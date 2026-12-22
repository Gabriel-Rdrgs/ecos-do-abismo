# Proposta: a visão das Ruínas, refeita (22/12)

> Pedido do dev: "refazer visão das Ruínas", no estilo da abertura nova. **✅ História aprovada pelo dev (22/12).** Falta a arte; ainda não está no jogo.

## 1. O problema
A abertura nova já mostra a luz, o coração, o grito e a queda dos quatro Colossos. A visão atual conta a mesma coisa, com as mesmas
pinturas e seis quadros de texto. Só trocar o estilo faria o jogador ver a mesma cena duas vezes.

## 2. A ideia: a corrida do Veloz
A visão toca quando fecha a tela do Dash, pego na estátua do Colosso Veloz. Então ela conta **de onde veio o que o jogador acabou de pegar**.
Quando o coração gritou, um deles não caiu: correu, com um último eco na mão, até o chão não ceder mais. Ali se ajoelhou, abriu a mão
e virou pedra esperando alguém. A mão que chega, séculos depois, é a do jogador.

Encaixa no que já está escrito: "antes que a pedra atrás dele tivesse tempo de ceder" (estátua do poço), "cruzava o salão num só passo"
(marcas de corrida), "não corria: ele esquecia a distância" (item Dash). **O que é novo, e é decisão do dev:** ele correu do grito, e o
Dash é o eco que ele salvou.

## 3. Os planos (uns 50 s, quase sem texto)
| # | O que se vê | O que vive | Som |
|---|---|---|---|
| 1 | clarão da sala → a luz do grito, vista por trás de um Colosso sozinho | ele fecha a mão num eco pequeno e **vira as costas** para a luz | o fim do grito, abafado |
| 2 | só os pés | um passo de pedra, e o chão se abre logo atrás | passos enormes, cada vez mais rápidos |
| 3 | o punho contra o peito | a luz escapa entre os dedos; rachaduras sobem pelo braço | a respiração dele, a pedra estalando |
| 4 | longe, minúsculo, um risco de luz na planície que desaba | o risco corre; o escuro vem atrás | tudo cresce → **silêncio** |
| 5 | a mão se abre no escuro | o eco fica na palma; os dedos viram pedra | a última respiração |
| 6 | a mesma mão, séculos depois: pó, uma teia, a luz ainda acesa | **uma mão pequena, de luva, entra e pega a luz** | o coração do Vagante |
| 7 | a palma de pedra, vazia; depois o preto | *Somos a pedra onde você pisa, / o pó que você respira.* e, no preto, *Lembre-se de nós, Eco. / Mas nunca lembre de tudo.* | vento → uma batida → a sala volta |

O plano 5 repete de propósito a palma da abertura: lá a mão se fecha para guardar; aqui ela se abre para dar.

## 4. O que sai e para onde vai
Das falas antigas ficam só as duas últimas, no fim da visão. A música M10 saiu e ficou guardada (`audio_bible.md`, 2.4).

## 5. Arte e som
- **Vídeos novos:** R1 a R4 (planos 1, 2, 3 e 6), em `docs/05_ai_handoffs/prompts_arte_cutscenes_v2.md`, parte R; R1 e R2 pedem antes uma imagem. Planos 4, 5 e 7: com o que já temos.
- **Sons** (AR1 a AR5, `prompts_audio.md`): passos de pedra, estalos no braço, desabamento longo, a mão que pega a luz. O resto reaproveita a abertura.
- Conferido: o manto dele é o mesmo da estátua da sala 9.

## 6. Decisões
1. ✅ A história é a corrida do Veloz.
2. ✅ "Somos a pedra onde você pisa, o pó que você respira" fecha a visão, sobre a palma vazia (dev, 22/12). Não vira inscrição.
3. Em aberto: a mão de pedra que já sai do chão ao lado do altar pode ser a do plano 7, aberta e virada para cima (precisa de arte).

**Feita em 22/12:** `tools/cutscene/direct_visao_ruinas.gd` (direção), `grade_veloz.py` (vídeos), `tools/audio/build_abertura.py` (sons).
