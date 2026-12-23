# Proposta: a abertura contada sem texto (22/12)

> Pedido do dev, depois de ver a primeira cena animada (a rua da Vila): "não é exatamente o que eu quero; podemos animar de
> outra perspectiva. Quase sem textos, elas entregam muito da história." **Espera a aprovação do dev. Nada disto está no jogo.**

## 0. O que o vídeo de referência mostra (dev, 22/12: 8 min com todas as cutscenes)
| Observado e medido | O que fazemos |
|---|---|
| A maioria dos planos é **uma pintura parada com uma coisa viva**: brilho nos olhos, capa, corrente. Em quase todos os segundos da abertura, menos de 15% da tela muda | escolher **a** coisa viva de cada plano |
| Muito escuro: brilho médio de 4 a 10 (de 255) nos primeiros 15 s; o clarão pesa por contraste | pintura em versão **escura**, com a luz por cima |
| Closes antes de mostrar o todo: corrente, peito, olhos | recorte fechado das pinturas; o conjunto só depois |
| Preto entre os planos, 0,5 a 1 s | transição sempre pelo preto |
| O som sobe sem parar por 17 s (de −66 a −15 dB), e depois some de todo | batidas crescendo → **silêncio** → olho → grito |
| Quase nenhuma animação longa: a mais complexa, a capa, tem poucas poses em laço | poucas poses por gesto |

Pegamos o **modo de contar**, nunca os planos, as figuras ou os símbolos de lá.

## 1. O teste: pronto para o dev ver
`data/cutscenes/abertura_teste.tres`, 79 s: recortes das nossas pinturas (`tools/cutscene/build_abertura.py`) e
quatro vídeos do dev tratados (`grade_videos.py`), dirigidos por `direct_abertura.gd`. A intro do jogo continua a mesma até o dev aprovar.

| # | O que se vê | O que vive | Som |
|---|---|---|---|
| 1 | *Houve um tempo em que nada se perdia.* | | nada |
| 2 | uma palma de pedra no escuro | **vídeo:** a luz cai, pousa, e os dedos se fecham em volta dela | vento, um toque |
| 3 | o rosto do Colosso | **vídeo:** ergue o olhar, fecha os olhos, e a luz vai embora | vozes, longe |
| 4 | silhuetas em volta do coração | o coração bate, todos dão a sua luz | primeira batida |
| 5 | o coração, de perto | a rachadura cresce a cada batida, cada vez mais rápido | batidas → **silêncio** |
| 6 | preto | **um olho se abre** | quase nada |
| 7 | o clarão | os Colossos caem contra a luz | o grito |
| 8 | um deles, já estátua | **vídeo:** só a cinza e o estandarte | vento |
| 9 | o fundo do Abismo | uma brasa sobe, quase apaga, volta a acender | o coração, baixo |
| 10 | o Vagante, quase só silhueta | **vídeo:** a runa bate, a capa ao vento; ele ergue a cabeça | o coração |
| 11 | *O mundo esqueceu quase tudo. / O Abismo, não.* | | última batida → sala 0 |

## 1.1 Como se tira a "cara de IA" dos vídeos (`tools/cutscene/grade_videos.py`)
| O que denuncia | O que se faz |
|---|---|
| movimento liso demais | 12 poses por segundo, e o tempo refeito: espera, acelera, segura |
| pedrinhas e faíscas que brotam do nada | mediana no tempo: o que passa voando some |
| detalhe que muda de forma (a runa) | travado num quadro só; o brilho é nosso |
| luz igual em tudo, cor demais | reiluminado: quase tudo preto, uma luz só, com hora de acender e apagar |
| trecho com defeito | cortado; o resto toca mais devagar |

## 2. Arte que ainda melhora o teste
V1 a V4 estão no teste (22/12). Reserva, se algum plano mudar: três gestos em imagens, em `docs/05_ai_handoffs/prompts_arte_cutscenes_v2.md`, parte A: o Colosso que **fecha os olhos** (A1), a **mão que se
fecha na cinza** (A2) e, se o dev quiser o Conclave na abertura, a **tampa de lótus** (A3).

O que sai da intro (Oráculos, Conclave) não se perde: já está nas estelas, nas visões e nos NPCs.

## 3. Como se faz
- `CutsceneLayer`: peça, luz somada, pulso, `appear_at`/`vanish_at`, deslize com hora marcada (`slide_at`/`slide_time`).
- Para mudar tempo, som ou luz: `tools/cutscene/direct_abertura.gd`, uma função por plano.
- As visões das Ruínas e das Cavernas passam pela mesma regra depois.

## 4. O que o dev decide
1. Trocar a intro atual por esta?
2. A cena da Vila (intro, quadro 8) sai junto?
3. Música: o teste não tem. Manter só os sons, ou pedir uma peça que cresça com as batidas e pare no olho?
