"""Reconstruye toledo_jara_streets.mbtiles (Esri World Street Map) y
toledo_jara.mbtiles (OpenTopoMap puro, SIN tile.openstreetmap.org),
y genera mosaicos de verificación visual para las 3 capas offline.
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
SCRATCH = Path(r"C:\Users\mike\.gemini\antigravity\brain\f1e4a0e4-be3d-486b-aca2-5a535658ca91\scratch")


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
            ("version", "2.0"),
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
        time.sleep(0.06)

    conn.commit()
    conn.close()
    mb = out.stat().st_size / (1024 * 1024)
    print(f"LISTO {filename}: {ok}/{len(tiles)} ok, {fail} fallos · {mb:.2f} MB", flush=True)


def save_mosaic(filename: str, out_name: str):
    SCRATCH.mkdir(parents=True, exist_ok=True)
    cx, cy = deg2num(39.765, -5.110, 13)
    conn = sqlite3.connect(str(MAPS_DIR / filename))
    canvas = Image.new("RGB", (256 * 3, 256 * 3), (237, 230, 216))
    for dy in range(-1, 2):
        for dx in range(-1, 2):
            x, y = cx + dx, cy + dy
            tms_y = (2 ** 13 - 1) - y
            row = conn.execute(
                "SELECT tile_data FROM tiles WHERE zoom_level=13 AND tile_column=? AND tile_row=?",
                (x, tms_y),
            ).fetchone()
            if row:
                im = Image.open(BytesIO(row[0])).convert("RGB")
                canvas.paste(im, ((dx + 1) * 256, (dy + 1) * 256))
    conn.close()
    p = SCRATCH / out_name
    canvas.save(p)
    print(f"MOSAICO: {p.name}", flush=True)


if __name__ == "__main__":
    # 1. Calles limpio con Esri World Street Map (sin API key, sin OSM block)
    build_layer(
        "toledo_jara_streets.mbtiles",
        "Piedras de Toledo - Calles",
        "Mapa limpio de calles y carreteras (Esri World Street Map)",
        "© Esri, HERE, Garmin, © OpenStreetMap contributors",
        [
            "https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}",
        ],
        quality=78,
    )
    # 2. Topográfico puro con OpenTopoMap (sin rotación a tile.openstreetmap.org)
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
        quality=75,
    )
    # 3. Mosaicos visuales de las 3 capas para inspección humana
    save_mosaic("toledo_jara_streets.mbtiles", "mosaic_streets_z13.png")
    save_mosaic("toledo_jara.mbtiles", "mosaic_topo_z13.png")
    save_mosaic("toledo_jara_satellite.mbtiles", "mosaic_satellite_z13.png")
