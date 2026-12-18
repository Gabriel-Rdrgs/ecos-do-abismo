# Inimigos das Cavernas de Cristal — proposta detalhada

> **Status (17/12/2026): PROPOSTA, aguardando o desenvolvedor.** Os **números** são ponto de partida, para ajustar jogando.
> ❓ = decidir. Base: GDD 3.2 (item 3: "golemas de cristal, fantasmas, cristais que refletem projéteis"; chefe "Cristal
> Vivo, usa reflexo de ataques, quebra cristais na arena"), `planejamento_futuro.md` (2: ritmos; 3: Lâminas Gêmeas) e o
> formato do `inimigos_vila.md`. Onde cada um fica: `layout_cavernas.md`.

## 0. Por que estes inimigos
As Cavernas são os laboratórios onde os Oráculos **cristalizavam memórias**. Os inimigos são o que sobrou do trabalho:
- o **Golem de Cristal** é uma ferramenta: um carregador de pedra que ainda faz o serviço, devagar, sem saber para quem;
- o **Eco Retido** é um assistente que teve a memória tirada e cristalizada: só sobrou o gesto, que **se repete**;
- o **Prisma Vigia** é um cristal de guarda: devolve tudo o que chega nele (a magia, que também é eco, volta);
- o **Lapidário** cortava as memórias das pessoas com duas lâminas;
- o **Cristal Vivo** é o que acontece quando se guarda memória demais num lugar só: ela cresce, e se defende.

Regra do dev (16/12): um inimigo em que o **parry é a melhor resposta** e um em que **outra mecânica é melhor**.

| Inimigo | Ritmo | Pune | Resposta principal |
|---|---|---|---|
| Golem de Cristal | **lento que bate rápido** | ficar colado trocando golpes | **distância**; golpe pesado **depois** do golpe dele |
| Eco Retido | **golpe com eco** (o golpe se repete) | esquivar e voltar logo; trocar golpes | **parry** no golpe verdadeiro |
| Prisma Vigia | **de longe** (feixe laranja) | ficar parado; **magia** (volta) | **dash** entre os disparos; cobertura; golpe pesado de perto |
| Lapidário (mini-chefe) | sequência quebrada + estocada laranja + corte segurado + zona | apertar no ritmo; pânico | contar os cortes, parry no último; pular a estocada |
| Cristal Vivo (chefe) | mão lenta que bate rápido + reflexo (segurado) + espinhos (zona) + feixe | ficar no mesmo lugar; magia no corpo | sair da mão; **parry** no reflexo; magia só no núcleo aberto |

Para comparar: Oco = 90 de vida, 40 de postura, 40 de dano, aviso 0,45 s, 40 Eco. Guardião = 1000 / 160 / 400 Eco.
As Cavernas vêm depois do Santuário (e às vezes do Pântano): os números ficam um degrau acima da Vila.

Convenção de cor (a mesma do jogo): golpe com brilho **teal/branco** = aparável; brilho **laranja** = não aparável.

## 1. Golem de Cristal (o "outra mecânica": distância)
**Quem é:** um carregador de pedra dos laboratórios, um corpo de rocha escura com **cristais crescendo nas costas e no
braço direito**, que vira uma maça de cristal. Anda e se vira **muito** devagar. Silhueta larga e baixa.

| | Valor |
|---|---|
| Vida / postura / Eco | 220 / 90 / 90 |
| Dano | 70 (a maça) |
| Velocidade | anda 30, persegue 55; leva **0,8 s para se virar** |
| Alcance do golpe | 60 px (um pouco mais de 2 tiles na frente) |

**Comportamento:**
- **Lento que bate rápido:** chega perto devagar e, quando o jogador entra nos 2 tiles da frente, golpeia com um aviso de
  só **0,12 s** (um estalo de cristal e um brilho rápido no braço). O golpe é instantâneo e **afunda a maça no chão**:
  ele fica **preso 1,4 s** (a hora de bater).
- **Aparável, mas não compensa:** o golpe é teal (pode ser aparado), só que com 0,12 s ninguém reage: só aparando "de
  cor". E o parry tira só 1/4 da postura e **não atordoa**. A resposta é ficar a 3 tiles, deixar o golpe sair e entrar.
- **Costas e recuperação:** durante a recuperação e pelas costas (ele se vira devagar), **golpe pesado** tira o dobro de
  postura. Atordoado: golpe de misericórdia "de chão".
- **Corpo pesado:** golpes leves **não** interrompem a caminhada nem o aviso (armadura). Ele não é empurrado.
- **Em cima dele:** se o jogador quica nele (pogo) mais de 2 vezes seguidas, ele **sacode os cristais das costas**
  (aviso 0,4 s, dano 25, joga para cima). O pogo funciona, mas não para sempre.
- Magia: funciona normal (não reflete). É uma boa resposta também, mas ele aguenta muitas.

**Onde:** K1 (chão largo, sozinho: a aula), K4, K6.

## 2. Eco Retido (o duelista: parry)
**Quem é:** um assistente dos Oráculos. A memória dele foi tirada e cristalizada; o corpo sumiu. Sobrou um vulto
translúcido de **avental e luvas compridas**, com um **bisturi de cristal** na mão, que repete o último gesto que fez.
Flutua um pouco acima do chão.

| | Valor |
|---|---|
| Vida / postura / Eco | 85 / 30 / 60 |
| Dano | 35 (o corte), 35 (o eco do corte) |
| Velocidade | flutua 70; atravessa o jogador (não empurra), **não** atravessa paredes |
| Alcance | 48 px |

**Comportamento:**
- **Golpe com eco:** ergue o bisturi (aviso **0,4 s**, brilho teal) e corta. **0,45 s depois**, um **eco translúcido**
  dele repete o mesmo corte **no mesmo lugar** (com um contorno fraco que aparece junto com o primeiro corte).
- **Parry no golpe verdadeiro:** o eco **se desfaz** (não sai) e ele fica **atordoado** na hora (misericórdia "de chão";
  ❓ ou a "de voadores", já que flutua). É a resposta mais limpa e a mais recompensadora.
- **Parry no eco:** também vale, mas só tira postura (1/2). Quem errou o primeiro ainda tem uma segunda chance.
- **Esquivar:** o dash para trás funciona, mas quem volta logo para bater **entra no eco**. Funciona esperar o eco
  passar, mas aí ele já sumiu (abaixo).
- **Some e volta:** depois de levar 2 golpes seguidos, ou a cada ~4 s, ele **fica transparente** (0,6 s, não toma dano;
  golpes e magia passam através) e reaparece a 2 tiles do jogador, de frente, já com o aviso. Trocar golpes com ele
  não funciona: o certo é esperar o golpe e aparar.

**Onde:** K1 (depois do Golem), K4 (com espaço: a aula), K5 (dois, um em cada andar).

## 3. Prisma Vigia (o de longe: dash e golpe pesado; magia é a resposta errada)
**Quem é:** um cristal de guarda dos laboratórios, preso na parede, no chão ou no teto. Um prisma alto com uma
**lente** no meio, de onde sai a luz. Não anda.

| | Valor |
|---|---|
| Vida / postura / Eco | 60 / — (não se atordoa) / 50 |
| Feixe | 30 de dano, em linha reta até bater na parede |
| Pulso (de perto) | 15 de dano + empurrão, raio de 2 tiles |
| Alcance | vê o jogador a até 12 tiles, em linha reta (paredes e pilares bloqueiam) |

**Comportamento:**
- **Feixe carregado:** mira o jogador e **carrega 0,8 s** (a lente acende, uma linha fina mostra a mira e **trava** nos
  últimos 0,2 s). Dispara um feixe **laranja** (não aparável). Intervalo de 2,2 s entre disparos.
- **Reflete magia:** todo projétil do jogador que bate nele **volta** (pelo mesmo caminho, com o dano da magia, e acerta
  o jogador). É a lição da área: **aqui a magia volta**. (Golpe físico funciona normal.)
- **De perto:** se o jogador fica a menos de 2 tiles por mais de 1 s, solta um **pulso** em volta (aviso 0,3 s, a lente
  pisca). Pune ficar parado batendo; pogo por cima não é atingido.
- **Quebrar:** golpe leve tira pouco (o cristal é duro: 0,5×); **golpe pesado** tira 2× e **interrompe a carga**. Dois
  pesados quebram. Pogo também funciona (a lente é o ponto fraco, em cima).
- Resposta: chegar perto **com dash entre dois disparos**, usar os pilares e as bancadas como cobertura, quebrar com
  pesado ou pogo.

**Onde:** K1 (no alto, guardando a porta da Mina), K4 (na bancada), K5, K6 (dois: um **dentro** do corredor dos
espelhos, que se vê pelo reflexo do teto antes de entrar).

## 4. Lapidário (mini-chefe, Mina dos Lapidários, sala K2)
**Quem é:** um Oráculo que **cortava memórias com duas lâminas**: separava o que ficava do que saía, como quem lapida
uma pedra. Alto, magro, de manto de oficina com mangas presas, uma **lente de lapidar** no lugar de um olho e as duas
lâminas curtas de cristal. Rápido e preciso: mostra ao jogador o que as **Lâminas Gêmeas** fazem antes de ele tê-las.
(Quem ele era e de quem é o túmulo: a decidir com o dev, Tarefa 3.)

| | Valor |
|---|---|
| Vida / postura / Eco | 700 / 110 / 450 |
| Dano | corte 28 (cada), corte final 40, estocada 45, corte em X 55, lascas 30 |
| Velocidade | anda 90, recua com um passo rápido (como o dash) |

**Golpes:**
1. **Lapidação (sequência quebrada):** 4 cortes: rápido (0,2 s), rápido (0,2 s), **pausa de 0,6 s**, corte final forte.
   Todos teal (aparáveis). O parry no **último** tira 1/3 da postura e o faz recuar; nos outros, pouca. Ensina a **contar**.
2. **Estocada que avança (laranja):** recua meio passo, aviso de **0,15 s**, e atravessa **5 tiles** com as duas lâminas à
   frente. **Não aparável.** Resposta: **pular por cima** ou dash para o lado. Depois fica **de costas 0,8 s**.
3. **Corte em X (segurado):** cruza as lâminas na frente do rosto e **segura de 0,4 a 1,1 s** (sorteado, tremendo de
   leve). Corta em X. Aparável: o parry no tempo certo **atordoa** na hora (misericórdia).
4. **Na metade da vida: "lapidar a sala":** corta os veios de cristal do teto; **3 pontos** no chão se marcam (brilho
   laranja, 1,2 s) e caem lascas. Ele mistura isso com os golpes 1–3 (zona: não ficar parado).
- **Recuo:** depois de 3 golpes levados, dá um passo rápido para trás. Não deixa o jogador "travar" nele.

**Mistura de ritmos:** sequência quebrada, lento que bate rápido (a estocada), segurado e zona. Aparáveis (1, 3) e não
aparáveis (2, 4).
**Golpe de misericórdia:** ❓ mini-chefe usa a misericórdia "de chão" de cada arma (mais barato) ou tem a sua? Proponho a
"de chão" para mini-chefes; as de chefe ficam para os chefes grandes (o custo de 3 tiras por chefe, seção 3.4 do
planejamento).
**Recompensa:** Eco, o **portão de cristal** do K3 se abre, e o **túmulo** das Lâminas se descobre (Tarefa 3).

## 5. Cristal Vivo (chefe, Coração Refletido, sala K7)
**Quem é:** o centro dos laboratórios. Os Oráculos juntaram aqui memórias demais, num cristal só, e ele **cresceu**:
uma massa de cristal que ocupa a parede do fundo da arena, com um **núcleo teal** pulsando dentro, e **uma mão enorme**
de cristal que sai do corpo. Ele não anda: a arena é ele. Usa **reflexo** e **quebra os cristais da arena** (GDD).

| | Valor |
|---|---|
| Vida / postura / Eco | 1500 / 180 / 900 |
| Dano | mão 70, reflexo 35 por golpe, espinhos 40, feixe 45 |
| Defesa | o **corpo** reflete magia e toma 0,5× de golpes físicos; o **núcleo aberto** toma 2× e aceita magia |

### Fase 1 (100% → 50%)
1. **A mão (lento que bate rápido):** a mão sobe e **segue o jogador por cima** devagar (até 2 s), depois desce com aviso
   de **0,15 s**. Laranja (não aparável). Afunda no chão e fica **presa 1,2 s**: golpes na mão tiram **postura** do
   chefe. Se descer sobre um **pilar**, quebra o pilar.
2. **O reflexo (segurado; o duelo):** o corpo solta um **reflexo de cristal do Vagante** (a mesma silhueta, translúcida),
   que anda até o jogador e faz **o combo da espada** (3 golpes) com o **último segurado** (0,4–1,0 s). Tudo teal.
   **Parry no último golpe:** o reflexo **estilhaça** e o **núcleo abre por 3 s** (o momento de dano). É a resposta
   principal da luta (o parry recompensado).
3. **Espinhos (zona):** marca 3 pontos no chão (brilho laranja, **0,8 s**); sobem espinhos de cristal. Ficar parado = levar.
4. **Feixe:** o núcleo dispara um feixe reto na altura do chão (carga de 0,8 s, como o Prisma, laranja). Os **4 pilares**
   da arena bloqueiam o feixe: cobertura, que a mão vai quebrando.
- **Magia no corpo volta** (como o Prisma). No núcleo aberto, a magia entra (2×).

### Fase 2 (50% → 0)
- O corpo **racha** e se espalha pelo teto; os pilares que sobraram estouram. A arena fica aberta (sem cobertura).
- **A mão em sequência quebrada:** desce 3 vezes seguidas, rápido, rápido, **pausa**, desce. Contar.
- **Dois reflexos**, um de cada lado do jogador, com o segurado em tempos diferentes. Aparar um, esquivar do outro.
- **Feixe refletido:** o feixe **quica** nas paredes da arena 2 vezes; o caminho inteiro aparece como uma linha fina
  antes (0,6 s). Pular ou passar pelo vão entre as linhas.
- Postura quebrada (pela mão presa, pelos parrys no reflexo): o núcleo cai ao alcance → **golpe de misericórdia** do
  Cristal Vivo (um por arma: espada agora; Machado e Lâminas quando existirem, seção 3.4 do planejamento).

**Mistura de ritmos:** lento que bate rápido (mão), segurado (reflexo), zona (espinhos), de longe (feixe) e, na fase 2,
sequência quebrada. Aparáveis (reflexo) e não aparáveis (mão, espinhos, feixe).
**Recompensa:** **Garra** + **Fragmento II** (cerimônia, `layout_cavernas.md` sala K7) + Eco.

## 6. O que isso pede no código
- Cada inimigo é uma **subclasse** de `EnemyBase` em `scripts/enemy/cavernas_*.gd` (`enemy_base.gd` é do chat B nesta
  rodada: não mexo nele). O aviso com duração sorteada (o "segurado") usa o que o B acrescentar ao `EnemyBase`
  (`windup_min`/`windup_max`); até lá, fica dentro da subclasse.
- **Eco do golpe** (Eco Retido): um segundo `strike()` atrasado na mesma área, cancelado pelo parry do primeiro.
- **Reflexo de magia** (Prisma, Cristal Vivo): o projétil do jogador que entra na `HurtBox` volta com a velocidade
  invertida e passa a acertar o player (troca a camada de colisão para "ataque inimigo", Layer 32).
- **Feixe com mira**: `RayCast2D` até a parede + linha de mira (`Line2D`) + área de dano curta.
- Chefes: barra de vida de chefe e música de chefe como o Guardião (`boss_music.gd`).
- Testes novos (`tests/cavernas_enemies_check.gd`): o Golem fica preso 1,4 s depois do golpe; o parry no Eco Retido
  cancela o eco; o feixe do Prisma não é aparável; a magia volta do Prisma; o Lapidário e o Cristal Vivo morrem e
  gravam a flag; a Garra entra em `abilities` e vai no save.

## 7. O que isso pede de arte (prompts depois da aprovação)
Em `docs/05_ai_handoffs/prompts_arte_cavernas_inimigos.md`, em inglês, com a paleta da art_bible (teal = eco, laranja = não
aparável, fundo liso):
- Golem: andar, virar, aviso, golpe, preso, apanhar, atordoado, morrer, sacudir.
- Eco Retido: flutuar, aviso, corte, eco do corte (pode ser o mesmo quadro mais transparente), sumir/voltar, atordoado, morrer.
- Prisma Vigia: parado, carregando, disparo (feixe é VFX), pulso, quebrar.
- Lapidário: folha de mini-chefe (como a Mariposa: uma folha só).
- Cristal Vivo: corpo (2 estados: inteiro e rachado), mão (subir, descer, presa), núcleo, reflexo (pode reaproveitar a
  folha do Vagante com um shader de cristal: barato e combina).
