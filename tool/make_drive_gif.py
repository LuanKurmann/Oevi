#!/usr/bin/env python3
"""Baut aus build/oevi_drive/frame_*.png ein GIF der Övi-Fahrt.

Aufruf (Repo-Root), nach dem Rendern der Einzelbilder:
  flutter test test/screenshots/drive_animation_test.dart --run-skipped --update-goldens
  python3 tool/make_drive_gif.py [ziel.gif]
"""
import sys
from pathlib import Path

from PIL import Image

FRAMES = sorted(Path("build/oevi_drive").glob("frame_*.png"))
TARGET = Path(sys.argv[1] if len(sys.argv) > 1 else "docs/screenshots/oevi_faehrt.gif")
WIDTH = 600
SCENE_RATIO = 220 / 390  # nur die Szene, ohne Begrüssung darunter

if not FRAMES:
    sys.exit("Keine Einzelbilder gefunden – zuerst den Animationstest ausführen.")

images = []
for path in FRAMES:
    img = Image.open(path).convert("RGB")
    w = img.width
    img = img.crop((0, 0, w, round(w * SCENE_RATIO)))
    img = img.resize((WIDTH, round(WIDTH * SCENE_RATIO)), Image.LANCZOS)
    images.append(img.quantize(colors=128, method=Image.Quantize.MEDIANCUT))

TARGET.parent.mkdir(parents=True, exist_ok=True)
images[0].save(
    TARGET,
    save_all=True,
    append_images=images[1:],
    duration=round(1000 / 12),
    loop=0,
    optimize=True,
)
print(f"{TARGET} ({len(images)} Bilder, {TARGET.stat().st_size // 1024} KB)")
