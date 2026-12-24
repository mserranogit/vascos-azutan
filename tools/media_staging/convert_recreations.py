"""Convierte las 4 recreaciones IA del directorio de artefactos a WebP optimizado."""
from pathlib import Path
from PIL import Image, ImageOps

ART = Path(r"C:\Users\mike\.gemini\antigravity\brain\f1e4a0e4-be3d-486b-aca2-5a535658ca91")
OUT = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\images")

PAIRS = [
    (ART / "vascos_recreacion_medina_1798135545979.jpg", OUT / "vascos/vascos_recreacion_medina.webp"),
    (ART / "vascos_recreacion_hammam_1798135543240.jpg", OUT / "vascos/vascos_recreacion_hammam.webp"),
    (ART / "dolmen_recreacion_construccion_v3_1798135579484.jpg", OUT / "dolmen/dolmen_recreacion_construccion.webp"),
    (ART / "sevilleja_recreacion_idolo_1798135544155.jpg", OUT / "sevilleja/sevilleja_recreacion_idolo.webp"),
]

for src, dst in PAIRS:
    dst.parent.mkdir(parents=True, exist_ok=True)
    img = Image.open(src)
    img = ImageOps.exif_transpose(img).convert("RGB")
    if img.width > 1600:
        img = img.resize((1600, int(img.height * 1600 / img.width)), Image.Resampling.LANCZOS)
    img.save(dst, "WEBP", quality=82, method=6)
    print(f"SAVED {dst.name}: {img.width}x{img.height} ({dst.stat().st_size // 1024} KB)")
