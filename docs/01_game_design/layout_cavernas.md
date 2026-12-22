# Layout das Cavernas de Cristal

> **Status (17/12/2026): PROPOSTA, respostas do dev na seção 8; falta o ok final.** Nada foi construído.
> **Para ver desenhado:** `layout_cavernas.png` (ou `layout_cavernas.html` no navegador), gerado dos mapas por
> `python3 tools/levels/cavernas/render_layout.py`. Os mapas ASCII abaixo são os
> mesmos arquivos de `tools/levels/cavernas/` (1 caractere = 1 tile de 32 px); as cenas vão sair de
> `tools/levels/build_cavernas.gd`. Perguntas ao dev: seção 8.
> Base: `mapa_mundo.md` (seção 4 e o mapa de salas K1–K8), GDD 3.2 (item 3), `planejamento_futuro.md` (seções 2 e 3),
> `roteiro_subtexto.md` (3.6 Nara, 3.8 etapa 4 da Elowen). Mesmo formato do `layout_santuario.md`.
> Inimigos em detalhe: `inimigos_cavernas.md`.

## 1. O que as Cavernas são

Os **laboratórios dos Oráculos**: aqui as memórias eram tiradas das pessoas e **cristalizadas**. O trabalho parou, mas os
cristais não: eles **ainda repetem as vozes** que guardam, em pedaços, quando alguém passa perto. É a primeira área depois
do Santuário que é **dos Oráculos por dentro** (o Pântano é a escola deles; aqui é a oficina). A emoção é **fascínio e
desconforto**: tudo brilha bonito, e tudo o que brilha é alguém que foi tirado de si.

Fica a leste e abaixo do Santuário, depois da Fenda (S4, precisa de Dash). Desce em dois braços:
o **braço de cima** (K1 → K2 → K3), com o Lapidário e as Lâminas, e o **braço de baixo** (K1 → K4 → K5 → K7), que leva
ao Cristal Vivo. O K6 e o K8 saem do braço de baixo para o sul (Elowen e a Descida Fria).

```
 Santuário                [K3] Poço Cristalino ⚓ ──(Garra, no alto)──► Arquivo Silente (só mostrado)
 [S4] Fenda Leste             ▲
    │ (vão de dash)            │
    ▼                          │
 [K1] Galeria Refratária ──► [K2] Mina dos Lapidários (Lapidário, túmulo das Lâminas)
    │ chaminé lisa (Garra) → Fragmento de Memória
    │ poço no chão
    ▼
 [K4] Laboratório (Nara) ──► [K5] Criptas Cristalinas ⚓ (proposta) ── canto escuro (Lamparina)
    │ cristal (Investida)          │ queda (paredes lisas: volta só com a Garra)
    │ poço no chão                 ▼
    ▼                           [K7] Coração Refletido (Cristal Vivo → Garra + Fragmento II)
 [K6] Salão dos Espelhos (Elowen, etapa 4)
    │ descida
    ▼
 [K8] Descida Fria ──(gelo, fechado)──► Cidade Afundada (só mostrado)
```

### Ordem em que o jogador vê as coisas (primeira visita)
1. **S4**: passa a Fenda com pulo + dash e entra pela porta da direita (hoje fechada por entulho; o chat A abre).
2. **K1**: letreiro "Cavernas de Cristal — Galeria Refratária". Sai numa prateleira alta e vê a galeria inteira embaixo:
   o primeiro **Golem**, um **Prisma** no alto da outra ponta e uma chaminé lisa com um brilho lá em cima (Garra).
3. Escolhe: **K2** (a porta alta da direita, que pede subir sob os disparos do Prisma) ou **o poço do chão** (K4).
   As duas são naturais; o mapa não diz qual. O K2 tem o mini-chefe (o jogador pode deixá-lo para depois).
4. **K4**: o Laboratório, baixo e comprido. **Nara** sentada num canto, entre cristais que repetem a voz dela. O primeiro
   **Eco Retido** (o duelista). Um cristal grosso no fundo da parede esquerda, com um brilho atrás (Investida).
5. **K5**: as criptas, e a queda para o chefe, com luz subindo de baixo.
6. **K7**: o Cristal Vivo. Vencido: a **Garra**. Sobe-se de volta pela própria queda (paredes lisas).
7. Com a Garra: a chaminé do K1 (Fragmento de Memória), o alto do K3 (até a boca do Arquivo, fechada) e a alcova do K3.

### Tamanhos: mapa × jogo
O mapa do mundo é em telas e é aproximado. As Cavernas ficam **menores no jogo que no mapa** (como a S6 do Santuário):
salas de 5 × 3 telas, cheias, levariam mais de um minuto para atravessar, e aqui a graça é a luta e a subida.

| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| K1 Galeria Refratária | 5 × 3 | 96 × 22 (+ chaminé de 12) | 4 × 1,6 (+1) | a galeria mostra a área inteira de cima |
| K2 Mina dos Lapidários | 4 × 2 | 72 × 18 | 3 × 1,3 | arena de mini-chefe (larga, sem buracos) |
| K3 Poço Cristalino | 2 × 9 | 32 × 56 | 1,3 × 4,1 | **metade**: a subida com a Garra fica em ~15 s |
| K4 Laboratório | 5 × 3 | 96 × 8 (+ poço de 10) | 4 × 0,6 | baixa e comprida: uma galeria de bancadas |
| K5 Criptas Cristalinas | 4 × 3 | 72 × 18 | 3 × 1,3 | dois andares de criptas |
| K6 Salão dos Espelhos | 4 × 2 | 72 × 14 | 3 × 1 | |
| K7 Coração Refletido | 6 × 3 | 56 × 16 (+ poço de 8) | 2,3 × 1,2 | arena de chefe; o tamanho do mapa conta o poço de cima |
| K8 Descida Fria | 2 × 7 | 32 × 47 | 1,3 × 3,5 | **metade**, como o K3 |

## 2. Inimigos (inimigo → ritmo → resposta)

Regra do dev (16/12): um inimigo em que o **parry é a melhor resposta** e um em que **outra mecânica é melhor**.
Detalhe, números e o que cada um pede no código: `inimigos_cavernas.md`. Nomes provisórios (❓).

| Inimigo | Ritmo | Pune | Resposta principal | Onde |
|---|---|---|---|---|
| **Golem de Cristal** | **lento que bate rápido** | ficar colado trocando golpes | **distância**; entrar **depois** do golpe com o pesado | K1, K4, K6 |
| **Eco Retido** (o fantasma) | **golpe com eco** (o golpe se repete 0,45 s depois, no mesmo lugar) | esquivar e voltar logo; trocar golpes | **parry** (desfaz o eco e atordoa) | K1, K4, K5 |
| **Prisma Vigia** (o cristal que reflete magia) | **de longe** (feixe carregado, laranja) | ficar parado; usar magia (ela volta) | **dash** entre os disparos, cobertura, **golpe pesado** de perto | K1, K4, K5, K6 |
| **Lapidário** (mini-chefe, K2) | sequência quebrada + estocada laranja + corte segurado | apertar no ritmo; pânico | contar os cortes; parry no último; pular a estocada | K2 |
| **Cristal Vivo** (chefe, K7) | mão lenta que bate rápido + reflexo duelista (segurado) + espinhos (zona) + feixe | ficar no mesmo lugar; magia no corpo | sair da mão; **parry** no reflexo abre o núcleo; magia só no núcleo aberto | K7 |

Por sala, a regra "um de cada" vale **em cada sala com luta** (K1, K4, K5, K6), não só na área.

## 3. Regras de design conferidas

| Regra | Como as Cavernas cumprem |
|---|---|
| Nada flutua | prateleiras e beirais presos nas paredes (K1, K2, K5); os beirais soltos (`-`) são vigas de mina, presas por escoras na arte; o corredor dos espelhos (K6) desce do teto; a bancada caída (K4) apoia no chão; os pilares da arena (K7) saem do chão |
| Nada "recortado por um quadrado" | as vigas de descanso do K3 saem da parede; os nichos (K1, K3) são cavados na rocha; o gelo do K8 é parte do chão |
| Máx. ~4 correntes por tela | as Cavernas **não usam correntes** (é mina, não ruína): vigas de madeira com escoras no lugar |
| Quem cai sempre volta | não há abismo (`KillZone`). Cada queda de poço tem o **Sopro do Eco** de volta (K1↔K4, K4↔K6, K6↔K8) ou beirais; a **única** queda sem volta imediata é a do chefe (K5 → K7), que se abre na hora da luta e se sobe com a Garra |
| Cura é rara | 2 Veios de Âmbar: fundo do K8 (beco) e o canto escuro do K5 (Lamparina). Proposta: um 3º na alcova do K3 (Garra) |
| Itens importantes têm cerimônia | Garra + Fragmento II (K7) e as Lâminas Gêmeas (K2), com `ItemGetSequence` |
| Beco sem saída tem recompensa | K1 chaminé → Fragmento de Memória; K4 atrás do cristal → Fragmento de Memória; K5 canto escuro → Veio de Âmbar; K8 fundo → Veio de Âmbar + lápide; K6 beco do Golem (col. 0–4, parede rachada) → **Sede da Lâmina** (22/12); K6 alto da direita (vigas, lajes e um pulo com dash até o nicho, col. 50–55, linha 4) → **Coração de Eco**; K8 patamar da linha 25, parede rachada (col. 28) → **Fôlego Arcano**; K3 alcova → Veio de Âmbar (ou o cristal da Nara, seção 8) |
| Mostrar antes de alcançar | K1 chaminé lisa com brilho; K3 o alto do poço (a boca do Arquivo, com luz e páginas caindo); K4 o cristal grosso (Investida) com o brilho atrás; K5 o canto escuro (Lamparina); K8 o gelo do fundo, com a luz fria da Cidade passando |
| Cada habilidade abre ≥ 3 lugares, 1 numa área antiga | a **Garra** abre aqui a chaminé do K1, o alto e a alcova do K3 e a saída do K7. Na área antiga: ❓ (Ruínas e Santuário não são deste chat; seção 8) |
| Travas legíveis | parede lisa (Garra): pedra polida com riscos de garra; cristal (Investida): bloco grosso translúcido; escuro (Lamparina): a névoa preta das Ruínas; gelo (Cidade): azul-branco, sem brilho teal |

## 4. Medidas usadas

Pulo sobe ~3 tiles **só para cima de plataforma vazada** (`-`); um bloco sólido sobe no máximo **2** (o teste de rota
conferiu em 17/12 e os degraus foram corrigidos). Vão sem dash ≤ ~6,5 tiles; com dash no alto do pulo ~8.
Coordenadas: `fy(r) = 11 + 32r` (topo do chão da linha r), player em pé em `fy(r) − 28`, centro da coluna `32c + 16`.
Poço com Sopro do Eco: o beiral de baixo fica **3 linhas** abaixo da boca (como no Santuário).

**Garra** (`PlayerClaw`, 18/12): agarrar a parede e escorregar devagar, pular da parede para o
outro lado ou para cima. A subida "de Garra" usa **chaminés de 4 tiles** (pula-se de uma parede para a outra) e
**paredes altas com vigas atravessáveis** (`-`) a cada ~12 linhas (descanso: passa-se por baixo subindo e para-se em cima;
um bloco sólido grudado na parede lisa bloquearia a subida, porque o pulo da parede sobe ~3 linhas). Os lugares da Garra ficam **10 ou mais linhas**
acima do ponto mais alto que se alcança sem ela.

## 5. As salas

**Perigos (22/12, diretrizes HK, seção 8; aprovado pelo dev).** Colunas e linhas dos mapas abaixo:
| Sala | Perigo | Onde | Papel |
|---|---|---|---|
| K1 | cristal que cai | col. 7, teto (linha 1) | o primeiro: lugar seguro, sem inimigo |
| K4 | cristal que cai | col. 30, teto (linha 12) | sobre o Golem: dá para derrubar nele |
| K4 | cristal que cai | col. 78, teto (linha 12) | no caminho das Criptas |
| K5 | cristais cortantes | cols. 58–61, chão 18 | antes do Prisma, fora do caminho do chefe |
| K5 | cristal que cai | col. 54, teto (linha 0) | galeria alta, antes do escuro |
| K6 | cristais cortantes | cols. 4–5, chão 5 | prateleira do Último Eco (Fase 6): pulo + dash da viga da linha 5 |
| K6 | cristal que cai | col. 64, teto −2 | em cima da última laje da subida do Coração de Eco |
| K6 | cristais cortantes | cols. 56–57, chão 14 | depois do teto espelhado (embaixo dele o pulo não passa) |

As arenas (K2, K7) ficam sem perigos.

Legenda (a das Ruínas e do Santuário, mais as letras novas): `#` pedra · `-` viga atravessável · `p` onde o player
nasce (só para testar a sala sozinha) · `a` Veio de Âmbar · `r` Fragmento de Memória · `k` Âncora.
**Novas:** `L` parede lisa (sólida; trava da Garra) · `X` cristal grosso (sólido; trava da Investida) · `E` escuro
(trava da Lamparina) · `Z` gelo (sólido; a saída para a Cidade, fechada) · `M` cristal que reflete (sólido, arte de
espelho) · `P` pilar de cristal que quebra (K7) · `Y` portão de cristal (abre com o Lapidário vencido) ·
`g` Golem de Cristal · `f` Eco Retido · `c` Prisma Vigia · `b` Lapidário · `V` Cristal Vivo · `T` túmulo das Lâminas ·
`n` lugar da Nara · `w` lugar da Elowen (etapa 4) · `C` lugar do Cálamo · `l` lápide.
Portas, poços, Sopro do Eco, letreiros, lápides e decoração ficam no código do gerador, como no Santuário.

### K1 — Galeria Refratária (4 × 1,6 telas)
- **Objetivo:** a porta da área. Mostrar **de cima** os três inimigos e as duas saídas; o primeiro Golem num chão largo.
- **O que o jogador vê:** sai da porta numa **prateleira alta** (chão 10) e a galeria se abre embaixo: chão de pedra
  escura com veios de cristal, colunas de cristal crescendo das paredes (fundo), a luz teal vindo de baixo. Na ponta da
  direita, no alto, a porta da Mina com um **Prisma** de guarda. Acima da porta de entrada, uma **chaminé de pedra polida**
  com um brilho dourado lá em cima.
- **Caminho:** desce da prateleira (3 beirais na col. 20–23 para voltar). No chão (22): o **Golem** (col. 30) e, depois
  do poço, um **Eco Retido** (col. 60). Duas saídas:
  - **poço no chão** (col. 44–47) → K4, com Sopro do Eco para voltar;
  - **porta alta da direita** (chão 14) → K2: sobe por dois beirais (col. 68–74) **sob os feixes do Prisma** (col. 88).
- **Lápide:** na prateleira da entrada (col. 10), o que eram as Cavernas (texto depois, pelo guia de escrita).
- **Cálamo (dev, 17/12):** aparece aqui, **no começo da área**, na prateleira da entrada (col. 16), desenhando a galeria
  lá de cima, sem descer (`NpcSpot` com `npc_id = "calamo"`). As falas são do chat A. Mais adiante ele volta num 2º lugar
  (proposta: o alto do K8, olhando a Descida Fria; seção 8).
- **Saídas:** esquerda → S4 (porta `door_left`, entrada `porta_dir` lá, pelo contrato); direita → K2; poço → K4.
- **Visível e inalcançável:** a **chaminé lisa** (col. 0–3, sobe 12 linhas do teto) e, no alto, o nicho com um
  **Fragmento de Memória** (col. 8). Só com a **Garra**.

```
# coluna -6 linha -16
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
#####L..........############################################################################################
#####L..........############################################################################################
#####L........r.############################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L....L#################################################################################################
#####L................................................................................................######
#####L................................................................................................######
#####L................................................................................................######
#####L................................................................................................######
#####L................................................................................................######
......................................................................................................######
......................................................................................................######
......................................................................................................######
.........p......l.....C...............................................................................######
##########################----..............................................................................
##########################..................................................................................
##########################..................................................................................
##########################----................................................................c.............
##########################........................................................##########################
##########################........................................................##########################
##########################----................................................----##########################
##########################........................................................##########################
##########################........................................................##########################
##########################----................................................----##########################
##########################........................................................##########################
##########################..........g.............................f...............##########################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
```

### K2 — Mina dos Lapidários (3 × 1,3 telas)
- **Objetivo:** a arena do **Lapidário** (mini-chefe) e o **túmulo das Lâminas Gêmeas**.
- **O que o jogador vê:** uma mina larga, de teto baixo, com **trilhos** e carrinhos tombados, pilhas de cristal cortado em
  facetas perfeitas (fundo) e bancadas de lapidar. No fundo à direita, um **portão de cristal** fechado e, à frente dele,
  um volume coberto de cristal bruto (o túmulo, ainda fechado).
- **Caminho:** entra por um degrau alto (chão 9) e desce à arena (chão 18; beirais na col. 10–12 para voltar). O
  Lapidário está **de costas, lapidando**: a luta começa quando o jogador desce, e a **arena tranca** (a porta da
  esquerda se fecha com cristal) até ele cair (dev, 17/12).
- **Vencido:** o cristal sobre o túmulo **se parte** e mostra a lápide; o **portão de cristal** (col. 71) se desfaz e
  abre o caminho do K3. O túmulo (`T`, col. 66) fica sobre o degrau da direita (chão 14), que se sobe por uma viga
  (col. 56–59). Cerimônia das Lâminas: Tarefa 3. O túmulo é da **aprendiz do Lapidário** (dev, 18/12, opção A): ela pediu
  que ele cortasse dela o próprio ofício; ele cortou e guardou as lâminas dela aqui (lápide `tumulo_laminas`).
  Textos aprovados pelo dev (18/12): a lápide (`data/lore/tumulo_laminas.tres`) e a lore das Lâminas
  (`data/items/laminas_gemeas.tres`).
- **Saídas:** esquerda → K1; direita → K3 (depois do Lapidário).
- **Visível e inalcançável:** o túmulo coberto e o portão, desde a entrada.

```
# coluna -6 linha -8
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
..............................................................................######
..............................................................................######
..............................................................................######
.........p....................................................................######
################---...........................................................######
################.............................................................Y......
################.............................................................Y......
################---..........................................................Y......
################........................................................T....Y......
################....................................................################
################---...........................................------################
################....................................................################
################..........................b.........................################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
```

### K3 — Poço Cristalino (1,3 × 4,1 telas, sobe)
- **Objetivo:** a **Âncora** do braço de cima (recompensa do Lapidário) e o **"eu já vi isso!"** da Garra: um poço altíssimo
  de paredes lisas que leva ao Arquivo.
- **O que o jogador vê:** um poço vertical de cristal claro, com a Âncora no fundo e **páginas soltas caindo** devagar lá do
  alto, onde uma luz quente (dourada, de lamparina) aparece numa abertura. As paredes são lisas e brilham.
- **Caminho:** entra embaixo (chão 6), descansa. Duas vigas (linhas 3 e 0) sobem um pouco; dali para cima, só com a
  **Garra**: as duas paredes lisas, com vigas atravessáveis (linhas −24 e −38) para descansar. À direita, duas vigas
  (linhas 0 e 3) levam do chão à parede; à esquerda, um degrau de pedra no chão (cols. 6–7) e uma viga no batente
  da porta (linha 1, batente liso).
- **Com a Garra:** uma **alcova** na parede esquerda (linha −27) com um Veio de Âmbar (ou o cristal da Nara: seção 8),
  e a **boca do Arquivo** no alto (col. 12–19), fechada por entulho até o Arquivo Silente existir.
- **Saídas:** esquerda → K2; alto → Arquivo Silente, sala Q1 (Garra; **fechada** nesta rodada).
- **Visível e inalcançável:** a luz e as páginas lá em cima.

```
# coluna -6 linha -54
##################........##################
##################........##################
##################........##################
##################........##################
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L...........................#####L#####
#####L...........................#####L#####
#####L...........................#####L#####
#####L...........................#####L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#.....................................L#####
#.....................................L#####
#.....................................L#####
#.a...................................L#####
#####L................................L#####
#####L................................L#####
#####L#####...........................L#####
#####L#####...........................L#####
#####L#####...........................L#####
#####L#####...........................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
#####L................................L#####
######................................######
######................................######
######..........................------######
######................................######
......................................######
................................------######
......................................######
..........p.........k.................######
############################################
############################################
############################################
############################################
############################################
############################################
```

### K4 — Laboratório (4 × 0,6 telas)
- **Objetivo:** o coração da área (cruza as três saídas do braço de baixo); **Nara**; o primeiro Eco Retido com espaço.
- **O que o jogador vê:** uma galeria **baixa e comprida** de bancadas de pedra, com moldes de cristal pela metade,
  ferramentas de lapidar e **cubas** onde cristais crescem em volta de alguma coisa que não se vê direito. Os cristais
  das bancadas **repetem frases** quando o jogador passa (seção 6). Na esquerda, num canto, **Nara**, sentada entre
  cristais que repetem a voz dela.
- **Caminho:** cai do poço do K1 (col. 44–47) no meio da sala; beirais na col. 40–43 (linhas 17 e 14) levam de volta ao
  poço (Sopro do Eco). Para a **esquerda**, o Golem (col. 30) e a Nara (col. 8); para a **direita**, uma bancada caída (col. 58–71) que é cobertura contra o **Prisma** no degrau de trás (col. 74; 22/12: em cima dela ele atirava em quem levantava da Âncora) e um **Eco Retido** (col. 84) perto da
  porta do K5. No chão, à esquerda, o **poço para o K6** (col. 20–23).
- **Saídas:** poço de cima → K1; direita → K5; poço do chão → K6.
- **Visível e inalcançável:** na parede da esquerda, atrás da Nara, um **cristal grosso** (`X`, col. −2 a −1) com um
  **Fragmento de Memória** brilhando do outro lado. Só com a **Investida** (Vale dos Colossos).

```
# coluna -6 linha 2
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
##################################################....######################################################
######................................................##..............................................######
######................................................##..............................................######
######............................................----##..............................................######
######................................................##..............................................######
#...XX................................................##................c...................................
#...XX............................................----##............##########..............................
#...XX..............................................................##########..............................
#.r.XX........n.....................g..............p........k...##################........f.................
##########################....##############################################################################
##########################....##############################################################################
##########################....##############################################################################
##########################....##############################################################################
##########################....##############################################################################
##########################....##############################################################################
##########################....##############################################################################
```

### K5 — Criptas Cristalinas (3 × 1,3 telas)
- **Objetivo:** descanso antes do chefe e a **descida para o Cristal Vivo**; um canto escuro para a Lamparina.
- **O que o jogador vê:** paredes cheias de **nichos com caixões de cristal**, cada um com uma silhueta dentro (não se vê
  quem). Embaixo, um buraco largo no chão de onde sobe a luz teal mais forte da área, com um zumbido grave.
- **Caminho:** entra pela esquerda (chão 18): a **Âncora** (col. 6). Um Eco Retido no meio (col. 28) e um
  Prisma no fim (col. 66). As **criptas** sobem em escada (topos nas linhas 16, 14 e 12, de 2 em 2) e uma plataforma
  vazada (linha 9) leva à **galeria alta**, com outro Eco Retido (col. 44); na ponta direita da galeria, **escuro total**
  (`E`, col. 58–71): sem a Lamparina, o jogador não passa (a névoa preta das Ruínas, que empurra de volta). Com ela: um
  **Veio de Âmbar** (col. 70).
- **A queda:** o buraco do chão (col. 50–53) é a entrada da arena. As paredes dele são **lisas**: depois de cair, só se
  sobe com a Garra. Na beirada, uma lápide ou um aviso visual (cristais rachados em volta) diz que é caminho sem volta.
- **Saídas:** esquerda → K4; queda → K7.
- **Visível e inalcançável:** o canto escuro, com um brilho âmbar bem fraco lá dentro.

```
# coluna -6 linha -6
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######..........................................................EEEEEEEEEEEEEE######
######..........................................................EEEEEEEEEEEEEE######
######..........................................................EEEEEEEEEEEEEE######
######..........................................................EEEEEEEEEEEEEE######
######............................................f.............EEEEEEEEEEEEaE######
######....................................------------------------------------######
######........................................................................######
######........................................................................######
######............................########....................................######
######............................########....................................######
..........................################....................................######
..........................################....................................######
..................########################....................................######
.........p........########################......f.......................c.....######
#######################################################L....L#######################
#######################################################L....L#######################
#######################################################L....L#######################
#######################################################L....L#######################
#######################################################L....L#######################
#######################################################L....L#######################
```

### K6 — Salão dos Espelhos (3 × 1 telas)
- **Objetivo:** o lugar da **Elowen (etapa 4)**; a sala dos Prismas (a lição "magia aqui volta").
- **O que o jogador vê:** um salão com o teto de **cristal espelhado**: o corredor do meio (col. 40–55) tem o teto baixo
  feito de um cristal que **reflete o Vagante de cabeça para baixo**, andando junto. Antes do corredor, de venda,
  **Elowen** (col. 36) parada. Ela não passa (roteiro 3.8, etapa 4: o cristal reflete). O jogador passa.
- **Caminho:** cai do poço do K4 (col. 20–23) sobre uma viga; quatro vigas (linhas 11, 8, 5, 2) sobem de volta ao poço
  (Sopro do Eco). Golem na esquerda (col. 10). Um **Prisma dentro do corredor** (col. 48), que só se vê pelo reflexo
  no teto antes de entrar, e outro depois (col. 60). No fim da direita, a **descida** para o K8 (col. 64–67).
- **Saídas:** poço de cima → K4; descida → K8.
- **Visível e inalcançável:** — (sala de passagem). A cena da Elowen (fala e fase) é do chat A; aqui fica só o lugar
  marcado (`NpcSpot` com `npc_id = "elowen"`, vazio até o arco chegar).

```
# coluna -6 linha -4
##########################....######################################################
##########################....######################################################
##########################....######################################################
##########################....######################################################
######........................##..............################................######
######........................##..............################................######
######....................----##..............################................######
######........................##..............################................######
######.h......................##..............################................######
####################......----##..............################................######
####################..........##..............################................######
######........................##..............################................######
######....................----##..............################................######
######........................##..............MMMMMMMMMMMMMMMM................######
######........................##..............................................######
######....................----##..............................................######
######........................................................................######
######..........g...................p.....w...........c...........c...........######
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
```

### K7 — Coração Refletido (2,3 × 1,2 telas)
- **Objetivo:** o chefe **Cristal Vivo** → **Garra** + **Fragmento II**.
- **O que o jogador vê:** cai numa câmara redonda de cristal. No fundo (atrás da arena, ocupando a parede), uma massa
  enorme de cristal com um **núcleo teal** que pulsa: o Cristal Vivo. Quatro **pilares de cristal** baixos (3 tiles) no
  chão servem de cobertura contra os feixes; o chefe os quebra ao longo da luta.
- **Caminho:** a luta começa quando o jogador pousa. Não há saída até vencer (a queda é lisa).
- **Vencido:** o cristal se parte; o núcleo cai no chão e vira o **Fragmento II** (luz da Chama, branca, dentro do teal)
  e a **Garra** (cerimônia com `ItemGetSequence`, como o Dash). As **paredes lisas da queda** se acendem de leve: a dica
  de que agora dá para subir. Placa de dica: "Agarre a parede e pule dela" com `ActionPrompt`.
- **Saídas:** alto → K5 (pela queda, com a Garra). A Âncora fica na K4 (22/12): a volta leva ~25 s.
- **Visível e inalcançável:** —.

```
# coluna -6 linha -8
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
#########################################################L....L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........................................................L#####
######........PP........PP.................PP........PP.......L#####
######........PP........PP.................PP........PP.......L#####
######........PP........PP........V........PP.......pPP.......L#####
####################################################################
####################################################################
####################################################################
####################################################################
####################################################################
####################################################################
```

### K8 — Descida Fria (1,3 × 3,5 telas, desce)
- **Objetivo:** mostrar a **Descida Fria** (a quebra de sequência para a Cidade Afundada) sem abri-la ainda.
- **O que o jogador vê:** um poço que **esfria** conforme desce: os cristais teal dão lugar a gelo azul-branco, e o ar
  embaça (névoa por código). Lá no fundo, uma placa de **gelo grosso** no chão, com uma luz fria e água se mexendo do
  outro lado.
- **Caminho:** cai do K6 (col. 2–5) num patamar; desce em zigue-zague por patamares presos às paredes (a cada 6 linhas)
  e vigas no meio. Cada queda leva só ao patamar de baixo; tudo se sobe de volta.
- **Fundo (beco com recompensa):** um **Veio de Âmbar** (col. 26) e uma **lápide** (col. 6), de alguém que desceu por
  aqui (texto depois).
- **Saídas:** cima → K6 (Sopro do Eco); baixo → Cidade Afundada, sala U9 (**fechada** pelo gelo nesta rodada).
- **Visível e inalcançável:** a Cidade do outro lado do gelo.

```
# coluna -6 linha -4
########....################################
########....################################
########....################################
########....################################
########....################################
######................................######
######................................######
######...p............................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######................................######
########################..............######
######................................######
######................................######
######..............########################
######................................######
######......l...................a.....######
##################ZZZZZZZZ##################
##################ZZZZZZZZ##################
##################ZZZZZZZZ##################
##################ZZZZZZZZ##################
##################ZZZZZZZZ##################
##################ZZZZZZZZ##################
```

## 6. Peças novas de código

| Peça | O que faz | Onde |
|---|---|---|
| **Gerador** | `tools/levels/build_cavernas.gd` estende `level_builder.gd`; lê os mapas acima e trata as letras novas (`L X E Z M P Y`) **no próprio arquivo** | `tools/levels/` |
| **Letras novas no `level_builder`** | só se for preciso para pintar os sólidos (`L`, `X`, `Z`, `M`, `P`, `Y`): uma função nova no fim do arquivo, sem mudar `load_map` (regra do compartilhado) | `level_builder.gd` (acrescentar) |
| **Parede lisa** | tiles sólidos comuns + arte de pedra polida com riscos de garra. Para o código, é só parede (a Garra vale em ❓ todas as paredes ou só nas lisas: seção 8) | gerador |
| **Cristal da Investida, escuro, gelo** | sólido com arte própria (`X`, `Z`); o escuro reaproveita a névoa que empurra das Ruínas, se existir, ou uma zona sólida invisível com névoa preta. Nenhum abre nesta rodada | `scripts/world/cavernas_*.gd` |
| **Cristal que repete vozes** | `CavernasEchoCrystal`: quando o player chega perto, toca um sussurro e mostra **uma frase curta** (legenda, como as falas) uma vez por visita. 4–6 frases para a área, escritas depois (seção 8) | `scripts/world/cavernas_echo_crystal.gd` |
| **Portão de cristal** | sólido; some (com som e lascas) quando a flag do Lapidário vencido estiver no save | `scripts/world/cavernas_crystal_gate.gd` |
| **Lugar de NPC** | `NpcSpot` (já existe) com `npc_id = "nara"` (K4) e `"elowen_espelhos"` (K6; não `"elowen"`, que o `NpcSpot` preenche com a Elowen da biblioteca), vazios. O chat A põe os NPCs | gerador |
| **Inimigos e chefes** | Golem, Eco Retido, Prisma, Lapidário, Cristal Vivo, como **subclasses** de `EnemyBase` (não mexo nele; o ritmo "segurado" usa o que o chat B acrescentar, ou fica na subclasse) | `scripts/enemy/cavernas_*.gd` |
| **Garra (lado do chefe)** | a cerimônia, a habilidade `"garra"` na lista de habilidades do save (`abilities`, como o Dash) e a dica | K7 |
| **Garra (lado do player)** | agarrar, escorregar, pular da parede (✅ 18/12, `scripts/player/player_claw.gd`, teste `garra_check`) | `scripts/player/` |
| **Teste de rota** | `tests/cavernas_route_check.gd`: S4 → K1 → K4 → K5 (descansa) → K7 → vence o chefe (teste dá dano direto) → sobe com a Garra ao K5; e K1 → K2 → (a arena tranca; Lapidário vencido pelo teste) → K3 | `tests/` |
| **Teste de salas** | todas abrem, as portas apontam para salas e entradas que existem, ninguém nasce dentro de parede | `tests/cavernas_rooms_check.gd` |

## 7. Assets

**Dá para construir tudo já, com o que existe** (geometria primeiro, arte depois): o terreno das Ruínas com a cor
puxada para o azul-acinzentado; cristais com o `deco_cristais.png` das Ruínas e **cristais desenhados em código**
(polígonos com brilho teal e `PointLight2D`); fundo das Ruínas escurecido. Inimigos e chefes com **placeholders legíveis**
(formas e cores claras, como os primeiros do Oco). Prompts em inglês em `docs/05_ai_handoffs/prompts_arte_cavernas_cenario.md`, `prompts_arte_cavernas_inimigos.md` e `prompts_arte_laminas.md`.

| # | Asset | Usado em | Prioridade |
|---|---|---|---|
| C1 | Tileset das Cavernas (piso, parede, teto; pedra escura com veios de cristal), pelo molde das Ruínas | todas | alta |
| C2 | Parede lisa (Garra), cristal grosso (Investida), gelo (Cidade) | K1, K3, K4, K5, K7, K8 | alta (é a cara das travas) |
| C3 | Golem de Cristal, Eco Retido, Prisma Vigia (folhas) | K1, K4–K6 | alta |
| C4 | Lapidário (folha de mini-chefe) | K2 | alta |
| C5 | Cristal Vivo (corpo, mão, reflexo, núcleo) | K7 | alta |
| C6 | Decoração: bancadas, cubas, trilhos, caixões de cristal, cristais que falam | K2, K4, K5 | média |
| C7 | Fundo em 6 camadas (um prompt por camada) | todas | média |
| C8 | Túmulo e lápide das Lâminas | K2 | média (Tarefa 3) |
| — | Sons: zumbido de cristal, estalo, sussurro, gelo | todas | baixa (`gen_sfx.py` ou CC0) |

Assets de fora (se precisar, por exemplo sons de cristal): só depois do seu ok, com a lista antes.

## 8. Respostas do desenvolvedor (17/12) e o que falta

1. **Âncoras: duas** — a do K3 (do mapa) e a do K4 (era na K5; mudou em 22/12 para servir ao Cristal Vivo e ao Lapidário). ✅
2. **Garra só nas paredes lisas** (`L`) por enquanto. ✅ Mais tarde, uma **melhoria da Garra** em algum lugar do jogo
   passa a deixar escalar qualquer parede (fica anotado no backlog, a decidir onde).
3. **Garra numa área antiga: eu escolho e faço.** ✅ Feito (18/12): no Salão das Ruínas, uma torre desce do teto sobre a passagem
   da sacada (col. 92–95); a face esquerda é lisa e leva a um nicho com um Fragmento de Memória. Vai nas **Ruínas** (nenhum outro chat mexe nelas nesta rodada): uma
   parede lisa com um nicho e uma recompensa, sem mudar a rota de ninguém. Mostro o lugar desenhado antes de construir.
4. **Cristais que repetem vozes: eu escrevo** (4–6 frases, pelo guia de escrita) e mostro antes de entrar no jogo. ✅ Aprovadas
   (18/12): K1 "Pode tirar. Essa eu não uso mais." · K2 "Ficou o lugar na mesa. Não lembro de quem." · K4 "Disseram que ia
   ficar mais leve. Ficou. Só não sei mais o que eu carregava." · K5 "Esqueci o rosto. Lembro que eu sorria quando via." ·
   K6 "Eu tinha um nome. Está numa destas pedras." · K8 "Não sangrou. Também não fechou."
5. **Nara (explicada de novo):** o arco dela (roteiro 3.6) é assim: os cristais repetem a voz dela dizendo que é um peso;
   o desfecho é o jogador achar **outro cristal, escondido**, com a voz de alguém que contava com ela. A pergunta era só
   **onde fica esse cristal escondido**. Proposta: na **alcova alta do K3**, que só se alcança com a Garra (o jogador
   volta lá depois do chefe, e o arco anda junto com o jogo). Eu deixo o lugar marcado; a fala e a fase são do chat A. ✅ (dev, 19/12):
   `Decor/LugarCristalNara` no K3 (`Marker2D`, grupo `lugar_quest`, chão da alcova, col. −2; o Veio de Âmbar continua na −4).
6. **Cálamo: no começo da área** (K1, prateleira da entrada). ✅ O 2º lugar, onde ficar mais natural: proponho o **alto do
   K8**, na beira da Descida Fria (ele desenha a borda, não desce: combina com o arco), com a **marca torta da Lira**
   (etapa 4) no fundo do K8, que o jogador decalca. ✅ (dev, 19/12): `Decor/LugarCalamoDescida` (`NpcSpot`, id `calamo_descida`,
   vazio, col. 13 do patamar do alto) e `Decor/MarcaDaLira` (`LiraMark`, `lira_marca_4`, col. 22 do fundo, à direita do gelo,
   flecha para o gelo). A marca existe desde o começo (regra das marcas); a reação do Cálamo e as falas são do chat A.
7. **Visão da área — sugestão:** entra **agora**, curta (3–4 quadros), logo depois da cerimônia da Garra no K7, com o
   mesmo sistema da visão da sala 9 das Ruínas. Tema do GDD: Oráculos nas bancadas cristalizando memórias, o cristal
   crescendo, e um Oráculo que não consegue mais parar de guardar. Os quadros começam **provisórios** (fundo escuro e
   legenda); os prompts das imagens vão em `prompts_arte_cavernas_cenario.md`; as legendas eu escrevo e te mostro. ❓
8. **Fragmento II — sugestão:** um **item-chave** `fragmento_chama_2` (o mesmo jeito da Chave do Elevador: lista
   `key_items` no save), que aparece no Inventário > Itens. Descrição funcional: "Um dos seis Fragmentos da Chama
   Branca. O Núcleo do Vazio só se abre com quatro." + uma linha de lore. O id entra numa linha nova no fim do `ORDER`
   do `item_catalog.gd` (regra do compartilhado). Quando o Núcleo existir, ele só conta quantos o jogador tem. ❓
9. **Nomes aprovados:** Golem de Cristal, Eco Retido, Prisma Vigia. ✅
10. **A arena do Lapidário tranca** (como a do Guardião) até ele cair. ✅ Quem morre volta à última Âncora em que descansou (a do
    K3 fica atrás do portão).

## 9. Ordem de construção (depois do ok)

1. Gerador + K1 ligada ao S4 (porta da esquerda, contrato) + K4 + K5 + K7 (só a geometria). Testo a rota.
2. K2, K3, K6, K8 (geometria, lápides, lugares dos NPCs, travas fechadas).
3. Inimigos (Golem, Eco Retido, Prisma), um commit cada, com teste.
4. Lapidário + portão; Cristal Vivo + cerimônia da Garra (lado do chefe) + save.
5. Testes de rota e de salas, `world_map_check`, docs.
6. Tarefa 3 (túmulo das Lâminas), depois da sua resposta sobre o lore.
7. Depois do merge do B: a Garra no player e as Lâminas como arma.
