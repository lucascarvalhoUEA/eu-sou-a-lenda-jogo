// Gera toda a pixel art do jogo "Eu Sou a Lenda" a partir de mapas de pixels desenhados à mão.
// Uso: node tools/make_sprites.mjs
import { Img, hex } from './png.mjs';
import fs from 'fs';
import path from 'path';

const OUT = path.resolve('game/assets/sprites');
fs.mkdirSync(OUT, { recursive: true });

// ---------- paleta ----------
const P = {
  k: '#141414', s: '#d9a37a', S: '#a8714c', h: '#d0a850', H: '#9a7638', d: '#b08a4a',
  b: '#4a6fa5', B: '#2f4a75', p: '#4b3d2e', P: '#33291f', o: '#2a1d14',
  v: '#a9b5ad', V: '#77857c', e: '#ff2a2a', n: '#1d1d22', g: '#6b6b62', G: '#4a4a43',
  j: '#2e2c34', w: '#f2efe4', W: '#c9c2ad', m: '#3a0c0c', q: '#5b1f33', Q: '#3d1322',
  y: '#c9c4b0', Y: '#9a957f', z: '#24242c', Z: '#111116', c: '#a0703c', C: '#6e4a24',
  x: '#e0bc84', a: '#b8452a', A: '#8a2e1a', l: '#e8e4da', L: '#b9b3a3', r: '#8a5a32',
  R: '#5e3a1e', t: '#8f9a5a', u: '#b52a22', U: '#7a1a14', i: '#a8acb2', I: '#6d7178',
  O: '#a0601a', E: '#4f6b4a', F: '#34482f', T: '#c9a227', K: '#8e6f15', M: '#8a0f12',
  f: '#f3d34a', N: '#e6e1cf', '1': '#7a2a2a', '2': '#4e1818', '3': '#ffd9a0', '4': '#ff8a3a',
  '5': '#3b6aa0', '6': '#9cc6e8', '7': '#e070a0', '8': '#a04070', '9': '#ffffff',
};
const PAL = Object.fromEntries(Object.entries(P).map(([k, v]) => [k, hex(v)]));

function grid(rows, w = 16, h = 16) {
  const img = new Img(w, h);
  rows.forEach((row, y) => {
    for (let x = 0; x < w; x++) {
      const ch = row[x];
      if (ch && ch !== '.' && PAL[ch]) img.set(x, y, PAL[ch]);
    }
  });
  return img;
}
function strip(frames, w = 16, h = 16) {
  const img = new Img(w * frames.length, h);
  frames.forEach((f, i) => img.blit(f, i * w, 0));
  return img;
}
function save(img, name) { img.save(path.join(OUT, name + '.png')); }
const E = '................';
const pad = (rows, n = 16) => { const r = [...rows]; while (r.length < n) r.unshift(E); return r; };

// ---------- personagens (3 frames por direção: parado, passo A, passo B) ----------
function char(down, up, side, legsDown, legsSide) {
  const fr = [];
  for (const body of [down, up]) for (const L of legsDown) fr.push(grid([...body, ...L]));
  for (const L of legsSide) fr.push(grid([...side, ...L]));
  return strip(fr);
}
const legsD = (p, f) => [
  [`....${p}${p}${p}..${p}${p}${p}....`, `....${p}${p}${p}..${p}${p}${p}....`, `....${f}${f}${f}..${f}${f}${f}....`],
  [`....${p}${p}${p}..${p}${p}${p}....`, `....${f}${f}${f}..${p}${p}${p}....`, `.........${f}${f}${f}....`],
  [`....${p}${p}${p}..${p}${p}${p}....`, `....${p}${p}${p}..${f}${f}${f}....`, `....${f}${f}${f}.........`],
];
const legsS = (p, f) => [
  [`.....${p}${p}.${p}${p}......`, `.....${p}${p}.${p}${p}......`, `.....${f}${f}.${f}${f}......`],
  [`....${p}${p}...${p}${p}.....`, `...${p}${p}.....${p}${p}....`, `...${f}${f}.....${f}${f}....`],
  [`.....${p}${p}${p}${p}.......`, `......${p}${p}........`, `......${f}${f}........`],
];

// Robert Neville — loiro, olhos azuis (5), camisa azul
const nevDown = [
  E, '.....hhhhhh.....', '....hhhhhhhh....', '....hssssssh....', '....s5ssss5s....',
  '....ssssssss....', '.....dssssd.....', '......dddd......', '....bbbbbbbb....',
  '...bbbbbbbbbb...', '...sbBbbbbBbs...', '...sbbbbbbbbs...', '....pppppppp....'];
const nevUp = [
  E, '.....hhhhhh.....', '....hhhhhhhh....', '....hhhhhhhh....', '....hhhhhhhh....',
  '....HhhhhhhH....', '.....ssssss.....', '......ssss......', '....BbbbbbbB....',
  '...bbbbbbbbbb...', '...sbbbbbbbbs...', '...sbbbbbbbbs...', '....pppppppp....'];
const nevSide = [
  E, '.....hhhhh......', '....hhhhhhh.....', '....hhhhssss....', '....hhhsss5S....',
  '....hhssssss....', '.....hsssddd....', '......sdddd.....', '.....bbbbbb.....',
  '....bbbbbbbb....', '....bbbsbbbb....', '....bbbsbbbb....', '.....pppppp.....'];
save(char(nevDown, nevUp, nevSide, legsD('p', 'o'), legsS('p', 'o')), 'neville');

// Vampiro comum
const vDown = [
  E, '.....nnnnnn.....', '....nnnnnnnn....', '....nvvvvvvn....', '....vevvvvev....',
  '....vvvvvvvv....', '....vVmwwmVv....', '.....vVmmVv.....', '....gggggggg....',
  '..vvgGggggGgvv..', '.vv.ggggGggg.vv.', '....gGgggggg....', '....jjjjjjjj....'];
const vUp = [
  E, '.....nnnnnn.....', '....nnnnnnnn....', '....nnnnnnnn....', '....nnnnnnnn....',
  '....vnnnnnnv....', '.....vvvvvv.....', '......vvvv......', '....gggggggg....',
  '..vvgggGggggvv..', '.vv.ggggggGg.vv.', '....ggGggggg....', '....jjjjjjjj....'];
const vSide = [
  E, '.....nnnnn......', '....nnnnnnn.....', '....nnnnvvvv....', '....nnnvvvev....',
  '....nnvvvvvv....', '.....nvvVmwm....', '......vVmm......', '.....gggggg.....',
  '....ggggvvvvvv..', '....gGggggg.....', '....ggGgggg.....', '.....jjjjjj.....'];
save(char(vDown, vUp, vSide, legsD('j', 'v'), legsS('j', 'v')), 'vampire');

// Vampira (cabelos longos, vestido)
const fDown = [
  E, '.....nnnnnn.....', '....nnnnnnnn....', '...nnvvvvvvnn...', '...nvevvvvevn...',
  '...nvvvvvvvvn...', '...nvVmwwmVvn...', '...nnvVmmVvnn...', '...n.qqqqqq.n...',
  '..vvqqQqqQqqvv..', '.vv.qqqqqqqq.vv.', '....qqqQqqqq....', '...qqqqqqqqqq...'];
const fUp = [
  E, '.....nnnnnn.....', '....nnnnnnnn....', '...nnnnnnnnnn...', '...nnnnnnnnnn...',
  '...nnnnnnnnnn...', '...nnnnnnnnnn...', '...nnnnnnnnnn...', '...nnqqqqqqnn...',
  '..vvqqqqQqqqvv..', '.vv.qqQqqqqq.vv.', '....qqqqqqQq....', '...qqqqqqqqqq...'];
const fSide = [
  E, '.....nnnnn......', '....nnnnnnn.....', '...nnnnnvvvv....', '...nnnnvvvev....',
  '...nnnvvvvvv....', '...nnnnvVmwm....', '...nnnnvVmm.....', '...nnqqqqqq.....',
  '....qqqqvvvvvv..', '....qQqqqqq.....', '....qqqQqqq.....', '....qqqqqqqq....'];
const legsF = [
  ['...qqqqqqqqqq...', '....vv....vv....', '....vv....vv....'],
  ['...qqqqqqqqqq...', '....vv.....vv...', '...vv......vv...'],
  ['...qqqqqqqqqq...', '.....vv..vv.....', '.....vv..vv.....'],
];
const legsFS = [
  ['....qqqqqqqq....', '.....vv.vv......', '.....vv.vv......'],
  ['....qqqqqqqq....', '....vv...vv.....', '...vv.....vv....'],
  ['....qqqqqqqq....', '......vvvv......', '......vv........'],
];
save(char(fDown, fUp, fSide, legsF, legsFS), 'vampire_f');

// Ben Cortman — corpulento, cabelo preto, barba e bigode ("Oliver Hardy maligno")
const cDown = [
  E, '....nnnnnnnn....', '...nnnnnnnnnn...', '...nvvvvvvvvn...', '...vvevvvvevv...',
  '...vvvvvvvvvv...', '...vnnnnnnnnv...', '...nnnmwwmnnn...', '..yyynnnnnnyyy..',
  '.vyyyyYyyYyyyyv.', 'vv.yyyyyyyyyy.vv', '...yyyyYyyyyy...', '...jjjjjjjjjj...'];
const cUp = [
  E, '....nnnnnnnn....', '...nnnnnnnnnn...', '...nnnnnnnnnn...', '...nnnnnnnnnn...',
  '...nnnnnnnnnn...', '...vnnnnnnnnv...', '....vvvvvvvv....', '..yyyyyyyyyyyy..',
  '.vyyyyyYyyyyyyv.', 'vv.yyyyyyyYyy.vv', '...yyYyyyyyyy...', '...jjjjjjjjjj...'];
const cSide = [
  E, '....nnnnnnn.....', '...nnnnnnnnn....', '...nnnnnvvvvv...', '...nnnnvvvvev...',
  '...nnnvvvvvvv...', '...nnnvnnnnnn...', '....nnnnmwwn....', '...yyyyyyyyy....',
  '..yyyyyyvvvvvvv.', '..yyyYyyyyyy....', '..yyyyyyYyyy....', '...jjjjjjjjj....'];
const legsC = [
  ['...jjjj..jjjj...', '...jjjj..jjjj...', '...nnnn..nnnn...'],
  ['...jjjj..jjjj...', '...nnnn..jjjj...', '.........nnnn...'],
  ['...jjjj..jjjj...', '...jjjj..nnnn...', '...nnnn.........'],
];
const legsCS = [
  ['....jjj.jjj.....', '....jjj.jjj.....', '....nnn.nnn.....'],
  ['...jjj...jjj....', '..jjj.....jjj...', '..nnn.....nnn...'],
  ['....jjjjjjj.....', '.....jjjj.......', '.....nnnn.......'],
];
save(char(cDown, cUp, cSide, legsC, legsCS), 'cortman');

// Homem de preto da nova sociedade (lança)
const zDown = [
  E, '.....zzzzzz...x.', '....zzzzzzzz..x.', '....zssssssz..c.', '....skssssks..c.',
  '....ssssssss..c.', '.....sSSSSs...c.', '......ssss....c.', '....zzzzzzzz..c.',
  '...zzzzZzzzzzsc.', '...szzzzzzzz..c.', '...szzzzZzzz..c.', '....zzzzzzzz..c.'];
const zUp = [
  E, '.....zzzzzz...x.', '....zzzzzzzz..x.', '....zzzzzzzz..c.', '....zzzzzzzz..c.',
  '....zzzzzzzz..c.', '.....ssssss...c.', '......ssss....c.', '....zzzzzzzz..c.',
  '...zzzzzzzZzzsc.', '...szzzZzzzz..c.', '...szzzzzzzz..c.', '....zzzzzzzz..c.'];
const zSide = [
  E, '.....zzzzz......', '....zzzzzzz.....', '....zzzzssss....', '....zzzsssks....',
  '....zzssssss....', '.....zsssSS.....', '......ssss......', '.....zzzzzz.....',
  '....zzzzsssxxccc', '....zZzzzzz.....', '....zzzZzzz.....', '.....zzzzzz.....'];
save(char(zDown, zUp, zSide, legsD('z', 'k'), legsS('z', 'k')), 'society');

// Ruth — ruiva, vestido branco sujo, cruz de ouro (T)
const rDown = [
  E, '.....aaaaaa.....', '....aaaaaaaa....', '...aassssssaa...', '...askssssksa...',
  '...assssssssa...', '...aasssSssaa...', '...aa.ssss.aa...', '...aallTllllaa..',
  '...llllllllll...', '...sllllLllls...', '...slLlllllls...', '...llllllllll...'];
const rUp = [
  E, '.....aaaaaa.....', '....aaaaaaaa....', '...aaaaaaaaaa...', '...aaaaaaaaaa...',
  '...aaaaaaaaaa...', '...aaaaaaaaaa...', '...aaaaaaaaaa...', '...aallllllaa...',
  '...llllllllll...', '...slllllLlls...', '...sllLlllll s..', '...llllllllll...'];
const rSide = [
  E, '.....aaaaa......', '....aaaaaaa.....', '...aaaaassss....', '...aaaasssks....',
  '...aaassssss....', '...aaaasssS.....', '...aaaa.ss......', '...aaallTll.....',
  '....llllllll....', '....lllsLlll....', '....lLlslll.....', '....llllllll....'];
const legsR = [
  ['...llllllllll...', '....ss....ss....', '....oo....oo....'],
  ['...llllllllll...', '....ss.....ss...', '...oo......oo...'],
  ['...llllllllll...', '.....ss..ss.....', '.....oo..oo.....'],
];
const legsRS = [
  ['....llllllll....', '.....ss.ss......', '.....oo.oo......'],
  ['....llllllll....', '....ss...ss.....', '...oo.....oo....'],
  ['....llllllll....', '......ssss......', '......oo........'],
];
save(char(rDown, rUp, rSide, legsR, legsRS), 'ruth');

// Cachorro vira-lata marrom e branco, orelha caída (vista lateral, 3 frames + doente)
const dogBase = [
  E, E, E, E, E, E,
  '...........rr...', '..........rRrr..', '..R.......rrkrw.', '...R.....rrrrrrk',
  '...rrrrrrrwwrr..', '...rrrwwwwwrr...', '...rwwwrrrwrr...'];
const dogLegs = [
  ['...r.r...r.r....', '...r.r...r.r....', '...k.k...k.k....'],
  ['....rr..rr......', '...r..r.r..r....', '..k...kk...k....'],
  ['...rr....rr.....', '...rr....rr.....', '...kk....kk.....'],
];
const dogFrames = dogLegs.map((L) => grid([...dogBase, ...L]));
const sick = grid([E, E, E, E, E, E, E, E, E,
  '................', '..........rRrr..', '...rrrrrrrrrkrk.', '..RrrwwwwwrrrrM.',
  '...rwwwrrrwrrrr.', '...k.k...k.k....', E]);
save(strip([...dogFrames, sick]), 'dog');

// Vampiros dormindo (deitados) — homem e mulher; e um cadáver com estaca
const sleeper1 = grid([E, E, E, E, E, E,
  '.nn.............', 'nvvv.ggggggg....', 'nvkvvgGgggggjjjv', 'nvvvvggggGggjjjv', '.vv..ggggggg....', E, E, E, E, E]);
const sleeper2 = grid([E, E, E, E, E, E,
  'nnnn............', 'nvvvnqqqqqqq....', 'nvkvvqQqqqqqqvvv', 'nvvvvqqqqQqqqvvv', 'nnnn.qqqqqqq....', E, E, E, E, E]);
const staked = grid([E, E, E, E, '.........x......', '.........c......',
  '.nn......c......', 'nvvv.gggggggM...', 'nvkvvgGgcgggjjjv', 'nvvvvggggGggjjjv', '.vv..ggMgggg....', '.....MM.........', E, E, E, E]);
const ash = grid([E, E, E, E, E, E, E, E,
  '................', '.....gYg.Y......', '...gYgYgYgYg....', '..YgGgYgGgYgY...', '...gYgGgYgY.....', E, E, E]);
save(strip([sleeper1, sleeper2, staked, ash]), 'sleepers');

// ---------- itens ----------
const items = {
  stake: ['..............x.', '.............cx.', '............ccC.', '...........ccC..', '..........ccC...', '.........ccC....',
    '........ccC.....', '.......ccC......', '......ccC.......', '.....ccC........', '....ccC.........', '...ccC..........', '..CCC...........', '..CC............', E, E],
  garlic: [E, E, '.......tt.......', '.......t........', '......wWw.......', '.....wwWww......', '....wwwWwww.....', '...wwWwwwWww....',
    '...wwWwwwWww....', '...wwWwwwWWw....', '...WwWwwwWwW....', '....WWwwwWW.....', '.....WWWWW......', '......t.t.......', E, E],
  wood: [E, E, E, E, E, '.cccccccccccccc.', '.cCccccccCccccc.', '.CCCCCCCCCCCCCC.', '.cccccccccccccc.', '.ccccCcccccccCc.', '.CCCCCCCCCCCCCC.',
    '.cccccccccccccc.', '.cccCccccccCccc.', '.CCCCCCCCCCCCCC.', E, E],
  fuel: [E, E, '..........kk....', '.....uuuuukk....', '....uuuuuuuu....', '....uUuuuuUu....', '....uuUuuUuu....', '....uuuUUuuu....',
    '....uuuUUuuu....', '....uuUuuUuu....', '....uUuuuuUu....', '....uuuuuuuu....', '....UUUUUUUU....', E, E, E],
  food: [E, E, E, E, '.....iiiiii.....', '....iIIIIIIi....', '....uuuuuuuu....', '....uwwuuuuu....', '....uwwuuuuu....', '....uuuuuuuu....',
    '....uuuuuuuu....', '....iIIIIIIi....', '.....iiiiii.....', E, E, E],
  blood: [E, E, '......kkkk......', '......iiii......', '......i..i......', '......i..i......', '......i..i......', '......ieei......',
    '......iMei......', '......iMei......', '......iMMi......', '......iMei......', '.......ii.......', E, E, E],
  whiskey: [E, '.......kk.......', '.......OO.......', '.......OO.......', '......OOOO......', '.....OOOOOO.....', '.....OyyyyO.....', '.....OykkyO.....',
    '.....OyyyyO.....', '.....OOOOOO.....', '.....OOOOOO.....', '.....OOOOOO.....', '......OOOO......', E, E, E],
  strand: [E, E, 'tttttttttttttttt', '.ww..ww..ww..ww.', '.wW..wW..wW..wW.', '.WW..WW..WW..WW.', '..t...t...t...t.', E, E, E, E, E, E, E, E, E],
  record: [E, E, E, '.....kkkkkk.....', '....kkgkkkkk....', '...kkkkkkkkkk...', '...kkkkuukkkk...', '...kkkuwwukkk...', '...kkkuwwukkk...',
    '...kkkkuukkkk...', '...kkkkkkkgkk...', '....kkkkkkkk....', '.....kkkkkk.....', E, E, E],
  heart: [E, E, '...uuu...uuu....', '..uuuuu.uuuuu...', '.uuwuuuuuuuuuu..', '.uwuuuuuuuuuuu..', '.uuuuuuuuuuuuu..', '..uuuuuuuuuuu...',
    '...uuuuuuuuu....', '....uuuuuuu.....', '.....uuuuu......', '......uuu.......', '.......u........', E, E, E],
  brain: [E, E, E, '....77777.......', '...7787777777...', '..778777877777..', '..777787778777..', '..787777787787..', '..778778777777..',
    '...7777877777...', '....777777777...', '.......88.......', '.......88.......', E, E, E],
  sun: [E, '.......f........', '..f....f....f...', '...f..fff..f....', '.....fffff......', '....fffffff.....', '.ffffffffffff...',
    '....fffffff.....', '.....fffff......', '...f..fff..f....', '..f....f....f...', '.......f........', E, E, E, E],
  moon: [E, E, '.....NNNN.......', '...NNNN.........', '..NNNN..........', '..NNN...........', '.NNNN...........', '.NNNN...........',
    '.NNNN...........', '..NNNN.......N..', '..NNNNN....NNN..', '...NNNNNNNNNN...', '.....NNNNNN.....', E, E, E],
  letter: [E, E, E, '..llllllllllll..', '..lLllllllllLl..', '..llLllllllLll..', '..lllLllllLlll..', '..llllLllLllll..', '..lllllLLlllll..',
    '..llllllllllll..', '..llllllllllll..', '..llllllllllll..', '..LLLLLLLLLLLL..', E, E, E],
  pills: [E, E, E, E, '.....LLLLLL.....', '....LllllllL....', '....l9l9l9ll....', '....llllllll....', '....l9l9l9ll....', '....llllllll....', '....LLLLLLLL....', E, E, E, E, E],
  pistol: [E, E, E, E, '...iiiiiiiiiii..', '..iIIIIIIIIIIIi.', '..ikkkkkkkkkkki.', '..iiiIIIIIIII...', '..iii.iI........', '..iii...........', '..iii...........', '..ii............', E, E, E, E],
};
const itemOrder = Object.keys(items);
save(strip(itemOrder.map((k) => grid(items[k]))), 'items');
fs.writeFileSync(path.join(OUT, 'items_order.txt'), itemOrder.join('\n'));

// ---------- mobília (16x16) ----------
const furn = {
  microscope: ['......kk........', '......kIk.......', '.......Ik.......', '.......Iik......', '......IIii......', '......kIIi......', '.....kkkkkk.ie..',
    'cccccccccccccccc', 'cCCCCCCCCCCCCCCc', 'cccccccccccccccc', 'C..............C', 'C..............C', 'C..............C', 'C..............C', E, E],
  workbench: [E, E, E, E, '..kk......ii....', '..kkkk...iIIi...', '.kIIIk...iIIi...', '.kkkkk..xxxxxx..', 'cccccccccccccccc', 'cCCCCCCCCCCCCCCc',
    'cccccccccccccccc', 'C.cc.cc........C', 'C.cc.cc........C', 'C..............C', 'C..............C', E],
  generator: [E, E, E, '...iiiiiiiiii...', '..iEEEEEEEEEEi..', '..iEFFFFFFFFEi..', '..iEFkkkkkkFEi..', '..iEFkiiiikFEi..', '..iEFkkkkkkFEi..',
    '..iEFFFFFFFFEi..', '..iEEEEuuEEEEi..', '..iEEEEEEEEEEi..', '..iiiiiiiiiiii..', '..kk........kk..', E, E],
  phonograph: ['.........TTTT...', '........TTTTTT..', '........TKKKKT..', '.........TKKT...', '..........TK....', '..........T.....', '..cccccccccccc..',
    '..cCkkkkkkkkCc..', '..cCkggkkkkkCc..', '..cCkkkkkkkkCc..', '..cccccccccccc..', '..CCCCCCCCCCCC..', '..C..........C..', '..C..........C..', E, E],
  bed: ['.cccccccccccccc.', '.cwwwwwwwwwwwwc.', '.cwwwwwwwwwwwwc.', '.cbbbbbbbbbbbbc.', '.cbbBbbbbbbBbbc.', '.cbbbbbbbbbbbbc.', '.cbbbbBbbBbbbbc.',
    '.cbbbbbbbbbbbbc.', '.cbbBbbbbbbBbbc.', '.cbbbbbbbbbbbbc.', '.cbbbbBbbBbbbbc.', '.cbbbbbbbbbbbbc.', '.cbbBbbbbbbBbbc.', '.cbbbbbbbbbbbbc.', '.cccccccccccccc.', E],
  shelf: ['CCCCCCCCCCCCCCCC', 'Cc.uu.ii.ww.OOcC', 'Cc.uu.ii.ww.OOcC', 'CCCCCCCCCCCCCCCC', 'Cc.ii.uu.OO.wwcC', 'Cc.ii.uu.OO.wwcC', 'CCCCCCCCCCCCCCCC',
    'C..............C', E, E, E, E, E, E, E, E],
  shelf_empty: ['CCCCCCCCCCCCCCCC', 'Cc............cC', 'Cc............cC', 'CCCCCCCCCCCCCCCC', 'Cc............cC', 'Cc............cC', 'CCCCCCCCCCCCCCCC',
    'C..............C', E, E, E, E, E, E, E, E],
  fridge: ['.wwwwwwwwwwwwww.', '.wWWWWWWWWWWWWw.', '.wwwwwwwwwwwwww.', '.wwwwwwwwwwwwkw.', '.wwwwwwwwwwwwkw.', '.WWWWWWWWWWWWWW.', '.wwwwwwwwwwwwww.',
    '.wwwwwwwwwwwwkw.', '.wwwwwwwwwwwwkw.', '.wwwwwwwwwwwwww.', '.wwwwwwwwwwwwww.', '.WWWWWWWWWWWWWW.', '.k............k.', E, E, E],
  armchair: [E, E, E, '...1111111111...', '..122222222221..', '..122222222221..', '..121111111121..', '..121222222121..', '..121222222121..',
    '..121222222121..', '..111111111111..', '..k..........k..', E, E, E, E],
  bar: ['CCCCCCCCCCCCCCCC', 'COkOkOkuOkOkOkOC', 'COOOOOOuOOOOOOOC', 'CCCCCCCCCCCCCCCC', 'cccccccccccccccc', 'cCCCCCCCCCCCCCCc', 'cccccccccccccccc',
    'C..............C', E, E, E, E, E, E, E, E],
  bowl: [E, E, E, E, E, E, E, E, E, E, '.....uuuuuu.....', '....uiiiiiiu....', '....uuuuuuuu....', '.....uuuuuu.....', E, E],
  bowl_full: [E, E, E, E, E, E, E, E, E, E, '.....uuuuuu.....', '....urrMrrru....', '....uuuuuuuu....', '.....uuuuuu.....', E, E],
  crate: [E, E, '..CCCCCCCCCCCC..', '..CccccccccccC..', '..CcCccccccCcC..', '..CccCccccCccC..', '..CcccCccCcccC..', '..CccccCCccccC..',
    '..CcccCccCcccC..', '..CccCccccCccC..', '..CcCccccccCcC..', '..CccccccccccC..', '..CCCCCCCCCCCC..', E, E, E],
  woodpile: [E, E, E, E, E, '..xCx.xCx.xCx...', '..CcC.CcC.CcC...', '..xCx.xCx.xCx...', '.xCx.xCx.xCx.xCx', '.CcC.CcC.CcC.CcC', '.xCx.xCx.xCx.xCx',
    'xCx.xCx.xCx.xCx.', 'CcC.CcC.CcC.CcC.', 'xCx.xCx.xCx.xCx.', E, E],
  coffin: [E, '.....RRRRRR.....', '....RrrrrrrR....', '...RrrrrrrrrR...', '...RrrrTTrrrR...', '...RrrTTTTrrR...', '...RrrrTTrrrR...', '...RrrrTTrrrR...',
    '...RrrrrrrrrR...', '....RrrrrrrR....', '....RrrrrrrR....', '.....RrrrrR.....', '.....RRRRRR.....', E, E, E],
  barrel: [E, E, '....IIIIIIII....', '...IuuuuuuuuI...', '...iiiiiiiiii...', '...uuuuuuuuuu...', '...uUuuuuuuUu...', '...iiiiiiiiii...',
    '...uuuuuuuuuu...', '...uUuuuuuuUu...', '...iiiiiiiiii...', '...IuuuuuuuuI...', '....IIIIIIII....', E, E, E],
  trash: [E, E, E, '.....iiiiii.....', '....IIIIIIII....', '....iIiIiIii....', '....iIiIiIii....', '....iIiIiIii....', '....iIiIiIii....', '....iIiIiIii....',
    '....IIIIIIII....', E, E, E, E, E],
};
const furnOrder = Object.keys(furn);
save(strip(furnOrder.map((k) => grid(furn[k]))), 'furniture');
fs.writeFileSync(path.join(OUT, 'furniture_order.txt'), furnOrder.join('\n'));

// ---------- janelas / porta com tábuas (estados 0..3) ----------
function windowState(n, door = false) {
  const img = new Img(16, 16);
  const frame = hex('#3a2a1c'), dark = hex('#0d0d10'), glass = hex('#6f8698');
  img.rect(0, 0, 16, 16, frame);
  img.rect(2, 2, 12, 12, dark);
  if (!door) { [[3, 3], [4, 3], [3, 4], [12, 11], [11, 12], [12, 12], [10, 3], [11, 3]].forEach(([x, y]) => img.set(x, y, glass)); }
  if (door && n > 0) { img.rect(2, 2, 12, 12, hex('#6e4a24')); for (let y = 2; y < 14; y++) img.set(8, y, hex('#4e3218')); img.set(11, 8, hex('#c9a227')); }
  const bands = door ? [[1, 4], [6, 4], [11, 4]] : [[2, 3], [7, 3], [11, 3]];
  const count = door ? Math.max(0, n - 1) : n;
  for (let b = 0; b < count; b++) {
    const [y0, h] = bands[b];
    const tilt = b % 2 === 0 ? 1 : -1;
    for (let x = 0; x < 16; x++) {
      const off = Math.round((x - 8) * 0.12 * tilt);
      for (let j = 0; j < h; j++) img.set(x, y0 + j + off, hex(j === h - 1 ? '#6e4a24' : '#b58450'));
    }
    img.set(1, y0 + 1 - Math.round(0.96 * tilt), hex('#d0d0d0'));
    img.set(14, y0 + 1 + Math.round(0.72 * tilt), hex('#d0d0d0'));
  }
  return img;
}
save(strip([0, 1, 2, 3].map((n) => windowState(n))), 'window');
save(strip([0, 1, 2, 3, 4].map((n) => windowState(n, true))), 'door');

// ---------- tiles do chão (procedurais, desenhados por código) ----------
let seed = 1337;
const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const jitter = (c, amt) => c.map((v, i) => (i < 3 ? Math.max(0, Math.min(255, v + (rnd() - 0.5) * amt)) : v));
function tile(base, amt, fn) {
  const img = new Img(16, 16);
  for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) img.set(x, y, jitter(hex(base), amt));
  if (fn) fn(img);
  return img;
}
const tiles = {};
tiles.grass1 = tile('#4a5a2e', 14, (im) => { for (let i = 0; i < 10; i++) im.set(rnd() * 16, rnd() * 16, hex('#5d6e38')); for (let i = 0; i < 5; i++) im.set(rnd() * 16, rnd() * 16, hex('#3a4824')); });
tiles.grass2 = tile('#55572f', 14, (im) => { for (let i = 0; i < 12; i++) im.set(rnd() * 16, rnd() * 16, hex('#6f6a3a')); });
tiles.grass3 = tile('#4a5a2e', 14, (im) => { for (let i = 0; i < 4; i++) { const x = 2 + rnd() * 12, y = 2 + rnd() * 12; im.set(x, y, hex('#d8d0b0')); im.set(x + 1, y, hex('#a8a080')); } });
tiles.dirt = tile('#6b5435', 16, (im) => { for (let i = 0; i < 6; i++) im.set(rnd() * 16, rnd() * 16, hex('#4d3c26')); });
tiles.road = tile('#38383c', 10, (im) => { for (let i = 0; i < 6; i++) im.set(rnd() * 16, rnd() * 16, hex('#2a2a2e')); });
tiles.road_crack = tile('#38383c', 10, (im) => { let x = 3, y = 2; for (let i = 0; i < 12; i++) { im.set(x, y, hex('#1c1c1f')); x += rnd() > 0.5 ? 1 : 0; y += 1; } });
tiles.road_line_h = tile('#38383c', 10, (im) => { im.rect(2, 7, 8, 2, hex('#b8a040')); });
tiles.road_line_v = tile('#38383c', 10, (im) => { im.rect(7, 2, 2, 8, hex('#b8a040')); });
tiles.sidewalk = tile('#85827a', 8, (im) => { for (let i = 0; i < 16; i++) { im.set(i, 15, hex('#64615a')); im.set(15, i, hex('#64615a')); } });
tiles.floor_wood = tile('#76532f', 8, (im) => { for (let x = 0; x < 16; x++) { im.set(x, 3, hex('#5a3c20')); im.set(x, 7, hex('#5a3c20')); im.set(x, 11, hex('#5a3c20')); im.set(x, 15, hex('#5a3c20')); } im.set(5, 1, hex('#5a3c20')); im.set(12, 5, hex('#5a3c20')); im.set(3, 9, hex('#5a3c20')); im.set(10, 13, hex('#5a3c20')); });
tiles.floor_tile = tile('#a9a493', 6, (im) => { for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) if (((x >> 3) + (y >> 3)) % 2) im.set(x, y, jitter(hex('#7f7a6b'), 6)); });
tiles.floor_dirty = tile('#6a604e', 12, (im) => { for (let i = 0; i < 8; i++) im.set(rnd() * 16, rnd() * 16, hex('#4a4234')); });
tiles.wall = tile('#4a3c36', 6, (im) => { im.rect(0, 0, 16, 2, hex('#6a5a52')); for (let x = 0; x < 16; x += 4) im.set(x, 6, hex('#332824')); for (let x = 2; x < 16; x += 4) im.set(x, 11, hex('#332824')); for (let x = 0; x < 16; x++) { im.set(x, 8, hex('#3a2e2a')); im.set(x, 13, hex('#3a2e2a')); } });
tiles.wall_neville = tile('#5b5f6a', 6, (im) => { im.rect(0, 0, 16, 2, hex('#7d828e')); for (let x = 0; x < 16; x++) { im.set(x, 8, hex('#454852')); im.set(x, 13, hex('#454852')); } for (let x = 0; x < 16; x += 4) im.set(x, 6, hex('#454852')); });
tiles.wall_burnt = tile('#2a2522', 10, (im) => { im.rect(0, 0, 16, 2, hex('#3a3430')); for (let i = 0; i < 6; i++) im.set(rnd() * 16, rnd() * 16, hex('#151210')); });
tiles.garlic_patch = tile('#5a4630', 12, (im) => { for (let y = 2; y < 16; y += 5) for (let x = 2; x < 16; x += 5) { im.set(x, y, hex('#e8e4d4')); im.set(x + 1, y, hex('#c8c0a8')); im.set(x, y - 1, hex('#6a8a3a')); im.set(x + 1, y - 2, hex('#6a8a3a')); } });
tiles.ash_pit = tile('#3a3430', 22, (im) => { for (let i = 0; i < 10; i++) im.set(rnd() * 16, rnd() * 16, hex('#ff7a2a')); for (let i = 0; i < 10; i++) im.set(rnd() * 16, rnd() * 16, hex('#1a1614')); });
tiles.blood = new Img(16, 16); { const im = tiles.blood; for (let i = 0; i < 26; i++) { const a = rnd() * 6.28, r = rnd() * 5; im.set(8 + Math.cos(a) * r, 8 + Math.sin(a) * r, hex('#5a0a0a', 200)); } }
tiles.grave = tile('#4a5a2e', 14, (im) => { im.rect(5, 2, 6, 8, hex('#8a8a90')); im.rect(6, 1, 4, 1, hex('#8a8a90')); im.rect(5, 9, 6, 1, hex('#5a5a60')); im.rect(7, 4, 2, 4, hex('#5a5a60')); im.rect(6, 5, 4, 1, hex('#5a5a60')); im.rect(4, 11, 8, 4, hex('#5a4630')); });
tiles.marble = tile('#c8c4bc', 8, (im) => { for (let i = 0; i < 5; i++) im.set(rnd() * 16, rnd() * 16, hex('#9a968e')); });
const tileOrder = Object.keys(tiles);
save(strip(tileOrder.map((k) => tiles[k])), 'tiles');
fs.writeFileSync(path.join(OUT, 'tiles_order.txt'), tileOrder.join('\n'));

// ---------- objetos grandes: árvores, carros ----------
function tree(dead) {
  const img = new Img(32, 32);
  if (dead) {
    const br = hex('#3a2c22');
    img.rect(14, 16, 4, 14, br);
    const lines = [[16, 18, 6, 6], [16, 16, 26, 6], [16, 20, 4, 14], [16, 22, 28, 12], [16, 14, 12, 2], [16, 14, 20, 3]];
    for (const [x0, y0, x1, y1] of lines) { for (let t = 0; t <= 1; t += 0.04) img.set(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, br); }
    img.rect(12, 29, 8, 2, hex('#1a1410', 120));
    return img;
  }
  img.rect(14, 22, 4, 8, hex('#4a3422'));
  for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) {
    const blobs = [[16, 12, 10], [10, 15, 7], [22, 15, 7], [16, 7, 7]];
    let inside = false, edge = 99;
    for (const [cx, cy, r] of blobs) { const d = Math.hypot(x - cx, y - cy); if (d < r) inside = true; edge = Math.min(edge, r - d); }
    if (inside) {
      let c = hex('#2f4a26');
      if (edge < 1.2) c = hex('#1e3018');
      else if ((x + y * 3) % 7 === 0 || (y < 12 && x < 18 && rnd() > 0.8)) c = hex('#4a6a34');
      img.set(x, y, jitter(c, 10));
    }
  }
  return img;
}
save(strip([tree(false), tree(true)], 32, 32), 'trees');

function car(body, dark, wreck) {
  const img = new Img(32, 16);
  img.rect(4, 1, 5, 2, hex('#111')); img.rect(23, 1, 5, 2, hex('#111')); img.rect(4, 13, 5, 2, hex('#111')); img.rect(23, 13, 5, 2, hex('#111'));
  img.rect(2, 3, 28, 10, hex(body));
  img.rect(2, 3, 28, 1, hex(dark)); img.rect(2, 12, 28, 1, hex(dark));
  img.rect(10, 4, 4, 8, hex('#2a3a48')); img.rect(21, 4, 3, 8, hex('#2a3a48'));
  img.rect(14, 4, 7, 8, hex(dark));
  img.set(2, 4, hex('#fff2a0')); img.set(2, 11, hex('#fff2a0')); img.set(29, 4, hex('#a01010')); img.set(29, 11, hex('#a01010'));
  if (wreck) for (let i = 0; i < 40; i++) img.set(2 + rnd() * 28, 3 + rnd() * 10, jitter(hex('#5a3a22'), 30));
  return img;
}
save(strip([car('#7a2a22', '#4e1a14', false), car('#3a5a6a', '#243a44', false), car('#8a8060', '#5a5440', true), car('#2a2a2a', '#111111', false)], 32, 16), 'cars');

// ---------- luz (textura radial) ----------
const light = new Img(128, 128);
for (let y = 0; y < 128; y++) for (let x = 0; x < 128; x++) {
  const d = Math.hypot(x - 64, y - 64) / 64;
  const a = Math.max(0, 1 - d);
  light.set(x, y, [255, 255, 255, Math.round(255 * Math.pow(a, 1.6))]);
}
save(light, 'light');

// ---------- ícone e logo pequeno ----------
const icon = new Img(64, 64);
icon.rect(0, 0, 64, 64, hex('#120a0a'));
for (let y = 0; y < 64; y++) for (let x = 0; x < 64; x++) { const d = Math.hypot(x - 32, y - 26); if (d < 18) icon.set(x, y, hex('#b0201a')); }
const nevBig = grid([...nevDown, ...legsD('p', 'o')[0]]);
for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) { const p = nevBig.get(x, y); if (p[3]) icon.rect(16 + x * 2, 24 + y * 2, 2, 2, [10, 10, 10, 255]); }
save(icon, 'icon');

console.log('Sprites gerados em', OUT);
