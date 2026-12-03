#!/usr/bin/env python3
"""Baut design/preview.html: eine animierte Galerie aller Övi-Assets.

Die SVGs werden inline eingebettet (IDs pro Datei mit Präfix versehen), damit
einzelne Ebenen per CSS animiert werden können – als Vorgeschmack auf die
späteren Rive-Animationen in der App.

Aufruf: python3 design/tools/build_preview.py
"""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
TOKENS = json.loads((ROOT / "tokens.json").read_text(encoding="utf-8"))
_counter = 0


def inline(rel: str, cls: str = "") -> str:
    """Liest ein SVG, versieht alle IDs mit einem eindeutigen Präfix und bettet es ein."""
    global _counter
    _counter += 1
    p = f"s{_counter}-"
    src = (ASSETS / rel).read_text(encoding="utf-8")
    src = re.sub(r'id="([^"]+)"', lambda m: f'id="{p}{m.group(1)}" data-part="{m.group(1)}"', src)
    src = re.sub(r"url\(#([^)]+)\)", lambda m: f"url(#{p}{m.group(1)})", src)
    src = src.replace('aria-labelledby="t"', f'aria-labelledby="{p}t"')
    src = re.sub(r'width="\d+" height="\d+" role', 'role', src, count=1)
    return src.replace("<svg ", f'<svg class="{cls}" ', 1)


def main() -> None:
    accents = TOKENS["accents"]["options"]
    modes = [m for m in TOKENS["transportModes"] if not m.startswith("$")]
    moods = [("idle", "Ruhig"), ("happy", "Fröhlich"), ("worried", "Besorgt"), ("sad", "Traurig"), ("sleeping", "Schläft")]
    mode_names = {"train": "Zug", "sbahn": "S-Bahn", "tram": "Tram", "bus": "Bus", "ship": "Schiff", "cablecar": "Luftseilbahn", "funicular": "Standseilbahn", "cogwheel": "Zahnradbahn", "metro": "Metro"}

    accent_chips = "".join(
        f'<button class="chip" data-accent="{k}" style="--c:{v["seed"]}" aria-label="{v["label"]["de"]}"><span></span>{v["label"]["de"]}</button>'
        for k, v in accents.items()
    )
    accent_mascots = "".join(
        f'<figure class="accent-mascot" data-accent="{k}">{inline(f"mascot/accents/oevi_happy_{k}.svg", "mascot bob")}</figure>'
        for k in accents
    )
    mood_cards = "".join(
        f'<figure class="card">{inline(f"mascot/oevi_{m}.svg", f"mascot mood-{m}")}<figcaption>{label}</figcaption></figure>'
        for m, label in moods
    )
    picto_cards = "".join(
        f'<figure class="picto">{inline(f"pictograms/{m}.svg", "pictogram")}<figcaption>{mode_names[m]}</figcaption></figure>'
        for m in modes
    )
    scenes = "".join(
        f'<figure class="card wide">{inline(f"scenes/{s}.svg", "scene")}<figcaption>{label}</figcaption></figure>'
        for s, label in [("day_summer", "Tag · Sommer"), ("night", "Nacht"), ("day_winter", "Tag · Winter mit Schnee")]
    )
    empties = "".join(
        f'<figure class="card">{inline(f"empty_states/{s}.svg", "empty")}<figcaption>{label}</figcaption></figure>'
        for s, label in [("no_favorites", "Noch keine Favoriten"), ("no_disruptions", "Keine Störungen"), ("offline", "Offline")]
    )
    accent_seeds = json.dumps({k: v["seed"] for k, v in accents.items()})

    html = f"""<!doctype html>
<html lang="de-CH">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Övi Designvorschau</title>
<!-- Nur für diese Vorschau. In der App werden die Schriften gebündelt (kein Laden zur Laufzeit). -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Nunito:wght@700;800;900&display=swap" rel="stylesheet">
<style>
:root {{
  --accent: {accents["petrol"]["seed"]};
  --bg: #FBF8F3; --surface: #FFFFFF; --surface-2: #F3EEE6; --ink: #1F2A37; --muted: #5B6675; --outline: #D9D2C7;
  --ok: #1F8A5B; --late: #B86E00; --late-bg: #FFF1D6;
  --display: "Nunito", "Arial Rounded MT Bold", system-ui, sans-serif;
  --text: "Inter", system-ui, sans-serif;
}}
@media (prefers-color-scheme: dark) {{
  :root:not([data-theme="light"]) {{ --bg: #141729; --surface: #1C2036; --surface-2: #262B47; --ink: #EEF0FA; --muted: #A9AFCB; --outline: #3A4066; --ok: #5FD39A; --late: #FFC15E; --late-bg: #4A3511; }}
}}
:root[data-theme="dark"] {{ --bg: #141729; --surface: #1C2036; --surface-2: #262B47; --ink: #EEF0FA; --muted: #A9AFCB; --outline: #3A4066; --ok: #5FD39A; --late: #FFC15E; --late-bg: #4A3511; }}
* {{ box-sizing: border-box; }}
body {{ margin: 0; background: var(--bg); color: var(--ink); font-family: var(--text); line-height: 1.45; }}
main {{ max-width: 1040px; margin: 0 auto; padding: 24px 16px 64px; }}
h1, h2 {{ font-family: var(--display); font-weight: 900; letter-spacing: -.01em; }}
h1 {{ font-size: clamp(32px, 6vw, 48px); margin: 8px 0 4px; }}
h1 span {{ color: var(--accent); transition: color .4s; }}
h2 {{ font-size: 26px; margin: 48px 0 6px; }}
p.lead, p.note {{ color: var(--muted); margin: 0 0 16px; max-width: 70ch; }}
.grid {{ display: grid; gap: 14px; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); }}
.grid.wide {{ grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); }}
figure {{ margin: 0; }}
.card {{ background: var(--surface); border: 1px solid var(--outline); border-radius: 24px; padding: 14px; text-align: center; }}
.card.wide {{ padding: 0; overflow: hidden; }}
.card.wide figcaption {{ padding: 10px 14px 14px; }}
figcaption {{ font-weight: 600; font-size: 14px; color: var(--muted); margin-top: 6px; }}
svg {{ display: block; width: 100%; height: auto; }}
.mascot {{ max-width: 150px; margin: 0 auto; overflow: visible; }}
.chips {{ display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0 18px; }}
.chip {{ font: 600 14px var(--text); border: 2px solid var(--outline); background: var(--surface); color: var(--ink); border-radius: 999px; padding: 6px 14px 6px 8px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; transition: transform .15s, border-color .2s; }}
.chip span {{ width: 20px; height: 20px; border-radius: 50%; background: var(--c); }}
.chip[aria-pressed="true"] {{ border-color: var(--c); transform: scale(1.04); }}
.chip:active {{ transform: scale(.96); }}
.toolbar {{ display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }}
.btn {{ font: 600 14px var(--text); border: 0; background: var(--accent); color: #fff; border-radius: 999px; padding: 8px 16px; cursor: pointer; transition: background .4s; }}
.btn.ghost {{ background: var(--surface-2); color: var(--ink); }}

.accent-stage {{ display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.3fr); gap: 16px; align-items: stretch; }}
@media (max-width: 720px) {{ .accent-stage {{ grid-template-columns: 1fr; }} }}
.accent-mascots {{ position: relative; min-height: 220px; }}
.accent-mascot {{ position: absolute; inset: 0; display: grid; place-items: center; opacity: 0; transform: scale(.85) translateY(10px); transition: opacity .35s, transform .45s cubic-bezier(.34,1.56,.64,1); }}
.accent-mascot.active {{ opacity: 1; transform: none; }}
.accent-mascot .mascot {{ max-width: 200px; }}

/* Telefon-Mockup */
.phone {{ background: var(--surface); border: 1px solid var(--outline); border-radius: 32px; overflow: hidden; max-width: 400px; width: 100%; margin: 0 auto; box-shadow: 0 18px 40px -24px rgba(31,42,55,.35); }}
.phone .scene {{ border-bottom: 1px solid var(--outline); }}
.phone-body {{ padding: 14px; display: grid; gap: 10px; }}
.phone-title {{ font-family: var(--display); font-weight: 900; font-size: 22px; margin: 2px 4px 0; display: flex; justify-content: space-between; align-items: center; }}
.status-pill {{ font: 700 12px var(--text); background: color-mix(in srgb, var(--ok) 16%, transparent); color: var(--ok); padding: 4px 10px; border-radius: 999px; }}
.dep {{ display: grid; grid-template-columns: 44px 1fr auto; gap: 12px; align-items: center; background: var(--surface-2); border-radius: 18px; padding: 10px 12px; position: relative; overflow: hidden; }}
.dep .pictogram {{ width: 44px; }}
.dep b {{ display: block; font-weight: 700; }}
.dep small {{ color: var(--muted); font-size: 13px; }}
.dep .late {{ color: var(--late); font-weight: 700; }}
.count {{ font-family: var(--display); font-weight: 900; font-size: 28px; font-variant-numeric: tabular-nums; text-align: right; line-height: 1; }}
.count small {{ display: block; font: 600 11px var(--text); color: var(--muted); }}
.flip {{ display: inline-block; }}
.flip.go {{ animation: flip .5s cubic-bezier(.3,0,0,1); }}
.progress {{ position: absolute; left: 12px; right: 12px; bottom: 5px; height: 4px; border-radius: 4px; background: color-mix(in srgb, var(--accent) 18%, transparent); }}
.progress i {{ position: absolute; left: 0; top: 0; bottom: 0; width: 70%; border-radius: 4px; background: var(--accent); transition: background .4s; animation: approach 6s linear infinite; }}

.type-sample {{ background: var(--surface); border: 1px solid var(--outline); border-radius: 24px; padding: 18px; display: grid; gap: 6px; }}
.type-sample .d {{ font-family: var(--display); font-weight: 900; font-size: 34px; line-height: 1.1; }}
.type-sample .t {{ font-weight: 700; font-size: 22px; font-variant-numeric: tabular-nums; }}
.swatches {{ display: flex; flex-wrap: wrap; gap: 10px; }}
.sw {{ width: 76px; text-align: center; font-size: 11px; color: var(--muted); }}
.sw i {{ display: block; height: 52px; border-radius: 16px; margin-bottom: 4px; border: 1px solid var(--outline); }}
.picto .pictogram {{ width: 64px; margin: 0 auto; transition: transform .25s cubic-bezier(.34,1.56,.64,1); }}
.picto:hover .pictogram {{ transform: translateY(-4px) rotate(-4deg) scale(1.08); }}
.picto {{ background: var(--surface); border: 1px solid var(--outline); border-radius: 20px; padding: 14px 6px; text-align: center; }}
.icon-wrap {{ display: flex; gap: 20px; align-items: end; flex-wrap: wrap; }}
.icon-wrap svg {{ width: 160px; filter: drop-shadow(0 12px 18px rgba(31,42,55,.2)); }}
.icon-wrap svg.s {{ width: 72px; }}
.icon-wrap svg.xs {{ width: 40px; }}

/* ---------------- Animationen (Vorgeschmack auf Rive) ---------------- */
@keyframes bob {{ 0%,100% {{ transform: translateY(0) }} 50% {{ transform: translateY(-5px) }} }}
@keyframes blink {{ 0%,92%,100% {{ transform: scaleY(1) }} 95% {{ transform: scaleY(.1) }} }}
@keyframes hop {{ 0%,100% {{ transform: translateY(0) }} 30% {{ transform: translateY(-14px) }} 45% {{ transform: translateY(0) }} 55% {{ transform: translateY(-6px) }} 65% {{ transform: translateY(0) }} }}
@keyframes shake {{ 0%,100% {{ transform: translateX(0) }} 20%,60% {{ transform: translateX(-2px) }} 40%,80% {{ transform: translateX(2px) }} }}
@keyframes drop {{ 0% {{ transform: translateY(-4px); opacity: 0 }} 30% {{ opacity: 1 }} 100% {{ transform: translateY(10px); opacity: 0 }} }}
@keyframes rain {{ 0% {{ transform: translateY(-4px); opacity: 0 }} 40% {{ opacity: 1 }} 100% {{ transform: translateY(12px); opacity: 0 }} }}
@keyframes zzz {{ 0% {{ transform: translate(0,6px); opacity: 0 }} 40% {{ opacity: 1 }} 100% {{ transform: translate(6px,-8px); opacity: 0 }} }}
@keyframes breathe {{ 0%,100% {{ transform: scale(1) }} 50% {{ transform: scale(1.02, .98) }} }}
@keyframes float-heart {{ 0% {{ transform: translateY(6px) scale(.6); opacity: 0 }} 40% {{ opacity: 1 }} 100% {{ transform: translateY(-14px) scale(1); opacity: 0 }} }}
@keyframes spark {{ 0%,80%,100% {{ opacity: 0; transform: scale(.4) }} 88% {{ opacity: 1; transform: scale(1.1) }} }}
@keyframes drift {{ from {{ transform: translateX(-120px) }} to {{ transform: translateX(420px) }} }}
@keyframes drift-slow {{ from {{ transform: translateX(-80px) }} to {{ transform: translateX(260px) }} }}
@keyframes twinkle {{ 0%,100% {{ opacity: 1 }} 50% {{ opacity: .35 }} }}
@keyframes sunpulse {{ 0%,100% {{ transform: scale(1) }} 50% {{ transform: scale(1.08) }} }}
@keyframes drive {{ 0% {{ transform: translateX(-80px) }} 100% {{ transform: translateX(420px) }} }}
@keyframes snow {{ from {{ transform: translateY(-190px) }} to {{ transform: translateY(0) }} }}
@keyframes shoot {{ 0%,85% {{ opacity: 0; transform: translate(0,0) }} 88% {{ opacity: 1 }} 100% {{ opacity: 0; transform: translate(120px,42px) }} }}
@keyframes glowwin {{ 0%,100% {{ opacity: 1 }} 50% {{ opacity: .7 }} }}
@keyframes ripple {{ 0%,100% {{ transform: translateX(0) }} 50% {{ transform: translateX(6px) }} }}
@keyframes flip {{ 0% {{ transform: rotateX(90deg); opacity: .2 }} 100% {{ transform: rotateX(0); opacity: 1 }} }}
@keyframes approach {{ from {{ width: 10% }} to {{ width: 100% }} }}
@keyframes pop {{ 0% {{ transform: scale(.6); opacity: 0 }} 60% {{ transform: scale(1.12); opacity: 1 }} 100% {{ transform: scale(1) }} }}
@keyframes sway {{ 0%,100% {{ transform: rotate(-3deg) }} 50% {{ transform: rotate(3deg) }} }}
@keyframes crawl {{ 0%,100% {{ transform: translateX(0) }} 50% {{ transform: translateX(-8px) }} }}
@keyframes signal {{ 0%,100% {{ opacity: .2 }} 50% {{ opacity: 1 }} }}

[data-part] {{ transform-box: fill-box; transform-origin: center; }}
.bob {{ animation: bob 2.6s ease-in-out infinite; }}
.mascot [data-part="eyes"] {{ animation: blink 4.5s infinite; }}
.mascot [data-part="body"] {{ animation: breathe 3s ease-in-out infinite; transform-origin: center bottom; }}
.mascot [data-part="spark"] {{ animation: spark 3s infinite; }}
.mood-happy {{ animation: hop 1.8s ease-in-out infinite; }}
.mood-happy [data-part="extras"] path {{ animation: float-heart 2.2s ease-out infinite; }}
.mood-happy [data-part="extras"] path + path {{ animation-delay: 1s; }}
.mood-worried [data-part="extras"] > path {{ animation: drop 1.6s ease-in infinite; }}
.mood-worried [data-part="face"] {{ animation: shake 2.5s ease-in-out infinite; }}
.mood-sad [data-part="rain"] path {{ animation: rain 1s linear infinite; }}
.mood-sad [data-part="rain"] path:nth-child(2) {{ animation-delay: .3s; }}
.mood-sad [data-part="rain"] path:nth-child(3) {{ animation-delay: .6s; }}
.mood-sad [data-part="cloud"] {{ animation: ripple 4s ease-in-out infinite; }}
.mood-sleeping [data-part="extras"] text {{ animation: zzz 2.4s ease-out infinite; }}
.mood-sleeping [data-part="extras"] text:nth-child(2) {{ animation-delay: .6s; }}
.mood-sleeping [data-part="extras"] text:nth-child(3) {{ animation-delay: 1.2s; }}
.mood-sleeping [data-part="eyes"] {{ animation: none; }}
.scene [data-part="cloud-1"] {{ animation: drift 38s linear infinite; }}
.scene [data-part="cloud-2"] {{ animation: drift-slow 26s linear infinite; }}
.scene [data-part="sun"] {{ animation: sunpulse 5s ease-in-out infinite; }}
.scene [data-part="stars"] circle:nth-child(3n) {{ animation: twinkle 2.2s ease-in-out infinite; }}
.scene [data-part="stars"] circle:nth-child(3n+1) {{ animation: twinkle 3.1s ease-in-out infinite .7s; }}
.scene [data-part="oevi"] {{ animation: drive 11s linear infinite; transform-box: view-box; transform-origin: 0 0; }}
.scene [data-part="oevi"] > * {{ transform-box: fill-box; }}
.scene [data-part="weather-snow"] {{ animation: snow 7s linear infinite; transform-box: view-box; }}
.scene [data-part="shooting-star"] {{ animation: shoot 6s ease-out infinite; }}
.scene [data-part="town"] rect[filter] {{ animation: glowwin 3s ease-in-out infinite; }}
.scene [data-part="lake"] path + path {{ animation: ripple 3s ease-in-out infinite; }}
.empty [data-part="star"] {{ animation: pop 2.4s cubic-bezier(.34,1.56,.64,1) infinite alternate; }}
.empty [data-part="sparkles"] circle {{ animation: twinkle 1.6s ease-in-out infinite; }}
.empty [data-part="sun"] {{ animation: sunpulse 3.5s ease-in-out infinite; }}
.empty [data-part="check"] {{ animation: pop 1.2s cubic-bezier(.34,1.56,.64,1) both; }}
.empty [data-part="snail"] {{ animation: crawl 4s ease-in-out infinite; }}
.empty [data-part="mast"] g path {{ animation: signal 1.4s ease-in-out infinite; }}
.empty [data-part="mast"] g path + path {{ animation-delay: .4s; }}
.empty [data-part="binoculars"] {{ animation: sway 2.4s ease-in-out infinite; }}

/* Szene im Mockup: zum Pausieren antippen (WCAG 2.2.2) */
.paused *, .paused {{ animation-play-state: paused !important; }}
@media (prefers-reduced-motion: reduce) {{
  *, *::before, *::after {{ animation: none !important; transition: none !important; }}
}}
footer {{ margin-top: 56px; color: var(--muted); font-size: 13px; }}
</style>
</head>
<body>
<main>
  <div class="toolbar" style="justify-content:space-between">
    <h1>Hoi, ich bin <span>Övi</span> 👋</h1>
    <button class="btn ghost" id="theme">🌙 Dunkel/Hell</button>
  </div>
  <p class="lead">Designvorschau: Farben, Schrift, Maskottchen, Piktogramme, Szenen und Leerzustände. Alles sind SVGs aus <code>design/assets/</code>, hier mit CSS animiert als Vorgeschmack auf die Rive-Animationen in der App.</p>

  <h2>So könnte „Heute“ aussehen</h2>
  <p class="note">Tippe auf die Szene, um die Animation zu pausieren. Wähle unten eine Akzentfarbe, dann färbt sich alles um.</p>
  <div class="phone" id="phone">
    <div id="phone-scene" title="Antippen zum Pausieren">{inline("scenes/day_summer.svg", "scene")}</div>
    <div class="phone-body">
      <div class="phone-title">Guten Morgen ☀️ <span class="status-pill">Alles pünktlich</span></div>
      <div class="dep">{inline("pictograms/tram.svg", "pictogram")}<div><b>9 → Hirzenbach</b><small>Zürich, Central · Kante B</small></div><div class="count"><span class="flip" id="c1">3</span>′<small>07:12</small></div><div class="progress"><i></i></div></div>
      <div class="dep">{inline("pictograms/sbahn.svg", "pictogram")}<div><b>S3 → Wetzikon</b><small>Zürich HB · Gleis 41 · <span class="late">+2′</span></small></div><div class="count"><span class="flip" id="c2">8</span>′<small>07:17</small></div></div>
      <div class="dep">{inline("pictograms/ship.svg", "pictogram")}<div><b>3732 → Rapperswil</b><small>Zürich Bürkliplatz (See)</small></div><div class="count"><span class="flip" id="c3">21</span>′<small>07:30</small></div></div>
    </div>
  </div>

  <h2>Akzentfarbe wählbar</h2>
  <p class="note">Sechs Akzentfarben, auf Android 12+ zusätzlich „Systemfarben“ (Material You). Övi nimmt die gewählte Farbe an. Status-Farben (pünktlich, verspätet, Ausfall) bleiben immer gleich.</p>
  <div class="chips" id="chips">{accent_chips}</div>
  <div class="accent-stage">
    <div class="card accent-mascots">{accent_mascots}</div>
    <div class="type-sample">
      <div class="d">Nächste Abfahrt</div>
      <div class="t">07:12 · 07:17 · 07:30 · 12:48</div>
      <div>Fliesstext in Inter: gut lesbar, mit tabellarischen Ziffern, damit Zeiten in Listen sauber untereinander stehen. Ä Ö Ü é è à ç – auch Neuchâtel, Gruyères und Sta. Maria Val Müstair.</div>
      <div class="toolbar" style="margin-top:8px"><button class="btn">Favorit speichern</button><button class="btn ghost">Abbrechen</button></div>
    </div>
  </div>

  <h2>Farben „Swiss-Pastell“</h2>
  <div class="swatches">
    {"".join(f'<div class="sw"><i style="background:{c}"></i>{n}</div>' for n, c in [("Himmel", "#BFE3F5"), ("Sonne", "#FFD27A"), ("Berg", "#9DB4D3"), ("Wiese", "#A8D8A0"), ("See", "#7CC6C9"), ("Sand", "#F6E7CF"), ("Aprikose", "#FFA374"), ("Rosé", "#F4B6C2"), ("Nacht", "#1E2348"), ("Tinte", "#1F2A37")])}
  </div>
  <div class="swatches" style="margin-top:10px">
    {"".join(f'<div class="sw"><i style="background:{c}"></i>{n}</div>' for n, c in [("Pünktlich", "#1F8A5B"), ("Verspätet", "#B86E00"), ("Ausfall", "#C93545"), ("Info", "#2F6FC0")])}
  </div>

  <h2>Maskottchen Övi – Stimmungen</h2>
  <p class="note">Später als Rive-State-Machine: Övi reagiert live auf Pünktlichkeit, Störungen, Tageszeit und Offline-Zustand.</p>
  <div class="grid">{mood_cards}</div>

  <h2>Verkehrsmittel-Piktogramme</h2>
  <p class="note">Eigene, runde Piktogramme (keine Logos von Transportunternehmen). Alle Hintergründe haben ≥ 3:1 Kontrast zur weissen Glyphe.</p>
  <div class="grid" style="grid-template-columns:repeat(auto-fill,minmax(104px,1fr))">{picto_cards}</div>

  <h2>Övi-Welt: Header-Szenen</h2>
  <p class="note">Wolken ziehen, Sterne funkeln, Övi fährt vorbei, im Winter schneit es. In der App wechselt die Szene nach Tageszeit, Wetter und Saison.</p>
  <div class="grid wide">{scenes}</div>

  <h2>Leerzustände</h2>
  <div class="grid wide" style="grid-template-columns:repeat(auto-fill,minmax(220px,1fr))">{empties}</div>

  <h2>App-Icon</h2>
  <div class="icon-wrap">{inline("app_icon/app_icon.svg")}{inline("app_icon/app_icon.svg", "s")}{inline("app_icon/app_icon.svg", "xs")}</div>

  <footer>Övi · Designvorschau · Schriften: Nunito &amp; Inter (SIL OFL) · Bewegung wird bei „Bewegung reduzieren“ automatisch abgeschaltet.</footer>
</main>
<script>
(() => {{
  const seeds = {accent_seeds};
  const root = document.documentElement;
  const chips = document.querySelectorAll('.chip');
  const mascots = document.querySelectorAll('.accent-mascot');
  function setAccent(key) {{
    root.style.setProperty('--accent', seeds[key]);
    chips.forEach(c => c.setAttribute('aria-pressed', String(c.dataset.accent === key)));
    mascots.forEach(m => m.classList.toggle('active', m.dataset.accent === key));
    try {{ localStorage.setItem('oevi-accent', key); }} catch (e) {{}}
  }}
  chips.forEach(c => c.addEventListener('click', () => setAccent(c.dataset.accent)));
  let saved = null; try {{ saved = localStorage.getItem('oevi-accent'); }} catch (e) {{}}
  setAccent(saved && seeds[saved] ? saved : 'petrol');

  document.getElementById('theme').addEventListener('click', () => {{
    const dark = root.dataset.theme ? root.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches;
    root.dataset.theme = dark ? 'light' : 'dark';
  }});
  const scene = document.getElementById('phone-scene');
  scene.addEventListener('click', () => scene.classList.toggle('paused'));

  // Fallblatt-Countdown
  const counters = [['c1', 3], ['c2', 8], ['c3', 21]];
  setInterval(() => {{
    counters.forEach(pair => {{
      pair[1] = pair[1] <= 1 ? (pair[0] === 'c1' ? 9 : pair[1] + 14) : pair[1] - 1;
      const el = document.getElementById(pair[0]);
      el.textContent = pair[1];
      el.classList.remove('go'); void el.offsetWidth; el.classList.add('go');
    }});
  }}, 4000);
}})();
</script>
</body>
</html>
"""
    (ROOT / "preview.html").write_text(html, encoding="utf-8")
    print("Vorschau erzeugt:", ROOT / "preview.html")


if __name__ == "__main__":
    main()
