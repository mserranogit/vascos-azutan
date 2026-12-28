"""Actualiza la ruta principal de 5 paradas (OSRM) y reconstruye las 3 capas MBTiles offline
cubriendo Azután, Dolmen de Azután (coordenada verificada), Centro de Interpretación (Navalmoralejo),
Ciudad de Vascos y Belvís de la Jara, además de Sevilleja de la Jara en vista regional.
"""
import json
import math
import sqlite3
import time
from io import BytesIO
from pathlib import Path
import requests
from PIL import Image

HEADERS = {"User-Agent": "PiedrasDeToledoOfflineApp/1.0 (personal educational guide)"}
MAPS_DIR = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\maps")
ROUTES_DIR = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\data\routes")

# Coordenadas verificadas (Wikipedia ES / OSM / Esri World Imagery)
STOPS = [
    ("Pueblo de Azután", 39.784167, -5.126389),
    ("Dolmen de Azután", 39.780606, -5.148400),
    ("Centro de Interpretación (Navalmoralejo)", 39.738308, -5.144819),
    ("Ciudad de Vascos", 39.756000, -5.087000),
    ("Belvís de la Jara", 39.759414, -4.949536),
]


def deg2num(lat_deg: float, lon_deg: float, zoom: int):
    lat_rad = math.radians(lat_deg)
    n = 2.0 ** zoom
    xtile = int((lon_deg + 180.0) / 360.0 * n)
    ytile = int((1.0 - math.asinh(math.tan(lat_rad)) / math.pi) / 2.0 * n)
    return xtile, ytile


def tiles_in_bbox(lat_min, lon_min, lat_max, lon_max, zoom):
    x1, y1 = deg2num(lat_max, lon_min, zoom)
    x2, y2 = deg2num(lat_min, lon_max, zoom)
    return [
        (zoom, x, y)
        for x in range(min(x1, x2), max(x1, x2) + 1)
        for y in range(min(y1, y2), max(y1, y2) + 1)
    ]


def collect_tiles(route_coords):
    s = set()
    # Regional z10–z13: toda la comarca de La Jara (incl. Sevilleja y Belvís)
    for z in (10, 11, 12, 13):
        s.update(tiles_in_bbox(39.53, -5.22, 39.85, -4.90, z))
    # z14: corredor completo desde Azután/Navalmoralejo hasta Belvís de la Jara
    s.update(tiles_in_bbox(39.725, -5.160, 39.800, -4.935, 14))
    # z15: núcleo Azután–Dolmen–Navalmoralejo–Vascos + entorno Belvís de la Jara + tiles a lo largo de la ruta
    s.update(tiles_in_bbox(39.730, -5.158, 39.796, -5.075, 15))
    s.update(tiles_in_bbox(39.748, -4.968, 39.772, -4.932, 15))
    for lon, lat in route_coords:
        tx, ty = deg2num(lat, lon, 15)
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                s.add((15, tx + dx, ty + dy))
    # z16: detalle fino alrededor de cada una de las 5 paradas
    s.update(tiles_in_bbox(39.776, -5.154, 39.790, -5.120, 16))  # Azután + Dolmen
    s.update(tiles_in_bbox(39.733, -5.150, 39.745, -5.137, 16))  # Navalmoralejo (C.I.)
    s.update(tiles_in_bbox(39.749, -5.098, 39.764, -5.076, 16))  # Ciudad de Vascos
    s.update(tiles_in_bbox(39.753, -4.958, 39.766, -4.942, 16))  # Belvís de la Jara
    return sorted(s)


def build_route():
    ROUTES_DIR.mkdir(parents=True, exist_ok=True)
    coords_str = ";".join(f"{lng},{lat}" for _, lat, lng in STOPS)
    osrm_url = f"https://router.project-osrm.org/route/v1/driving/{coords_str}?overview=full&geometries=geojson"
    r = requests.get(osrm_url, headers=HEADERS, timeout=25)
    r.raise_for_status()
    route = r.json()["routes"][0]
    dist_km = round(route["distance"] / 1000.0, 1)
    dur_min = max(1, round(route["duration"] / 60.0))
    legs = [
        {
            "from": STOPS[i][0],
            "to": STOPS[i + 1][0],
            "distanceKm": round(leg["distance"] / 1000.0, 1),
            "durationMin": max(1, round(leg["duration"] / 60.0)),
        }
        for i, leg in enumerate(route["legs"])
    ]
    print("LEGS:", json.dumps(legs, ensure_ascii=False))
    print(f"TOTAL: {dist_km} km, ~{dur_min} min ({len(route['geometry']['coordinates'])} pts)")

    car_geojson = {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "properties": {
                    "id": "route-car-main",
                    "name": "Azután → Dolmen → C.I. Navalmoralejo → Vascos → Belvís de la Jara",
                    "mode": "car",
                    "distanceKm": dist_km,
                    "durationHint": f"~{dur_min} min en coche (con pistas)",
                    "surfaceWarning": (
                        "El Dolmen de Azután carece de aparcamiento señalizado en la CM-4100. "
                        "El acceso entre Navalmoralejo y Ciudad de Vascos (6,9 km) y la salida hacia el este "
                        "discurren por pista de tierra (Fuentelapio → Las Cucañas), no apta para autobuses."
                    ),
                },
                "geometry": route["geometry"],
            }
        ],
    }
    out_file = ROUTES_DIR / "azutan_dolmen_vascos.geojson"
    out_file.write_text(json.dumps(car_geojson, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"WROTE {out_file}")
    return route["geometry"]["coordinates"]


def build_layer(filename: str, name: str, description: str, attribution: str, urls: list[str], tiles: list, quality: int = 75):
    out = MAPS_DIR / filename
    tmp_old = {}
    # Reuse existing tiles from previous mbtiles when possible to save bandwidth and time!
    if out.exists():
        try:
            old_conn = sqlite3.connect(str(out))
            for z, col, row, blob in old_conn.execute("SELECT zoom_level, tile_column, tile_row, tile_data FROM tiles"):
                tmp_old[(z, col, row)] = blob
            old_conn.close()
        except Exception:
            pass
        out.unlink()

    conn = sqlite3.connect(str(out))
    cur = conn.cursor()
    cur.execute("CREATE TABLE metadata (name TEXT, value TEXT);")
    cur.execute("CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB);")
    cur.execute("CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row);")
    cur.executemany(
        "INSERT INTO metadata (name, value) VALUES (?, ?);",
        [
            ("name", name),
            ("type", "baselayer"),
            ("version", "3.0"),
            ("description", description),
            ("format", "webp"),
            ("bounds", "-5.22,39.53,-4.90,39.85"),
            ("minzoom", "10"),
            ("maxzoom", "16"),
            ("attribution", attribution),
        ],
    )

    reused = 0
    fetched = 0
    fail = 0
    for idx, (z, x, y) in enumerate(tiles):
        tms_y = (2 ** z - 1) - y
        if (z, x, tms_y) in tmp_old:
            cur.execute(
                "INSERT OR REPLACE INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?);",
                (z, x, tms_y, tmp_old[(z, x, tms_y)]),
            )
            reused += 1
            continue

        data = None
        for attempt in range(4):
            url = urls[(idx + attempt) % len(urls)].format(z=z, x=x, y=y)
            try:
                r = requests.get(url, headers=HEADERS, timeout=20)
                if r.status_code == 200 and r.content and r.headers.get("Content-Type", "").startswith("image/"):
                    im = Image.open(BytesIO(r.content)).convert("RGB")
                    buf = BytesIO()
                    im.save(buf, "WEBP", quality=quality, method=4)
                    data = buf.getvalue()
                    break
            except Exception:
                time.sleep(0.5)
        if data:
            cur.execute(
                "INSERT OR REPLACE INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?);",
                (z, x, tms_y, data),
            )
            fetched += 1
        else:
            fail += 1
        if fetched > 0 and fetched % 50 == 0:
            conn.commit()
            print(f"  [{filename}] {idx + 1}/{len(tiles)} (reused={reused}, fetched={fetched}, fail={fail})", flush=True)
        time.sleep(0.05)

    conn.commit()
    conn.close()
    mb = out.stat().st_size / (1024 * 1024)
    print(f"LISTO {filename}: reused={reused}, fetched={fetched}, fail={fail} · {mb:.2f} MB", flush=True)


if __name__ == "__main__":
    route_coords = build_route()
    tiles = collect_tiles(route_coords)
    print(f"TOTAL TILES PLANIFICADOS: {len(tiles)}", flush=True)
    # Count per zoom
    by_z = {}
    for z, _, _ in tiles:
        by_z[z] = by_z.get(z, 0) + 1
    print("POR ZOOM:", sorted(by_z.items()), flush=True)

    build_layer(
        "toledo_jara_streets.mbtiles",
        "Piedras de Toledo - Calles",
        "Mapa limpio de calles y carreteras (Esri World Street Map)",
        "© Esri, HERE, Garmin, © OpenStreetMap contributors",
        [
            "https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}",
        ],
        tiles,
        quality=78,
    )
    build_layer(
        "toledo_jara.mbtiles",
        "Piedras de Toledo - Topográfico",
        "Mapa topográfico puro (OpenTopoMap)",
        "© OpenStreetMap contributors · OpenTopoMap (CC-BY-SA)",
        [
            "https://a.tile.opentopomap.org/{z}/{x}/{y}.png",
            "https://b.tile.opentopomap.org/{z}/{x}/{y}.png",
            "https://c.tile.opentopomap.org/{z}/{x}/{y}.png",
        ],
        tiles,
        quality=75,
    )
    build_layer(
        "toledo_jara_satellite.mbtiles",
        "Piedras de Toledo - Satélite",
        "Ortofoto aérea (Esri World Imagery)",
        "© Esri, Maxar, Earthstar Geographics",
        [
            "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
        ],
        tiles,
        quality=72,
    )
