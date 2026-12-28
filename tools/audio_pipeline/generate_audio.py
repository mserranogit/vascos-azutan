"""Genera los audios explicativos en español con Edge TTS + normalización ffmpeg (-16 LUFS, mono).
Uso:
  python generate_audio.py                  # regenera todas las pistas
  python generate_audio.py --only p01 p02 b01 b02  # solo las indicadas (conservando el resto)
"""
import asyncio
import json
import subprocess
import sys
from pathlib import Path
import edge_tts

SCRIPTS_DIR = Path(r"i:\___IA_mobile\vascos-azutan\tools\audio_pipeline\scripts")
RAW_DIR = Path(r"i:\___IA_mobile\vascos-azutan\tools\audio_pipeline\raw")
OUT_AUDIO_DIR = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\audio")
OUT_TRACKS_JSON = Path(r"i:\___IA_mobile\vascos-azutan\src\mobile\assets\data\tracks.json")
META_PATH = Path(r"i:\___IA_mobile\vascos-azutan\tools\audio_pipeline\tracks_meta.json")


def ffprobe_duration(path: Path) -> int:
    out = subprocess.check_output(
        [
            "ffprobe",
            "-v",
            "error",
            "-show_entries",
            "format=duration",
            "-of",
            "default=noprint_wrappers=1:nokey=1",
            str(path),
        ],
        text=True,
    ).strip()
    return max(1, round(float(out)))


async def synth_one(item: dict) -> dict:
    track_id = item["id"]
    script_file = SCRIPTS_DIR / f"{track_id}.txt"
    text = script_file.read_text(encoding="utf-8").strip()
    raw_mp3 = RAW_DIR / f"{track_id}_raw.mp3"
    final_mp3 = OUT_AUDIO_DIR / f"{track_id}.mp3"

    voice = item.get("voice", "es-ES-AlvaroNeural")
    rate = item.get("rate", "-4%")

    comm = edge_tts.Communicate(text=text, voice=voice, rate=rate)
    await comm.save(str(raw_mp3))

    # Normalización EBU R128 (-16 LUFS), mono, 24 kHz, 64 kbps CBR -> óptimo para voz en campo
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-i",
            str(raw_mp3),
            "-ac",
            "1",
            "-ar",
            "24000",
            "-af",
            "loudnorm=I=-16:TP=-1.5:LRA=11",
            "-c:a",
            "libmp3lame",
            "-b:a",
            "64k",
            str(final_mp3),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    dur = ffprobe_duration(final_mp3)
    kb = final_mp3.stat().st_size // 1024
    print(f"OK {track_id}: {dur}s ({dur//60}:{dur%60:02d}) · {kb} KB · {voice}")

    return {
        "id": track_id,
        "siteId": item["siteId"],
        "order": item["order"],
        "title": item["title"],
        "durationSeconds": dur,
        "assetPath": f"assets/audio/{track_id}.mp3",
        "coverImagePath": item["coverImagePath"],
        "coverIsRecreation": item.get("coverIsRecreation", False),
        "voice": voice,
        "summary": item["summary"],
        "transcript": text,
        "sourceRefs": item["sourceRefs"],
    }


async def main():
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    OUT_AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    meta = json.loads(META_PATH.read_text(encoding="utf-8"))

    only_ids = None
    if "--only" in sys.argv:
        idx = sys.argv.index("--only")
        only_ids = set(sys.argv[idx + 1 :])

    existing = {}
    if OUT_TRACKS_JSON.exists():
        for t in json.loads(OUT_TRACKS_JSON.read_text(encoding="utf-8")):
            existing[t["id"]] = t

    results = []
    for item in meta:
        tid = item["id"]
        if only_ids is not None and tid not in only_ids and tid in existing:
            results.append(existing[tid])
        else:
            results.append(await synth_one(item))

    OUT_TRACKS_JSON.write_text(
        json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    total_s = sum(r["durationSeconds"] for r in results)
    total_mb = sum((OUT_AUDIO_DIR / f"{r['id']}.mp3").stat().st_size for r in results) / (1024 * 1024)
    print(f"\nTOTAL: {len(results)} pistas · {total_s//60}:{total_s%60:02d} min · {total_mb:.2f} MB")


if __name__ == "__main__":
    asyncio.run(main())
