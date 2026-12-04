#!/usr/bin/env python3
"""Erzeugt alle Övi-Illustrationen als SVG aus design/tokens.json.

Aufruf (aus dem Repo-Root):  python3 design/tools/generate_svgs.py

Die SVGs sind statische Basis-Assets (für flutter_svg, Store-Grafiken und als
Ebenen-Vorlage für die Rive-Animationen). Jede Szene/Figur ist in benannte
Gruppen (<g id="...">) zerlegt, damit sie in Rive einzeln animiert werden kann.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOKENS = json.loads((ROOT / "tokens.json").read_text(encoding="utf-8"))
OUT = ROOT / "assets"
P = TOKENS["palette"]
N = P["night"]
INK = P["ink"]


def svg(view_w: int, view_h: int, body: str, title: str) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {view_w} {view_h}" '
        f'width="{view_w}" height="{view_h}" role="img" aria-labelledby="t">\n'
        f"<title id=\"t\">{title}</title>\n{body}\n</svg>\n"
    )


def write(rel: str, content: str) -> None:
    path = OUT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


# --------------------------------------------------------------------------
# Maskottchen „Övi“ (viewBox 0 0 200 200)
# --------------------------------------------------------------------------

def mascot(mood: str, accent: dict, uid: str = "m") -> str:
    """Gibt die Gruppen des Maskottchens zurück (ohne <svg>-Wrapper)."""
    body_c = accent["mascot"]
    shade = accent["mascotShade"]
    hi = accent["mascotHighlight"]
    stripe = accent["stripe"]
    lights_on = mood != "sleeping"
    light_c = "#FFE29A" if lights_on else "#C9CED8"

    eyes = {
        "idle": f'''<g id="eyes">
  <ellipse cx="82" cy="96" rx="8" ry="11" fill="{INK}"/><ellipse cx="118" cy="96" rx="8" ry="11" fill="{INK}"/>
  <circle cx="85" cy="91.5" r="3" fill="#fff"/><circle cx="121" cy="91.5" r="3" fill="#fff"/>
</g>''',
        "happy": f'''<g id="eyes" fill="none" stroke="{INK}" stroke-width="5" stroke-linecap="round">
  <path d="M73 99 Q82 85 91 99"/><path d="M109 99 Q118 85 127 99"/>
</g>''',
        "worried": f'''<g id="eyes">
  <ellipse cx="80" cy="98" rx="7" ry="10" fill="{INK}"/><ellipse cx="116" cy="98" rx="7" ry="10" fill="{INK}"/>
  <circle cx="82" cy="94" r="2.6" fill="#fff"/><circle cx="118" cy="94" r="2.6" fill="#fff"/>
  <path d="M70 82 L90 78" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>
  <path d="M110 78 L130 82" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>
</g>''',
        "sad": f'''<g id="eyes">
  <ellipse cx="82" cy="100" rx="7" ry="9" fill="{INK}"/><ellipse cx="118" cy="100" rx="7" ry="9" fill="{INK}"/>
  <circle cx="84" cy="97" r="2.4" fill="#fff"/><circle cx="120" cy="97" r="2.4" fill="#fff"/>
  <path d="M72 86 L90 82" stroke="{INK}" stroke-width="4" stroke-linecap="round" transform="rotate(14 81 84)"/>
  <path d="M110 82 L128 86" stroke="{INK}" stroke-width="4" stroke-linecap="round" transform="rotate(-14 119 84)"/>
  <path d="M126 106 q3 7 0 10 q-3 -3 0 -10z" fill="#7FC3EA"/>
</g>''',
        "sleeping": f'''<g id="eyes" fill="none" stroke="{INK}" stroke-width="4.5" stroke-linecap="round">
  <path d="M73 96 Q82 104 91 96"/><path d="M109 96 Q118 104 127 96"/>
</g>''',
    }[mood]

    mouth = {
        "idle": f'<path id="mouth" d="M91 112 Q100 120 109 112" fill="none" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>',
        "happy": f'''<g id="mouth"><path d="M86 109 Q100 128 114 109 Z" fill="{INK}" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/>
  <path d="M93 118 Q100 114 107 118 Q100 124 93 118Z" fill="{P["rose"]}"/></g>''',
        "worried": f'<path id="mouth" d="M88 116 q4 -4 8 0 t8 0 t8 0" fill="none" stroke="{INK}" stroke-width="3.5" stroke-linecap="round"/>',
        "sad": f'<path id="mouth" d="M91 118 Q100 110 109 118" fill="none" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>',
        "sleeping": f'<ellipse id="mouth" cx="100" cy="114" rx="4" ry="3" fill="{INK}"/>',
    }[mood]

    extras = {
        "idle": "",
        "happy": f'''<g id="extras" fill="#F27A93">
  <path d="M160 52 c0 -6 8 -8 10 -2 c2 -6 10 -4 10 2 c0 7 -10 12 -10 12 s-10 -5 -10 -12z"/>
  <path d="M24 70 c0 -4 5 -5 6.5 -1.3 c1.5 -3.7 6.5 -2.7 6.5 1.3 c0 4.6 -6.5 8 -6.5 8 s-6.5 -3.4 -6.5 -8z" opacity=".8"/>
</g>''',
        "worried": f'''<g id="extras">
  <path d="M152 62 q7 12 0 16 q-7 -4 0 -16z" fill="#7FC3EA"/>
  <g transform="translate(22 52)"><circle r="14" cx="14" cy="14" fill="#fff" stroke="{INK}" stroke-width="3"/>
  <path d="M14 7 V14 L19 17" stroke="{INK}" stroke-width="3" fill="none" stroke-linecap="round"/></g>
</g>''',
        "sad": f'''<g id="extras">
  <g id="cloud" fill="#AEB8C8"><circle cx="150" cy="30" r="11"/><circle cx="163" cy="26" r="13"/><circle cx="176" cy="31" r="10"/><rect x="146" y="29" width="34" height="12" rx="6"/></g>
  <g id="rain" stroke="#7FC3EA" stroke-width="3" stroke-linecap="round"><path d="M154 46 l-2 6"/><path d="M164 48 l-2 6"/><path d="M174 46 l-2 6"/></g>
</g>''',
        "sleeping": f'''<g id="extras" fill="{INK}" font-family="Nunito, Arial Rounded MT Bold, sans-serif" font-weight="900">
  <text x="148" y="50" font-size="22">Z</text><text x="166" y="34" font-size="16" opacity=".7">z</text><text x="179" y="22" font-size="12" opacity=".5">z</text>
</g>''',
    }[mood]

    spark = (
        f'<g id="spark" fill="{P["sun"]}"><path d="M138 8 l3 5 l5 -1 l-3 5 l3 4 l-6 -1 l-3 5 l-1 -6 l-6 -1 l5 -3z"/></g>'
        if mood in ("idle", "happy") else ""
    )

    return f'''<defs><clipPath id="{uid}-body"><rect x="38" y="50" width="124" height="118" rx="38"/></clipPath></defs>
<ellipse id="shadow" cx="100" cy="184" rx="60" ry="8" fill="{INK}" opacity=".12"/>
<g id="pantograph" fill="none" stroke="{INK}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">
  <path d="M100 46 L84 30 L118 17"/>
  <path d="M104 14 H134"/>
</g>
{spark}
<rect id="roof" x="78" y="41" width="44" height="12" rx="6" fill="{shade}"/>
<g id="wheels" fill="{INK}"><rect x="54" y="164" width="28" height="13" rx="6.5"/><rect x="118" y="164" width="28" height="13" rx="6.5"/></g>
<g id="body">
  <rect x="38" y="50" width="124" height="118" rx="38" fill="{body_c}"/>
  <g clip-path="url(#{uid}-body)">
    <rect x="38" y="136" width="124" height="11" fill="{stripe}"/>
    <rect x="38" y="155" width="124" height="20" fill="{shade}" opacity=".35"/>
  </g>
  <path d="M66 60 H134" stroke="{hi}" stroke-width="5" stroke-linecap="round"/>
</g>
<g id="face">
  <rect id="windshield" x="54" y="68" width="92" height="60" rx="24" fill="#EAF7F8"/>
  <path d="M62 80 Q66 72 76 71" stroke="#fff" stroke-width="5" stroke-linecap="round" fill="none" opacity=".9"/>
  {eyes}
  <g id="cheeks" fill="{P["rose"]}"><ellipse cx="67" cy="113" rx="7" ry="4.5"/><ellipse cx="133" cy="113" rx="7" ry="4.5"/></g>
  {mouth}
</g>
<g id="headlights"><circle cx="63" cy="153" r="7" fill="{light_c}"/><circle cx="137" cy="153" r="7" fill="{light_c}"/></g>
{extras}'''


MOODS = {
    "idle": "Övi – ruhig",
    "happy": "Övi – fröhlich, alles pünktlich",
    "worried": "Övi – besorgt, Verspätung",
    "sad": "Övi – traurig, Ausfall oder Störung",
    "sleeping": "Övi – schläft, Nachtruhe",
}


def mascot_svg(mood: str, accent_key: str) -> str:
    acc = TOKENS["accents"]["options"][accent_key]
    return svg(200, 200, mascot(mood, acc), MOODS[mood])


def mascot_side(mood: str, accent: dict, uid: str = "ms", wheels_on: bool = True) -> str:
    """Övi in Seitenansicht, fährt nach rechts (für Szenen mit Gleisen).

    Lokales Koordinatensystem 240 × 112, Radunterkante auf y = 110.
    """
    body_c = accent["mascot"]
    shade = accent["mascotShade"]
    hi = accent["mascotHighlight"]
    stripe = accent["stripe"]
    night = mood == "sleeping"
    glass = "#FFE6A6" if night else "#EAF7F8"
    light_c = "#C9CED8" if night else "#FFE29A"

    eye = {
        "idle": f'<g id="eyes"><ellipse cx="197" cy="56" rx="4" ry="5.5" fill="{INK}"/><circle cx="198.5" cy="53.5" r="1.6" fill="#fff"/></g>',
        "happy": f'<g id="eyes"><path d="M192 58 Q197 50 202 58" fill="none" stroke="{INK}" stroke-width="3" stroke-linecap="round"/></g>',
        "worried": f'<g id="eyes"><ellipse cx="197" cy="57" rx="3.6" ry="5" fill="{INK}"/><path d="M191 48 L202 46" stroke="{INK}" stroke-width="2.5" stroke-linecap="round"/></g>',
        "sad": f'<g id="eyes"><ellipse cx="197" cy="58" rx="3.6" ry="4.6" fill="{INK}"/><path d="M191 47 L202 50" stroke="{INK}" stroke-width="2.5" stroke-linecap="round"/></g>',
        "sleeping": f'<g id="eyes"><path d="M192 56 Q197 61 202 56" fill="none" stroke="{INK}" stroke-width="2.6" stroke-linecap="round"/></g>',
    }[mood]
    mouth = {
        "idle": f'<path id="mouth" d="M204 64 Q208 67 211 64" fill="none" stroke="{INK}" stroke-width="2.4" stroke-linecap="round"/>',
        "happy": f'<path id="mouth" d="M203 63 Q208 71 212 63 Z" fill="{INK}" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/>',
        "worried": f'<path id="mouth" d="M204 66 q2 -2 4 0 t4 0" fill="none" stroke="{INK}" stroke-width="2" stroke-linecap="round"/>',
        "sad": f'<path id="mouth" d="M204 67 Q208 63 211 67" fill="none" stroke="{INK}" stroke-width="2.4" stroke-linecap="round"/>',
        "sleeping": f'<ellipse id="mouth" cx="207" cy="65" rx="2" ry="1.6" fill="{INK}"/>',
    }[mood]
    extras = {
        "happy": '<g id="extras" fill="#F27A93"><path d="M214 22 c0 -4 6 -5 7 -1 c1 -4 7 -3 7 1 c0 5 -7 8 -7 8 s-7 -3 -7 -8z"/></g>',
        "sleeping": f'<g id="extras" fill="{INK}" font-family="Nunito, Arial Rounded MT Bold, sans-serif" font-weight="900"><text x="206" y="30" font-size="16">Z</text><text x="220" y="18" font-size="11" opacity=".7">z</text></g>',
    }.get(mood, "")
    windows = "".join(
        f'<rect x="{x}" y="46" width="30" height="22" rx="7" fill="{glass}"/>' for x in (34, 72, 110)
    )
    wheels = "".join(
        f'<g><circle cx="{x}" cy="101" r="9" fill="{INK}"/><circle cx="{x}" cy="101" r="3" fill="#8E97B8"/></g>'
        for x in (52, 80, 160, 188)
    )
    body_path = "M38 34 H184 Q220 34 225 70 V84 Q225 96 213 96 H30 Q20 96 20 86 V48 Q20 34 38 34Z"
    return f'''<defs><clipPath id="{uid}-body"><path d="{body_path}"/></clipPath></defs>
<ellipse id="shadow" cx="120" cy="110" rx="100" ry="4" fill="{INK}" opacity=".12"/>
<g id="pantograph" fill="none" stroke="{INK}" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round">
  <path d="M104 34 L120 18 L106 6"/><path d="M94 6 H124"/>
</g>
<rect id="roof" x="88" y="28" width="40" height="8" rx="4" fill="{shade}"/>
{f'<g id="wheels">{wheels}</g>' if wheels_on else ""}
<g id="body">
  <path d="{body_path}" fill="{body_c}"/>
  <g clip-path="url(#{uid}-body)">
    <rect x="18" y="76" width="210" height="7" fill="{stripe}"/>
    <rect x="18" y="88" width="210" height="10" fill="{shade}" opacity=".35"/>
  </g>
  <path d="M40 40 H170" stroke="{hi}" stroke-width="3.5" stroke-linecap="round"/>
  <g id="windows">{windows}</g>
</g>
<g id="face">
  <path id="windshield" d="M152 51 Q152 46 157 46 H190 Q212 47 219 72 H157 Q152 72 152 67Z" fill="#EAF7F8"/>
  <path d="M158 51 Q160 49 166 49" stroke="#fff" stroke-width="3" stroke-linecap="round" fill="none" opacity=".9"/>
  {eye}
  <ellipse id="cheeks" cx="193" cy="66" rx="4.5" ry="3" fill="{P["rose"]}"/>
  {mouth}
</g>
<g id="headlights"><circle cx="221" cy="86" r="4" fill="{light_c}"/></g>
{extras}'''


# Haltepunkt von Övi in der Szene (x in Szenen-Einheiten). Muss mit
# `OeviDrive.stopX` in lib/features/oevi_world/domain/drive_path.dart übereinstimmen.
STOP_X = 140


def mascot_side_svg(mood: str, accent_key: str) -> str:
    """Wagenkasten ohne Räder – die App zeichnet die Räder drehend dazu."""
    acc = TOKENS["accents"]["options"][accent_key]
    return svg(240, 112, mascot_side(mood, acc, f"s-{mood}", wheels_on=False), MOODS[mood] + " (Seitenansicht)")


def scene_mascot(x: float, rail_top: float, scale: float, mood: str, uid: str) -> str:
    """Övi in Seitenansicht, Räder auf der Schiene bei rail_top (für Szenen)."""
    acc = TOKENS["accents"]["options"][TOKENS["accents"]["default"]]
    ty = rail_top - 110 * scale
    return f'<g id="oevi"><g transform="translate({x} {ty}) scale({scale})">{mascot_side(mood, acc, uid)}</g></g>'


# --------------------------------------------------------------------------
# Verkehrsmittel-Piktogramme (viewBox 0 0 64 64)
# --------------------------------------------------------------------------

GLYPHS = {
    "tram": ("Tram", lambda bg: f'''
  <path d="M32 21 L27 14 L37 10" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
  <rect x="19" y="20" width="26" height="27" rx="8" fill="#fff"/>
  <rect x="23" y="24" width="18" height="10" rx="4" fill="{bg}"/>
  <circle cx="26" cy="41" r="2.2" fill="{bg}"/><circle cx="38" cy="41" r="2.2" fill="{bg}"/>
  <path d="M17 52 H47" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
    "train": ("Zug", lambda bg: f'''
  <path d="M18 44 V26 Q18 14 32 14 Q46 14 46 26 V44 Q46 48 42 48 H22 Q18 48 18 44Z" fill="#fff"/>
  <path d="M22.5 32 L25 21 Q25.5 19.5 27 19.5 H37 Q38.5 19.5 39 21 L41.5 32Z" fill="{bg}"/>
  <path d="M22 37 H42" stroke="{bg}" stroke-width="2" stroke-linecap="round"/>
  <circle cx="25" cy="42.5" r="2.2" fill="{bg}"/><circle cx="39" cy="42.5" r="2.2" fill="{bg}"/>
  <path d="M25 48 L21 54 M39 48 L43 54" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
    "sbahn": ("S-Bahn", lambda bg: f'''
  <rect x="19" y="15" width="26" height="33" rx="8" fill="#fff"/>
  <rect x="23" y="20" width="18" height="12" rx="4" fill="{bg}"/>
  <text x="32" y="45" text-anchor="middle" font-family="Nunito, Arial Rounded MT Bold, sans-serif" font-weight="900" font-size="10" fill="{bg}">S</text>
  <path d="M25 48 L21 54 M39 48 L43 54" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
    "bus": ("Bus", lambda bg: f'''
  <rect x="17" y="16" width="30" height="31" rx="7" fill="#fff"/>
  <rect x="21" y="21" width="22" height="12" rx="3.5" fill="{bg}"/>
  <circle cx="24" cy="40" r="2.2" fill="{bg}"/><circle cx="40" cy="40" r="2.2" fill="{bg}"/>
  <rect x="20" y="45" width="7" height="7" rx="2.5" fill="#fff"/><rect x="37" y="45" width="7" height="7" rx="2.5" fill="#fff"/>
  <path d="M15 22 V28 M49 22 V28" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
    "ship": ("Schiff", lambda bg: f'''
  <rect x="34" y="15" width="6" height="10" rx="2" fill="#fff"/>
  <rect x="21" y="24" width="23" height="11" rx="3.5" fill="#fff"/>
  <circle cx="27" cy="29.5" r="2" fill="{bg}"/><circle cx="33" cy="29.5" r="2" fill="{bg}"/><circle cx="39" cy="29.5" r="2" fill="{bg}"/>
  <path d="M13 37 H51 L45 46 Q44 47 42 47 H21 Q19 47 18.5 46Z" fill="#fff"/>
  <path d="M12 53 q5 -4 10 0 t10 0 t10 0 t10 0" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
    "cablecar": ("Luftseilbahn", lambda bg: f'''
  <path d="M10 18 L54 10" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
  <path d="M32 14 V23" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
  <circle cx="32" cy="14" r="3" fill="#fff"/>
  <rect x="19" y="23" width="26" height="25" rx="7" fill="#fff"/>
  <rect x="22.5" y="27" width="19" height="9" rx="3" fill="{bg}"/>
  <path d="M32 27 V36" stroke="#fff" stroke-width="2"/>'''),
    "funicular": ("Standseilbahn", lambda bg: f'''
  <path d="M11 52 L53 24" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
  <g transform="rotate(-33.7 32 36)">
    <rect x="19" y="24" width="26" height="17" rx="5" fill="#fff"/>
    <rect x="22" y="27" width="8" height="7" rx="2" fill="{bg}"/><rect x="34" y="27" width="8" height="7" rx="2" fill="{bg}"/>
  </g>'''),
    "cogwheel": ("Zahnradbahn", lambda bg: f'''
  <path d="M11 52 L53 30" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
  <g transform="rotate(-27.6 31 36)"><rect x="18" y="22" width="26" height="18" rx="5" fill="#fff"/>
  <rect x="21" y="25" width="20" height="7" rx="2.5" fill="{bg}"/></g>
  <circle cx="22" cy="48" r="4.5" fill="none" stroke="#fff" stroke-width="2.4" stroke-dasharray="2.4 1.6"/>'''),
    "metro": ("Metro", lambda bg: f'''
  <rect x="18" y="15" width="28" height="33" rx="10" fill="#fff"/>
  <text x="32" y="38" text-anchor="middle" font-family="Nunito, Arial Rounded MT Bold, sans-serif" font-weight="900" font-size="16" fill="{bg}">M</text>
  <path d="M25 48 L21 54 M39 48 L43 54" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>'''),
}


def pictogram_svg(mode: str) -> str:
    bg = TOKENS["transportModes"][mode]
    title, glyph = GLYPHS[mode]
    body = f'<rect id="bg" width="64" height="64" rx="18" fill="{bg}"/>\n<g id="glyph">{glyph(bg)}\n</g>'
    return svg(64, 64, body, title)


# --------------------------------------------------------------------------
# Header-Szenen (viewBox 0 0 390 220) – Ebenen: sky, celestial, mountains, hills, lake, town, track
# --------------------------------------------------------------------------

def mountains(fill: str, dark: str, snow: str) -> str:
    return f'''<g id="mountains">
  <path d="M0 150 L48 96 L82 124 L140 62 L190 118 L236 84 L290 132 L338 92 L390 126 V220 H0Z" fill="{dark}"/>
  <path d="M0 160 L70 112 L120 140 L176 98 L236 146 L300 116 L390 150 V220 H0Z" fill="{fill}"/>
  <g fill="{snow}">
    <path d="M126 77 L140 62 L155 79 L148 76 L141 82 L134 76Z"/>
    <path d="M226 93 L236 84 L247 96 L241 94 L236 98 L231 94Z"/>
    <path d="M40 105 L48 96 L57 106 L52 104 L48 108 L44 104Z"/>
    <path d="M330 99 L338 92 L347 101 L342 99 L338 103 L334 99Z"/>
  </g>
</g>'''


# Kamin-Öffnungen (x, y oben) – Rauch steigt in der App hier auf.
# Muss mit `SceneLayout.chimneys` in lib/features/oevi_world/domain/scene_layout.dart übereinstimmen.
CHIMNEYS = [(309, 127), (371, 132)]


def houses(wall_a: str, wall_b: str, roof: str, roof_b: str, window: str, glow: bool, chimney: str = "#9A8478") -> str:
    glow_f = ' filter="url(#glow)"' if glow else ""
    out = ['<g id="town">']
    out.append('<g id="chimneys">' + "".join(
        f'<rect x="{cx - 2.5}" y="{cy}" width="5" height="10" rx="1" fill="{chimney}"/>' for cx, cy in CHIMNEYS
    ) + "</g>")
    spots = [(262, 150, 26, 28, wall_a, roof), (292, 142, 22, 36, wall_b, roof_b), (318, 152, 30, 26, wall_a, roof_b), (352, 146, 24, 32, wall_b, roof)]
    for x, y, w, h, wall, r in spots:
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="2" fill="{wall}"/>')
        out.append(f'<path d="M{x-3} {y+1} L{x + w/2} {y - 14} L{x + w + 3} {y+1}Z" fill="{r}" stroke="{r}" stroke-width="2" stroke-linejoin="round"/>')
        out.append(f'<rect x="{x + w/2 - 4}" y="{y + 7}" width="8" height="8" rx="1.5" fill="{window}"{glow_f}/>')
    # Kirchturm
    out.append(f'<rect x="240" y="128" width="14" height="50" rx="2" fill="{wall_b}"/>')
    out.append(f'<path d="M237 129 L247 106 L257 129Z" fill="{roof}" stroke="{roof}" stroke-width="2" stroke-linejoin="round"/>')
    out.append(f'<circle cx="247" cy="140" r="4" fill="{window}"{glow_f}/>')
    out.append("</g>")
    return "\n".join(out)


# Fahrdraht-Höhe: Der Stromabnehmer von Övi berührt ihn (Oberkante 147,4 + 6 × 0,46).
WIRE_Y = 150.2


def catenary(color: str) -> str:
    """Fahrleitung: Masten mit Ausleger, Tragseil mit Durchhang, Fahrdraht."""
    poles = [64, 194, 324]
    out = [f'<g id="catenary" stroke="{color}" stroke-linecap="round" fill="none">']
    for x in poles:
        out.append(f'<path d="M{x} 199 V140" stroke-width="2.4"/>')
        out.append(f'<path d="M{x} 143 H{x + 9}" stroke-width="1.4"/>')
    span = [-66] + poles + [456]
    messenger = "".join(
        f'M{a} 144 Q{(a + b) / 2} 148 {b} 144 ' for a, b in zip(span, span[1:])
    )
    out.append(f'<path d="{messenger}" stroke-width=".8" opacity=".7"/>')
    droppers = "".join(f'M{x} 146.6 V{WIRE_Y}' for x in range(-40, 400, 26))
    out.append(f'<path d="{droppers}" stroke-width=".5" opacity=".5"/>')
    out.append(f'<path d="M0 {WIRE_Y} H390" stroke-width=".9"/>')
    out.append("</g>")
    return "".join(out)


def stop_sign(pole: str, lit: bool) -> str:
    """Haltestellen-Tafel am Halt von Övi (grün mit weissem H)."""
    x = STOP_X + 118
    glow = f'<circle cx="{x}" cy="167" r="9" fill="#FFE9B8" opacity=".35"/>' if lit else ""
    return f'''<g id="stop">{glow}
  <path d="M{x} 199 V172" stroke="{pole}" stroke-width="1.8" stroke-linecap="round"/>
  <circle cx="{x}" cy="167" r="5.6" fill="#2E8B57" stroke="#fff" stroke-width="1.2"/>
  <path d="M{x - 2} 164.4 V169.6 M{x + 2} 164.4 V169.6 M{x - 2} 167 H{x + 2}" stroke="#fff" stroke-width="1.1" stroke-linecap="round"/>
</g>'''


def track(rail: str, sleeper: str, ground: str) -> str:
    sleepers = "".join(f'<rect x="{x}" y="199" width="10" height="6" rx="2" fill="{sleeper}"/>' for x in range(4, 390, 22))
    return f'''<g id="track">
  <rect x="0" y="188" width="390" height="32" fill="{ground}"/>
  {sleepers}
  <rect x="0" y="198" width="390" height="3.5" rx="1.5" fill="{rail}"/>
</g>'''


def scene_day(season: str = "summer", layer: str = "full") -> str:
    """layer="full": komplettes Standbild; "land": nur Landschaft (transparenter
    Himmel, ohne Sonne, Wolken, Schnee und Övi) für die animierte App-Szene."""
    full = layer == "full"
    winter = season == "winter"
    meadow = "#E8F1F8" if winter else P["meadow"]
    ground = "#DCE8F2" if winter else P["meadowDeep"]
    roof = "#FFFFFF" if winter else P["roof"]
    roof_b = "#FFFFFF" if winter else P["roofAlt"]
    snowflakes = ""
    if winter:
        import random
        rnd = random.Random(7)
        flakes = "".join(f'<circle cx="{rnd.randint(4, 386)}" cy="{rnd.randint(4, 180)}" r="{rnd.choice([1.6, 2.2, 2.8])}"/>' for _ in range(45))
        snowflakes = f'<g id="weather-snow" fill="#fff" opacity=".95">{flakes}</g>'
    sky_top, sky_bot = ("#CFE0EE", "#F1F6FA") if winter else (P["sky"], P["skyLight"])
    sky_day = f'''<rect id="sky" width="390" height="220" fill="url(#sky)"/>
<g id="sun"><circle cx="322" cy="52" r="34" fill="{P["sunGlow"]}" opacity=".7"/><circle cx="322" cy="52" r="21" fill="{P["sun"]}"/></g>
<g id="clouds" fill="{P["cloud"]}">
  <g id="cloud-1"><rect x="40" y="38" width="62" height="18" rx="9"/><circle cx="62" cy="38" r="12"/><circle cx="80" cy="36" r="9"/></g>
  <g id="cloud-2" opacity=".85"><rect x="176" y="22" width="48" height="14" rx="7"/><circle cx="194" cy="22" r="9"/><circle cx="208" cy="23" r="7"/></g>
</g>'''
    body = f'''<defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{sky_top}"/><stop offset="1" stop-color="{sky_bot}"/></linearGradient>
  <clipPath id="frame"><rect width="390" height="220"/></clipPath>
</defs>
<g clip-path="url(#frame)">
{sky_day if full else ""}
{mountains(P["mountain"], P["mountainDark"], P["snow"])}
<path id="hills" d="M0 172 Q80 140 170 160 T390 150 V220 H0Z" fill="{meadow}"/>
<g id="lake"><path d="M0 178 Q120 170 230 176 T390 178 V190 H0Z" fill="{P["lake"]}"/>
  {'<path d="M40 182 h26 M150 180 h18 M300 182 h22" stroke="#fff" stroke-width="2" stroke-linecap="round" opacity=".7"/>' if full else ""}</g>
{houses(P["sand"], "#FFF3E2", roof, roof_b, "#8CCBEB", False)}
{stop_sign(P["rail"], False)}
{track(P["rail"], P["sleeper"], ground)}
{catenary(P["rail"])}
{scene_mascot(STOP_X, 198, 0.46, "happy", "sd") if full else ""}
{snowflakes if full else ""}
</g>'''
    return svg(390, 220, body, "Övi-Welt – Tag" + (" im Winter" if winter else ""))


def scene_night(layer: str = "full") -> str:
    full = layer == "full"
    import random
    rnd = random.Random(42)
    stars = "".join(f'<circle cx="{rnd.randint(4, 386)}" cy="{rnd.randint(4, 120)}" r="{rnd.choice([0.9, 1.2, 1.6])}"/>' for _ in range(55))
    sky_night = f'''<rect id="sky" width="390" height="220" fill="url(#sky)"/>
<g id="stars" fill="{N["star"]}">{stars}</g>
<g id="moon"><circle cx="322" cy="52" r="30" fill="{N["star"]}" opacity=".12"/><circle cx="322" cy="52" r="20" fill="{N["star"]}" mask="url(#moon-mask)"/></g>
<path id="shooting-star" d="M60 30 l40 14" stroke="{N["star"]}" stroke-width="2" stroke-linecap="round" opacity=".8"/>'''
    body = f'''<defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{N["sky"]}"/><stop offset="1" stop-color="{N["skyLow"]}"/></linearGradient>
  <mask id="moon-mask"><rect width="390" height="220" fill="#fff"/><circle cx="334" cy="44" r="18" fill="#000"/></mask>
  <filter id="glow" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="2.5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <clipPath id="frame"><rect width="390" height="220"/></clipPath>
</defs>
<g clip-path="url(#frame)">
{sky_night if full else ""}
{mountains(N["mountain"], N["mountainDark"], N["snow"])}
<path id="hills" d="M0 172 Q80 140 170 160 T390 150 V220 H0Z" fill="{N["meadow"]}"/>
<g id="lake"><path d="M0 178 Q120 170 230 176 T390 178 V190 H0Z" fill="{N["lake"]}"/>
  {f'<path d="M312 181 h20 M316 185 h12" stroke="{N["star"]}" stroke-width="2" stroke-linecap="round" opacity=".6"/>' if full else ""}</g>
{houses(N["house"], "#4C5288", N["roof"], "#6B4E78", N["window"], True, "#3F4478")}
{stop_sign("#8E97B8", True)}
{track("#8E97B8", "#5B5470", N["meadowDeep"])}
{catenary("#8E97B8")}
{scene_mascot(STOP_X, 198, 0.46, "sleeping", "sn") if full else ""}
</g>'''
    return svg(390, 220, body, "Övi-Welt – Nacht")


# --------------------------------------------------------------------------
# Leerzustände (viewBox 0 0 280 220)
# --------------------------------------------------------------------------

def empty_no_favorites() -> str:
    acc = TOKENS["accents"]["options"]["petrol"]
    body = f'''<circle id="backdrop" cx="140" cy="112" r="92" fill="{P["skyLight"]}"/>
<g id="star"><g transform="translate(178 34)">
  <path d="M30 4 L38 21 L57 23 L43 36 L47 55 L30 45 L13 55 L17 36 L3 23 L22 21Z" fill="{P["sun"]}" stroke="#E9B44C" stroke-width="3" stroke-linejoin="round"/>
</g></g>
<g id="sparkles" fill="{P["apricot"]}"><circle cx="170" cy="40" r="3"/><circle cx="246" cy="58" r="3.5"/><circle cx="232" cy="102" r="2.5"/></g>
<g transform="translate(46 30) scale(0.86)">{mascot("idle", acc, "ef")}</g>
<g id="binoculars"><g transform="translate(112 116)">
  <circle cx="10" cy="10" r="10" fill="{INK}"/><circle cx="34" cy="10" r="10" fill="{INK}"/><rect x="10" y="4" width="24" height="10" fill="{INK}"/>
  <circle cx="10" cy="10" r="5" fill="#8CCBEB"/><circle cx="34" cy="10" r="5" fill="#8CCBEB"/>
</g></g>'''
    return svg(280, 220, body, "Noch keine Favoriten")


def empty_no_disruptions() -> str:
    acc = TOKENS["accents"]["options"]["petrol"]
    arches = "".join(f'<path d="M{x} 200 V168 Q{x + 20} 146 {x + 40} 168 V200" fill="{P["sky"]}"/>' for x in range(30, 250, 52))
    body = f'''<defs><clipPath id="c"><rect width="280" height="220" rx="28"/></clipPath></defs>
<g clip-path="url(#c)">
<rect width="280" height="220" fill="{P["skyLight"]}"/>
<g id="sun"><circle cx="210" cy="56" r="40" fill="{P["sunGlow"]}" opacity=".8"/><circle cx="210" cy="56" r="24" fill="{P["sun"]}"/>
  <g stroke="{P["sun"]}" stroke-width="4" stroke-linecap="round">{"".join(f'<path d="M{210 + 32*math.cos(a):.1f} {56 + 32*math.sin(a):.1f} L{210 + 40*math.cos(a):.1f} {56 + 40*math.sin(a):.1f}"/>' for a in [i*math.pi/4 for i in range(8)])}</g></g>
<path d="M0 170 L50 120 L90 150 L140 100 L200 160 L280 120 V220 H0Z" fill="{P["mountain"]}" opacity=".7"/>
<g id="viaduct"><rect x="20" y="150" width="240" height="14" rx="3" fill="#D9B48F"/><rect x="20" y="160" width="240" height="60" fill="#E7C7A3"/>{arches}</g>
<g transform="translate(40 {150 - 110 * 0.62:.1f}) scale(0.62)">{mascot_side("happy", acc, "ed")}</g>
<g id="check"><g transform="translate(30 30)"><circle cx="22" cy="22" r="22" fill="{TOKENS["status"]["light"]["onTime"]}"/><path d="M12 22 L19 29 L33 15" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/></g></g>
</g>'''
    return svg(280, 220, body, "Keine Störungen – alles im Lot")


def empty_offline() -> str:
    body = f'''<circle id="backdrop" cx="140" cy="116" r="92" fill="#EEF0F6"/>
<path d="M30 186 H250" stroke="{P["rail"]}" stroke-width="4" stroke-linecap="round"/>
<g id="snail">
  <path d="M70 184 Q66 150 96 146 L170 146 Q200 148 204 184Z" fill="#EFC99A"/>
  <path d="M184 150 L192 126 M196 152 L208 130" stroke="#EFC99A" stroke-width="5" stroke-linecap="round"/>
  <circle cx="192" cy="124" r="5" fill="{INK}"/><circle cx="209" cy="128" r="5" fill="{INK}"/>
  <circle cx="186" cy="166" r="3" fill="{INK}"/>
  <path d="M180 174 Q186 178 192 174" fill="none" stroke="{INK}" stroke-width="2.5" stroke-linecap="round"/>
  <circle id="shell" cx="128" cy="130" r="44" fill="{P["apricot"]}"/>
  <path d="M128 130 m0 -6 a6 6 0 1 1 -6 6 a14 14 0 1 1 14 14 a22 22 0 1 1 -22 -22 a30 30 0 1 1 30 30" fill="none" stroke="#E0784A" stroke-width="5" stroke-linecap="round"/>
</g>
<g id="mast"><g transform="translate(120 34)">
  <path d="M8 56 L8 18" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>
  <path d="M0 56 L8 30 L16 56" fill="none" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/>
  <circle cx="8" cy="16" r="5" fill="{TOKENS["status"]["light"]["cancelled"]}"/>
  <g fill="none" stroke="#AEB8C8" stroke-width="3" stroke-linecap="round" stroke-dasharray="4 5">
    <path d="M-6 6 Q8 -8 22 6"/><path d="M-14 0 Q8 -20 30 0"/>
  </g>
</g></g>'''
    return svg(280, 220, body, "Offline – Funkloch")


# --------------------------------------------------------------------------
# Störungsursachen (viewBox 0 0 280 220): Övi wartet geduldig links,
# rechts das Motiv. Bewusst freundlich, beim Unfall ohne Drastik.
# --------------------------------------------------------------------------

def _disruption_frame(backdrop: str, prop: str, title: str, mood: str = "worried") -> str:
    acc = TOKENS["accents"]["options"]["petrol"]
    rail = P["rail"]
    sleepers = "".join(f'<rect x="{x}" y="186" width="12" height="5" rx="1.5" fill="{P["sleeper"]}"/>' for x in range(8, 280, 22))
    body = f'''<defs><clipPath id="c"><rect width="280" height="220" rx="28"/></clipPath></defs>
<g clip-path="url(#c)">
<rect width="280" height="220" fill="{backdrop}"/>
<path d="M0 168 L46 128 L84 152 L132 112 L186 158 L240 126 L280 146 V220 H0Z" fill="{P["mountain"]}" opacity=".45"/>
<rect y="178" width="280" height="42" fill="{P["meadow"]}" opacity=".55"/>
<g id="track">{sleepers}<path d="M0 184 H280" stroke="{rail}" stroke-width="4"/></g>
<g id="oevi"><g transform="translate(14 {184 - 110 * 0.5:.1f}) scale(0.5)">{mascot_side(mood, acc, "dz" + title[:3])}</g></g>
<g id="prop">{prop}</g>
</g>'''
    return svg(280, 220, body, title)


def _barrier(x: float, y: float) -> str:
    stripes = "".join(f'<path d="M{x + 6 + i * 14} {y} l8 0 l-6 14 l-8 0Z" fill="#fff"/>' for i in range(5))
    return f'''<g id="barrier"><rect x="{x}" y="{y}" width="76" height="14" rx="3" fill="{TOKENS["status"]["light"]["cancelled"]}"/>{stripes}
<path d="M{x + 10} {y + 14} V{y + 50} M{x + 66} {y + 14} V{y + 50}" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>
<circle cx="{x + 10}" cy="{y - 6}" r="6" fill="{P["sun"]}"/><circle cx="{x + 10}" cy="{y - 6}" r="11" fill="{P["sun"]}" opacity=".3"/></g>'''


def _cone(x: float, y: float) -> str:
    return f'''<g><path d="M{x} {y} L{x + 9} {y - 26} L{x + 18} {y}Z" fill="{P["apricot"]}"/>
<path d="M{x + 4} {y - 9} H{x + 14} M{x + 6.5} {y - 17} H{x + 11.5}" stroke="#fff" stroke-width="3"/>
<rect x="{x - 3}" y="{y - 2}" width="24" height="4" rx="2" fill="{INK}"/></g>'''


def disruption_construction() -> str:
    excavator = f'''<g id="excavator"><g transform="translate(206 98)">
  <rect x="0" y="40" width="62" height="16" rx="8" fill="{INK}"/>
  <circle cx="10" cy="48" r="5" fill="#6B7585"/><circle cx="31" cy="48" r="5" fill="#6B7585"/><circle cx="52" cy="48" r="5" fill="#6B7585"/>
  <rect x="6" y="14" width="40" height="28" rx="6" fill="{P["sun"]}"/>
  <rect x="24" y="19" width="16" height="12" rx="3" fill="#BFE6F5"/>
  <path d="M8 22 L-18 -4 L-34 18" fill="none" stroke="#E9B44C" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M-34 18 l-6 10 l14 0 z" fill="#E9B44C"/>
</g></g>'''
    return _disruption_frame(P["skyLight"], _barrier(146, 134) + _cone(236, 184) + excavator, "Störung: Bauarbeiten")


def disruption_weather() -> str:
    drops = "".join(f'<path d="M{x} {y} l-4 10" stroke="#5B8FD6" stroke-width="3" stroke-linecap="round"/>' for x, y in [(150, 92), (172, 104), (196, 90), (218, 106), (240, 94), (160, 120), (206, 124), (232, 130)])
    prop = f'''<g id="cloud"><g fill="#7F8BA3"><circle cx="170" cy="66" r="24"/><circle cx="202" cy="54" r="30"/><circle cx="236" cy="68" r="22"/><rect x="150" y="66" width="104" height="22" rx="11"/></g></g>
<g id="lightning"><path d="M206 84 L192 112 L206 112 L196 140 L222 104 L208 104 L218 84Z" fill="{P["sun"]}" stroke="#E9B44C" stroke-width="2" stroke-linejoin="round"/></g>
<g id="rain">{drops}</g>
<g id="puddle"><ellipse cx="206" cy="196" rx="44" ry="7" fill="#9CC4EC" opacity=".8"/></g>'''
    return _disruption_frame("#DCE3EE", prop, "Störung: Unwetter")


def disruption_technical() -> str:
    prop = f'''<g id="signal"><rect x="128" y="96" width="24" height="52" rx="10" fill="{INK}"/>
  <circle cx="140" cy="112" r="7" fill="{TOKENS["status"]["light"]["cancelled"]}"/><circle cx="140" cy="132" r="7" fill="#4A5262"/>
  <path d="M140 148 V184" stroke="{INK}" stroke-width="5" stroke-linecap="round"/></g>
<g id="toolbox"><g transform="translate(176 140)">
  <path d="M18 10 V2 H46 V10" fill="none" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/>
  <rect x="0" y="10" width="64" height="34" rx="6" fill="{TOKENS["status"]["light"]["cancelled"]}"/>
  <rect x="0" y="22" width="64" height="5" fill="#9E2635"/><rect x="27" y="19" width="10" height="11" rx="2" fill="{P["sun"]}"/>
</g></g>
<g id="wrench"><g transform="translate(222 92) rotate(35)">
  <rect x="-4" y="0" width="8" height="40" rx="4" fill="#AEB8C8"/>
  <path d="M-12 -4 a12 12 0 1 1 24 0 l-6 0 l0 8 l-12 0 l0 -8z" fill="#AEB8C8"/>
</g></g>
<g id="sparks" stroke="{P["sun"]}" stroke-width="3" stroke-linecap="round"><path d="M156 90 l8 -8"/><path d="M162 104 l10 -2"/><path d="M150 82 l2 -10"/></g>'''
    return _disruption_frame(P["skyLight"], prop, "Störung: Technische Störung")


def disruption_accident() -> str:
    # Neutral: nur Warndreieck und Pylonen, keine beschädigten Fahrzeuge.
    prop = f'''<g id="triangle"><g transform="translate(160 96)">
  <path d="M40 4 L78 72 H2Z" fill="#fff" stroke="{TOKENS["status"]["light"]["cancelled"]}" stroke-width="9" stroke-linejoin="round"/>
  <rect x="36" y="26" width="8" height="26" rx="4" fill="{INK}"/><circle cx="40" cy="61" r="5" fill="{INK}"/>
  <path d="M40 76 V88" stroke="{INK}" stroke-width="5" stroke-linecap="round"/>
</g></g>
{_cone(144, 184)}{_cone(252, 184)}'''
    return _disruption_frame(P["skyLight"], prop, "Störung: Unfall")


def disruption_event() -> str:
    flags = "".join(f'<path d="M{x} {y} l8 14 l8 -14" fill="{c}"/>' for x, y, c in [(132, 70, P["apricot"]), (150, 66, P["sun"]), (168, 63, P["rose"]), (186, 62, P["lake"]), (204, 63, P["meadowDeep"]), (222, 66, P["apricot"]), (240, 70, P["sun"])])
    confetti = "".join(f'<rect x="{x}" y="{y}" width="5" height="9" rx="1.5" fill="{c}" transform="rotate({r} {x} {y})"/>' for x, y, c, r in [(140, 100, P["rose"], 20), (250, 96, P["lake"], -30), (230, 110, P["sun"], 45), (120, 120, P["apricot"], -10)])
    prop = f'''<g id="garland"><path d="M128 70 Q192 54 256 70" fill="none" stroke="{INK}" stroke-width="2"/>{flags}</g>
<g id="tent"><g transform="translate(150 104)">
  <path d="M46 0 L92 44 V80 H0 V44Z" fill="#fff"/>
  <path d="M46 0 L0 44 H18Z M46 0 L36 44 H56Z M46 0 L74 44 H92Z" fill="{TOKENS["status"]["light"]["cancelled"]}"/>
  <path d="M46 0 V-14" stroke="{INK}" stroke-width="3" stroke-linecap="round"/><path d="M46 -14 l14 5 l-14 5Z" fill="{P["sun"]}"/>
  <path d="M36 80 V58 Q46 48 56 58 V80Z" fill="{INK}"/>
</g></g>
<g id="confetti">{confetti}</g>
<g id="note"><path d="M118 92 V72 l14 -4 V88" fill="none" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/><circle cx="114" cy="92" r="5" fill="{INK}"/><circle cx="128" cy="88" r="5" fill="{INK}"/></g>'''
    return _disruption_frame(P["skyLight"], prop, "Störung: Veranstaltung", mood="idle")


def disruption_other() -> str:
    prop = f'''<g id="sign"><g transform="translate(170 86)">
  <path d="M30 60 V100" stroke="{INK}" stroke-width="5" stroke-linecap="round"/>
  <rect x="0" y="0" width="60" height="60" rx="14" fill="{TOKENS["status"]["light"]["info"]}"/>
  <circle cx="30" cy="16" r="5" fill="#fff"/><rect x="25" y="25" width="10" height="24" rx="5" fill="#fff"/>
</g></g>
{_cone(144, 184)}'''
    return _disruption_frame(P["skyLight"], prop, "Störung")


def disruption_resolved() -> str:
    """Störung behoben: Schranke hochgeklappt, Övi fährt fröhlich los.

    Den grünen Haken zeichnet die App animiert darüber.
    """
    stripes = "".join(f'<path d="M{6 + i * 14} 0 l8 0 l-6 14 l-8 0Z" fill="#fff"/>' for i in range(5))
    prop = f'''<g id="barrier-open"><g transform="translate(214 184)">
  <path d="M0 0 V-44" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>
  <g transform="translate(0 -44) rotate(-80)"><rect x="0" y="-7" width="76" height="14" rx="3" fill="{TOKENS["status"]["light"]["cancelled"]}"/><g transform="translate(0 -7)">{stripes}</g></g>
</g></g>
<g id="sparkles" fill="{P["sun"]}"><circle cx="160" cy="70" r="4"/><circle cx="250" cy="96" r="3"/><circle cx="182" cy="112" r="2.5"/></g>'''
    return _disruption_frame(P["skyLight"], prop, "Störung behoben", mood="happy")


# --------------------------------------------------------------------------
# App-Icon (viewBox 0 0 1024 1024)
# --------------------------------------------------------------------------

def app_icon(accent_key: str = "petrol") -> str:
    acc = TOKENS["accents"]["options"][accent_key]
    body = f'''<defs>
  <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{P["sky"]}"/><stop offset="1" stop-color="{P["skyLight"]}"/></linearGradient>
<clipPath id="squircle"><rect width="1024" height="1024" rx="224"/></clipPath>
</defs>
<g clip-path="url(#squircle)">
<rect width="1024" height="1024" fill="url(#bg)"/>
<path d="M0 760 L190 560 L330 680 L520 470 L720 690 L860 580 L1024 700 V1024 H0Z" fill="{P["mountain"]}"/>
<path d="M470 525 L520 470 L572 532 L548 522 L520 544 L494 522Z" fill="#fff"/>
<path d="M0 840 Q300 760 560 820 T1024 800 V1024 H0Z" fill="{P["meadow"]}"/>
<g transform="translate(192 150) scale(3.2)">{mascot("happy", acc, "ai")}</g>
</g>'''
    return svg(1024, 1024, body, "Övi App-Icon")


def main() -> None:
    accents = TOKENS["accents"]["options"]
    for mood in MOODS:
        write(f"mascot/oevi_{mood}.svg", mascot_svg(mood, "petrol"))
    for key in accents:
        write(f"mascot/accents/oevi_happy_{key}.svg", mascot_svg("happy", key))
    for mode in GLYPHS:
        write(f"pictograms/{mode}.svg", pictogram_svg(mode))
    write("scenes/day_summer.svg", scene_day("summer"))
    write("scenes/day_winter.svg", scene_day("winter"))
    write("scenes/night.svg", scene_night())
    # Landschaft ohne Himmel, Wetter und Övi: Die App animiert diese Teile.
    write("scenes/day_summer_land.svg", scene_day("summer", layer="land"))
    write("scenes/day_winter_land.svg", scene_day("winter", layer="land"))
    write("scenes/night_land.svg", scene_night(layer="land"))
    for key in accents:
        for mood in MOODS:
            write(f"mascot/side/oevi_side_{mood}_{key}.svg", mascot_side_svg(mood, key))
    write("empty_states/no_favorites.svg", empty_no_favorites())
    write("empty_states/no_disruptions.svg", empty_no_disruptions())
    write("empty_states/offline.svg", empty_offline())
    for name, make in [
        ("construction", disruption_construction),
        ("weather", disruption_weather),
        ("technical", disruption_technical),
        ("accident", disruption_accident),
        ("event", disruption_event),
        ("other", disruption_other),
        ("resolved", disruption_resolved),
    ]:
        write(f"disruptions/{name}.svg", make())
    write("app_icon/app_icon.svg", app_icon())
    print("SVGs erzeugt in", OUT)


if __name__ == "__main__":
    main()
