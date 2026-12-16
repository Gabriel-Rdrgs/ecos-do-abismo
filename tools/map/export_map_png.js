// Gera docs/01_game_design/mapa_mundo.png a partir da página (mapa de salas, último passo: tudo aberto).
// Uso: python3 tools/map/build_map_page.py && node tools/map/export_map_png.js  (precisa do Playwright)
const {chromium} = require('playwright');
const path = require('path');
const docs = path.join(__dirname, '..', '..', 'docs', '01_game_design');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 1800, height: 1200}, deviceScaleFactor: 2});
  await p.goto('file://' + path.join(docs, 'mapa_mundo.html'));
  await p.evaluate(() => { while (!document.getElementById('next').disabled) document.getElementById('next').click(); });
  await p.evaluate(() => document.querySelectorAll('#rmap .room').forEach(g => g.classList.remove('sel', 'new', 'here')));
  await p.locator('#rmap').screenshot({path: path.join(docs, 'mapa_mundo.png')});
  await b.close();
})();
