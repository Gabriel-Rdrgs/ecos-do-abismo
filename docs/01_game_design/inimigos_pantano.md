# Inimigos do Pântano da Podridão — proposta detalhada

> **Atualização (23/12): aprovado com as mudanças de `revisao_pantano.md`.** Onde os dois discordarem, vale a revisão
> (faixa F2, Âncora na M4, respiração, elite, números). Falta passar as mudanças para este arquivo.
>
> **Status (21/12/2026): PROPOSTA, aguardando o desenvolvedor.** Os **números** são ponto de partida, para ajustar
> jogando. ❓ = decidir. Base: GDD 3.2 (item 2: "fungos venenosos, sapos saltadores, ex-alunos enlouquecidos"; chefe
> "Rei dos Esporos, fase 1 ranged venenosa, fase 2 melee"), `planejamento_futuro.md` (2: ritmos), o formato do
> `inimigos_cavernas.md`. Onde cada um fica: `layout_pantano.md`.

## 0. Por que estes inimigos
O Pântano é a **escola** dos Oráculos. Os alunos treinavam mexer em memórias em si mesmos; onde a memória saía,
crescia fungo (lore proposto: `layout_pantano.md` seção 8). Os inimigos são o que a escola virou:
- o **Fungo Cuspidor** é um aluno que tirou tanto de si que virou raiz: não anda, cospe;
- o **Aluno Enlouquecido** ainda está na lição: repete o mesmo gesto, no mesmo compasso;
- o **Sapo Saltador** é bicho do brejo, gordo de esporos (nem tudo aqui foi gente);
- o **Rei dos Esporos** é quem os alunos copiaram (❓ o Reitor).

Regra do dev (16/12): um inimigo em que o **parry é a melhor resposta** e um em que **outra mecânica é melhor**.

| Inimigo | Ritmo | Pune | Resposta principal |
|---|---|---|---|
| Fungo Cuspidor | **de longe** (cuspe laranja em arco) + zona pequena | ficar parado; bater de frente no chapéu fechado | **dash** para chegar; **pogo** no chapéu; magia |
| Sapo Saltador | **agarrão** (língua laranja) + salto em arco | ficar colado; tentar aparar | **dash para trás / pular por cima**; bater na língua presa; **pogo** no salto |
| Aluno Enlouquecido | **lento que bate rápido**, sempre no mesmo compasso | esquivar por pânico; ficar colado sem ler o tique | **parry** no compasso; ou distância e entrar depois |
| Rei dos Esporos (chefe) | de longe + zona (névoa no chão) + segurado + lento que bate rápido | ficar no chão; ficar parado | **lutar no alto**; **parry** no esporo teal e no cetro; pular o pisão |

Para comparar: Oco = 90 de vida, 40 de postura, 40 de dano, aviso 0,45 s, 40 Eco. Partido (Vila) = aviso 0,35–1,0 s.
Eco Retido (Cavernas) = 140 / 45 / 60 Eco. Carrasco = 850 / 125 / 300 Eco. Cristal Vivo = 1800 / 180 / 900 Eco.
O Pântano é a **rota segura** e vem logo depois do Santuário: os números ficam **entre a Vila e as Cavernas**.

Convenção de cor (a do jogo): brilho **teal/branco** = aparável; brilho **laranja** = não aparável. Os esporos de
dano são **amarelo-esverdeados**, sempre com borda laranja (zona: não se apara, sai-se de dentro).

**Veneno** ❓ (pergunta 4 do layout): proposta sem estado novo no player. "Venenoso" = **zona**: poças e névoa de
esporos que dão dano por tique **enquanto** o jogador está dentro (como o fogo do Lanterneiro). Sair resolve.

## 1. Fungo Cuspidor (o "outra mecânica": dash e pogo)
**Quem é:** um aluno que virou raiz. Um corpo curvado preso no chão, coberto por um **chapéu de cogumelo largo** (a
silhueta lembra um capuz de estudante). O chapéu respira (incha e murcha). Não anda.

| | Valor |
|---|---|
| Vida / postura / Eco | 70 / 25 / 35 |
| Dano | cuspe 25; poça de esporos 6 a cada 0,5 s (2 s) |
| Alcance | vê a até 10 tiles, em linha reta (paredes bloqueiam) |
| Intervalo | 2,6 s entre cuspes |

**Comportamento:**
- **Cuspe em arco (laranja, não aparável):** o chapéu **incha 0,6 s** (o aviso), e ele cospe uma bola de esporos em
  arco, mirando onde o jogador **está** (não onde vai estar). Ela estoura no chão e deixa uma **poça de esporos** de 2
  tiles por 2 s. Quem corre não leva; quem fica parado, sim.
- **De perto:** com o jogador a menos de 2 tiles, ele **fecha o chapéu** (0,2 s): golpes de frente tiram metade
  (0,5×). Por cima (golpe para cima de baixo, ou **pogo** no chapéu) o dano é normal e o pogo quica sempre. O **golpe
  pesado** abre o chapéu (tira 2× de postura) e atordoa se a postura acabar.
- Fechado, ele não cospe: ficar colado é seguro, mas lento. A resposta boa é chegar **com dash entre dois cuspes** e
  quicar no chapéu, ou bater pesado.
- **Magia:** funciona normal e é uma boa resposta (ele não anda nem desvia).
- Golpe de misericórdia: o "de chão".

**Onde:** M1 (a aula: num monte, cospe quem desce a estrada), M2 (no toco da saída), M3 (na sacada), M4 (na
floreira), M5 (andar da entrada), M6.

## 2. Sapo Saltador (o "outra mecânica": esquiva)
**Quem é:** um sapo do brejo do tamanho de um cachorro grande, gordo, com bolhas de esporos nas costas e um **papo**
que acende em laranja. Salta longe. Não é um aluno.

| | Valor |
|---|---|
| Vida / postura / Eco | 110 / 40 / 50 |
| Dano | língua (agarrão) 45; pouso em cima do jogador 30 |
| Salto | até 6 tiles na horizontal, 3 de altura; atravessa os poços |
| Velocidade | parado entre saltos (0,8–1,4 s, sorteado) |

**Comportamento:**
- **Salto em arco:** agacha **0,35 s** e salta na direção do jogador, até cair perto dele (1–2 tiles). Cair **em cima**
  do jogador machuca (30, laranja). No ar ele **não se defende**: o **pogo** nas costas dele dá o dano todo e o
  desequilibra (pousa de lado, 0,6 s parado).
- **Língua (agarrão, laranja, não aparável):** com o jogador a até 3 tiles na frente, o **papo incha 0,25 s** (brilho
  laranja e um som molhado) e a língua sai reta. Pegou: puxa e **prende 0,8 s** (sem controle), 45 de dano. Errou: a
  língua fica **presa no chão 1,0 s**: a hora de bater (golpe na língua tira o dobro de postura).
- **Parry:** não funciona na língua (é agarrão). Tentar aparar é o erro que ele pune. A resposta é **dash para trás ou
  pular por cima** quando o papo incha, e bater na língua presa.
- **Água:** salta por cima da lama funda; nunca cai nela.
- Golpe de misericórdia: o "de chão".

**Onde:** M2 (dois, um por trecho: a aula), M6 (dois), M7 (três, nas pedras e na margem).

## 3. Aluno Enlouquecido (o duelista: parry)
**Quem é:** um Oráculo jovem com o manto de estudante rasgado, fungo crescendo nas costas e no ombro, um **livro
aberto** numa mão e um **estilete de escriba** (de ferro, comprido) na outra. Anda devagar, lendo, murmurando.

| | Valor |
|---|---|
| Vida / postura / Eco | 130 / 45 / 55 |
| Dano | estocada 40 |
| Velocidade | anda 40, persegue 60 (devagar: lento que bate rápido) |
| Alcance | 2 tiles na frente |

**Comportamento ("a lição decorada"):**
- Chega perto devagar, lendo. Nos 2 tiles da frente ele dá a **lição**, sempre igual: **duas batidas no livro**
  (o tique: 0,25 s cada, com som de papel e um brilho teal no estilete) e, logo depois, **0,15 s**, a **estocada**,
  rápida. Depois fica **0,9 s** parado, relendo o livro (a janela).
- É **lento que bate rápido** (o aviso real é curtíssimo), mas o compasso **nunca muda**: batida, batida, estocada.
  Quem aprende o compasso **apara na estocada**: o parry **atordoa na hora** (ele deixa cair o livro) → golpe de
  misericórdia. É a resposta mais limpa e a mais recompensadora da área.
- **Sem parry:** distância. Sair dos 2 tiles ao ouvir a 1ª batida e entrar depois da estocada, na releitura. Golpes
  leves durante a lição **não** interrompem (ele não larga a lição); golpe pesado interrompe e tira o dobro de postura.
- **Errou três vezes seguidas** (três estocadas no vazio), ele **vira a página**: uma lição nova, que é a mesma (a
  piada triste do inimigo; só uma animação de folhear, 0,6 s, sem perigo).
- Golpe de misericórdia: o "de chão".

**Onde:** M3 (sozinho no pátio largo, perto da Âncora: a aula), M4 (perto da porta da Torre), M5 (1º andar e o salão
de baixo, guardando a porta do Trono).

## 4. Rei dos Esporos (chefe, Trono dos Esporos, sala M8)
**Quem é:** ❓ o Reitor da academia, o primeiro a testar em si mesmo. Um corpo grande e curvado, sentado no trono do
auditório, **fundido a ele** por raízes. Na cabeça, um **chapéu de fungo largo e recortado** que parece uma coroa; na
mão, o **bastão de reitor** coberto de fungo (o cetro). Respira esporos. Na fase 2 ele arranca as raízes e levanta:
fica alto (~3 tiles), lento e pesado.

| | Valor |
|---|---|
| Vida / postura / Eco | 1300 / 150 / 700 |
| Dano | bola de esporos 30 (+ poça 8 a cada 0,5 s), esporo teal 35, raiz 50, névoa 10 a cada 0,5 s, cetro 60, pisão 55, salto 50 |
| Fase 2 | a 50% da vida |

### Fase 1 (100% → 50%): de longe e venenosa, do trono
Ele **não sai do trono** (col. 0–4). Golpes, com `think_time` de ~1,2 s entre eles:
1. **Chuva de esporos (de longe, laranja):** o chapéu incha (0,6 s) e ele lança **3 bolas** em arco: uma onde o jogador
   está, uma à frente, uma atrás. Estouram e deixam **poças** por 3 s. Pune ficar parado.
2. **Esporo teal (aparável):** uma bola **teal**, mais lenta, em linha reta. O **parry devolve** a bola: ela volta e
   acerta o Rei, tirando **1/3 da postura** (e 35 de vida). É o parry recompensado da fase 1: três devolvidas seguidas
   quebram a postura e ele fica tonto no trono (golpe de misericórdia de chefe, se o jogador chegar a tempo).
3. **Exalar (zona: o chão vira névoa):** ele **inspira 1,0 s** (o chapéu fecha, som grave, as partículas da arena são
   puxadas para ele) e sopra uma **névoa** que cobre **o chão inteiro** da arena até **2 tiles de altura**, por **4 s**.
   As **galerias** (3 tiles acima do chão) e a galeria do meio ficam fora dela: é a hora de **lutar no alto**. A
   névoa não passa das galerias; dali o jogador acerta o esporo teal de volta e, na mais perto do trono (col. 8–13),
   pode bater nele.
4. **Raiz segurada (o golpe segurado):** uma raiz marca o chão embaixo do jogador (um brilho **teal** que cresce) e
   **segura 0,4 a 1,0 s** (sorteado, tremendo); depois sobe, 2 tiles de altura. **Aparável:** o parry na hora certa
   **quebra a raiz** e tira postura (1/4). Quem esquiva no pânico (antes da hora) é pego pela raiz que ainda não subiu.
   Nas galerias, a raiz sai da parede embaixo delas (alcança a galeria): o alto não é esconderijo.
- **Perto do trono:** com o jogador a menos de 2 tiles por mais de 1 s, ele **sacode** os esporos do corpo (aviso 0,3 s,
  laranja, raio de 2 tiles, 20 de dano, empurra). Ficar colado batendo não é de graça.
- **Magia:** funciona normal no corpo (sem reflexo).

### Fase 2 (50% → 0): de perto, no chão
- **Troca de fase:** ele arranca as raízes do trono (pausa de 2,0 s, como o Carrasco; não toma dano); o trono **racha**
  e solta uma névoa curta (2 s) no chão. Ele **levanta** e passa a **andar** (30 px/s) atrás do jogador.
1. **Cetro segurado (aparável, teal):** ergue o bastão e **segura 0,4 a 1,1 s** (sorteado), depois desce num golpe
   largo na frente (3 tiles). O **parry** no tempo certo tira **1/2 da postura**.
2. **Pisão (lento que bate rápido, laranja):** aviso de **0,15 s** (o pé levanta e o chapéu pisca em laranja) e pisa:
   uma **onda de esporos** em volta, raio de 3 tiles, rente ao chão (até 1 tile de altura). **Pula-se** por cima.
   Depois fica **parado 1,2 s** (a janela de bater).
3. **Salto até a galeria (anti-esconderijo):** com o jogador mais de 1,5 s numa galerinha, ele **agacha 0,5 s** e salta
   até embaixo dela, pisando o chão com uma onda (como o pisão). Na fase 2 o alto ainda ajuda, mas não por muito tempo.
4. **Exalar** continua, mais curto (**3 s**, a cada ~12 s), e as bolas da chuva voltam, uma por vez, entre os golpes.
- **Postura quebrada** (pelos parrys no cetro e na raiz, e pelo pesado na janela do pisão): ele cai de joelhos →
  **golpe de misericórdia** de chefe (por enquanto o do Guardião, `mercy_guardiao`, como o Carrasco).

**Mistura de ritmos:** de longe (chuva), zona (névoa, poças), segurado (raiz, cetro), lento que bate rápido (pisão),
anti-esconderijo (salto). Aparáveis: esporo teal, raiz, cetro. Não aparáveis: chuva, névoa, pisão, sacudida.
**Arena:** chão largo, três galerias a 3 tiles e uma a 6 (a do meio); a névoa nunca passa de 2 tiles.
**Barra de chefe:** "Rei dos Esporos". **Música:** ❓ provisória (a do Guardião) até a sua lista; para ao morrer.
**Recompensa:** **Pulo Duplo** + **Fragmento da Chama I** + Eco (cerimônia: `layout_pantano.md` 7.3). Grava a marca
de vencido pela constante `DEFEATED_FLAG := "rei_dos_esporos_vencido"` (o `BossGate` grava antes do save, como os
outros chefes).

## 5. O que isso pede no código
- Cada inimigo é uma **subclasse** de `EnemyBase` em `scripts/enemy/pantano_*.gd` (sem mexer no `enemy_base.gd`; o
  aviso sorteado usa o `roll_windup` e o tremor `start_hold_tremor` que a Vila já acrescentou).
- **Cuspe e chuva:** projétil em arco `pantano_cuspe` (como o `vila_frasco`: Area2D Layer 32 / Mask 4 + 16, não
  aparável) que, ao bater no chão, cria a **poça** `pantano_nuvem` (Area2D Layer 32 / Mask 4, dano por tique, tempo
  de vida; como o `vila_fogo`).
- **Esporo teal:** projétil reto `pantano_esporo` aparável; no parry, troca de camada (passa a acertar a `HurtBox` do
  Rei, Layer 2 / Mask 8, como a magia refletida das Cavernas ao contrário) e volta.
- **Névoa do chão:** uma `pantano_nuvem` larga (a arena toda, 2 tiles de altura) com aparecer/sumir em degradê.
- **Agarrão do Sapo:** golpe não aparável (`strike(area, dano, false)`) e o player preso 0,8 s com o
  `PlayerTransition.hold()` que o golpe de misericórdia já usa ❓ (ou só um empurrão para a boca do sapo, se o hold
  pegar mal).
- **Lição do Aluno:** dois sons/brilhos de tique e a estocada num tempo fixo; o parry chama `_on_stunned()` direto.
- **Chefe:** barra de chefe (`BossHealthBar`), música de chefe, `DEFEATED_FLAG`, fases (como o Carrasco),
  `immune_to_hazards` (a névoa não machuca o próprio Rei).
- **Testes** (`tests/pantano_enemies_check.gd`): o cuspe e a língua não são aparáveis; o esporo teal aparado volta e
  tira postura do Rei; o parry no compasso atordoa o Aluno; a névoa fica abaixo das galerias; o Rei morre, grava
  `rei_dos_esporos_vencido` e libera o Pulo Duplo.

## 6. O que isso pede de arte (prompts na Tarefa 2, em `docs/05_ai_handoffs/prompts_arte_pantano.md`)
Em inglês, com a paleta da art_bible (cinzas frios, marrom mineral, teal = eco, laranja = não aparável; o verde-
amarelado dos esporos com muito controle) e fundo liso:
- Fungo Cuspidor: parado (respirando), inchar, cuspir, fechar o chapéu, apanhar, atordoado, morrer (murchar).
- Sapo Saltador: parado, agachar, saltar (subindo/caindo), pousar, papo inchado, língua, língua presa, apanhar,
  atordoado, morrer.
- Aluno Enlouquecido: andar lendo, as duas batidas, estocada, reler, virar a página, apanhar, atordoado (livro
  caindo), morrer.
- Rei dos Esporos: sentado (fase 1: respirar, inchar, lançar, inspirar/exalar, raiz), troca de fase (levantar),
  em pé (andar, cetro erguido/segurado/golpe, pisão, agachar/saltar), atordoado, morte em duas partes; a coroa de
  fungo e o trono como peças separadas.
- Até a arte chegar: placeholders legíveis desenhados em código (formas simples com a cor certa de cada aviso).
