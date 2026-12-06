# Eu Sou a Lenda

Jogo de **Survival Horror Top-Down 2D** e investigação científica adaptado do romance clássico *Eu Sou a Lenda* (*I Am Legend*, Richard Matheson, 1954), desenvolvido na **Godot Engine 4.7.2** com pixel art e efeitos sonoros 100% autorais.

🌐 **Site e Demo Web jogável:** https://lucascarvalhouea.github.io/eu-sou-a-lenda-jogo/

---

## Sobre o Jogo

Em uma Los Angeles devastada por tempestades de poeira e pelo bacilo *Vampiris*, **Robert Neville** é o último ser humano não infectado na **Cimarron Street**.

- **De dia (06:00 – 18:00):** Explore casas abandonadas, a *Sears*, a Vala de Fogo, o Bosque e o Cemitério (Cripta de Virgínia) em busca de madeira, alho, gasolina, munição e amostras de sangue enquanto os vampiros dormem em coma.
- **À noite (18:00 – 06:00):** Fortifique janelas e portas com tábuas e colares de alho, mantenha o gerador abastecido, toque discos de Beethoven na vitrola para preservar sua sanidade e resista ao cerco liderado por **Ben Cortman**.
- **Investigação Científica:** Analise amostras de sangue no microscópio do laboratório para descobrir a biologia real da praga — entendendo por que balas apenas atordoam os mortos-vivos e por que a estaca (exposição ao oxigênio) e a luz solar os destroem.
- **Campanha em 4 Atos & Modo Sobrevivência:** Acompanhe os marcos narrativos do livro (a descoberta do sol, o Cachorro, Ruth e a Nova Sociedade) ou teste quantos dias sobrevive no modo livre.

---

## Controles (Teclado/Mouse e Joystick)

| Ação | Teclado / Mouse | Joystick |
| :--- | :--- | :--- |
| Mover (8 direções) | `W A S D` ou `Setas` | Analógico Esquerdo |
| Correr (Sprint) | `Shift` | Botão B / Círculo |
| Esgueirar (Furtivo) | `C` ou `Ctrl` | `LB` / `L1` |
| Esquiva (Dash) | `Espaço` | Botão A / Cruz |
| Mirar / Lanterna | `Mouse` | Analógico Direito |
| Estaca / Usar Item | `Clique Esq.` ou `J` | `RB` / `R1` |
| Atirar (Pistola) | `Clique Dir.` ou `K` | `LT` / `L2` |
| Interagir | `E` | Botão X / Quadrado |
| Lanterna | `F` | Botão Y / Triângulo |
| Itens Rápidos | `1` `2` `3` `4` | D-Pad |
| Diário Científico & Mapa | `Tab` ou `M` | Back / Select |
| Pausar | `Esc` | Start / Options |

---

## Como Executar

### Versão Completa (Godot Engine 4.7+)
1. Abra a **Godot Engine 4.7.2** (ou superior).
2. Importe o arquivo `game/project.godot`.
3. Pressione `F5` para iniciar a partir de `scenes/menu.tscn`.

### Demo Web
Acesse diretamente pelo navegador em https://lucascarvalhouea.github.io/eu-sou-a-lenda-jogo/#jogar ou abra `docs/index.html` por meio de um servidor HTTP local.

---

## Estrutura do Repositório

- `game/` — Projeto Godot 4.7.2 (`scenes/`, `scripts/` em GDScript modular e `assets/`).
- `docs/` — Site oficial do jogo e protótipo jogável em HTML5 Canvas (`index.html`, `style.css`, `web_demo.js`).
- `tools/` — Scripts Node.js geradores de pixel art (`make_sprites.mjs`, `make_extra_art.mjs`) e síntese de áudio WAV (`make_audio.mjs`).
- `GDD_Eu_Sou_a_Lenda.pptx` — Game Design Document completo com ficha técnica, controles, movimentação, mecânicas e storytelling.

---

## Créditos

- **Game Design, Programação, Pixel Art e Áudio:** Lucas Carvalho
- **Obra Original:** *Eu Sou a Lenda* — Richard Matheson (1954)
