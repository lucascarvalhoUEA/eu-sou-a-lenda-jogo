// Gera efeitos sonoros originais em WAV (16-bit PCM mono, 22050 Hz) para "Eu Sou a Lenda".
// Uso: node tools/make_audio.mjs
import fs from 'fs';
import path from 'path';

const OUT = path.resolve('game/assets/audio');
fs.mkdirSync(OUT, { recursive: true });

const SR = 22050;
function saveWav(name, samples) {
  const buf = Buffer.alloc(44 + samples.length * 2);
  buf.write('RIFF', 0);
  buf.writeUInt32LE(36 + samples.length * 2, 4);
  buf.write('WAVE', 8);
  buf.write('fmt ', 12);
  buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20);
  buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(SR, 24);
  buf.writeUInt32LE(SR * 2, 28);
  buf.writeUInt16LE(2, 32);
  buf.writeUInt16LE(16, 34);
  buf.write('data', 36);
  buf.writeUInt32LE(samples.length * 2, 40);
  for (let i = 0; i < samples.length; i++) {
    const v = Math.max(-1, Math.min(1, samples[i]));
    buf.writeInt16LE(Math.round(v * 32767), 44 + i * 2);
  }
  fs.writeFileSync(path.join(OUT, name + '.wav'), buf);
}

function synth(dur, fn) {
  const n = Math.floor(SR * dur);
  const out = new Float32Array(n);
  for (let i = 0; i < n; i++) out[i] = fn(i / SR, i / n);
  return out;
}

const noise = () => Math.random() * 2 - 1;

// 1. Martelada / pregar tábua
saveWav('hammer', synth(0.18, (t, p) => {
  const thud = Math.sin(2 * Math.PI * (140 - p * 80) * t) * Math.exp(-t * 28);
  const click = noise() * Math.exp(-t * 55) * 0.5;
  return (thud * 0.7 + click * 0.5) * 0.8;
}));

// 2. Golpe de estaca
saveWav('stake', synth(0.22, (t, p) => {
  const crunch = noise() * Math.exp(-t * 24) * 0.6;
  const punch = Math.sin(2 * Math.PI * (220 - p * 160) * t) * Math.exp(-t * 20);
  return (crunch + punch * 0.6) * 0.85;
}));

// 3. Tiro de pistola
saveWav('gunshot', synth(0.32, (t, p) => {
  const boom = Math.sin(2 * Math.PI * (110 - p * 75) * t) * Math.exp(-t * 16);
  const crack = noise() * Math.exp(-t * 22);
  return (boom * 0.5 + crack * 0.8) * 0.9;
}));

// 4. Passo leve
saveWav('step', synth(0.08, (t) => noise() * Math.exp(-t * 45) * 0.25));

// 5. Dano / impacto no jogador
saveWav('hurt', synth(0.28, (t, p) => {
  const low = Math.sin(2 * Math.PI * (180 - p * 110) * t) * Math.exp(-t * 12);
  return low * 0.8 + noise() * Math.exp(-t * 30) * 0.3;
}));

// 6. Vampiro pulverizado / rugido
saveWav('vamp_die', synth(0.45, (t, p) => {
  const hiss = noise() * Math.exp(-t * 5) * (0.4 + 0.3 * Math.sin(t * 50));
  const drop = Math.sin(2 * Math.PI * (340 - p * 260) * t) * Math.exp(-t * 6);
  return (hiss * 0.6 + drop * 0.4) * 0.7;
}));

// 7. Coleta / interação / UI
saveWav('pickup', synth(0.16, (t) => {
  const f = t < 0.08 ? 523.25 : 659.25;
  return Math.sin(2 * Math.PI * f * t) * Math.exp(-t * 14) * 0.5;
}));

// 8. Vitrola (acorde clássico quente estilo Beethoven)
saveWav('music_chord', synth(1.6, (t) => {
  const env = Math.min(1, t * 8) * Math.exp(-t * 1.4);
  const freqs = [220, 277.18, 329.63, 440]; // Lá maior quente
  let s = 0;
  for (const f of freqs) s += Math.sin(2 * Math.PI * f * t) * 0.22 + Math.sin(4 * Math.PI * f * t) * 0.06;
  const crackle = (Math.random() > 0.992 ? noise() * 0.15 : 0);
  return s * env + crackle;
}));

// 9. Alerta do pôr do sol (badalada grave)
saveWav('dusk_bell', synth(1.2, (t) => {
  const env = Math.exp(-t * 2.5);
  return (Math.sin(2 * Math.PI * 196 * t) * 0.6 + Math.sin(2 * Math.PI * 293.66 * t) * 0.3) * env * 0.75;
}));

// 10. Latido do cachorro
saveWav('bark', synth(0.24, (t, p) => {
  const f = 320 + Math.sin(p * Math.PI) * 260 - p * 120;
  const env = Math.sin(Math.min(1, p * 4) * Math.PI * 0.5) * Math.exp(-t * 12);
  return (Math.sin(2 * Math.PI * f * t) * 0.7 + Math.sin(4 * Math.PI * f * t) * 0.25) * env * 0.7;
}));

// 11. Descoberta científica (acorde luminoso)
saveWav('discovery', synth(0.65, (t) => {
  const notes = [440, 554.37, 659.25, 880];
  const idx = Math.min(3, Math.floor(t / 0.12));
  let s = 0;
  for (let i = 0; i <= idx; i++) s += Math.sin(2 * Math.PI * notes[i] * t) * 0.2;
  return s * Math.exp(-t * 2.5);
}));

// 12. Sussurro / Vento noturno (loop curto)
saveWav('night_wind', synth(2.0, (t) => {
  const mod = 0.35 + 0.25 * Math.sin(2 * Math.PI * 0.5 * t);
  const low = Math.sin(2 * Math.PI * 65 * t) * 0.08;
  return (noise() * 0.06 * mod + low) * Math.sin(Math.PI * (t / 2.0));
}));

console.log('Áudios WAV gerados em', OUT);
