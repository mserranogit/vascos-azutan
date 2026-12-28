"""Valida integridad referencial de los JSON y resume el peso real de assets/."""
import json
from pathlib import Path

root = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile")
sites = json.loads((root / "assets/data/sites.json").read_text(encoding="utf-8"))
tracks = json.loads((root / "assets/data/tracks.json").read_text(encoding="utf-8"))
timeline = json.loads((root / "assets/data/timeline.json").read_text(encoding="utf-8"))
credits = json.loads((root / "assets/data/credits.json").read_text(encoding="utf-8"))

errors = []
site_ids = {s["id"] for s in sites}
track_ids = {t["id"] for t in tracks}

for s in sites:
    for im in s["images"]:
        if not (root / im["assetPath"]).exists():
            errors.append(f"MISSING IMAGE: {im['assetPath']}")
    for tid in s["trackIds"]:
        if tid not in track_ids:
            errors.append(f"MISSING TRACK ID: {tid} in {s['id']}")

for t in tracks:
    if t["siteId"] not in site_ids:
        errors.append(f"BAD SITE ID: {t['siteId']} in {t['id']}")
    if not (root / t["assetPath"]).exists():
        errors.append(f"MISSING AUDIO: {t['assetPath']}")
    if not (root / t["coverImagePath"]).exists():
        errors.append(f"MISSING COVER: {t['coverImagePath']}")

for ev in timeline:
    if ev["siteId"] not in site_ids:
        errors.append(f"BAD TL SITE: {ev['siteId']}")
    if ev["relatedTrackId"] and ev["relatedTrackId"] not in track_ids:
        errors.append(f"BAD TL TRACK: {ev['relatedTrackId']}")

for im in credits["images"]:
    if not (root / im["assetPath"]).exists():
        errors.append(f"MISSING CREDIT IMG: {im['assetPath']}")

for f in [
    "assets/maps/toledo_jara.mbtiles",
    "assets/data/routes/azutan_dolmen_vascos.geojson",
    "assets/data/routes/vascos_interior.geojson",
]:
    if not (root / f).exists():
        errors.append(f"MISSING FILE: {f}")

assets_dir = root / "assets"
by_top = {}
for p in assets_dir.rglob("*"):
    if p.is_file() and p.name != ".gitkeep":
        top = p.relative_to(assets_dir).parts[0]
        by_top[top] = by_top.get(top, 0) + p.stat().st_size

print("ERRORS:", errors if errors else "NONE (100% VALID)")
print(f"COUNTS: sites={len(sites)}, tracks={len(tracks)}, timeline={len(timeline)}, credited_images={len(credits['images'])}")
total = sum(by_top.values())
for k, v in sorted(by_top.items()):
    print(f"  assets/{k}: {v / (1024 * 1024):.2f} MB")
print(f"TOTAL ASSETS: {total / (1024 * 1024):.2f} MB")
