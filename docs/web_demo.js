// Abas interativas das 7 mecânicas
const MECH_DATA = [
  {
    title: '1. Ciclo Dia & Noite (e Dias Nublados)',
    what: 'O tempo avança entre 06:00 e 18:00 (Dia) e 18:00–06:00 (Noite). Em dias nublados, o céu cinza engana a percepção do pôr do sol.',
    steps: [
      'Manhã (06:00): Vampiros ao ar livre queimam no sol e viram pó.',
      'Exploração Diurna: Busque suprimentos na Casa de Cortman, Sears e Cripta.',
      'Alerta (16:30): O sino avisa — volte para casa antes de escurecer!',
      'Noite (18:00): Ben Cortman lidera o cerco até o amanhecer ou você dormir após as 20:30.'
    ],
    book: 'Livro (P6 e P33): Neville teme dias nublados e quase morre quando seu relógio de pulso para.'
  },
  {
    title: '2. Fortificação da Casa (Tábuas, Alho e Gerador)',
    what: 'A casa na Cimarron Street tem 5 janelas e 1 porta principal, além de um gerador na garagem.',
    steps: [
      'Aproxime-se de qualquer janela/porta e aperte [E] para pregar tábuas (1 Madeira).',
      'Com tábuas intactas, aperte [E] novamente para pendurar um colar de alho.',
      'Vampiros recuam diante do alho e atacam aberturas desprotegidas atirando pedras.',
      'Abasteça o gerador na garagem com Gasolina para manter a luz da casa e o poste acesos.'
    ],
    book: 'Livro (Cap. 1 e 5): 25 colares de alho da estufa, tábuas nas janelas e gerador constante.'
  },
  {
    title: '3. Caçada Diurna & Furtividade',
    what: 'De dia, os vampiros dormem em coma dentro de construções escuras (Casa de Cortman e Sears).',
    steps: [
      'Segure [C] ou [Ctrl] para caminhar em passo furtivo dentro das casas.',
      'Elimine vampiros adormecidos silenciosamente com 1 golpe de Estaca.',
      'Se correr [Shift] ou atirar perto deles, o ruído os acorda em fúria!',
      'Colete Amostras de Sangue dos inimigos derrotados para estudar no laboratório.'
    ],
    book: 'Livro (Cap. 2): Caçada de casa em casa com o saco de estacas e dilemas morais.'
  },
  {
    title: '4. Pesquisa Científica no Microscópio',
    what: 'Investigue as amostras de sangue no laboratório para trocar o medo pela ciência.',
    steps: [
      '1ª Análise [E]: Descobre a teoria dos germes e que balas não matam mortos-vivos.',
      '2ª Análise [E]: Isola o bacilo anaeróbio Vampiris — “Eu te nomeio Vampiris!”',
      'Bônus Tático: Sabendo que a estaca deixa entrar ar, ela passa a eliminar em 1 golpe!',
      'Ato III: Analisar o sangue de Ruth revela a mutação e a Nova Sociedade.'
    ],
    book: 'Livro (Cap. 10, 11 e 17): Da Biblioteca Pública de LA ao microscópio caseiro.'
  },
  {
    title: '5. Combate Assimétrico (Estaca vs. Pistola vs. Sol)',
    what: 'Cada ameaça reage conforme a biologia do romance.',
    steps: [
      'Estaca [1]: Deixa entrar oxigênio no bacilo anaeróbio, pulverizando mortos-vivos.',
      'Pistola [2]: Em mortos-vivos, apenas atordoa e empurra — o bacilo sela ferimentos com cola orgânica!',
      'Contra Vivos: No Ato IV, os Homens de Preto morrem normalmente para tiros.',
      'Luz Solar: Empurrar ou atrair vampiros para o sol durante o dia os destrói instantaneamente.'
    ],
    book: 'Livro (Cap. 4, 8 e 17): Cortman leva tiros e se levanta; a cripta revela o poder do sol.'
  },
  {
    title: '6. Gestão de Sanidade & Vitrola',
    what: 'A solidão prolongada e a escuridão noturna drenam a Sanidade de Neville.',
    steps: [
      'Ficar sem luz ou música à noite reduz gradualmente a Sanidade.',
      'Toque discos de Beethoven/Rachmaninoff na Vitrola [E] para recuperar Sanidade.',
      'O Uísque [4] alivia o medo rapidamente, mas causa leve oscilação na movimentação.',
      'Dormir na cama após as 20:30 recupera Saúde e Sanidade até as 05:30.'
    ],
    book: 'Livro (Cap. 1 e 3): Discos clássicos, tampões de ouvido e o mini-bar contra o desespero.'
  },
  {
    title: '7. Relações e Esperança (O Cachorro & Ruth)',
    what: 'Os encontros externos conduzem os arcos emocionais dos Atos II e III.',
    steps: [
      'Encha a tigela na calçada [E] e aproxime-se devagar [C] para conquistar o cachorro vira-lata.',
      'No Ato II, a perda do cachorro infectado marca o ponto de virada dramático.',
      'No Ato III, encontre Ruth no Bosque ao Sudoeste e traga-a para sua casa.',
      'O teste de sangue no laboratório revela a verdade e desencadeia o cerco final.'
    ],
    book: 'Livro (Cap. 13, 15–19): Sombras de Ândrocles e a espiã da Nova Sociedade.'
  }
];

function renderMechTab(idx) {
  const m = MECH_DATA[idx];
  const el = document.getElementById('mech-content');
  if (!el) return;
  el.innerHTML = `
    <div class="card gold">
      <h3>${m.title}</h3>
      <p style="margin-bottom:0.8rem"><strong>O que é:</strong> ${m.what}</p>
      <ul style="margin-bottom:0.8rem">${m.steps.map(s => `<li>${s}</li>`).join('')}</ul>
      <p style="color:var(--muted);font-size:0.88rem"><strong>Conexão com o livro:</strong> ${m.book}</p>
    </div>
  `;
  document.querySelectorAll('.tab-btn').forEach((b, i) => b.classList.toggle('active', i === idx));
}

document.addEventListener('DOMContentLoaded', () => {
  const tabs = document.getElementById('mech-tabs');
  if (tabs) {
    MECH_DATA.forEach((m, i) => {
      const b = document.createElement('button');
      b.className = 'tab-btn' + (i === 0 ? ' active' : '');
      b.textContent = `${i + 1}. ` + m.title.replace(/^\d+\.\s*/, '').split('(')[0].trim();
      b.onclick = () => renderMechTab(i);
      tabs.appendChild(b);
    });
    renderMechTab(0);
  }
  initWebDemo();
});

// =========================================================================
// PROTÓTIPO WEB JOGÁVEL NA CIMARRON STREET (usando os sprites e áudios do projeto!)
// =========================================================================
function initWebDemo() {
  const canvas = document.getElementById('demo-canvas');
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  ctx.imageSmoothingEnabled = false;

  const imgs = {};
  ['neville', 'cortman', 'vampire', 'tiles', 'window', 'door', 'items', 'furniture'].forEach((n) => {
    const im = new Image();
    im.src = `assets/sprites/${n}.png`;
    imgs[n] = im;
  });

  const sfx = {};
  ['hammer', 'stake', 'gunshot', 'music_chord', 'vamp_die'].forEach((n) => {
    sfx[n] = new Audio(`assets/audio/${n}.wav`);
  });
  const playSfx = (n) => {
    if (!sfx[n]) return;
    const a = sfx[n].cloneNode();
    a.volume = 0.35;
    a.play().catch(() => {});
  };

  let running = false;
  const keys = {};
  const W = 480, H = 270;
  const state = {
    hp: 100, sanity: 90, stakes: 6, wood: 5, garlic: 3, kills: 0,
    hour: 16.8, flashlight: true, msg: 'Proteja a casa antes das 18:00! [E] Tábuas/Vitrola | Clique = Estaca',
    msgTimer: 5,
    player: { x: 240, y: 120, dir: 0, frame: 0, aimX: 1, aimY: 0, cd: 0, dash: 0 },
    boards: [2, 2, 2],
    garlics: [true, false, true],
    enemies: [],
  };

  const openings = [
    { x: 168, y: 158, isDoor: false },
    { x: 240, y: 158, isDoor: true },
    { x: 312, y: 158, isDoor: false },
  ];
  const vitrola = { x: 204, y: 104 };
  const bancada = { x: 164, y: 92 };

  function spawnEnemy(isCortman = false) {
    const side = Math.random() < 0.5 ? 20 : W - 20;
    state.enemies.push({
      x: side, y: 215 + (Math.random() * 26 - 13),
      hp: isCortman ? 3 : 2,
      kind: isCortman ? 'cortman' : 'vampire',
      targetOp: Math.floor(Math.random() * 3),
      bangCd: 1.5,
      say: isCortman ? '— Sai de casa, Neville!' : '',
    });
  }

  window.addEventListener('keydown', (e) => {
    keys[e.code] = true;
    if (running && ['Space', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.code)) {
      e.preventDefault();
    }
    if (!running) return;
    if (e.code === 'KeyF') state.flashlight = !state.flashlight;
    if (e.code === 'Space' && state.player.dash <= 0) state.player.dash = 0.16;
    if (e.code === 'KeyE') handleInteract();
  });
  window.addEventListener('keyup', (e) => { keys[e.code] = false; });

  canvas.addEventListener('mousemove', (e) => {
    const r = canvas.getBoundingClientRect();
    const mx = ((e.clientX - r.left) / r.width) * W;
    const my = ((e.clientY - r.top) / r.height) * H;
    const dx = mx - state.player.x, dy = my - state.player.y;
    const len = Math.hypot(dx, dy) || 1;
    state.player.aimX = dx / len;
    state.player.aimY = dy / len;
  });

  canvas.addEventListener('mousedown', () => {
    if (!running) { running = true; return; }
    if (state.player.cd > 0) return;
    state.player.cd = 0.3;
    playSfx('stake');
    const ax = state.player.x + state.player.aimX * 18;
    const ay = state.player.y + state.player.aimY * 18;
    for (let i = state.enemies.length - 1; i >= 0; i--) {
      const en = state.enemies[i];
      if (Math.hypot(en.x - ax, en.y - ay) < 22) {
        en.hp -= 1;
        en.x += state.player.aimX * 12;
        if (en.hp <= 0) {
          playSfx('vamp_die');
          state.enemies.splice(i, 1);
          state.kills++;
        }
      }
    }
  });

  function handleInteract() {
    const p = state.player;
    if (Math.hypot(p.x - vitrola.x, p.y - vitrola.y) < 26) {
      playSfx('music_chord');
      state.sanity = Math.min(100, state.sanity + 18);
      setMsg('Tocando Beethoven na Vitrola (+Sanidade)');
      return;
    }
    if (Math.hypot(p.x - bancada.x, p.y - bancada.y) < 26) {
      if (state.wood > 0) { state.wood--; state.stakes += 2; playSfx('hammer'); setMsg('Afiou +2 Estacas (-1 Madeira)'); }
      return;
    }
    for (let i = 0; i < openings.length; i++) {
      if (Math.hypot(p.x - openings[i].x, p.y - openings[i].y) < 28) {
        if (state.boards[i] < 3 && state.wood > 0) {
          state.wood--; state.boards[i]++; playSfx('hammer'); setMsg('Pregou tábua na janela/porta!');
        } else if (!state.garlics[i] && state.garlic > 0) {
          state.garlic--; state.garlics[i] = true; setMsg('Pendurou colar de alho!');
        }
        return;
      }
    }
  }
  function setMsg(t) { state.msg = t; state.msgTimer = 3.2; }

  let last = performance.now(), spawnCd = 1.5;
  function loop(now) {
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    if (running) update(dt);
    draw();
    requestAnimationFrame(loop);
  }

  function update(dt) {
    const p = state.player;
    p.cd = Math.max(0, p.cd - dt);
    if (state.msgTimer > 0) state.msgTimer -= dt;

    state.hour += dt * 0.16;
    if (state.hour >= 24) {
      state.hour = 6.2; state.wood += 2; state.garlic += 1;
      state.enemies = [];
      setMsg('Amanheceu! Os vampiros queimaram no sol!');
    }
    const isNight = state.hour >= 18 || state.hour < 6;

    let vx = 0, vy = 0;
    if (keys['KeyW'] || keys['ArrowUp']) vy -= 1;
    if (keys['KeyS'] || keys['ArrowDown']) vy += 1;
    if (keys['KeyA'] || keys['ArrowLeft']) vx -= 1;
    if (keys['KeyD'] || keys['ArrowRight']) vx += 1;
    const len = Math.hypot(vx, vy);
    if (len > 0) {
      vx /= len; vy /= len;
      const spd = p.dash > 0 ? 195 : (keys['ShiftLeft'] ? 115 : 74);
      p.x = Math.max(24, Math.min(W - 24, p.x + vx * spd * dt));
      p.y = Math.max(64, Math.min(H - 22, p.y + vy * spd * dt));
      p.frame = (p.frame + dt * 8) % 2;
      if (Math.abs(vx) > Math.abs(vy)) p.dir = 2;
      else p.dir = vy < 0 ? 1 : 0;
    }
    if (p.dash > 0) p.dash -= dt;

    if (isNight) {
      spawnCd -= dt;
      if (spawnCd <= 0 && state.enemies.length < 6) {
        spawnEnemy(state.enemies.every(e => e.kind !== 'cortman'));
        spawnCd = 3.2;
      }
      state.sanity = Math.max(0, state.sanity - dt * 0.9);
    }

    for (const en of state.enemies) {
      const inHouse = p.x > 136 && p.x < 344 && p.y > 68 && p.y < 158;
      const op = openings[en.targetOp];
      const tx = (!inHouse || state.boards[en.targetOp] <= 0) ? p.x : op.x;
      const ty = (!inHouse || state.boards[en.targetOp] <= 0) ? p.y : op.y + 18;
      const dx = tx - en.x, dy = ty - en.y, d = Math.hypot(dx, dy);
      if (d > 8) {
        en.x += (dx / d) * 38 * dt;
        en.y += (dy / d) * 38 * dt;
      } else if (inHouse && state.boards[en.targetOp] > 0) {
        if (state.garlics[en.targetOp]) {
          en.targetOp = (en.targetOp + 1) % 3;
        } else {
          en.bangCd -= dt;
          if (en.bangCd <= 0) {
            en.bangCd = 2.0;
            state.boards[en.targetOp]--;
            playSfx('hammer');
            if (state.boards[en.targetOp] === 0) setMsg('ALERTA! Quebraram uma tábua!');
          }
        }
      } else if (d < 14) {
        state.hp = Math.max(0, state.hp - 14 * dt);
        if (state.hp <= 0) {
          state.hp = 100; state.sanity = 90; state.boards = [2, 2, 2]; state.enemies = []; state.hour = 16.8;
          setMsg('Você caiu na Cimarron Street! Reiniciando...');
        }
      }
    }
  }

  function readyImg(im) {
    return im && im.complete && im.naturalWidth > 0;
  }

  function drawTile(idx, x, y) {
    if (readyImg(imgs.tiles)) ctx.drawImage(imgs.tiles, idx * 16, 0, 16, 16, x, y, 16, 16);
  }

  function draw() {
    ctx.clearRect(0, 0, W, H);
    // Chão
    for (let y = 0; y < H; y += 16) {
      for (let x = 0; x < W; x += 16) {
        if (y >= 176 && y < 240) drawTile(4, x, y);
        else if (y >= 160 && y < 176) drawTile(8, x, y);
        else if (x >= 136 && x < 344 && y >= 64 && y < 160) drawTile(9, x, y);
        else drawTile(0, x, y);
      }
    }
    // Paredes da casa
    for (let x = 136; x <= 328; x += 16) { drawTile(13, x, 64); if (![168, 240, 312].includes(x)) drawTile(13, x, 144); }
    for (let y = 80; y < 144; y += 16) { drawTile(13, 136, y); drawTile(13, 328, y); }

    // Mobília
    if (readyImg(imgs.furniture)) {
      ctx.drawImage(imgs.furniture, 3 * 16, 0, 16, 16, vitrola.x - 8, vitrola.y - 8, 16, 16);
      ctx.drawImage(imgs.furniture, 1 * 16, 0, 16, 16, bancada.x - 8, bancada.y - 8, 16, 16);
    }

    // Janelas/Porta + Alho
    openings.forEach((op, i) => {
      const sheet = op.isDoor ? imgs.door : imgs.window;
      if (readyImg(sheet)) ctx.drawImage(sheet, state.boards[i] * 16, 0, 16, 16, op.x - 8, op.y - 8, 16, 16);
      if (state.garlics[i] && readyImg(imgs.items)) ctx.drawImage(imgs.items, 16, 0, 16, 16, op.x + 2, op.y - 12, 12, 12);
    });

    // Inimigos
    for (const en of state.enemies) {
      const sheet = en.kind === 'cortman' ? imgs.cortman : imgs.vampire;
      if (readyImg(sheet)) ctx.drawImage(sheet, 0, 0, 16, 16, en.x - 8, en.y - 8, 16, 16);
      if (en.say) {
        ctx.fillStyle = '#ff524a'; ctx.font = 'bold 8px sans-serif';
        ctx.fillText(en.say, en.x - 36, en.y - 12);
      }
    }

    // Neville
    const p = state.player;
    if (readyImg(imgs.neville)) {
      const fr = p.dir * 3 + Math.floor(p.frame);
      ctx.drawImage(imgs.neville, fr * 16, 0, 16, 16, p.x - 8, p.y - 8, 16, 16);
    }

    // Escuridão noturna + cone de lanterna
    const isNight = state.hour >= 18 || state.hour < 6;
    if (isNight) {
      ctx.fillStyle = 'rgba(8, 8, 16, 0.58)';
      ctx.fillRect(0, 0, W, H);
      if (state.flashlight) {
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(Math.atan2(p.aimY, p.aimX));
        const g = ctx.createRadialGradient(0, 0, 4, 55, 0, 95);
        g.addColorStop(0, 'rgba(255, 240, 185, 0.45)');
        g.addColorStop(1, 'rgba(255, 240, 185, 0)');
        ctx.fillStyle = g;
        ctx.beginPath(); ctx.moveTo(0, 0); ctx.arc(0, 0, 100, -0.45, 0.45); ctx.closePath(); ctx.fill();
        ctx.restore();
      }
    }

    // HUD compacto
    ctx.fillStyle = 'rgba(10,10,14,0.82)';
    ctx.fillRect(6, 6, 468, 20);
    ctx.fillStyle = '#f2ede4'; ctx.font = 'bold 9px sans-serif';
    const hh = String(Math.floor(state.hour)).padStart(2, '0');
    const mm = String(Math.floor((state.hour % 1) * 60)).padStart(2, '0');
    ctx.fillText(`HP:${Math.round(state.hp)}  SAN:${Math.round(state.sanity)}  MAD:${state.wood}  ALHO:${state.garlic}  EST:${state.stakes}  KILLS:${state.kills}  |  ${hh}:${mm}`, 12, 19);

    if (state.msgTimer > 0) {
      ctx.fillStyle = 'rgba(10,10,14,0.82)';
      ctx.fillRect(30, H - 24, W - 60, 18);
      ctx.fillStyle = '#e8b954'; ctx.font = '9px sans-serif';
      ctx.fillText(state.msg, 40, H - 12);
    }

    if (!running) {
      ctx.fillStyle = 'rgba(10,10,14,0.72)';
      ctx.fillRect(0, 0, W, H);
      ctx.fillStyle = '#d9382e'; ctx.font = 'bold 18px sans-serif';
      ctx.fillText('CLIQUE AQUI PARA TESTAR A CIMARRON STREET', 44, H / 2 - 4);
      ctx.fillStyle = '#f2ede4'; ctx.font = '10px sans-serif';
      ctx.fillText('WASD: Mover | Shift: Correr | E: Tábuas/Alho/Vitrola | Clique: Estaca | F: Lanterna', 48, H / 2 + 16);
    }
  }

  requestAnimationFrame(loop);
}
