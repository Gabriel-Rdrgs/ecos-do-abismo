# Proposta: a abertura contada sem texto (22/12)

> Pedido do dev, depois de ver a primeira cena animada (a rua da Vila): "não é exatamente o que eu quero; podemos animar de
> outra perspectiva. Quase sem textos, elas entregam muito da história." **Espera a aprovação do dev. Nada disto está no jogo.**

## 1. O que muda
| Hoje | Proposta |
|---|---|
| 11 quadros explicam cinco eras | **uma história só**: guardaram demais num coração, ele se partiu, e você é um pedaço |
| Duas frases por quadro | **uma frase no começo, uma no fim**; no meio, nenhuma |
| Vista de lado, de longe, como no jogo | **planos de cinema**: rosto, mão, olho, silhueta contra a luz, o minúsculo diante do imenso |
| A câmera passeia pela pintura | a câmera quase parada; **quem se mexe é o personagem**, num gesto só por plano |
| Todo quadro dura parecido | planos lentos, depois três cortes rápidos, depois o silêncio |

O que sai da intro (Oráculos, Conclave, Lótus) não se perde: já está nas estelas, nas visões e nos NPCs. Descobrir vale mais que ouvir.

## 2. Os planos
| # | O que se vê | O gesto (animado) | Som |
|---|---|---|---|
| 1 | Preto. Uma luz teal minúscula cai, sozinha | a luz cai e **pousa numa palma de pedra** maior que a tela | só o vento; um toque leve |
| 2 | Rosto do Colosso, de perto, no escuro, iluminado de baixo pela luz | **os olhos se fecham devagar** | pedra que range |
| 3 | De costas, silhueta: ele leva a luz a um coração enorme, já cheio de milhares delas | a mão **solta** a luz; o coração bate uma vez | a primeira batida |
| 4 | O coração de perto, cheio demais; uma rachadura fina | bate mais rápido; a rachadura **cresce a cada batida** | batidas aceleram e **param** |
| 5 | Corte seco: um olho se abre dentro do coração e olha para você | **abre** | silêncio total |
| 6 | O grito: clarão, os Colossos em silhueta contra a luz | eles **caem**, um a um | o grito, depois só um zumbido |
| 7 | Muito longe: mãos de lótus fecham uma tampa branca sobre o buraco aceso | a tampa **fecha**; a luz some; frestas ficam | pedra pesada; escuro |
| 8 | Preto. Por uma fresta sobe uma única luz teal | sobe, hesita, quase apaga, **volta a acender** | o coração, bem baixo |
| 9 | De perto: cinza no chão. A luz entra nela | **uma mão se fecha na cinza** | corte para a sala 0, onde ele já se levanta |

Frase do começo (sobre o preto, antes do plano 1): *Houve um tempo em que nada se perdia.*
Frase do fim (depois do plano 9): *O mundo esqueceu quase tudo. O Abismo, não.*
As duas já existem e já foram aprovadas. O plano 9 emenda no despertar da sala 0, sem corte para menu nem letreiro.

## 3. Como se faz
- Cada plano = 1 cenário vazio + 1 tira de **6 a 8 poses do mesmo gesto**, grande na tela (não o boneco do jogo).
- O programa mistura uma pose na outra, move luz, poeira e câmera, e casa tudo com a música. O suporte a tiras já está pronto.
- **Limite honesto:** o gerador de imagem não mantém um desenho idêntico em dezenas de quadros. Por isso, gestos lentos, luz forte
  e silhueta: escondem a troca e pesam mais. Movimento solto e longo, só desenhando à mão ou com vídeo gerado por IA.
- **Ordem:** fazer primeiro só os planos 1 e 2 (a palma e o rosto). Se convencerem, o resto segue o mesmo molde.
- As visões das Ruínas e das Cavernas passam pela mesma regra depois.

## 4. O que o dev decide
1. Contar só essa história na abertura, e deixar Oráculos e Conclave para o jogo?
2. A cena da Vila (intro, quadro 8): sai da abertura quando esta entrar?
