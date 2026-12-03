#!/usr/bin/env python3
"""Erzeugt die gebündelten statischen Schriftschnitte aus den variablen Google-Fonts-Dateien.

Quelle: https://github.com/google/fonts (ofl/nunito, ofl/inter), Lizenz SIL OFL 1.1.

Aufruf: python3 design/tools/build_fonts.py <ordner-mit-variablen-ttf>
Benötigt: pip install fonttools
"""
from __future__ import annotations

import shutil
import sys
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

OUT = Path(__file__).resolve().parents[2] / "assets" / "fonts"

NUNITO = {"Bold": 700, "ExtraBold": 800, "Black": 900}
INTER = {"Regular": 400, "Medium": 500, "SemiBold": 600, "Bold": 700}


def build(src: Path, family: str, weights: dict[str, int], extra_axes: dict[str, float]) -> None:
    for name, weight in weights.items():
        font = TTFont(src)
        axes = {"wght": weight, **extra_axes}
        static = instantiateVariableFont(font, axes, static=True)
        target = OUT / f"{family}-{name}.ttf"
        static.save(target)
        print("erzeugt", target.name)


def main() -> None:
    src_dir = Path(sys.argv[1])
    OUT.mkdir(parents=True, exist_ok=True)
    build(src_dir / "nunito_Nunito[wght].ttf", "Nunito", NUNITO, {})
    build(src_dir / "inter_Inter[opsz,wght].ttf", "Inter", INTER, {"opsz": 14})
    shutil.copy(src_dir / "nunito_OFL.txt", OUT / "Nunito-OFL.txt")
    shutil.copy(src_dir / "inter_OFL.txt", OUT / "Inter-OFL.txt")


if __name__ == "__main__":
    main()
