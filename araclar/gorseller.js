// Duvar kâğıtları, Limine arka planları ve Plymouth kareleri: manzaralar araclar/manzara.py'den, fanus kurucu/index.html'den.
//   node araclar/gorseller.js      (playwright + ffmpeg gerekir; çıktılar depoda durur)
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const { execFileSync } = require('child_process');
const RUBIK = process.env.RUBIK || '/usr/share/fonts/fanus/Rubik.ttf'; // https://fonts.google.com/specimen/Rubik
const kok = path.resolve(__dirname, '..'), A = kok + '/profil/ortak/airootfs/usr/share';
const maskot = JSON.parse(fs.readFileSync(kok + '/kurucu/maskot.json')).maskot;
(async () => {
  const b = await chromium.launch(), gecici = fs.mkdtempSync('/tmp/fanus-'), p = await b.newPage();
  const html = gecici + '/i.html'; fs.writeFileSync(html, fs.readFileSync(kok + '/kurucu/index.html', 'utf8').replace('__MASCOT__', maskot).replace(/<link rel="stylesheet"[^>]*>/, ''));
  await p.goto('file://' + html);
  const W = await p.evaluate(() => FANUS_CIZIM.W);
  execFileSync('python3', [kok + '/araclar/manzara.py']); fs.mkdirSync(kok + '/kurucu/manzara', { recursive: true });
  const fanus = await p.evaluate(() => { const g = document.getElementById('fanus').cloneNode(true); g.querySelectorAll('[style]').forEach(e => e.removeAttribute('style')); return { g: g.outerHTML, defs: document.querySelector('aside svg defs').outerHTML } });
  const cek = async (w, h, govde, dosya, o = {}) => { const s = await b.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: o.k || 1 }); await s.setContent(`<style>*{margin:0;animation:none!important}svg{display:block}</style>${govde}`); await s.waitForTimeout(o.bekle || 0); await s.screenshot({ path: dosya, omitBackground: true, type: dosya.endsWith('.jpg') ? 'jpeg' : 'png', ...(dosya.endsWith('.jpg') ? { quality: 90 } : {}) }); await s.close() };
  fs.mkdirSync(A + '/backgrounds/fanus', { recursive: true }); fs.mkdirSync(A + '/fanus/limine', { recursive: true });
  for (const k of Object.keys(W)) {
    const sv = fs.readFileSync(`${kok}/araclar/manzara/${k}.svg`, 'utf8').replace('width="1600" height="900"', 'width="100%" height="100%" style="width:100vw;height:100vh"');
    await cek(1280, 720, sv, `${A}/backgrounds/fanus/${k}.jpg`, { k: 2 });
    await cek(1920, 1080, sv, `${A}/fanus/limine/${k}.jpg`);
    await cek(1280, 720, sv, `${kok}/kurucu/manzara/${k}.jpg`);
    // GRUB teması: dokuz parçalı menü zemini ve seçili satır. Yazı tipleri: araclar/grub-yazi.py
    const G = `${A}/fanus/grub/${k}`; fs.mkdirSync(G, { recursive: true });
    const dokuz = async (ad, r, renk, op) => { // r köşe yarıçaplı kutuyu dokuz parçaya böler
      const s = await b.newPage({ viewport: { width: 3 * r, height: 3 * r } });
      await s.setContent(`<style>*{margin:0;background:transparent}</style><svg width="${3 * r}" height="${3 * r}" style="display:block"><rect width="${3 * r}" height="${3 * r}" rx="${r}" fill="${renk}" fill-opacity="${op}"/></svg>`);
      const yon = { nw: [0, 0], n: [1, 0], ne: [2, 0], w: [0, 1], c: [1, 1], e: [2, 1], sw: [0, 2], s: [1, 2], se: [2, 2] };
      for (const [n, [x, y]] of Object.entries(yon)) await s.screenshot({ path: `${G}/${ad}_${n}.png`, omitBackground: true, clip: { x: x * r, y: y * r, width: r, height: r } });
      await s.close();
    };
    await dokuz('menu', 14, W[k][4], .86); await dokuz('sec', 8, W[k][2], 1);
    await cek(120, 120, `<svg width="120" height="120" viewBox="14 40 272 272">${fs.readFileSync(A + '/pixmaps/fanus.svg', 'utf8').replace(/^[^]*?<svg[^>]*>|<\/svg>\s*$/g, '')}</svg>`, `${G}/fanus.png`);
    fs.writeFileSync(`${G}/theme.txt`, `# Fanus OS GRUB teması (${W[k][0]}); araclar/gorseller.js üretir
title-text: ""
desktop-image: "arka.jpg"
desktop-image-scale-method: "crop"
desktop-color: "${W[k][4]}"
terminal-font: "Fanus Kucuk Regular 20"
terminal-left: "10%"
terminal-top: "10%"
terminal-width: "80%"
terminal-height: "80%"
+ image { left = 50%-60 top = 50%-250 width = 120 height = 120 file = "fanus.png" }
+ hbox { left = 50%-190 top = 50%+118 width = 380 height = 34
    + label { id = "__timeout__" width = 380 align = "center" font = "Fanus Kucuk Regular 20" color = "${W[k][2]}" text = "@SURE@" }
}
+ boot_menu {
    left = 50%-380
    top = 50%-105
    width = 760
    height = 262
    item_font = "Fanus Buyuk Regular 30"
    item_color = "#f3eee9"
    selected_item_color = "${W[k][3]}"
    item_height = 40
    item_padding = 16
    item_spacing = 24
    item_icon_space = 0
    icon_width = 0
    icon_height = 0
    menu_pixmap_style = "menu_*.png"
    selected_item_pixmap_style = "sec_*.png"
    scrollbar = false
}
`);
    // Plymouth: 13 su seviyesi x 4 dalga anı
    const [ , , p1, , s, w1, w2, oda] = W[k], T = `${A}/plymouth/themes/fanus-${k}`; fs.rmSync(T, { recursive: true, force: true }); fs.mkdirSync(T, { recursive: true });
    const kareler = [];
    for (let l = 0; l <= 12; l++) for (let d = 0; d < 4; d++) {
      const y = 272 - (0.08 + l / 12 * 0.86) * 205, f = Math.min(152, y + 20) + [0, -2, 0, 2][d];
      const g = fanus.g.replace(/var\(--w1\)/g, w1).replace(/var\(--w2\)/g, w2).replace('id="wa"', `transform="translate(${-30 * d} ${y})"`).replace('id="wb"', `transform="translate(${30 * d - 120} ${y + 10})"`).replace('id="fish"', `transform="translate(0 ${f})"`);
      kareler.push([l * 4 + d, `<svg viewBox="20 30 260 262" width="300" height="302">${fanus.defs}${g}</svg>`]);
    }
    const s2 = await b.newPage({ viewport: { width: 300, height: 302 } });
    for (const [n, g] of kareler) { await s2.setContent(`<style>*{margin:0;animation:none!important}</style>${g}`); if (!n) await s2.waitForTimeout(150); await s2.screenshot({ path: `${T}/kare-${n}.png`, omitBackground: true }) }
    await s2.setContent(`<style>*{margin:0}</style><svg width="340" height="50"><rect x="2" y="2" width="336" height="46" rx="6" fill="${s}" stroke="#1f1b24" stroke-width="4"/></svg>`); await s2.setViewportSize({ width: 340, height: 50 }); await s2.screenshot({ path: `${T}/kutu.png`, omitBackground: true });
    await s2.setContent(`<style>*{margin:0}</style><svg width="14" height="14"><circle cx="7" cy="7" r="6" fill="${p1}"/></svg>`); await s2.setViewportSize({ width: 14, height: 14 }); await s2.screenshot({ path: `${T}/nokta.png`, omitBackground: true }); 
    const c = oda.match(/\w\w/g).map(x => (parseInt(x, 16) / 255).toFixed(3));
    fs.writeFileSync(`${T}/fanus-${k}.plymouth`, `[Plymouth Theme]\nName=Fanus ${W[k][0]}\nDescription=Sistem açıldıkça dolan fanus\nModuleName=script\nFont=Rubik 13\n\n[script]\nImageDir=/usr/share/plymouth/themes/fanus-${k}\nScriptFile=/usr/share/plymouth/themes/fanus-${k}/fanus.script\n`);
    const koyu = c[0] * .3 + c[1] * .59 + c[2] * .11 > .45 ? '#1f1b24' : '#f5f0e8', rb = fs.readFileSync(RUBIK).toString('base64');
    for (const [d, y] of [['tr', 'Disk parolası'], ['en', 'Disk password']]) {
      await s2.setViewportSize({ width: 340, height: 34 });
      await s2.setContent(`<style>@font-face{font-family:R;src:url(data:font/ttf;base64,${rb})}*{margin:0}body{background:transparent;font:500 19px/34px R;text-align:center;color:${koyu}}</style>${y}`);
      await s2.evaluate(() => document.fonts.ready); await s2.screenshot({ path: `${T}/baslik-${d}.png`, omitBackground: true });
    }
    fs.copyFileSync(`${T}/baslik-en.png`, `${T}/baslik.png`);
    await s2.close();
    fs.writeFileSync(`${T}/fanus.script`, fs.readFileSync(kok + '/araclar/plymouth.script', 'utf8').replaceAll('@ZEMIN@', c.join(', ')).replaceAll('@YAZI@', c[0] * .3 + c[1] * .59 + c[2] * .11 > .45 ? '0.12, 0.11, 0.14' : '0.96, 0.94, 0.91'));
  }
  await b.close(); fs.rmSync(gecici, { recursive: true });
})();
