# Página do itch.io — textos e configuração (23/12)

Imagens nesta pasta: `capa.png` (630×500), `faixa.png` (960×300) e `capturas/` (1920×1080, tiradas do jogo).
Para refazer a capa e a faixa: `python3 tools/art/build_itch.py`.

## Antes de publicar
1. **Licenças de IA:** o dev informou (22/12) que usa os planos **pagos** de todas as ferramentas. Falta só confirmar que nenhum som ou voz da ElevenLabs foi gerado antes da assinatura, no plano gratuito (sem licença comercial); se algum foi, gere de novo. Guarde os recibos. https://elevenlabs.io/docs/help-center/legal/can-i-publish-the-content-i-generate-on-the-platform
2. **Google (Gemini e Flow):** confira nos termos o uso comercial do seu plano e guarde a data em que leu.
3. Testar o `.exe` num computador que nunca abriu o projeto, em jogo novo, do começo ao fim.

## Campos do formulário (Create new project)
| Campo | O que pôr |
|---|---|
| Title | `Ecos do Abismo` |
| Project URL | `ecos-do-abismo` |
| Short description | `Metroidvânia souls-like em um mundo que esqueceu de si. Demo gratuita. PT-BR / English.` |
| Classification | Games |
| Kind of project | Downloadable |
| Release status | In development |
| Pricing | grátis com doação opcional, valor sugerido US$ 3 (depois de conferir o item 1) |
| Uploads | o `.zip` do Windows, marcado como **Windows** e como demo, se a opção aparecer |
| Genre | Platformer (ou Action) |
| Tags | `metroidvania`, `souls-like`, `2d`, `dark-fantasy`, `atmospheric`, `exploration`, `singleplayer`, `godot` |
| AI generation disclosure | **Sim**: gráficos, som e código |
| Languages | Portuguese (Brazil), English |
| Inputs | Keyboard, Xbox controller |
| Average session | About a few hours |
| Community | Comments |
| Visibility | **Draft** primeiro; Public depois de testar o download |

Cores do tema: fundo `#07090d`, caixa `#07090d` (a mesma cor: as imagens do Details se emendam na página), texto `#d9d5c8`, links `#5fd9c9`, botão `#8a7440`.

## O site dentro da página do itch.io (recomendado)
Projeto do tipo HTML: o itch roda o nosso site num quadro no topo da página, e o jogo para Windows continua como download logo abaixo.
1. Gere o pacote: `python3 tools/site/build_itch_zip.py` → `exports/site_itch.zip` (cerca de 10 MB, 56 arquivos).
2. Em *Edit game*: **Kind of project → HTML**.
3. **Uploads:** envie `site_itch.zip` e marque **This file will be played in the browser**. Mantenha o `.zip` do jogo na lista, marcado só como **Windows**.
4. **Embed options:** *Embed in page*, tamanho **960 × 640**, com o botão de tela cheia ligado e a barra de rolagem desligada (o site tem a dele).
5. Mudou algo em `site/`? Refaça o passo 1 e envie o arquivo de novo.

O botão do fim avisa que o download fica abaixo da janela. Com o site no topo, o Details abaixo pode ficar completo ou só com controles, instalação e "como é feito".

## Campo Details em HTML
`detalhes.html`: a página bilíngue pronta, com GIFs do jogo (`details/`). O itch aceita HTML simples e remove scripts e quase todo estilo; por isso o movimento está nos GIFs.
1. No campo **Details**, clique no botão de código (**`<>`**, "View HTML") e cole o conteúdo inteiro de `detalhes.html`.
2. Salve e abra a prévia. As imagens vêm do GitHub; se o itch não as mostrar, apague cada uma e envie o arquivo de mesmo nome da pasta `details/` pelo botão de imagem.
3. Em **Edit theme**: fundo e caixa `#07090d`, texto `#d9d5c8`, links `#5fd9c9`, botão `#8a7440`.
4. Depois de colar, edite sempre no modo HTML: o editor visual pode reescrever o código.

Refazer os GIFs: `python3 tools/art/build_itch_details.py`. Os textos abaixo são a versão simples, sem imagens.

## Descrição (português)

**Você é um Eco-Vagante: o que restou de alguém, acordando no fundo de um mundo que esqueceu de si.**

Explore ruínas, uma vila de portas fechadas e cavernas onde os cristais ainda falam. Aprenda o ritmo de cada inimigo. Morra, volte e recupere o que ficou para trás.

**Nesta demo**
- Quatro lugares ligados entre si: as Ruínas Cinzentas, o Santuário das Almas, a Vila Cerrada e as Cavernas de Cristal
- Quatro chefes, cada um com música própria
- Três armas, magias e Memórias que mudam o jeito de lutar
- Segredos, atalhos e personagens que lembram de você
- Cerca de 3 horas na primeira vez (estimativa)
- Em português e em inglês (o botão fica no canto do título)

**Controles**

| Ação | Teclado | Controle |
|---|---|---|
| Pular | Espaço | A |
| Atacar / ataque forte | J / L | RB / RT |
| Dash | Shift | LT |
| Aparar | U | LB |
| Magia | K | B |
| Usar item (cura) | Q | X |
| Interagir e descansar | E | Y |
| Inventário e mapa | Tab | Select |
| Pausa | Esc | Start |

**Como instalar:** baixe o `.zip`, extraia e abra `EcosDoAbismo.exe`. O Windows pode mostrar "O Windows protegeu o computador", porque o jogo não tem assinatura digital: clique em *Mais informações* e *Executar assim mesmo*.

**Está em desenvolvimento.** Conte nos comentários onde você travou, o que achou injusto e qual chefe mais gostou. Se quiser ajudar mais, mande o `relatorio_01.txt` da pasta `%APPDATA%\Godot\app_userdata\Ecos do Abismo\saves`: ele tem só tempos, tentativas e mortes, e o jogo não envia nada sozinho.

**Como o jogo é feito**
Direção, criação e design: Gabriel Rodrigues. Em geral, os desenhos de referência e as melodias são meus, e uso IA para transformá-los em jogo: Google Gemini (sprites, animações, cenários e trilha), Google Flow (cenas em vídeo) e ElevenLabs (efeitos e vozes). O código é feito com auxílio do Claude. A música da Vila Cerrada é "Medieval: The Bard's Tale", de RandomMind (CC0). A lista completa está nos créditos do jogo.

## Description (English; to reach more people, put it above the Portuguese)

**You are an Echo-Wanderer: what is left of someone, waking at the bottom of a world that forgot itself.**

Explore ruins, a village of closed doors and caverns where the crystals still speak. Learn the rhythm of every enemy. Die, go back, and recover what you left behind.

**In this demo**
- Four connected areas: the Ashen Ruins, the Sanctuary of Souls, the Shuttered Village and the Crystal Caverns
- Four bosses, each with its own music
- Three weapons, spells and Memories that change how you fight
- Secrets, shortcuts and characters who remember you
- About 3 hours on a first run (estimate)
- English and Brazilian Portuguese (switch in the corner of the title screen)

**Controls**

| Action | Keyboard | Controller |
|---|---|---|
| Jump | Space | A |
| Attack / heavy attack | J / L | RB / RT |
| Dash | Shift | LT |
| Parry | U | LB |
| Spell | K | B |
| Use item (heal) | Q | X |
| Interact and rest | E | Y |
| Inventory and map | Tab | Select |
| Pause | Esc | Start |

**How to install:** download the `.zip`, extract it and open `EcosDoAbismo.exe`. Windows may show "Windows protected your PC" because the game is not digitally signed: click *More info*, then *Run anyway*.

**In development.** Tell me in the comments where you got stuck, what felt unfair and which boss you liked most.

Directed, created and designed by Gabriel Rodrigues. Most reference drawings and melodies are my own; generative AI turns them into game assets: Google Gemini (sprites, animation, backgrounds, soundtrack), Google Flow (video scenes) and ElevenLabs (sound effects, voices). Code written with help from Claude.

## Site próprio (`site/`)
O campo Details do itch.io aceita HTML simples, mas não JavaScript nem CSS livre. Por isso a página animada é um **site à parte**, com um botão que leva ao itch.io.
- **Ver:** abra `site/index.html` no navegador (não precisa de servidor).
- **Ligar o botão:** cole o endereço do jogo em `site/config.js`. Vazio, o botão do fim diz "Demo em breve".
- **Publicar (GitHub Pages, de graça e público):**
  1. Uma vez só: no GitHub, Settings → Pages → *Build and deployment* → Source: **GitHub Actions**.
  2. Actions → **Publicar site** → **Run workflow** (branch `master`). Em cerca de um minuto a página fica em https://gabriel-rdrgs.github.io/ecos-do-abismo/
  3. Mudou algo em `site/`? Repita só o passo 2. Para tirar do ar: Settings → Pages → *Unpublish site*.
- **Link compartilhado:** a imagem que aparece no WhatsApp, Discord e redes é `site/img/cartao.jpg`.
- **Mudar textos:** português em `site/index.html`, inglês e listas em `site/textos.js`.
- **Refazer as imagens e músicas:** `python3 tools/site/build_site.py --som`.

## Mensagem da doação
> A demo é gratuita. Se ela ficou com você, uma doação ajuda a construir a próxima área.
>
> This demo is free. If it stayed with you, a donation helps build the next area.
