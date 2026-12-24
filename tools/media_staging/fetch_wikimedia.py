"""Descarga fotografías reales CC/PD desde Wikimedia Commons y las convierte a WebP optimizado."""
import json
import os
import sys
from io import BytesIO
from pathlib import Path
import requests
from PIL import Image, ImageOps

HEADERS = {
    "User-Agent": "PiedrasDeToledoApp/1.0 (https://example.local; educational archaeological field guide)"
}

API = "https://commons.wikimedia.org/w/api.php"
OUT_ROOT = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\images")
MANIFEST_PATH = Path(r"i:\___IA_mobile\vascos-azutan\tools\media_staging\wikimedia_manifest.json")

CATEGORIES = [
    ("Category:Ciudad de Vascos", 12),
    ("Category:Dolmen de Azután", 10),
    ("Category:Azután", 10),
]


def list_category_files(cat: str, limit: int = 12):
    r = requests.get(
        API,
        params={
            "action": "query",
            "format": "json",
            "generator": "categorymembers",
            "gcmtitle": cat,
            "gcmtype": "file",
            "gcmlimit": limit,
            "prop": "imageinfo",
            "iiprop": "url|size|mime|extmetadata",
            "iiurlwidth": 1600,
        },
        headers=HEADERS,
        timeout=30,
    )
    r.raise_for_status()
    pages = r.json().get("query", {}).get("pages", {})
    items = []
    for p in pages.values():
        ii = (p.get("imageinfo") or [None])[0]
        if not ii:
            continue
        mime = ii.get("mime", "")
        if not mime.startswith("image/") or mime == "image/svg+xml":
            continue
        meta = ii.get("extmetadata", {})
        items.append(
            {
                "title": p.get("title", ""),
                "url": ii.get("thumburl") or ii.get("url"),
                "descriptionurl": ii.get("descriptionurl", ""),
                "width": ii.get("thumbwidth") or ii.get("width", 0),
                "height": ii.get("thumbheight") or ii.get("height", 0),
                "license": (meta.get("LicenseShortName") or {}).get("value", "CC/PD"),
                "artist": (meta.get("Artist") or {}).get("value", "Desconocido"),
                "description": (meta.get("ImageDescription") or {}).get("value", ""),
            }
        )
    return items


def main():
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    if "--list" in sys.argv:
        all_info = {}
        for cat, lim in CATEGORIES:
            items = list_category_files(cat, lim)
            all_info[cat] = items
            print(f"\n=== {cat} ({len(items)}) ===")
            for i, it in enumerate(items):
                print(f"  [{i}] {it['title']} | {it['width']}x{it['height']} | {it['license']}")
        MANIFEST_PATH.write_text(json.dumps(all_info, ensure_ascii=False, indent=2), encoding="utf-8")
        return

    # Descargar selección curada
    data = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    selections = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    credits = []
    for sel in selections:
        cat_items = data.get(sel["category"], [])
        item = next((x for x in cat_items if x["title"] == sel["title"]), None)
        if not item:
            print(f"SKIP (not found): {sel['title']}")
            continue
        out_file = OUT_ROOT / sel["dest"]
        out_file.parent.mkdir(parents=True, exist_ok=True)
        resp = requests.get(item["url"], headers=HEADERS, timeout=45)
        resp.raise_for_status()
        img = Image.open(BytesIO(resp.content))
        img = ImageOps.exif_transpose(img).convert("RGB")
        if img.width > 1600:
            ratio = 1600 / img.width
            img = img.resize((1600, int(img.height * ratio)), Image.Resampling.LANCZOS)
        img.save(out_file, "WEBP", quality=80, method=6)
        size_kb = out_file.stat().st_size // 1024
        print(f"SAVED {out_file.name}: {img.width}x{img.height} ({size_kb} KB)")
        credits.append(
            {
                "assetPath": f"assets/images/{sel['dest'].replace(os.sep, '/')}",
                "kind": "realPhoto",
                "title": sel["title"],
                "author": item["artist"],
                "license": item["license"],
                "sourceUrl": item["descriptionurl"],
            }
        )
    Path(r"i:\___IA_mobile\vascos-azutan\tools\media_staging\downloaded_credits.json").write_text(
        json.dumps(credits, ensure_ascii=False, indent=2), encoding="utf-8"
    )


if __name__ == "__main__":
    main()
