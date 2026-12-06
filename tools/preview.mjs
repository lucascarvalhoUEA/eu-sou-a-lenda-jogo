// Gera uma prancha de pré-visualização ampliada de todos os sprites (para revisão).
import { Img, hex } from './png.mjs';
import fs from 'fs';
import zlib from 'zlib';
function load(p) {
  const b = fs.readFileSync(p);
  const w = b.readUInt32BE(16), h = b.readUInt32BE(20);
  let off = 8; const idat = [];
  while (off < b.length) { const len = b.readUInt32BE(off); const t = b.toString('ascii', off + 4, off + 8); if (t === 'IDAT') idat.push(b.subarray(off + 8, off + 8 + len)); off += 12 + len; }
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const img = new Img(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const i = y * (w * 4 + 1) + 1 + x * 4; img.d.set(raw.subarray(i, i + 4), (y * w + x) * 4); }
  return img;
}
const dir = 'game/assets/sprites/';
const files = fs.readdirSync(dir).filter((f) => f.endsWith('.png') && f !== 'light.png');
const S = 3; let y = 4; const W = 1400;
const imgs = files.map((f) => load(dir + f));
const H = imgs.reduce((a, im) => a + im.h * S + 8, 8);
const out = new Img(W, H); out.rect(0, 0, W, H, hex('#30303a'));
for (const im of imgs) {
  for (let yy = 0; yy < im.h; yy++) for (let xx = 0; xx < Math.min(im.w, W / S - 2); xx++) { const p = im.get(xx, yy); if (p[3]) out.rect(4 + xx * S, y + yy * S, S, S, p); }
  y += im.h * S + 8;
}
out.save(process.argv[2] || 'preview.png');
console.log(files.join(', '));
