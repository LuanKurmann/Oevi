// Rendert die App-Icons aus design/assets/app_icon/*.svg für Android und iOS.
// Aufruf (Playwright mit Chromium nötig): node tool/make_app_icons.js
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const icon = (name) => fs.readFileSync(path.join(root, 'design/assets/app_icon', name), 'utf8');

// Einfarbig: helle Flächen (Frontscheibe, Lichter) ausstanzen, damit Övis
// Gesicht im Themen-Icon erkennbar bleibt; Schatten fällt weg.
const monoFilter =
  '<defs><filter id="mono" color-interpolation-filters="sRGB">' +
  '<feColorMatrix type="luminanceToAlpha" result="l"/>' +
  '<feComponentTransfer in="l" result="t"><feFuncA type="discrete" tableValues="1 1 1 1 1 1 0 0"/></feComponentTransfer>' +
  '<feComposite in="t" in2="SourceAlpha" operator="in" result="c"/>' +
  '<feComponentTransfer in="c"><feFuncA type="discrete" tableValues="0 0 1 1"/></feComponentTransfer>' +
  '</filter></defs>';

async function render(page, svg, out, size, { transparent = true, mono = false } = {}) {
  let sized = svg.replace(/<svg([^>]*?) width="\d+" height="\d+"/, `<svg$1 width="${size}" height="${size}"`);
  if (mono) {
    sized = sized.replace(/(<svg[^>]*>)/, `$1${monoFilter}<g filter="url(#mono)">`).replace('</svg>', '</g></svg>');
  }
  await page.setViewportSize({ width: size, height: size });
  await page.setContent(
    `<html><body style="margin:0;${transparent ? 'background:transparent' : 'background:#fff'}">` +
      `<div style="width:${size}px;height:${size}px">${sized}</div></body></html>`,
  );
  fs.mkdirSync(path.dirname(out), { recursive: true });
  await page.screenshot({ path: out, omitBackground: transparent, clip: { x: 0, y: 0, width: size, height: size } });
}

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  const res = path.join(root, 'android/app/src/main/res');
  const densities = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
  for (const [d, f] of Object.entries(densities)) {
    const dir = path.join(res, `mipmap-${d}`);
    // Klassisches Icon (vor Android 8) mit runden Ecken.
    await render(page, icon('app_icon.svg'), path.join(dir, 'ic_launcher.png'), Math.round(48 * f));
    // Adaptives Icon: 108 dp, Vordergrund im sicheren Bereich.
    const s = Math.round(108 * f);
    await render(page, icon('app_icon_background.svg'), path.join(dir, 'ic_launcher_background.png'), s, { transparent: false });
    await render(page, icon('app_icon_foreground.svg'), path.join(dir, 'ic_launcher_foreground.png'), s);
    // Einfarbig für Themen-Icons (Android 13+).
    await render(page, icon('app_icon_foreground.svg'), path.join(dir, 'ic_launcher_monochrome.png'), s, { mono: true });
  }
  // Play Store: 512 × 512.
  await render(page, icon('app_icon_square.svg'), path.join(root, 'design/assets/app_icon/play_store_512.png'), 512, { transparent: false });
  // iOS: quadratisch, ohne Transparenz (iOS rundet selbst).
  const iosDir = path.join(root, 'ios/Runner/Assets.xcassets/AppIcon.appiconset');
  const contents = JSON.parse(fs.readFileSync(path.join(iosDir, 'Contents.json'), 'utf8'));
  for (const img of contents.images) {
    const px = Math.round(parseFloat(img.size) * parseFloat(img.scale));
    await render(page, icon('app_icon_square.svg'), path.join(iosDir, img.filename), px, { transparent: false });
  }
  await browser.close();
})();
