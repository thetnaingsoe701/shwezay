// Makes every app icon from one SVG in tool/icons/.
// Usage: node tool/make_icons.js golden-bag   (needs Playwright)
const {chromium} = require('playwright');
const fs = require('fs');
const path = require('path');
const name = process.argv[2] || 'golden-bag';
const root = path.join(__dirname, '..');
const svg = fs.readFileSync(path.join(__dirname, 'icons', name + '.svg'), 'utf8');
// background = the first <rect>; foreground = everything else
const bgOnly = svg.replace(/(<rect width="1024" height="1024"[^>]*\/>)[\s\S]*<\/svg>/, '$1</svg>');
const fgOnly = svg.replace(/<rect width="1024" height="1024"[^>]*\/>/, '');
const jobs = [];
const dens = {mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4};
for (const [d, k] of Object.entries(dens)) {
  const dir = path.join(root, 'android/app/src/main/res/mipmap-' + d);
  jobs.push([svg, 48 * k, path.join(dir, 'ic_launcher.png'), 0.22]);
  jobs.push([svg, 48 * k, path.join(dir, 'ic_launcher_round.png'), 0.5]);
  jobs.push([fgOnly, 108 * k, path.join(dir, 'ic_launcher_foreground.png'), 0]);
  jobs.push([bgOnly, 108 * k, path.join(dir, 'ic_launcher_background.png'), 0]);
}
jobs.push([svg, 192, path.join(root, 'web/icons/Icon-192.png'), 0.22]);
jobs.push([svg, 512, path.join(root, 'web/icons/Icon-512.png'), 0.22]);
jobs.push([svg, 192, path.join(root, 'web/icons/Icon-maskable-192.png'), 0]);
jobs.push([svg, 512, path.join(root, 'web/icons/Icon-maskable-512.png'), 0]);
jobs.push([svg, 64, path.join(root, 'web/favicon.png'), 0.22]);
jobs.push([svg, 512, path.join(root, 'assets/logo.png'), 0]);
jobs.push([svg, 512, path.join(root, 'store/play-icon-512.png'), 0]);
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage();
  for (const [s, size, out, radius] of jobs) {
    const px = Math.round(size);
    await p.setViewportSize({width: px, height: px});
    await p.setContent(`<html><body style="margin:0;background:transparent"><div style="width:${px}px;height:${px}px;border-radius:${radius * 100}%;overflow:hidden">${s.replace('<svg ', `<svg width="${px}" height="${px}" `)}</div></body></html>`);
    fs.mkdirSync(path.dirname(out), {recursive: true});
    await p.screenshot({path: out, omitBackground: true});
  }
  await b.close();
  console.log('made', jobs.length, 'icons from', name);
})();
