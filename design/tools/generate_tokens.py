#!/usr/bin/env python3
"""Erzeugt lib/design_system/tokens/tokens.g.dart aus design/tokens.json.

Aufruf (aus dem Repo-Root):  python3 design/tools/generate_tokens.py
Prüfen, ob die Datei aktuell ist (CI):  python3 design/tools/generate_tokens.py --check
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
TOKENS = json.loads((REPO / "design" / "tokens.json").read_text(encoding="utf-8"))
TARGET = REPO / "lib" / "design_system" / "tokens" / "tokens.g.dart"


def color(hex_value: str) -> str:
    h = hex_value.lstrip("#").upper()
    if len(h) != 6:
        raise ValueError(f"Ungültige Farbe: {hex_value}")
    return f"Color(0xFF{h})"


def camel(name: str) -> str:
    parts = re.split(r"[^a-zA-Z0-9]", name)
    return parts[0] + "".join(p[:1].upper() + p[1:] for p in parts[1:])


def dart_string(value: str) -> str:
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'") + "'"


def public(d: dict) -> dict:
    return {k: v for k, v in d.items() if not k.startswith("$")}


def gen_accents() -> str:
    acc = TOKENS["accents"]
    lines = [
        "/// Vom Nutzer wählbare Akzentfarben (Standard: [OeviAccent.fallback]).",
        "enum OeviAccent {",
    ]
    entries = []
    for key, v in public(acc["options"]).items():
        labels = ", ".join(f"{dart_string(lang)}: {dart_string(text)}" for lang, text in v["label"].items())
        entries.append(
            f"  {camel(key)}(\n"
            f"    id: {dart_string(key)},\n"
            f"    seed: {color(v['seed'])},\n"
            f"    mascot: {color(v['mascot'])},\n"
            f"    mascotShade: {color(v['mascotShade'])},\n"
            f"    mascotHighlight: {color(v['mascotHighlight'])},\n"
            f"    stripe: {color(v['stripe'])},\n"
            f"    labels: {{{labels}}},\n"
            f"  )"
        )
    lines.append(",\n".join(entries) + ";")
    lines.append(
        """
  const OeviAccent({
    required this.id,
    required this.seed,
    required this.mascot,
    required this.mascotShade,
    required this.mascotHighlight,
    required this.stripe,
    required this.labels,
  });

  /// Stabile ID für die Speicherung (nie umbenennen).
  final String id;

  /// Seed für `ColorScheme.fromSeed`.
  final Color seed;

  /// Körperfarbe des Maskottchens.
  final Color mascot;

  /// Schattenfarbe des Maskottchens.
  final Color mascotShade;

  /// Glanzlicht des Maskottchens.
  final Color mascotHighlight;

  /// Zierstreifen des Maskottchens.
  final Color stripe;

  /// Anzeigenamen pro Sprachcode (de, fr, it, en).
  final Map<String, String> labels;
"""
    )
    lines.append(f"  /// Standard-Akzent.\n  static const OeviAccent fallback = OeviAccent.{camel(acc['default'])};\n")
    lines.append(
        """  /// Findet einen Akzent anhand seiner [id], sonst [fallback].
  static OeviAccent fromId(String? id) =>
      values.firstWhere((a) => a.id == id, orElse: () => fallback);

  /// Anzeigename in [languageCode], Rückfall auf Deutsch.
  String label(String languageCode) => labels[languageCode] ?? labels['de']!;
}
"""
    )
    return "\n".join(lines)


def gen_color_set(class_name: str, doc: str, data: dict) -> str:
    keys = list(public(data["light"]).keys())
    fields = "\n".join(f"  final Color {camel(k)};" for k in keys)
    params = "\n".join(f"    required this.{camel(k)}," for k in keys)

    def instance(mode: str) -> str:
        vals = "\n".join(f"    {camel(k)}: {color(data[mode][k])}," for k in keys)
        return f"  static const {class_name} {mode} = {class_name}(\n{vals}\n  );"

    return f"""/// {doc}
final class {class_name} {{
  const {class_name}({{
{params}
  }});

{fields}

{instance('light')}

{instance('dark')}
}}
"""


def gen_static_colors(class_name: str, doc: str, data: dict, prefix: str = "") -> list[str]:
    out = []
    for k, v in public(data).items():
        if isinstance(v, dict):
            out += gen_static_colors(class_name, doc, v, prefix + k + "_")
        else:
            out.append(f"  static const Color {camel(prefix + k)} = {color(v)};")
    return out


def gen_typography() -> str:
    t = TOKENS["typography"]
    families = {"display": t["display"]["family"], "text": t["text"]["family"]}
    lines = [
        "/// Ein Eintrag der Typo-Skala.",
        "final class OeviTypeToken {",
        "  const OeviTypeToken({",
        "    required this.family,",
        "    required this.size,",
        "    required this.weight,",
        "    required this.height,",
        "    this.letterSpacing = 0,",
        "    this.tabularFigures = false,",
        "  });",
        "",
        "  final String family;",
        "  final double size;",
        "  final int weight;",
        "  final double height;",
        "  final double letterSpacing;",
        "  final bool tabularFigures;",
        "}",
        "",
        "/// Schriften und Typo-Skala.",
        "abstract final class OeviTypography {",
        f"  static const String displayFamily = {dart_string(families['display'])};",
        f"  static const String textFamily = {dart_string(families['text'])};",
        "",
    ]
    for name, v in public(t["scale"]).items():
        fam = "displayFamily" if v["family"] == "display" else "textFamily"
        tabular = "tnum" in v.get("features", [])
        lines.append(
            f"  static const OeviTypeToken {camel(name)} = OeviTypeToken(\n"
            f"    family: {fam},\n"
            f"    size: {float(v['size'])},\n"
            f"    weight: {int(v['weight'])},\n"
            f"    height: {float(v['lineHeight'])},\n"
            + (f"    letterSpacing: {float(v['letterSpacing'])},\n" if "letterSpacing" in v else "")
            + ("    tabularFigures: true,\n" if tabular else "")
            + "  );"
        )
    lines.append("}")
    return "\n".join(lines)


def gen_numbers(class_name: str, doc: str, data: dict) -> str:
    vals = "\n".join(f"  static const double {camel(k)} = {float(v)};" for k, v in public(data).items())
    return f"/// {doc}\nabstract final class {class_name} {{\n{vals}\n}}\n"


def gen_motion() -> str:
    m = TOKENS["motion"]
    durs = "\n".join(f"  static const Duration {camel(k)} = Duration(milliseconds: {int(v)});" for k, v in public(m["duration"]).items())
    eases = "\n".join(f"  static const Cubic {camel(k)} = Cubic({', '.join(str(float(x)) for x in v)});" for k, v in public(m["easing"]).items())
    return f"""/// Bewegung: Dauern und Kurven. Bei reduzierter Bewegung siehe `OeviMotion.of`.
abstract final class OeviMotionTokens {{
{durs}

{eases}
}}
"""


def render() -> str:
    parts = [
        "// GENERATED CODE – NICHT VON HAND ÄNDERN.",
        "// Quelle: design/tokens.json · Generator: design/tools/generate_tokens.py",
        "// ignore_for_file: public_member_api_docs, lines_longer_than_80_chars",
        "",
        "import 'package:flutter/animation.dart' show Cubic;",
        "import 'package:flutter/painting.dart' show Color;",
        "",
        gen_accents(),
        gen_color_set("OeviNeutralColors", "Neutrale Flächen- und Textfarben.", TOKENS["neutral"]),
        gen_color_set("OeviStatusColors", "Status-Farben – unabhängig vom Akzent, immer mit Icon und Text kombinieren.", TOKENS["status"]),
        "/// Hintergrundfarben der Verkehrsmittel-Piktogramme (Glyphe weiss).\nabstract final class OeviModeColors {\n"
        + "\n".join(gen_static_colors("OeviModeColors", "", TOKENS["transportModes"]))
        + "\n}\n",
        "/// Swiss-Pastell-Illustrationsfarben.\nabstract final class OeviPalette {\n"
        + "\n".join(gen_static_colors("OeviPalette", "", TOKENS["palette"]))
        + "\n}\n",
        gen_typography(),
        "",
        gen_numbers("OeviRadius", "Eckenradien.", TOKENS["radius"]),
        gen_numbers("OeviSpacing", "Abstände (4er-Raster).", TOKENS["spacing"]),
        gen_motion(),
    ]
    return "\n".join(parts)


def formatted(content: str) -> str:
    """Formatiert mit `dart format`, damit Generator und CI-Formatprüfung übereinstimmen."""
    dart = shutil.which("dart")
    if dart is None:
        raise SystemExit("dart nicht gefunden – Flutter/Dart-SDK in den PATH aufnehmen.")
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "tokens.g.dart"
        path.write_text(content, encoding="utf-8")
        subprocess.run([dart, "format", "--output=write", str(path)], check=True, capture_output=True)
        return path.read_text(encoding="utf-8")


def main() -> int:
    content = formatted(render())
    if "--check" in sys.argv:
        current = TARGET.read_text(encoding="utf-8") if TARGET.exists() else ""
        if current != content:
            print("tokens.g.dart ist veraltet. Bitte 'python3 design/tools/generate_tokens.py' ausführen und 'dart format' anwenden.")
            return 1
        print("tokens.g.dart ist aktuell.")
        return 0
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    TARGET.write_text(content, encoding="utf-8")
    print("erzeugt", TARGET.relative_to(REPO))
    return 0


if __name__ == "__main__":
    sys.exit(main())
