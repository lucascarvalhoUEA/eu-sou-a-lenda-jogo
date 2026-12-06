# Eu Sou a Lenda — Projeto de Game Design

Adaptação interativa do romance **Eu Sou a Lenda** (*I Am Legend*, Richard Matheson, 1954), desenvolvido por **Lucas Carvalho**.

## Entregáveis do Projeto

1. **Jogo em Godot 4.7.2 (`game/`)**
   - Abra `game/project.godot` no `Godot_v4.7.2-stable_win64.exe` (incluído na pasta) e pressione `F5` para jogar.
   - Inclui Campanha fiel aos **4 Atos do livro** (Jan/1976 a Jan/1979), **Modo Sobrevivência Livre**, Diário Científico do bacilo *Vampiris*, Minimapa da Cimarron Street, suporte a Teclado/Mouse e Joystick.
   - **Assets 100% desenhados/sintetizados**: sprites em pixel art (`tools/make_sprites.mjs`, `tools/make_extra_art.mjs`) e efeitos sonoros em WAV (`tools/make_audio.mjs`).

2. **Apresentação GDD (`GDD_Eu_Sou_a_Lenda.pptx`)**
   - 15 slides cobrindo: Capa, Ficha Técnica, Plot, Controles (Teclado/Mouse e Joystick), Movimentação do Personagem, 7 Mecânicas (1 por slide com explicação didática), Storytelling (Estrutura em Atos, Jornada do Herói e adaptação livro → jogo) e Galeria do protótipo.

3. **Site do Jogo para GitHub Pages (`docs/`)**
   - Contém `docs/index.html`, `docs/style.css`, `docs/web_demo.js` (com **Demo Web jogável** no navegador usando os mesmos sprites e áudios do projeto!) e capturas reais do Godot.
   - Para publicar no GitHub Pages (conforme [documentação oficial](https://docs.github.com/pt/pages/getting-started-with-github-pages/creating-a-github-pages-site)):
     1. Crie um repositório no GitHub e envie os arquivos (`git init`, `git add .`, `git commit -m "Eu Sou a Lenda"`, `git push`).
     2. No GitHub, acesse **Settings → Pages → Build and deployment**.
     3. Em **Source**, escolha **Deploy from a branch**, selecione a branch `main` e a pasta **`/docs`**, e clique em **Save**.
     4. Se desejar também exibir em um **Google Sites**, basta inserir o link publicado do GitHub Pages via bloco **Incorporar (Embed)** no Google Sites.
