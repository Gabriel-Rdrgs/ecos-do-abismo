# Inimigos do Pântano da Podridão

> **Status (23/12/2026): revisão aprovada pelo dev, passada para este arquivo. Nada foi construído ainda.**
> Fonte principal: `revisao_pantano.md` (onde discordarem, vale ela). Base: GDD 3.2 (item 2), `planejamento_futuro.md`
> (2: ritmos), `diretrizes_hollow_knight.md` (4: faixas de dano; 1.20: avisos; 11.2 e 11.3: checklists),
> `proposta_elites.md`. Onde cada um fica: `layout_pantano.md`. ❓ = ainda pede o dev.
> As **vidas** são ponto de partida: o `difficulty_check` e o `boss_run_check` conferem o dano e a corrida, e o dev ajusta jogando.

## 0. Por que estes inimigos
O Pântano é a **escola** dos Oráculos. Os alunos treinavam mexer em memórias em si mesmos; onde a memória saía,
crescia fungo. Os inimigos são o que a escola virou:
- o **Fungo Cuspidor** é um aluno que tirou tanto de si que virou raiz: não anda, cospe;
- o **Aluno Enlouquecido** ainda está na lição: repete o mesmo gesto, no mesmo compasso;
- as **Folhas Soltas** são as páginas que os alunos arrancaram de si;
- **A Primeira da Turma** apagou todos os erros, e por isso não erra duas vezes;
- o **Sapo Saltador** é bicho do brejo, gordo de esporos (nem tudo aqui foi gente);
- o **Rei dos Esporos** era o **Reitor** (dev, 23/12), o primeiro a apagar a própria memória. Ninguém diz o que ele apagou.

**Faixa F2** (dev, 23/12; `DifficultyTiers`: `AREA_TIERS` já põe `pantano` em F2). Dano-alvo por classe: **fraco 58,
comum 77, forte e chefe 92**. Pesos (diretrizes 4.6): 1,0 golpe normal; 0,8 de longe ou varredura; até 1,2 o golpe mais
forte de um chefe; 0,5–0,7 golpes de apoio.

| Inimigo | Classe | Vida / postura / Eco | Dano (peso) | Ritmo | Resposta principal |
|---|---|---|---|---|---|
| **Fungo Cuspidor** | comum | 90 / 30 / 40 | cuspe **61** (0,8); poça **22** por toque | de longe + zona pequena | **dash** para chegar; **pogo** no chapéu; magia |
| **Sapo Saltador** | comum | 130 / 45 / 55 | língua **77** (1,0); pouso **61** (0,8) | agarrão + salto em arco | sair de perto; bater na língua presa; pogo no salto |
| **Aluno Enlouquecido** | comum | 220 / 50 / 60 | estocada **77** (1,0); faísca **61** (0,8) | lento que bate rápido, sempre no mesmo compasso; de longe solta o livro | **parry** no compasso: batida, batida, estocada; a faísca também se apara |
| **Folhas Soltas** (novo) | fraco, grupo de 3 | 25 / — / 8 cada | mergulho **58** (1,0) | emboscada em fila | um golpe largo, ou dash por dentro da fila |
| **A Primeira da Turma** (elite) | forte | 520 / 110 / 300 | golpes **92** (1,0); de longe **74** (0,8) | pune a repetição | **variar os golpes** |
| **Libélula do Brejo** | comum | 120 / 40 / 50 | mergulho **77** (1,0) | voa em volta, sem parar; aviso 0,5 s | sair da linha; pogo no ar |
| **Rei dos Esporos** | chefe | 1300 / 150 / 700 | cetro **110** (1,2); raiz e pisão **92**; salto **83** (0,9); chuva e esporo teal **74** (0,8); sacudida **55** (0,6); névoa **46** (0,5) por tique | de longe + zona + segurado + lento que bate rápido | **lutar no alto**; parry no esporo, na raiz e no cetro |

Para comparar (F2): Eco Retido 140 / 45 / 60 Eco; Carrasco 850 / 125 / 300; Cristal Vivo 1800 / 180 / 900; Golem 320.
A poça de 22 por toque fica abaixo do peso mínimo de apoio (0,5 = 38): é dano por tique (a cada 0,5 s, até 2 s), como a
poça do fogo da Vila. ❓ Se o `difficulty_check` reclamar, sobe para 38 por toque a cada 1,0 s.

**Cor dos avisos** (diretrizes 1.20, a do jogo): brilho **teal/branco** = aparável; **laranja** = não aparável. Os
esporos de dano são **amarelo-esverdeados com borda laranja** (zona: não se apara, sai-se de dentro). **Um aviso = uma
resposta**: um golpe com tempo sorteado (raiz, cetro) tem um **lampejo branco 0,2 s antes de descer**, sempre igual.

**Sem estado de veneno** (dev): todo "veneno" é **zona** (poça, névoa) que dói por tique **enquanto** o jogador está
dentro. Sair resolve. A névoa da respiração (`layout_pantano.md` 3) é a mesma coisa, em escala de área.

**Respiração** (a regra da área): os inimigos seguem o mesmo fôlego. **Dentro da névoa, o Fungo cospe mais** (intervalo
2,6 s → 1,6 s). O Sapo e o Aluno não mudam. As Folhas dormem enquanto a área expira (o papel fica pesado de umidade).

## 1. Fungo Cuspidor (comum; o "outra mecânica": dash e pogo) — anuncia o Rei
**Quem é:** um aluno que virou raiz. Um corpo curvado preso no chão, coberto por um **chapéu de cogumelo largo** (a
silhueta lembra um capuz de estudante). O chapéu respira (incha e murcha **no ritmo da área**). Não anda. É o inimigo
que **anuncia o chefe**: o mesmo chapéu, a mesma chuva de esporos, em pequeno.

| | Valor |
|---|---|
| Vida / postura / Eco | 90 / 30 / 40 |
| Dano | cuspe 61 (de longe, 0,8); poça de esporos 22 por toque (a cada 0,5 s, 2 s) |
| Alcance | vê a até 10 tiles, em linha reta (paredes bloqueiam) |
| Intervalo | 2,6 s entre cuspes; **1,6 s dentro da névoa** |

- **Cuspe em arco (laranja, não aparável):** o chapéu **incha 0,6 s** com um som de bolha (o aviso, `pantano_fungo_aviso`)
  e ele cospe uma bola de esporos em arco, mirando onde o jogador **está**. Ela estoura e deixa uma **poça** de 2 tiles
  por 2 s. Quem corre não leva; quem fica parado, sim.
- **De perto:** com o jogador a menos de 2 tiles, ele **fecha o chapéu** (0,2 s). Fechado, golpe de frente **não tira
  vida** (dev, 27/12). Por cima (golpe para cima, ou **pogo** no chapéu) o dano é normal e o pogo quica sempre. O
  **pesado** de frente só abre o chapéu. Fechado, não cospe.
- **Magia:** normal (ele não anda nem desvia). Golpe de misericórdia: o "de chão".
- **Onde:** M1 (a aula, no monte de raízes, sem perigo por perto), M2 (no toco da saída), M4 (na névoa), M6.

## 2. Sapo Saltador (comum; o "outra mecânica": esquiva)
**Quem é:** um sapo do brejo do tamanho de um cachorro grande, gordo, com bolhas de esporos nas costas e um **papo** que
acende em laranja. Salta longe.

| | Valor |
|---|---|
| Vida / postura / Eco | 130 / 45 / 55 |
| Dano | língua (agarrão) 77; pouso em cima do jogador 61 |
| Salto | até 6 tiles na horizontal, 3 de altura; atravessa o lodo |
| Ritmo | parado entre saltos 0,8–1,4 s (sorteado; o aviso do salto é sempre o mesmo) |

- **Salto em arco (laranja no pouso):** agacha **0,35 s** (som `pantano_sapo_agacha`) e salta na direção do jogador.
  Cair **em cima** dele machuca. No ar não se defende: o **pogo** nas costas dá o dano todo e o desequilibra (0,6 s).
- **Língua (agarrão, laranja, não aparável):** com o jogador a até 3 tiles na frente, o **papo incha 0,35 s** (brilho
  laranja e som molhado, `pantano_sapo_papo`) e a língua sai reta. Pegou: puxa e **prende 0,8 s**, 77 de dano. Errou: a
  língua fica **presa no chão 1,0 s**: golpe na língua tira o dobro de postura.
- **Parry** não funciona na língua (agarrão). A resposta é **sair de perto** (dash para trás ou pular por cima).
- **Lodo:** salta por cima; nunca cai nele. Golpe de misericórdia: o "de chão".
- **Onde:** M2 (dois, depois da aula da respiração), M6 (dois), M7 (dois, nas pedras). Primeiro Sapo: M2, chão plano,
  sem lodo no lugar do pouso dele (diretrizes 10.1).

## 3. Aluno Enlouquecido (comum; o duelista: parry)
**Quem é:** um Oráculo jovem com o manto de estudante rasgado, fungo nas costas e no ombro, um **livro aberto** numa mão
e um **estilete de escriba** comprido na outra. Anda devagar, lendo, murmurando.

| | Valor |
|---|---|
| Vida / postura / Eco | 220 / 50 / 60 (vida subiu no playtest de 27/12; o dano não mudou) |
| Dano | estocada 77; faísca do livro **61** (0,8, de longe) |
| Velocidade | anda 40, persegue 60 |
| Alcance | 2 tiles na frente; a faísca sai até uns 240 px |

- **"A lição decorada", sempre igual:** **duas batidas no livro** (0,25 s cada, som de papel `pantano_aluno_batida` e
  brilho **teal** no estilete) e, **0,15 s** depois, a **estocada**. Depois fica **0,9 s** relendo (a janela).
- **De longe:** se o jogador está fora dos 2 tiles e a até ~240 px, ele para, o livro acende em **teal** (0,5 s) e
  solta uma faísca. Dá para **aparar** (a faísca apaga e ele perde postura) ou sair da linha. Depois ele relê e,
  se o jogador chegou perto, começa a lição.
- O aviso real é curto, mas o compasso **nunca muda**: quem aprende **apara na estocada** e o parry **atordoa na hora**
  (ele deixa cair o livro) → golpe de misericórdia. Sem parry: sair dos 2 tiles na 1ª batida e entrar na releitura.
  Golpes leves não interrompem a lição; o pesado interrompe e tira o dobro de postura.
- **Errou três vezes seguidas:** vira a página (0,6 s, sem perigo) e recomeça a mesma lição.
- **Onde** (dev, 23/12): o **1º, sozinho**, no andar da entrada da M5 (col. 9; anda só nas col. 8–18, **sem chegar ao
  monta-cargas**): a aula do parry, em chão plano. O 2º na cripta. Nenhum na M3 (respiro) nem na M4 (a corrida até o
  Rei fica com um inimigo só).

## 4. Folhas Soltas (fraco, em grupo de 3; novo)
**Quem é:** as páginas que os alunos arrancaram de si. Dormem como papel no chão, entre outros papéis velhos.

| | Valor |
|---|---|
| Vida / postura / Eco | 25 / — / 8 cada (um golpe de espada) |
| Dano | mergulho 58 |
| Grupo | sempre 3, que mergulham **em fila**, 0,3 s uma depois da outra |

- **Acordar (aviso):** com o jogador a 5 tiles, **farfalham** (som `pantano_folhas_farfalhar`) e sobem 2 tiles,
  devagar (0,6 s).
- **Mergulho:** cada uma **para no ar e treme 0,4 s** (brilho branco-teal na borda) e mergulha em linha reta até onde o
  jogador estava. **Aparável:** a folha aparada vira pó. Errou: escorrega 1 tile pelo chão e sobe de novo.
- **Resposta:** um **golpe largo** (o pesado, o machado) pega duas de uma vez; ou **dash por dentro** da fila, que passa
  pelas três. Magia: uma bola mata uma folha.
- **Morte:** rasga ao meio (som `pantano_folhas_rasga`). Volta ao descansar, como todos.
- **Onde:** M5 (o dormitório, chão 8, **sem o Aluno junto**: os dois não estreiam juntos; dev, 23/12) e M9 (passarela do
  meio do Canal). Primeira vez: o dormitório, chão plano.

## 5. A Primeira da Turma (elite; M3, no alto da biblioteca)
**Quem é:** a melhor aluna da academia. Apagou **todos** os erros, e por isso **não erra duas vezes**. Uma Oráculo
jovem, alta e reta, de manto de estudante **limpo** (o único sem fungo), com um **livro fechado preso ao braço**, como um
escudo, e uma **régua de ferro** comprida. Cabelo preso, rosto sem expressão. Não é um Aluno maior: tem a silhueta
dela (postura de quem responde certo; o livro sempre na frente). Segue `proposta_elites.md` (vida e prêmio de elite).

| | Valor |
|---|---|
| Vida / postura / Eco | 520 / 110 / 300 |
| Dano | régua 92; página arremessada 74 (de longe); avanço com o livro 92 |
| Lugar | galeria do alto da biblioteca (M3, chão 10, 20 × 14 tiles), fora do caminho; vista de baixo |
| Prêmio | a Memória **Lição Decorada** (1 espaço) |

**Golpes (todos com aviso e som próprios):**
1. **Régua (aparável, teal):** ergue a régua (0,45 s) e desce. Parry tira 1/4 da postura.
2. **Página arremessada (de longe, laranja):** arranca uma folha do livro (0,5 s, som de papel rasgando) e a joga em
   linha reta. Pula-se ou dá-se dash.
3. **Avanço com o livro (laranja):** fecha o livro na frente do corpo (0,5 s) e avança 4 tiles empurrando. Pula-se por cima.

**A regra dela ("não erra duas vezes"):** ela conta os golpes do jogador. O **mesmo tipo de golpe três vezes seguidas**
(leve, pesado, para cima, para baixo/pogo, magia) é **aparado e devolvido** na terceira (ela vira o livro, brilho
branco, e o jogador leva 74 e recua). Marcas de giz no livro mostram quantas vezes o mesmo golpe veio (1, 2: a terceira
é a que ela pega). Ela obriga a usar tudo: leve, pesado, para cima, pogo, magia.
- **Abaixo de 50%:** **larga o livro** (cai no chão da galeria) e passa a **errar**: perde a regra, os golpes ganham
  0,1 s de aviso a mais e ela tropeça depois do avanço (0,8 s de janela). É a hora de bater.
- **Prêmio: Lição Decorada** (Memória, 1 espaço): **janela do parry 40% maior, golpes do jogador com 15% menos de dano**.
  Grava `primeira_da_turma_vencida` e não volta.
- Golpe de misericórdia: o "de chão".

## 6. Rei dos Esporos (chefe, Trono dos Esporos, sala M8)
**Quem é:** o **Reitor** da academia, o primeiro a apagar a própria memória (os alunos copiaram o mestre). Um corpo grande
e curvado, sentado no trono do auditório, **fundido a ele** por raízes. Na cabeça, um **chapéu de fungo largo e recortado**
que parece uma coroa; na mão, o **bastão de reitor** coberto de fungo (o cetro). **É o pulmão do Pântano:** a área inteira
respira com ele. Na fase 2 arranca as raízes e levanta: fica alto (~3 tiles), lento e pesado.

| | Valor |
|---|---|
| Vida / postura / Eco | 1300 / 150 / 700 |
| Dano | cetro 110; raiz 92; pisão 92; salto 83; chuva 74 (+ poça 22 por toque); esporo teal 74; sacudida 55; névoa 46 a cada 1,2 s |
| Fase 2 | a 2/3 da vida (arena inteira) |
| Fase 3 | abaixo de 1/3 da vida |
| Testa | **lutar no alto** (pulo e, depois, o pogo) e o **parry com tempo sorteado** (raiz, cetro) |
| Iniciativa | **reativo** (diretrizes 1.21: chefe do começo da rota): a posição do jogador chama os golpes |

### Fase 1 (100% → 2/3): de longe, do trono
Ele **não sai do trono** (col. 0–4). Entre os golpes, ~1,2 s.
1. **Chuva de esporos (laranja):** o chapéu incha (0,6 s, som `pantano_rei_incha`) e ele lança **3 bolas** em arco: onde
   o jogador está, à frente e atrás. Deixam **poças** por 3 s.
2. **Esporo teal (aparável):** uma bola **teal**, lenta, em linha reta (aviso: o chapéu acende teal 0,5 s). O **parry
   devolve** a bola: acerta o Rei e tira **1/3 da postura**. Três devolvidas quebram a postura: ele fica tonto no trono.
3. **Respirar (a névoa):** é a **mesma respiração da área**, no mesmo tempo: **inspira 2 s** (o som grave de todas as
   salas; os esporos da arena correm para ele) e **expira 4 s**: névoa no **chão inteiro** até **2 tiles**. As
   **galerias** (3 acima do chão) ficam fora dela: a hora de **lutar no alto**. Quem aprendeu a área já sabe o golpe.
4. **Raiz segurada (aparável, teal):** uma raiz marca o chão embaixo do jogador (brilho teal que cresce) e **segura
   0,4 a 1,0 s** (sorteado, tremendo); **0,2 s antes de subir, um lampejo branco** (sempre o mesmo, som
   `pantano_rei_raiz_lampejo`). Sobe 2 tiles. Parry no lampejo **quebra a raiz** (1/4 de postura). Nas galerias, a raiz
   sai da parede embaixo delas.
- **Sacudida (laranja):** com o jogador a menos de 2 tiles por mais de 1 s, ele **sacode** os esporos (aviso 0,3 s,
  raio de 2 tiles, empurra). Ficar colado batendo não é de graça.
- **Magia:** normal no corpo.

### Fase 2 (2/3 → 1/3): de perto, na arena inteira
- **Troca de fase:** arranca as raízes (2 s, não toma dano); o trono **racha**; ele **levanta** e anda (55 px/s) pela arena inteira.
1. **Cetro segurado (aparável, teal):** ergue o bastão e **segura 0,4 a 1,1 s**; **lampejo branco 0,2 s** antes de
   descer, num golpe largo de 3 tiles. Parry tira **1/2 da postura**.
2. **Pisão (laranja):** **aviso de 0,45 s** (o pé sobe devagar e o chapéu pisca em laranja, som `pantano_rei_pisao_aviso`)
   e pisa. **A surpresa é a onda**, não o golpe: uma onda de esporos corre pelo chão para os dois lados (raio 3, até
   1 tile de altura), **0,25 s** depois da pisada. Pula-se a onda. Depois fica **parado 1,2 s** (a janela).
3. **Salto até a galeria (laranja):** com o jogador mais de 1,5 s numa galeria, ele **agacha 0,5 s** e salta até
   embaixo dela, com uma onda como a do pisão.
4. **Respirar** continua, mais curto (**expira 3 s**), e a chuva volta, uma bola por vez, entre os golpes.

### Fase 3 (abaixo de 1/3): o mesmo chão, mais rápido
- Anda a 90 px/s, pausa 0,55 s entre golpes, a expiração dura 4,5 s e três raízes sobem no mesmo lampejo. Se o jogador está longe ou no alto, o salto entra mais cedo.
- **Postura quebrada** (parry no cetro e na raiz, pesado na janela do pisão): cai de joelhos → **golpe de misericórdia**
  de chefe (por enquanto o do Guardião, `mercy_guardiao`, como o Carrasco).

**Mistura:** de longe (chuva), zona (névoa, poças), segurado (raiz, cetro), lento que bate rápido (pisão),
anti-esconderijo (salto). **Aparáveis:** esporo teal, raiz, cetro. **Não aparáveis:** chuva, névoa, pisão e onda,
salto, sacudida. **Música:** a do chefe ainda não existe (prompt em `prompts_audio.md`, três fases); até lá, a do
Guardião (`guardiao_1` na fase 1, `guardiao_2` a partir da fase 2). Entra quando a luta começa e para na morte. **Vencido:** **o Pântano para de respirar, para sempre** (grava
`pantano_respiracao_parada` junto do `DEFEATED_FLAG := "rei_dos_esporos_vencido"`); o fungo da arena cai como neve;
**Pulo Duplo** + **Fragmento da Chama I** + Eco (cerimônia: `layout_pantano.md` 8).

## 7. Checklists (diretrizes 11.2 e 11.3)

### 7.1 Inimigos (11.2)
| | Fungo | Sapo | Aluno | Folhas | Primeira da Turma |
|---|---|---|---|---|---|
| Faixa e classe; dano calculado | F2 comum: 61 / 22 | F2 comum: 77 / 61 | F2 comum: 77 | F2 fraco: 58 | F2 forte: 92 / 74 |
| Todo ataque com aviso visual **e** sonoro; maior para golpe maior | chapéu incha 0,6 s + bolha | agacha 0,35 s; papo 0,35 s + som molhado | duas batidas (0,5 s) + papel | farfalhar; tremor 0,4 s | régua 0,45 s; página 0,5 s; livro 0,5 s |
| Resposta principal anotada | dash, pogo, magia | sair de perto, língua presa | parry no compasso | golpe largo, dash por dentro | variar os golpes |
| Sons próprios (golpe, dano, morte) | `pantano_fungo_*` | `pantano_sapo_*` | `pantano_aluno_*` | `pantano_folhas_*` | `pantano_primeira_*` |
| Dá para vencer sem dano | ☐ conferir jogando | ☐ | ☐ | ☐ | ☐ |

### 7.2 Chefe (11.3)
- [x] Diz qual habilidade testa: lutar no alto e o parry de tempo sorteado.
- [x] 3–6 ataques por fase (fase 1: chuva, esporo teal, respirar, raiz; fase 2: cetro, pisão, salto, respirar); a fase 2
  muda o ritmo (do trono ao chão); vários golpes não se resolvem com parry (chuva, névoa, pisão, salto).
- [x] Dano na faixa F2 (74–110 em volta de 92; névoa 46 de apoio).
- [x] Âncora a 2 salas (M4 → M5 → M8); corrida estimada em ~25 s do robô (`layout_pantano.md` 4.3); atalho: o monta-cargas.
- [x] Porta da arena anuncia o chefe (o fungo em volta do portão incha e murcha com a respiração); arena sem distração.
- [x] Sem dano injusto: todos os golpes têm aviso; a raiz e o cetro têm o lampejo fixo de 0,2 s; nada nasce em cima do
  jogador (a raiz marca o chão antes).
- [ ] Medir: `difficulty_check` (dano) e `boss_run_check` (corrida), quando as salas existirem.

## 8. O que isso pede no código
- Cada inimigo é uma **subclasse** de `EnemyBase` em `scripts/enemy/pantano_*.gd` (sem mexer no `enemy_base.gd`), com
  `tier = F2` e `threat` da tabela; dano pelo `CombatCalculator.enemy_damage(tier, threat, peso)`.
- **Cuspe e chuva:** projétil em arco `pantano_cuspe` (Layer 32 / Mask 4 + 16, não aparável) que cria a **poça**
  `pantano_nuvem` (dano por tique, tempo de vida).
- **Esporo teal:** projétil `pantano_esporo` aparável; no parry, troca de camada e volta no Rei.
- **Respiração:** um nó por sala, `PantanoBreath` (`scripts/world/pantano_breath.gd`), que segue um relógio **comum a
  todas as salas** (o tempo de jogo, para o ciclo não recomeçar a cada porta) e liga as **névoas** (`pantano_mist`,
  46 a cada 1,2 s, o 1º segundo de graça) sobre os trechos marcados no mapa. Lê `pantano_respiracao_parada` e desliga
  para sempre. O Rei usa o mesmo relógio. Os Fungos escutam o sinal da névoa para cuspir mais.
- **Agarrão do Sapo:** `strike(area, dano, false)` e o player preso 0,8 s (`PlayerTransition.hold()`) ❓.
- **A Primeira da Turma:** guarda o tipo do último golpe recebido (o `PlayerCombat` sabe qual é); na terceira
  repetição, devolve (dano e recuo no player). Prêmio pela `memory_catalog.gd` (só acrescentar).
- **Testes** (`tests/pantano_enemies_check.gd`): o cuspe e a língua não são aparáveis; o esporo teal aparado volta e tira
  postura; o parry no compasso atordoa o Aluno; a elite devolve o 3º golpe igual e perde a regra abaixo de 50%; a névoa
  não passa de 2 tiles nem chega às galerias; o Rei morre, grava as duas marcas e a respiração para.

## 9. O que isso pede de arte e som
Prompts em inglês na etapa 2 (`prompts_arte_pantano.md`, `prompts_audio.md`), dizendo quais imagens anexar. Paleta da
art_bible; teal = aparável, laranja = não aparável; o verde-amarelado dos esporos com controle. Personagens marcantes
(dev): a Primeira da Turma e o Rei seguem o cuidado da Liriel e da Elowen, nada genérico.
- Fungo: parado (respirando), inchar, cuspir, fechar o chapéu, apanhar, atordoado, murchar.
- Sapo: parado, agachar, saltar, pousar, papo, língua, língua presa, apanhar, atordoado, morrer.
- Aluno: andar lendo, duas batidas, estocada, reler, virar a página, apanhar, atordoado (livro caindo), morrer.
- Folhas: dormindo no chão, subir, tremer, mergulhar, rasgar.
- A Primeira da Turma: guarda com o livro, régua, arrancar e jogar a página, avanço com o livro, devolver o golpe (o
  livro vira), largar o livro, tropeçar, apanhar, atordoada, morrer.
- Rei: sentado (respirar, inchar, lançar, inspirar/expirar, raiz), levantar, em pé (andar, cetro erguido e golpe,
  pisão, agachar e saltar), atordoado, morte em duas partes; coroa e trono como peças separadas.
- Até a arte chegar: formas simples em código, com a cor certa de cada aviso.
