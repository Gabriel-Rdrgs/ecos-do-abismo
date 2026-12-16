# Inimigos da Vila Cerrada — proposta detalhada

> Ideia aprovada pelo dev em 16/12/2026 (Vagante Partido, Lanterneiro Oco e o mini-chefe do porão). Os **números** são
> ponto de partida, para ajustar jogando. ❓ = decidir. Vai para a seção "Inimigos" do layout da Vila quando ele for feito.

## 0. Por que estes inimigos
A Vila Cerrada é a "vila que fecha as portas quando os Vagantes passam". Os moradores estão **vivos e têm medo**: o
jogador **não** luta contra eles (matar moradores quebraria o tom). Os inimigos são **aquilo de que a vila tem medo**:
Vagantes que se apagaram e rondam as ruas. Isso explica as portas fechadas e prepara a Irmã Liriel (ela cuida deles).
A Vila tem **pouca luta** (5 salas): 2 inimigos novos e o mini-chefe.

Regra do dev (16/12): um inimigo em que o **parry é a melhor resposta** e um em que **outra mecânica é melhor**.

| Inimigo | Ritmo | Pune | Resposta principal |
|---|---|---|---|
| Vagante Partido | **golpe segurado** | parry/esquiva "no tempo de sempre" | **parry** no tempo certo |
| Lanterneiro Oco | **de longe** + **zona** | ficar parado, trocar golpes à distância | **dash** para fechar a distância; golpe para baixo |
| Carrasco (mini-chefe) | segurado + lento que bate rápido + agarrão | pânico e ficar colado | ler o atraso, parry, dash no agarrão |

Para comparar: Oco = 90 de vida, 40 de postura, 40 de dano, aviso 0,45 s, 40 Eco.

## 1. Vagante Partido (o duelista)
**Quem é:** outro Eco-Vagante que perdeu as memórias e virou casca. Mesma silhueta do jogador, mas com o capuz rasgado,
a lâmina apagada (cinza, sem teal) e os olhos **sem** brilho. É o espelho do que o jogador pode virar.

| | Valor |
|---|---|
| Vida / postura / Eco | 120 / 45 / 60 |
| Dano | 45 (corte) |
| Velocidade | anda 45, persegue 120 (um pouco mais rápido que o Oco) |
| Alcance do golpe | 44 px |

**Comportamento:**
- **Golpe segurado:** ergue a espada; o aviso dura um tempo **sorteado entre 0,35 e 1,0 s**. Durante a espera, a pose
  treme de leve ("vai sair"). Depois desce rápido. O parry no instante certo **atordoa na hora** (como no Oco).
- **Dois golpes** (1 vez em 3): depois do primeiro, um segundo corte 0,25 s depois, sem segurar. Só dá para aparar o
  segundo se o jogador não tiver gastado o parry no primeiro.
- **Recuo:** depois de levar 2 golpes seguidos, dá um dash curto para trás (como o do jogador, com rastro cinza). Ensina
  que ele também se mexe.
- Golpe de misericórdia: o mesmo do Oco por enquanto (o "de chão").

**Onde:** ruas da Vila, sozinho (nunca dois juntos na primeira vez). O primeiro aparece numa rua larga, sem buracos,
para o jogador aprender o atraso com calma.

## 2. Lanterneiro Oco (o de longe)
**Quem é:** um Partido que ainda carrega a lanterna da vigília. Curvado, lento, a lanterna acesa em laranja.

| | Valor |
|---|---|
| Vida / postura / Eco | 70 / 30 / 45 |
| Frasco de óleo | 25 de dano no impacto |
| Chão em chamas | 2 tiles de largura, 3 s, 15 de dano por toque (com invencibilidade curta, como os espinhos) |
| Distância preferida | 5 a 8 tiles do jogador |

**Comportamento:**
- **Arremessa o frasco** em arco quando o jogador está a 4–9 tiles: aviso de 0,6 s (a lanterna brilha mais forte).
  O frasco é **laranja**: não dá para aparar. Onde cai, o chão pega fogo por 3 s.
- **Foge:** se o jogador chega a menos de 4 tiles, recua andando. Encurralado (parede ou buraco atrás), dá um golpe
  fraco com a lanterna (aparável, mas o parry só tira postura; não vale a pena).
- Resposta: **dash** para chegar perto entre um frasco e outro; o golpe para baixo (pogo) por cima do fogo também serve.
- ❓ O frasco pode ser **cortado no ar** pela espada (o fogo cai onde ele quebra)? Fica bonito, mas é mais código.

**Onde:** em telhados e sacadas, acima do jogador, para ele aprender a subir até lá.

## 3. Carrasco (mini-chefe, Porão do Coletor, sala V4)
**Quem é:** o carrasco que o Conclave deixou guardando o porão (já previsto no planejamento: dá a **Chave do Elevador**
e, quando a arte existir, o **Machado do Carrasco**). Grande, encapuzado, machado de cabo longo preso a uma corrente.

| | Valor |
|---|---|
| Vida / postura / Eco | 600 / 100 / 300 |
| Dano | machado 55, varredura 45, agarrão 60 |

**Golpes:**
1. **Machado por cima (segurado):** levanta e segura de 0,4 a 1,2 s; desce e afunda no chão. Aparável: tira 1/3 da
   postura e ele recua.
2. **Varredura baixa (lento que bate rápido):** anda devagar até perto e varre o chão com aviso de só **0,15 s**.
   Aparável, mas é mais seguro **pular** (passa por baixo do jogador). Depois fica 1 s parado: a hora de bater.
3. **Agarrão (laranja):** se o jogador fica colado por mais de ~1,5 s, agarra e levanta. Não aparável: **dash para trás**.
4. **Na metade da vida:** arremessa o machado pela corrente na horizontal (de longe, laranja) e puxa de volta: pular ou
   ir para baixo da corrente.

**Recompensa:** Chave do Elevador (liga o elevador da Fenda, S4) + Eco. O Machado entra depois, com a arte (caminho B).

## 4. O que isso pede no código
- `EnemyBase`: **aviso com duração sorteada** (`windup_min`/`windup_max`) e o estado **HOLD** com tremor (seção 2.4 do
  `planejamento_futuro.md`). É a primeira vez que o "golpe segurado" é usado: entra aqui, antes do Pântano.
- Teste `tests/enemy_rhythm_check.gd`: o golpe segurado respeita o mínimo e o máximo; o frasco não é aparável; o fogo
  some depois de 3 s.
- Fogo no chão: reaproveita a lógica de dano dos espinhos (`hazard`).

## 5. O que isso pede de arte (prompts depois da aprovação dos números)
- Vagante Partido: folha como a do Oco (andar, aviso/segurar, golpe, recuperar, apanhar, morrer, atordoado, misericórdia).
- Lanterneiro Oco: andar, arremessar, fugir, golpe de lanterna, apanhar, morrer, atordoado + frasco e fogo (VFX).
- Carrasco: folha de chefe (como a do Guardião).
