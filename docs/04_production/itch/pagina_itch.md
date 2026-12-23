# Página do itch.io — textos e configuração (23/12)

Imagens nesta pasta: `capa.png` (630×500), `faixa.png` (960×300) e `capturas/` (1920×1080, tiradas do jogo).
Para refazer a capa e a faixa: `python3 tools/art/build_itch.py`.

## Antes de publicar
1. **ElevenLabs:** a central de ajuda deles diz que o plano gratuito **não** tem licença comercial. Se os sons ou as vozes foram gerados nele, publique sem doações até resolver isso. Confirme em qual plano cada lote foi gerado e o que vale para sons antigos: https://elevenlabs.io/docs/help-center/legal/can-i-publish-the-content-i-generate-on-the-platform
2. **Google (Gemini e Flow):** confira nos termos o uso comercial do seu plano e guarde a data em que leu.
3. **Fim da demo:** decidir o que acontece depois do Cristal Vivo (hoje o jogo continua aberto, sem aviso de fim).
4. Testar o `.exe` num computador que nunca abriu o projeto, em jogo novo, do começo ao fim.

## Campos do formulário (Create new project)
| Campo | O que pôr |
|---|---|
| Title | `Ecos do Abismo` |
| Project URL | `ecos-do-abismo` |
| Short description | `Metroidvânia souls-like em um mundo que esqueceu de si. Demo gratuita, em português.` |
| Classification | Games |
| Kind of project | Downloadable |
| Release status | In development |
| Pricing | grátis com doação opcional; **sem pagamentos** enquanto o item 1 não estiver resolvido |
| Uploads | o `.zip` do Windows, marcado como **Windows** e como demo, se a opção aparecer |
| Genre | Platformer (ou Action) |
| Tags | `metroidvania`, `souls-like`, `2d`, `dark-fantasy`, `atmospheric`, `exploration`, `singleplayer`, `godot` |
| AI generation disclosure | **Sim**: gráficos, som e código |
| Languages | Portuguese (Brazil) |
| Inputs | Keyboard, Xbox controller |
| Average session | About a few hours |
| Community | Comments |
| Visibility | **Draft** primeiro; Public depois de testar o download |

Cores do tema: fundo `#0b0f14`, caixa `#121820`, texto `#d9d5c8`, links `#5fd9c9`, botão `#8a7440`.

## Descrição (português)

**Você é um Eco-Vagante: o que restou de alguém, acordando no fundo de um mundo que esqueceu de si.**

Explore ruínas, uma vila de portas fechadas e cavernas onde os cristais ainda falam. Aprenda o ritmo de cada inimigo. Morra, volte e recupere o que ficou para trás.

**Nesta demo**
- Quatro lugares ligados entre si: as Ruínas Cinzentas, o Santuário das Almas, a Vila Cerrada e as Cavernas de Cristal
- Quatro chefes, cada um com música própria
- Três armas, magias e Memórias que mudam o jeito de lutar
- Segredos, atalhos e personagens que lembram de você
- Cerca de 3 horas na primeira vez (estimativa)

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

## Description (English, optional, below the Portuguese)

**You are an Echo-Wanderer: what is left of someone, waking at the bottom of a world that forgot itself.**

A 2D metroidvania with souls-like combat. This free demo has four connected areas, four bosses, three weapons, spells and plenty of secrets, about 3 hours on a first run (estimate). **The game is currently in Brazilian Portuguese only.** Windows, keyboard or Xbox controller.

Directed, created and designed by Gabriel Rodrigues. Most reference drawings and melodies are my own; generative AI turns them into game assets: Google Gemini (sprites, animation, backgrounds, soundtrack), Google Flow (video scenes) and ElevenLabs (sound effects, voices). Code written with help from Claude.

## Mensagem da doação
> A demo é gratuita. Se ela ficou com você, uma doação ajuda a construir a próxima área.
