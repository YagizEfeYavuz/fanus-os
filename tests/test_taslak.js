// Tıklanabilir taslak baştan sona: node tests/test_taslak.js
const { chromium } = require('playwright'), { execFileSync } = require('child_process'), path = require('path'), fs = require('fs');
const kok = path.resolve(__dirname, '..'); let hata = 0; const ok = (a, x) => { console.log((x ? '  tamam  ' : '  HATA   ') + a); if (!x) hata = 1 };
(async () => {
  const html = fs.mkdtempSync('/tmp/taslak-') + '/i.html'; execFileSync('python3', [kok + '/kurucu/derle.py', 'taslak', html]); const b = await chromium.launch();
  await Promise.all([['masaüstü', 1280, 800, 'tr'], ['telefon', 390, 844, 'en']].map(async ([ad, w, h, dil]) => {
    const p = await b.newPage({ viewport: { width: w, height: h } }), e = []; p.setDefaultTimeout(5000); p.on('pageerror', x => e.push(x.message)); await p.route(/googleapis|gstatic/, r => r.abort()); await p.goto('file://' + html);
    await p.check(`[value=${dil}]`, { force: true }); await p.fill('#ara-saat', 'tokyo'); await p.check('[value="Asia/Tokyo"]', { force: true }); await p.click('#go'); await p.click('#go'); await p.check('[value=yan]', { force: true }); await p.fill('#gb', '150'); ok(ad + ' disk çubuğu', /150 GB/.test(await p.textContent('#bar'))); await p.click('#go'); await p.click('#go');
    ok(ad + ' 17 masaüstü', await p.locator('[name=de]').count() === 17); await p.locator('label:has([value=niri])').click(); await p.click('#go'); await p.check('[value=derin]', { force: true }); await p.click('#go');
    ok(ad + ' özet', /Niri/.test(await p.textContent('dl'))); await p.click('#go'); await p.waitForSelector('#re', { timeout: 18000 }); await p.click('#re'); await p.click('#boot li button'); await p.waitForSelector('#shut', { timeout: 9000 }); await p.click('#shut');
    ok(ad + ' hatasız', !e.length || console.log(e)); ok(ad + ' yatay taşma yok', await p.evaluate(() => document.documentElement.scrollWidth <= innerWidth)) }));
  await b.close(); process.exit(hata);
})();
