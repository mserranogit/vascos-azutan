"""Genera toledo_jara.mbtiles (OpenTopoMap/OSM offline) y rutas GeoJSON reales."""
import json
import math
import sqlite3
import time
from io import BytesIO
from pathlib import Path
import requests
from PIL import Image

HEADERS = {"User-Agent": "PiedrasDeToledoOfflineApp/1.0 (personal educational guide)"}
MBTILES_PATH = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\maps\toledo_jara.mbtiles")
ROUTES_DIR = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\data\routes")


def deg2num(lat_deg: float, lon_deg: float, zoom: int):
    lat_rad = math.radians(lat_deg)
    n = 2.0 ** zoom
    xtile = int((lon_deg + 180.0) / 360.0 * n)
    ytile = int((1.0 - math.asinh(math.tan(lat_rad)) / math.pi) / 2.0 * n)
    return xtile, ytile


def tiles_in_bbox(lat_min, lon_min, lat_max, lon_max, zoom):
    x1, y1 = deg2num(lat_max, lon_min, zoom)
    x2, y2 = deg2num(lat_min, lon_max, zoom)
    res = []
    for x in range(min(x1, x2), max(x1, x2) + 1):
        for y in range(min(y1, y2), max(y1, y2) + 1):
            res.append((zoom, x, y))
    return res


def collect_tiles():
    s = set()
    # Regional: cubre Puente del Arzobispo, Azután, Vascos y Sevilleja de la Jara
    for z in (10, 11, 12, 13):
        s.update(tiles_in_bbox(39.53, -5.22, 39.85, -4.90, z))
    # Corredor principal: Azután <-> Dolmen <-> Navalmoralejo <-> Ciudad de Vascos
    for z in (14, 15):
        s.update(tiles_in_bbox(39.735, -5.155, 39.800, -5.060, z))
    # Zoom fino z16 solo en Ciudad de Vascos y Azután/Dolmen
    s.update(tiles_in_bbox(39.749, -5.098, 39.764, -5.076, 16))
    s.update(tiles_in_bbox(39.760, -5.143, 39.790, -5.120, 16))
    return sorted(s)


def build_mbtiles():
    tiles = collect_tiles()
    print(f"Total tiles planificados: {len(tiles)}")
    MBTILES_PATH.parent.mkdir(parents=True, exist_ok=True)
    if MBTILES_PATH.exists():
        MBTILES_PATH.unlink()

    conn = sqlite3.connect(str(MBTILES_PATH))
    cur = conn.cursor()
    cur.execute("CREATE TABLE metadata (name TEXT, value TEXT);")
    cur.execute(
        "CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB);"
    )
    cur.execute("CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row);")

    metadata = [
        ("name", "Piedras de Toledo - La Jara"),
        ("type", "baselayer"),
        ("version", "1.0"),
        ("description", "Mapa topográfico offline (Azután, Dolmen, Ciudad de Vascos y Sevilleja de la Jara)"),
        ("format", "webp"),
        ("bounds", "-5.22,39.53,-4.90,39.85"),
        ("minzoom", "10"),
        ("maxzoom", "16"),
        ("attribution", "© OpenStreetMap contributors · OpenTopoMap (CC-BY-SA)"),
    ]
    cur.executemany("INSERT INTO metadata (name, value) VALUES (?, ?);", metadata)

    # OpenTopoMap (con curvas de nivel para campo/senderismo); fallback a OSM estándar si alguna falla
    urls = [
        "https://a.tile.opentopomap.org/{z}/{x}/{y}.png",
        "https://b.tile.opentopomap.org/{z}/{x}/{y}.png",
        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
    ]

    ok = 0
    fail = 0
    for idx, (z, x, y) in enumerate(tiles):
        data = None
        for attempt in range(3):
            url = urls[(idx + attempt) % len(urls)].format(z=z, x=x, y=y)
            try:
                r = requests.get(url, headers=HEADERS, timeout=20)
                if r.status_code == 200 and r.content:
                    # Comprimir a WebP calidad 75 -> reduce mucho peso manteniendo gran nitidez
                    im = Image.open(BytesIO(r.content)).convert("RGB")
                    buf = BytesIO()
                    im.save(buf, "WEBP", quality=75, method=4)
                    data = buf.getvalue()
                    break
            except Exception:
                time.sleep(0.5)
        if data:
            tms_y = (2 ** z - 1) - y
            cur.execute(
                "INSERT OR REPLACE INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?);",
                (z, x, tms_y, data),
            )
            ok += 1
        else:
            fail += 1
        if (idx + 1) % 50 == 0:
            conn.commit()
            print(f"  Progreso: {idx + 1}/{len(tiles)} (ok={ok}, fail={fail})")
        time.sleep(0.08)

    conn.commit()
    conn.close()
    mb = MBTILES_PATH.stat().st_size / (1024 * 1024)
    print(f"MBTILES LISTO: {ok} tiles ok, {fail} fallos · {mb:.2f} MB")


def build_routes():
    ROUTES_DIR.mkdir(parents=True, exist_ok=True)
    # 1. Ruta real por carretera (OSRM) Azután -> Dolmen de Azután -> Ciudad de Vascos
    coords_str = "-5.126389,39.784167;-5.136691,39.764945;-5.087,39.756"
    osrm_url = f"https://router.project-osrm.org/route/v1/driving/{coords_str}?overview=full&geometries=geojson"
    r = requests.get(osrm_url, headers=HEADERS, timeout=25)
    r.raise_for_status()
    route = r.json()["routes"][0]
    dist_km = round(route["distance"] / 1000.0, 1)
    dur_min = max(1, round(route["duration"] / 60.0))

    car_geojson = {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "properties": {
                    "id": "route-car-main",
                    "name": "Pueblo de Azután → Dolmen → Ciudad de Vascos",
                    "mode": "car",
                    "distanceKm": dist_km,
                    "durationHint": f"~{dur_min} min en coche",
                    "surfaceWarning": "Último tramo hacia Ciudad de Vascos por pista de tierra (Fuentelapio → Las Cucañas). No apto para autobuses. El Dolmen carece de aparcamiento señalizado en la CM-4100.",
                },
                "geometry": route["geometry"],
            }
        ],
    }
    (ROUTES_DIR / "azutan_dolmen_vascos.geojson").write_text(
        json.dumps(car_geojson, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(f"RUTA COCHE OK: {dist_km} km, ~{dur_min} min")

    # 2. Itinerario a pie ORIENTATIVO interior Ciudad de Vascos (no es track GPS oficial)
    walk_geojson = {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "properties": {
                    "id": "route-walk-vascos",
                    "name": "Itinerario orientativo interior de Ciudad de Vascos",
                    "mode": "walk",
                    "distanceKm": 1.6,
                    "durationHint": "60–90 min a pie con audioguía",
                    "surfaceWarning": "Trazado orientativo. Dentro de la finca Las Cucañas sigue siempre los caminos marcados y no subas a los muros.",
                    "isSchematic": True,
                },
                "geometry": {
                    "type": "LineString",
                    "coordinates": [
                        [-5.0862, 39.7544],  # Puerta Sur / acceso
                        [-5.0868, 39.7556],  # Eje central / Área Centro
                        [-5.0872, 39.7565],  # La Vaguada / zoco y mezquita
                        [-5.0882, 39.7574],  # Ascenso Alcazaba (qasaba)
                        [-5.0887, 39.7567],  # Bajada Puerta Oeste
                        [-5.0894, 39.7563],  # Arrabal / Baños arroyo de la Mora
                    ],
                },
            }
        ],
    }
    (ROUTES_DIR / "vascos_interior.geojson").write_text(
        json.dumps(walk_geojson, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print("RUTA A PIE ORIENTATIVA OK")


if __name__ == "__main__":
    build_routes()
    build_mbtiles()
