#!/usr/bin/env python3
"""Baut aus build/oevi_drive/<szene>/frame_*.png je ein GIF der Övi-Welt.

Aufruf (Repo-Root), nach dem Rendern der Einzelbilder:
  flutter test test/screenshots/drive_animation_test.dart --run-skipped --update-goldens
  python3 tool/make_drive_gif.py
Ergebnis: docs/screenshots/oevi_welt_<szene>.gif
"""
import sys
from pathlib import Path

from PIL import Image

SOURCE = Path("build/oevi_drive")
TARGET_DIR = Path("docs/screenshots")
WIDTH = 600
SCENE_RATIO = 220 / 390  # nur die Szene, ohne Begrüssung darunter
FPS = 12

scenes = sorted(p for p in SOURCE.iterdir() if p.is_dir()) if SOURCE.exists() else []
if not scenes:
    sys.exit("Keine Einzelbilder gefunden – zuerst den Animationstest ausführen.")

TARGET_DIR.mkdir(parents=True, exist_ok=True)
for scene in scenes:
    frames = sorted(scene.glob("frame_*.png"))
    images = []
    for path in frames:
        img = Image.open(path).convert("RGB")
        w = img.width
        img = img.crop((0, 0, w, round(w * SCENE_RATIO)))
        img = img.resize((WIDTH, round(WIDTH * SCENE_RATIO)), Image.LANCZOS)
        images.append(img.quantize(colors=160, method=Image.Quantize.MEDIANCUT))
    target = TARGET_DIR / f"oevi_welt_{scene.name}.gif"
    images[0].save(
        target,
        save_all=True,
        append_images=images[1:],
        duration=round(1000 / FPS),
        loop=0,
        optimize=True,
    )
    print(f"{target} ({len(images)} Bilder, {target.stat().st_size // 1024} KB)")
