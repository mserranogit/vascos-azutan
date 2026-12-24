"""Genera dos paquetes MBTiles offline adicionales para el mismo corredor de La Jara:
- toledo_jara_streets.mbtiles (estilo limpio de calles/carreteras tipo Google Maps)
- toledo_jara_satellite.mbtiles (imagen aérea Esri World Imagery)
"""
import math
import sqlite3
import time
from io import BytesIO
from pathlib import Path
import requests
from PIL import Image

HEADERS = {"User-Agent": "PiedrasDeToledoOfflineApp/1.0 (personal educational guide)"}
MAPS_DIR = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\maps")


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


def collect_tiles():
    s = set()
    for z in (10, 11, 12, 13):
        s.update(tiles_in_bbox(39.53, -5.22, 39.85, -4.90, z))
    for z in (14, 15):
        s.update(tiles_in_bbox(39.735, -5.155, 39.800, -5.060, z))
    s.update(tiles_in_bbox(39.749, -5.098, 39.764, -5.076, 16))
    s.update(tiles_in_bbox(39.760, -5.143, 39.790, -5.120, 16))
    return sorted(s)


def build_layer(filename: str, name: str, description: str, attribution: str, urls: list[str], quality: int = 75):
    tiles = collect_tiles()
    out = MAPS_DIR / filename
    if out.exists():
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
            ("version", "1.0"),
            ("description", description),
            ("format", "webp"),
            ("bounds", "-5.22,39.53,-4.90,39.85"),
            ("minzoom", "10"),
            ("maxzoom", "16"),
            ("attribution", attribution),
        ],
    )

    ok = 0
    fail = 0
    for idx, (z, x, y) in enumerate(tiles):
        data = None
        for attempt in range(3):
            url = urls[(idx + attempt) % len(urls)].format(z=z, x=x, y=y)
            try:
                r = requests.get(url, headers=HEADERS, timeout=20)
                if r.status_code == 200 and r.content:
                    im = Image.open(BytesIO(r.content)).convert("RGB")
                    buf = BytesIO()
                    im.save(buf, "WEBP", quality=quality, method=4)
                    data = buf.getvalue()
                    break
            except Exception:
                time.sleep(0.4)
        if data:
            tms_y = (2 ** z - 1) - y
            cur.execute(
                "INSERT OR REPLACE INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?);",
                (z, x, tms_y, data),
            )
            ok += 1
        else:
            fail += 1
        if (idx + 1) % 75 == 0:
            conn.commit()
            print(f"  [{filename}] {idx + 1}/{len(tiles)} (ok={ok}, fail={fail})", flush=True)
        time.sleep(0.05)

    conn.commit()
    conn.close()
    mb = out.stat().st_size / (1024 * 1024)
    print(f"LISTO {filename}: {ok}/{len(tiles)} ok, {fail} fallos · {mb:.2f} MB", flush=True)


if __name__ == "__main__":
    build_layer(
        "toledo_jara_streets.mbtiles",
        "Piedras de Toledo - Calles OSM",
        "Mapa limpio de calles y carreteras (CARTO Voyager / OpenStreetMap)",
        "© OpenStreetMap contributors · © CARTO",
        [
            "https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png",
            "https://b.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png",
            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
        ],
        quality=78,
    )
    build_layer(
        "toledo_jara_satellite.mbtiles",
        "Piedras de Toledo - Satélite",
        "Ortofoto aérea (Esri World Imagery)",
        "© Esri, Maxar, Earthstar Geographics",
        [
            "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
        ],
        quality=72,
    )
