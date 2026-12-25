# Inimigos do Vale dos Colossos (23/12/2026)

> **Estado (24/12):** Gralha, Carniceiro, Seguidor e Eco de Colosso **estão no jogo**, com as artes do dev (seções 1 a 4; teste
> `vale_inimigos_check`). Sedento e Veloz esperam a sala deles. Faixa F3: fraco 86, comum 120, forte e chefe 133. Pesos entre parênteses. Vida, postura e tempos são ponto de
> partida. Teal = dá para aparar; laranja = não dá. Todo golpe tem aviso visual e som próprio; cada inimigo tem som de dano e de morte.

## 1. Gralha de Cal (fraco)
Pássaro de pedra branca, do tamanho de um escudo. Fica pousada em bando de três. **Vida 30, sem postura, 15 de Eco.**
- **Mergulho 86:** sobe, abre as asas 0,5 s (teal) e desce em linha. As três nunca mergulham juntas: 0,6 s entre uma e outra.
- **Percebe a Passada** 1 s antes e levanta voo: é o aviso que se aprende a ler.
- **Resposta:** golpe para cima, pogo.

## 2. Carniceiro de Pedra (comum): o duelista
Quadrúpede baixo e largo, com mandíbula de moer pedra e âmbar entre os dentes. Rói os Colossos. **Vida 200, postura 60, 70 de Eco.**
- **Três mordidas 84 (0,7), 84 (0,7), 120:** aviso de 0,45 s; as duas primeiras seguidas; depois **0,7 s parado, rosnando**; e a terceira. Todas teal.
- **Resposta:** aparar a terceira atordoa na hora; aparar as outras só tira postura.

## 3. Seguidor (comum): anuncia o chefe
Aprendiz do Veloz: magro, curvado para a frente, os pés gastos até o osso. Nunca aprendeu a parar. **Vida 160, postura 40, 65 de Eco.**
- **Corrida 120 (laranja):** agacha, raspa o pé três vezes (0,6 s) e corre reto até uma parede. Bate e fica tonto 1,5 s. Não cai em buraco: vira na beirada.
- **Resposta:** pular por cima, ou pogo nas costas. Tonto, leva o dobro de postura.

## 4. Eco de Colosso (forte)
Só o tronco e um braço, de luz teal desbotada, 4 tiles de altura. Repete o gesto de segurar um teto que não existe mais. **Vida 380, postura 120, 130 de Eco.**
- **Não ataca** até levar um golpe. Dá para passar por baixo no tempo do gesto.
- **Braço 133 (laranja):** ergue 0,9 s e baixa. Golpe leve não interrompe.
- **Tremor 80 (0,6):** onda rente ao chão depois do braço: pula-se.
- **Resposta:** golpe pesado na postura. É o alvo do teste do Impacto.
- **Ao cair**, termina o gesto: solta o teto devagar e se desfaz.

## 5. O Sedento (elite, C6)
Um Carniceiro que roeu âmbar demais. Grande como um boi, a pele de pedra rachada, o âmbar aceso por dentro e escorrendo da boca. Uma vez vencido, não volta.
**Vida 780, postura 130, 350 de Eco.**
| Golpe | Aviso | Dano | Resposta |
|---|---|---|---|
| **Mordida dupla** | 0,5 s, teal; segura 0,3 a 0,8 s antes da segunda | 106 (0,8) e 133 | parry |
| **Bote** | encolhe 0,6 s, laranja | 133 | dash por baixo |
| **Farejar o âmbar** | se você **usa uma Lasca** perto dele, ele salta na hora (0,5 s, laranja) | 106 (0,8) | curar longe, ou depois de atordoá-lo |

- **Cada golpe que acerta devolve 8% da vida dele**, e o âmbar brilha mais. Trocar golpes perde a luta.
- Abaixo de 50%, o âmbar vaza: poças que **ele** lambe se você deixar (cura 5%, leva 1,5 s): a melhor hora de bater.
- **Prêmio:** a **Sede da Lâmina**.

## 6. Eco do Colosso Veloz (chefe, C4)
**Vida 1600, postura 170, 900 de Eco.** Testa o Dash. Marca de vencido: `colosso_veloz_vencido`.
A cada 12% de vida perdida ele fica um pouco menor: de 12 tiles até o tamanho do Vagante, em 50%.

**Fase 1, o gigante.** Corre de um lado ao outro do fundo; só pés e mãos entram na pista. Bate-se neles quando param.
| Golpe | Aviso | Dano | Resposta |
|---|---|---|---|
| **Três passos** | três sombras no chão, na ordem, 0,8 s | 160 (1,2), laranja | dash entre elas |
| **Mão que varre** | pousa e recua, 0,7 s | 106 (0,8), laranja | pular |
| **Palma** | erguida, segura 0,4 a 1,0 s; lampejo 0,2 s antes de descer | 133, teal | parry: a mão fica presa 3 s |
| **Pedras** | poeira atrás dele, 0,6 s | 86 (0,65) | pogo ou pesado |

**Fase 2, do seu tamanho.** Toma a iniciativa e quase não para.
| Golpe | Aviso | Dano | Resposta |
|---|---|---|---|
| **Arrancada** | agacha, as pegadas acendem à frente, 0,5 s | 133, laranja | pular; ele bate no joelho ou no portão, tonto 1,5 s |
| **Ida e volta** | pegadas acesas nos **dois** sentidos, 0,6 s | 133, laranja | pular duas vezes |
| **Punho** | fecha a mão, 0,35 s | 120 (0,9), teal | parry |
| **Freada** | derrapa, a poeira sobe, 0,3 s | 106 (0,8), teal | distância; depois ele fica 1,2 s parado |

**O fim:** corre mais uma vez, tropeça, ajoelha e estende a mão. **[E] segura a mão.** Nada de misericórdia com arma: nenhuma das três animações é necessária.

**No jogo desde 24/12.** Na fase 1 ele encolhe sem degraus, conforme apanha, até 72% do tamanho; na metade da vida, encolhe o resto de uma vez.

## 7. O que cada um pede de arte
| | Quadros (estimativa) |
|---|---|
| Gralha | pousada, voo, mergulho, dano e morte |
| Carniceiro | andar, 2 mordidas, rosnar, atordoado, morte, misericórdia |
| Seguidor | parado, raspar o pé, corrida, bater, tonto, morte, misericórdia |
| Eco de Colosso | gesto, erguer, baixar, atordoado, desfazer |
| Sedento | andar, mordidas, bote, farejar, lamber, atordoado, morte |
| Veloz | gigante: corrida ao fundo, pé, mão que varre, palma. Pequeno: corrida, agachar, punho, freada, tonto, ajoelhar, mão aberta |

Os prompts vêm depois do ok, dizendo quais imagens anexar em cada um.
