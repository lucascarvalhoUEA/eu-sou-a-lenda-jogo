// Gera cone de lanterna e arte de capa/título em pixel art para "Eu Sou a Lenda".
import { Img, hex } from './png.mjs';
import fs from 'fs';
import path from 'path';

const OUT = path.resolve('game/assets/sprites');

// 1. Cone de lanterna (192x128, origem à esquerda)
const cone = new Img(192, 128);
for (let y = 0; y < 128; y++) {
  for (let x = 0; x < 192; x++) {
    const dx = x - 8;
    const dy = y - 64;
    if (dx < 0) continue;
    const dist = Math.hypot(dx, dy);
    const angle = Math.abs(Math.atan2(dy, dx));
    const maxAng = 0.44;
    if (dist < 180 && angle < maxAng) {
      const falloffDist = Math.pow(Math.max(0, 1 - dist / 180), 1.3);
      const falloffAng = Math.pow(Math.max(0, 1 - angle / maxAng), 1.5);
      const a = Math.round(255 * falloffDist * falloffAng);
      cone.set(x, y, [255, 240, 200, a]);
    }
  }
}
cone.save(path.join(OUT, 'flashlight_cone.png'));

// 2. Arte de capa pixel-art (320x180) — Casa de Neville na Cimarron Street sob a Lua Vermelha
const W = 320, H = 180;
const art = new Img(W, H);
let seed = 42;
const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);

// Céu gradiente noturno sangrento
for (let y = 0; y < H; y++) {
  const t = y / H;
  const r = Math.round(14 + t * 38);
  const g = Math.round(8 + t * 10);
  const b = Math.round(16 + t * 14);
  for (let x = 0; x < W; x++) art.set(x, y, [r, g, b, 255]);
}
// Estrelas e poeira
for (let i = 0; i < 60; i++) {
  art.set(rnd() * W, rnd() * 95, [220, 210, 190, Math.round(60 + rnd() * 140)]);
}
// Grande Lua Vermelha
for (let y = 10; y < 86; y++) {
  for (let x = 200; x < 280; x++) {
    const d = Math.hypot(x - 240, y - 48);
    if (d < 30) {
      const shade = ((x * 3 + y * 5) % 17 === 0) ? '#7a1212' : (d < 25 ? '#b8251e' : '#8f1816');
      art.set(x, y, hex(shade));
    } else if (d < 36) {
      art.set(x, y, [180, 35, 25, Math.round(70 * (1 - (d - 30) / 6))]);
    }
  }
}
// Horizonte com casas incendiadas ao fundo
art.rect(0, 118, W, 62, hex('#121014'));
for (let x = 0; x < W; x += 28) {
  const bh = 18 + Math.floor(rnd() * 18);
  art.rect(x, 118 - bh, 22, bh, hex('#19151a'));
  if (rnd() > 0.4) art.rect(x + 6, 118 - bh + 5, 4, 5, hex('#0a080a'));
}
// Chão / Rua Cimarron
art.rect(0, 134, W, 46, hex('#24242a'));
art.rect(0, 132, W, 4, hex('#4a4842'));
for (let x = 10; x < W; x += 26) art.rect(x, 155, 14, 2, hex('#7a6c2e'));

// Casa de Robert Neville (centro-esquerda)
art.rect(48, 78, 108, 54, hex('#3a3e48')); // fachada
// Telhado
for (let i = 0; i < 24; i++) {
  art.rect(42 + i * 2, 78 - i, 120 - i * 4, 1, hex('#252226'));
}
// Chaminé
art.rect(128, 52, 10, 18, hex('#2e2828'));
// Porta com barra & alho
art.rect(94, 104, 16, 28, hex('#4e3218'));
art.rect(92, 110, 20, 3, hex('#a87842')); // tábua
art.rect(92, 120, 20, 3, hex('#a87842')); // tábua
// Janelas pregadas com tábuas e frestas de luz quente da vitrola
for (const wx of [60, 122]) {
  art.rect(wx, 94, 22, 18, hex('#1a1410'));
  art.rect(wx + 2, 96, 18, 14, hex('#d4842a')); // luz interna quente
  art.rect(wx - 1, 98, 24, 3, hex('#8a5a32')); // tábua 1
  art.rect(wx - 1, 104, 24, 3, hex('#7a4e2a')); // tábua 2
}
// Colares de alho pendurados na varanda
for (let x = 58; x <= 146; x += 12) {
  art.rect(x, 86, 4, 4, hex('#e8e4d4'));
  art.rect(x + 1, 84, 2, 2, hex('#6a8a3a'));
}
// Poste de luz ligado ao gerador à direita da casa
art.rect(170, 80, 3, 52, hex('#4a4a52'));
art.rect(166, 78, 10, 4, hex('#fff0a0'));
for (let y = 78; y < 134; y++) {
  for (let x = 144; x < 198; x++) {
    const dx = x - 171, dy = y - 80;
    const dist = Math.hypot(dx * 1.4, dy);
    if (dist < 44 && y > 80) {
      art.set(x, y, [255, 220, 130, Math.round(65 * (1 - dist / 44))]);
    }
  }
}
// Silhueta de Ben Cortman + vampiros na rua olhando para a casa
function drawSil(ox, oy, tall = 18, eyes = true) {
  art.rect(ox - 3, oy - tall, 6, 5, hex('#0a080a'));
  art.rect(ox - 4, oy - tall + 5, 8, tall - 9, hex('#0a080a'));
  art.rect(ox - 3, oy - 4, 2, 4, hex('#0a080a'));
  art.rect(ox + 1, oy - 4, 2, 4, hex('#0a080a'));
  if (eyes) { art.set(ox - 1, oy - tall + 2, hex('#ff2a2a')); art.set(ox + 1, oy - tall + 2, hex('#ff2a2a')); }
}
drawSil(212, 146, 20, true); // Cortman
drawSil(232, 149, 18, true);
drawSil(252, 145, 19, true);
drawSil(275, 152, 17, true);
drawSil(294, 147, 18, true);

// Árvore seca à esquerda
art.rect(14, 96, 5, 38, hex('#1a1410'));
for (let i = 0; i < 16; i++) {
  art.set(14 - i, 104 - Math.floor(i * 0.7), hex('#1a1410'));
  art.set(18 + i, 100 - Math.floor(i * 0.8), hex('#1a1410'));
}

art.save(path.join(OUT, 'title_art.png'));
console.log('Extras gerados!');
