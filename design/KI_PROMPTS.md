# Övi – KI-Prompts für Illustrationen

Die SVGs in `design/assets/` sind die **verbindliche Basis** (Maskottchen, Piktogramme, Szenen-Ebenen). KI-Bilder eignen sich für **aufwändigere Illustrationen**: Onboarding-Szenen, Store-Grafiken, Störungs-Illustrationen, Abzeichen und saisonale Szenen.

## 1. Empfohlene Werkzeuge

| Werkzeug | Stärke | Empfehlung |
|---|---|---|
| **Recraft** | Erzeugt echte **Vektorgrafiken (SVG)**, eigene Farbpalette und Stil-Referenz | **Erste Wahl**, da die Ergebnisse direkt animierbar sind (Rive) und scharf in jeder Grösse bleiben |
| **Adobe Firefly** | Mit lizenziertem Material trainiert, kommerziell abgesichert | Gut für Store-Grafiken |
| **Midjourney** | Sehr hohe Bildqualität, Stil- und Charakter-Referenzen (`--sref`, `--cref`/Omni-Reference) | Gut für Moodboards und Store-Grafiken. Ergebnisse müssen vektorisiert werden |
| **ChatGPT / DALL·E, Gemini** | Einfache Bedienung, gute Text-Befolgung | Für schnelle Entwürfe |

> **Rechtliches:** Vor der Nutzung in der App die aktuellen Nutzungsbedingungen des Tools prüfen (kommerzielle Nutzung, Rechte am Ergebnis). In manchen Rechtsordnungen sind rein KI-generierte Bilder nicht urheberrechtlich geschützt, Övi kann sie dann nicht exklusiv beanspruchen. Keine Marken, Logos oder Fahrzeugdesigns realer Transportunternehmen erzeugen lassen.

## 2. Arbeitsablauf

1. **Stil-Referenz hochladen:** `design/assets/scenes/day_summer.svg` und `design/assets/mascot/oevi_happy.svg` als PNG exportieren (z. B. mit 4-facher Grösse) und im Tool als Stil- bzw. Charakter-Referenz verwenden. So bleibt Övi in allen Bildern gleich.
2. **Palette festlegen:** In Recraft die Farben unten als eigene Palette anlegen. Bei anderen Tools die Hex-Codes im Prompt mitgeben.
3. **Generieren:** Basis-Stil (Abschnitt 3) + Motiv-Prompt (Abschnitt 4) kombinieren.
4. **Nachbearbeiten:** Pixelbilder vektorisieren (Recraft-Vektorisierer, Vectorizer.ai oder Inkscape „Bitmap nachzeichnen“), Farben auf die Tokens korrigieren, Ebenen sinnvoll benennen.
5. **Animieren:** SVG in Rive importieren, Ebenen animieren, State Machine anlegen.
6. **Ablegen:** Endergebnis nach `design/assets/<kategorie>/` mit Quelle und Prompt in `design/assets/SOURCES.md` dokumentieren.

## 3. Basis-Stil (vor jeden Prompt setzen)

**Englisch (funktioniert in allen Tools am besten):**

```
Flat vector illustration, soft rounded geometric shapes, no outlines, no gradients except a subtle sky gradient, Swiss pastel color palette: sky blue #BFE3F5, sun yellow #FFD27A, mountain blue-grey #9DB4D3, meadow green #A8D8A0, lake teal #7CC6C9, warm sand #F6E7CF, apricot #FFA374, blush pink #F4B6C2, petrol #0E7C86, dark ink #1F2A37. Friendly, cheerful, calm, minimal details, generous negative space, clean modern app illustration style, Swiss landscape motifs.
```

**Negativ-Prompt** (wo unterstützt, z. B. `--no` in Midjourney):

```
text, letters, logos, watermark, brand names, SBB, realistic photo, 3D render, harsh shadows, outlines, grain, noise, clutter, scary, violence
```

**Maskottchen-Beschreibung** (immer mitgeben, wenn Övi vorkommt):

```
Övi the mascot: a small, chubby, front-facing tram character in petrol #0E7C86 with a big light windshield as its face, two oval dark eyes with white highlights, pink blush cheeks, a small smile, an apricot #FFA374 stripe across the lower body, two round yellow headlights, a black pantograph on top like an antenna, short dark wheels. Cute, kawaii-inspired but clean and modern.
```

## 4. Motiv-Prompts

Format: *[Basis-Stil] + [Maskottchen, falls nötig] + Motiv*. Empfohlene Seitenverhältnisse in Klammern.

### 4.1 Onboarding (4:5, hochkant)

1. **Willkommen**
   `Övi waving happily at a small Swiss train station platform with a station clock, mountains and a lake in the background, morning light.`
2. **Favorit wählen**
   `Övi placing a big map pin on a tram stop sign, a simplified city map with colorful lines beneath, sparkles around the pin.`
3. **Benachrichtigungen**
   `Övi gently ringing a small golden bell, a calendar with weekdays Monday to Friday floating next to it, soft sunrise sky.`
4. **Datenschutz**
   `Övi holding a small padlock-shaped heart close to its body, a cozy shield shape around it, calm and trustworthy mood.`

### 4.2 Störungs-Illustrationen (16:9)

| Ursache | Prompt |
|---|---|
| Baustelle | `A small railway construction site with orange-white barriers, a cute yellow excavator and traffic cones on a track, Övi waiting patiently with a slightly worried face.` |
| Unwetter | `A stormy sky with soft rounded rain clouds and a small lightning bolt over hills and a railway line, Övi under a little umbrella, worried but brave.` |
| Technische Störung | `A friendly toolbox with a wrench and screwdriver next to a railway signal showing a question mark, Övi with a little sweat drop.` |
| Unfall (neutral) | `A calm scene of a railway line with a simple warning triangle and an orange barrier, no people hurt, no vehicles damaged, Övi stopped and waiting. Neutral, non-dramatic.` |
| Grossanlass | `A festive scene with a white festival tent, bunting flags and many happy simplified people walking to a tram stop, Övi smiling with a little party hat.` |
| Störung behoben | `Workers' barriers being cleared away from a sunny railway track, a green checkmark badge floating, Övi driving off happily.` |

### 4.3 Saisonale Szenen (Header, 16:9, ohne Övi; Övi kommt als eigene Ebene dazu)

| Anlass | Prompt |
|---|---|
| Frühling | `Swiss valley in spring, blossoming cherry trees, butterflies, fresh green meadows, a railway track in the foreground, snowy peaks in the distance.` |
| Sommer | `Swiss lake in summer, people swimming and a paddle steamer on the lake, sunny sky, lush green hills, railway track in the foreground.` |
| Herbst | `Swiss vineyard hills in autumn, orange and red leaves blowing across a railway track, low warm sun, misty lake.` |
| Winter | `Snowy Swiss mountain village, skiers on the slopes, smoke from chimneys, snow-covered roofs, railway track in the foreground, falling snowflakes.` |
| Advent | `Swiss old town at dusk in December, fairy lights strung between houses, a small Christmas market, warm glowing windows, light snow.` |
| 1. August | `Swiss mountains at night with small bonfires on the peaks, fireworks in pastel colors, small Swiss flags on the houses, railway track in the foreground.` |
| Fasnacht | `Colorful confetti and cheerful carnival masks in a Swiss old town alley, pastel colors, festive and fun.` |
| Nacht | `Swiss lake town at night, starry sky, crescent moon, warm glowing windows, calm water reflecting the moonlight, railway track in the foreground.` |
| Nebel | `Swiss lowland covered in a soft sea of fog, mountain peaks rising above the fog in sunshine, calm and dreamy.` |

### 4.4 Abzeichen (1:1, runde Medaille)

```
Round badge icon, flat vector, thick soft border in petrol #0E7C86, centered symbol, Swiss pastel palette, simple and readable at small sizes. Symbol: <SYMBOL>
```

| Abzeichen | `<SYMBOL>` |
|---|---|
| 5 Tage pünktlich | `a smiling clock with a small star` |
| Frühaufsteher | `a rising sun over a train track` |
| Nachteule | `a cute owl sitting on a tram pantograph under a crescent moon` |
| Seebär | `a small paddle steamer with a captain's hat` |
| Bergfex | `a red cable car gondola in front of a snowy peak` |
| Entdecker | `a compass rose with a tiny map pin` |

### 4.5 Store-Grafiken

- **Feature-Grafik Google Play (1024×500):**
  `Wide panoramic Swiss landscape with mountains, a lake and a small town, Övi happily driving on a track in the center, plenty of empty space on the left for a headline.`
- **App-Store-Screenshot-Hintergründe (9:19.5):**
  `Soft abstract background with gentle rounded hills and a subtle sky gradient in Swiss pastel colors, empty center area for a phone mockup.`

## 5. Qualitäts-Checkliste

- [ ] Övi sieht aus wie in `design/assets/mascot/oevi_*.svg` (Proportionen, Farben, Gesicht)
- [ ] Nur Farben aus der Palette (ggf. nachkorrigiert)
- [ ] Keine Texte, Logos, realen Marken oder Fahrzeugdesigns
- [ ] Funktioniert auch klein (Leerzustand ≈ 200 px, Abzeichen ≈ 48 px)
- [ ] Dark-Mode-Variante vorhanden bzw. umfärbbar
- [ ] Vektorisiert, Ebenen benannt, Dateigrösse geprüft (Budget ≤ 6 MB für alle Assets)
- [ ] Quelle, Tool und Prompt in `design/assets/SOURCES.md` dokumentiert
