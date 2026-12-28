# Layout do Pântano da Podridão

> **Status (23/12/2026): revisão aprovada pelo dev, passada para este arquivo, com mapas novos. Nada foi construído.**
> Fonte principal: `revisao_pantano.md` (e `revisao_pantano.png`); onde discordarem, vale ela. Prompt da área:
> `docs/05_ai_handoffs/prompt_chat_pantano.md`. Inimigos em detalhe: `inimigos_pantano.md`.
> Os mapas ASCII abaixo são os arquivos de `tools/levels/pantano/` (1 caractere = 1 tile de 32 px). Saem de
> `python3 tools/levels/pantano/gerar_mapas.py tools/levels/pantano`; as cenas vão sair de `tools/levels/build_pantano.gd`.
> **Conferido por script:** `python3 tools/levels/pantano/conferir_alcance.py` simula a física do player (pulo, dash,
> Pulo Duplo, pogo nos chapéus) e diz o que se alcança com e sem o Pulo Duplo (seção 4).
> Checklists das diretrizes (seção 11) nas seções 5 (salas) e 7 (área); os do inimigo e do chefe, em `inimigos_pantano.md` 7.
> As 6 perguntas da 1ª passada foram respondidas pelo dev (23/12): seção 12.

## 1. O que o Pântano é
A **escola dos Oráculos**: uma academia que afundou num brejo. Os Oráculos jovens aprendiam a mexer em memórias, e os
mais aplicados **testaram em si mesmos**: tiraram o que doía, corrigiram o que tinham errado. Onde a memória saía,
crescia fungo. O **Reitor** foi o primeiro (o Rei dos Esporos); os alunos copiaram o mestre. As Cavernas são a oficina
dos Oráculos; o Pântano é a sala de aula. A emoção é **abafamento e pena**.

**Faixa F2**, como a Vila e as Cavernas: o jogador escolhe a ordem das três. Entra pelo Santuário (S3, sem trava).

```
                              Vale dos Colossos (Garra; fechado até o merge)
                                      ▲ chaminé lisa
                                      │
 [M5] Torre dos Alunos ◄──────── [M4] Estufas ⚓ ◄── [M3] Academia ◄── [M2] Charco ◄── [M1] Margem ◄── S3
  quarto do alto (Pulo Duplo)       │ poço           (respiro: fonte,   (aula da        (livro de pedra
  dormitório: Três Batidas          ▼                 elite no alto)    respiração)      ao fundo)
  Ivo (2º andar)               [M6] Brejo (chapéus; Fragmento; Último Eco sob a névoa)
  monta-cargas (atalho)             │ poço
  cripta ◄─(porta de um lado só)── [M7] Lagoa (Cálamo) ──► [M10] Pátio dos Chapéus (pogo, espinho, Veio de Âmbar no alto)
    │ porta                         │ descida
    ▼                               ▼
 [M8] Trono dos Esporos         [M9] Canal Velho (⚓ escondida; túnel: Lasca de Eco, Pulo Duplo)
  Rei → Pulo Duplo + Fragmento I       └─ grade da Cidade Afundada (fechada)
```

**O círculo:** M4 → M6 → M7 → cripta da Torre → monta-cargas → M4. Ao Rei, pela Torre **ou** pelo Brejo.

### 1.1 Ordem em que o jogador vê as coisas (primeira visita)
1. **S3** (fronteira, do chat principal): as últimas 20 colunas ganham raízes, água rasa e esporos; ouve-se a primeira
   respiração, de longe.
2. **M1 Margem:** letreiro. Ao fundo, o **gigante da área**: um **livro de pedra aberto**, do tamanho de um monte, afundado
   até a metade, com cogumelos entre as páginas. O primeiro **Fungo** e o primeiro **lodo**, cada um em lugar seguro.
3. **M2 Charco:** a **aula da respiração** logo na entrada (uma boca, nenhum inimigo, um toco para esperar). Depois, os
   **Sapos**. No meio, um pilar com **dois anéis de cogumelo claro** e um beiral alto (Pulo Duplo).
4. **M3 Academia (respiro):** a fonte, a biblioteca, nenhum inimigo no caminho. No alto da biblioteca, **A Primeira da
   Turma**, vista de baixo.
5. **M4 Estufas:** a **Âncora** na única estufa de vidro inteiro. A névoa do lado esquerdo. A chaminé lisa (Vale). O cruzamento.
6. **M5 Torre:** o quarto com a vela, alto demais; o dormitório (alguém bate num armário); **Ivo**; o monta-cargas preso.
7. **M8 Trono:** o Rei. Vencido: o Pântano **para de respirar, para sempre**; Pulo Duplo e Fragmento da Chama I.
8. O Brejo (M6 → M7 → M9) antes ou depois do chefe. Depois do Rei, a cova da M6 se abre (Último Eco).

### 1.2 Tamanhos: mapa × jogo
| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| M1 Margem | 5 × 2 | 72 × 18 | 3 × 1,3 | a porta da área |
| M2 Charco Raso | 6 × 2 | 96 × 18 | 4 × 1,3 | a aula da respiração e a travessia |
| M3 Academia Afundada | 7 × 3 | 96 × 19 (+ galeria de 14) | 4 × 1,4 | o respiro; a galeria da elite sobe por cima |
| M4 Estufas de Esporos | 6 × 3 | 72 × 14 (+ chaminé de 18) | 3 × 1 (+1,3) | a altura do mapa é a chaminé do Vale |
| M5 Torre dos Alunos | 3 × 7 | 32 × 47 | 1,3 × 3,5 | metade, como o K3 |
| M6 Brejo Profundo | 5 × 2 | 72 × 14 | 3 × 1 | |
| M7 Lagoa dos Sapos | 5 × 2 | 72 × 16 | 3 × 1,2 | |
| M8 Trono dos Esporos | 6 × 3 | 64 × 16 | 2,7 × 1,2 | arena (52) + antessala (12) |
| M9 Canal Velho | 2 × 6 | 32 × 32 | 1,3 × 2,4 | metade |

## 2. A regra da área e o perigo
### 2.1 O Pântano respira (revisão 3)
O fungo do Rei é o pulmão do brejo inteiro. Um relógio **só**, para todas as salas (o ciclo não recomeça a cada porta):
1. **Calmo, 6 s** (era 9 s; dev, 27/12: o fôlego passou a apertar). Anda-se em qualquer lugar.
2. **Inspira, 2 s.** Um som grave; os esporos do ar correm para o **oeste**, para o Rei. É o aviso, igual em todas as salas.
3. **Expira, 4 s.** A névoa sai das **bocas** (`v`, sempre visíveis no chão) e cobre os trechos marcados (`,` no mapa)
   até **2 tiles** de altura. No alto (um toco ou floreira de 2), não chega.
- Dentro da névoa, o **1º segundo é de graça**; depois, **46** (golpe de apoio, F2) a cada **1,2 s**. Saiu, parou.
  Não existe "envenenado".
- **Onde:** M2 (uma boca, sem inimigo: a aula), M4 (lado esquerdo), M6, M7. **Nunca** na M1, na M3, na M8 (lá quem
  sopra é o Rei, no mesmo relógio), nem perto de uma Âncora.
- Os inimigos seguem o mesmo fôlego: na névoa, o Fungo cospe mais.
- **Com o Rei morto, o Pântano para de respirar, para sempre** (marca `pantano_respiracao_parada` no save): silêncio, os
  esporos caem como neve, e onde a névoa nunca baixava aparece um lugar novo (a cova da M6).
- **Medidas:** cada trecho com névoa tem um lugar alto de **2 tiles** (um toco, uma floreira) a no máximo 6 tiles de
  qualquer ponto dele, para esperar. O maior trecho tem 26 tiles (~5 s): no calmo de 6 s ainda se cruza, sem folga.

### 2.2 O perigo: lodo podre, e os chapéus
- **Lodo podre** (`W`): **77** (um golpe comum da F2) e volta ao **último chão seguro**, como os espinhos. Não mata na
  hora. Cor de perigo: verde-escuro com bolhas amarelas e borda laranja; som de borbulha ao tocar.
- **Não aceita pogo** (a única exceção, dev): a lâmina afunda. Com o Pulo Duplo voltando a cada pogo, daria para
  atravessar a área quicando.
- **Chapéus de cogumelo** (`O`) sobre o lodo **aceitam pogo, com qualquer arma**: fazem o jogador quicar e mostram o
  caminho. Não se pisa neles: quem cai sem golpear passa pelo chapéu e afunda. O chapéu e o caule mudam de um
  cogumelo para o outro; no vão, o caule desce até o apoio.
- **Mostrar antes** (diretrizes 10.1): o primeiro lodo é o da M1 (sem inimigo perto); o primeiro chapéu é o da M6, num
  lodo largo sem inimigo em cima (o Sapo fica do outro lado).

## 3. Inimigos (resumo; detalhe em `inimigos_pantano.md`)
| Inimigo | Classe (F2) | Resposta principal | Onde |
|---|---|---|---|
| **Fungo Cuspidor** (anuncia o Rei) | comum | dash, pogo no chapéu, magia | M1, M2, M4 (névoa), M6 |
| **Sapo Saltador** | comum | sair de perto; bater na língua presa | M2 (2), M6 (2), M7 (2) |
| **Aluno Enlouquecido** | comum | **parry** no compasso | M5: o 1º sozinho no andar da entrada (sem chegar ao monta-cargas); o 2º na cripta |
| **Folhas Soltas** | fraco, grupo de 3 | golpe largo; dash por dentro | M5 (dormitório, sozinhas), M9 (Canal) |
| **A Primeira da Turma** | elite | variar os golpes | M3, galeria da biblioteca |
| **Libélula do Brejo** | comum | sair da linha; pogo no ar | M2 (1), M6 (1), M7 (1) |
| **Rei dos Esporos** | chefe | lutar no alto; parry no esporo, na raiz e no cetro | M8 |

## 4. Medidas e conferência
### 4.1 Medidas
- `fy(r) = 11 + 32r` (topo do chão da linha r); player em pé em `fy(r) − 28`; centro da coluna `32c + 16`.
- Física de hoje (conferida em 23/12, igual à de 21/12; só entrou o recuo no ar, que não muda o alcance): corpo 20 × 56,
  anda 180 px/s, gravidade 980, pulo −460 (~3,4 tiles), dash 420 px/s por 0,18 s. Um **bloco sólido** sobe-se até **2**
  (3 só por uma viga `-`); vão sem dash ≤ ~5,3 tiles na mesma altura, ~6,5 com dash.
- **Pulo Duplo:** os lugares dele ficam **6 tiles** acima do ponto mais alto que se alcança sem ele.
- **Pogo:** o quique mais baixo é o das Lâminas Gêmeas (−330); o script confere com ele (a espada é −400, o machado −470).
- **Névoa:** 2 tiles; lugar de espera: 2 tiles de altura.
- **Nada flutua:** vigas `-` são troncos deitados no lodo, tábuas de estante (com a estante desenhada embaixo), floreiras
  penduradas por correntes e beirais presos às paredes; o builder desenha o apoio (`pillar`, `chain`). As lajes `=` da
  Torre ficam penduradas por correntes. O beiral dos anéis (M2) é preso a um pilar quebrado que desce do teto.

### 4.2 O que o script diz (mapas de 23/12)
- **Sem Pulo Duplo** se alcança: os inimigos do caminho, a fonte, o Ivo, o Cálamo, o lugar da Elowen, a
  Âncora da M4, a Escuta das três salas, o armário das Três Batidas, o Veio da cripta (M5), a porta de um lado só (do
  lado da Lagoa), todas as portas de saída. A elite da M3 fica à vista, na galeria, e só se alcança com o Pulo Duplo. **Atravessar o lodo largo da M6 pede o pogo nos chapéus** (sem dash: um
  jeito só; com dash: cinco). Quem não consegue volta pelo **Sopro do Eco** da M6 (a boca da chegada) para a M4: o script
  confere que as prateleiras de raiz levam até a boca.
- **Só com Pulo Duplo:** a galeria da Primeira (M3), o reservatório de Eco do beiral dos anéis (M2), o reservatório do quarto do alto (M5), o caderno do Ivo e a
  Lasca de Eco do túnel (M9). Esses lugares têm os **dois anéis** de cogumelo claro (o sinal). No beiral da
  M2 e no quarto da M5 um Fungo cospe de cima. O Veio de Âmbar da área fica só na cripta.
- **Nunca sem a Garra:** o Último Eco do nicho da chaminé (M4) e a saída do Vale (M4).
- **Atrás de parede falsa** (rodando com `--quebra`): o Fragmento de Memória (M6) e a Âncora escondida (M9).
- **Depois do Rei:** a cova da M6 se alcança (o script não sabe da névoa; o Último Eco só aparece com a marca do Rei).
- **Volta de toda queda:** da cripta e do salão de baixo da Torre à entrada, pelos beirais; do fundo do Canal ao alto.
- **Outras áreas** (o Pulo Duplo abre; salas sem mudança desde 21/12, a V2 conferida de novo): S3 nicho do teto,
  S5 beiral do Portão Branco e câmara do sino, V2 sacada alta: **alcançam**. **Ruínas, sala 3: não alcança** (fica com o
  chat principal, prompt 11).

### 4.3 Corrida até o Rei (conta, não medida)
Da Âncora da M4 (col. 64) até o portão da arena, andando (180 px/s = 5,6 tiles/s), com o monta-cargas já solto:
M4 até a porta da esquerda, 64 tiles (~11,4 s) → M5: entrada ao monta-cargas (~1 s), descida de 24 linhas (~4,8 s com
a partida e a chegada) e o salão até a porta do Trono, 25 tiles (~4,4 s) → M8: antessala, 10 tiles (~1,8 s) → duas
portas (~1,5 s). **Total ~25 s do robô** (o `boss_run_check` pede 13–31 s); uma pessoa, ~33 s. Se pegar a expiração na
névoa da M4, espera até 6 s (em média ~1,5 s). Inimigos no caminho: **1** (o Fungo da M4). Sem o monta-cargas (1ª vez,
pelos andares): ~25 s também, mas com o Aluno do andar da entrada e as Folhas do dormitório. **Fica assim** (dev,
23/12): o ganho do atalho é pular os inimigos. **Medido em 27/12**, com o monta-cargas solto: 23,9 s do robô (~31 s jogando), dentro de 13–31 s. A primeira descida, sem o atalho, ainda não foi medida.

## 5. As salas
Legenda (a do `level_builder` mais as do Pântano; também no topo do `gerar_mapas.py`):
`#` pedra · `-` viga atravessável · `=` laje pendurada · `B` parede rachada ou falsa · `D` porta de um lado só ·
`p` onde o player nasce (testar a sala sozinha) · `a` Veio de Âmbar · `r` Fragmento de Memória · `k` Âncora · `l` lápide ·
`h` Último Eco · `x` Lasca de Eco. **Do Pântano:** `W` lodo podre · `w` água rasa (desenho) · `O` chapéu de cogumelo (pogo) ·
`v` boca da névoa · `,` chão coberto pela névoa (ela sobe 2 tiles daí) · `:` névoa que nunca baixa (até o Rei) ·
`2` os dois anéis do Pulo Duplo (na pedra) · `3` porta do armário das Três Batidas · `|` boca de poço que se sobe (Sopro do Eco) · `L` parede lisa (Garra) ·
`N` parede escura (Ninhal, fechada) · `G` grade do Canal (Cidade, fechada) · `f` Fungo · `s` Sapo · `u` Aluno ·
`t` Folha Solta · `E` A Primeira da Turma · `K` Rei · `i` Ivo · `c` caderno do Ivo · `F` a fonte (StillWater) ·
`z` Escuta · `e` lugar reservado (Elowen, etapa 3) · `C` lugar do Cálamo · `d` Pulo Duplo · `j` Fragmento da Chama I ·
`y` monta-cargas. Portas, poços, letreiros, decoração e o portão da arena ficam no código do gerador.

Checklist de cada sala (diretrizes 11.1): **Papel** · **Queda** (quem cai volta) · **Novo em lugar seguro** ·
**Olho** (pista, segredo, visível e inalcançável ou vista) · **Véu** (parede falsa com `secret_rect`) · **Números** (`difficulty_check`, depois de construir).

### M1 — Margem (3 × 1,3 telas)
- **Papel:** passagem; a porta da área. Ensina com calma o Fungo e o lodo.
- **O que se vê:** sai da porta (direita, chão 12) no fim de uma **estrada de pedra** da academia, que desce em dois
  degraus para a lama. Ao fundo, o **livro de pedra** (o gigante da área). Letreiro e uma lápide (col. 62).
- **Caminho:** um **monte de raízes** (col. 16–21) com o primeiro **Fungo**; depois o **primeiro lodo** (col. 32–36, 5
  tiles, pula-se), sem inimigo perto. **Sem névoa:** só se ouve a respiração.
- **Saídas:** direita → S3 (`santuario_03_passagem.tscn`, entrada `porta_esq`: o contrato); esquerda → M2.
- **Checklist:** Papel ✓ · Queda: o lodo devolve ✓ · Novo em lugar seguro: Fungo e lodo separados ✓ · Olho: o livro de
  pedra (vista) ✓ · Véu: — · Números ☐.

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
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######..............................................................................
######..............................................................................
######..............................................................................
######..............................................................l...p...........
..............................................................######################
........................f.....................................######################
......................######......................##################################
......wwwwwwwwwwwwwwww######wwwwwwwwww.....wwwwwww##################################
######################################WWWWW#########################################
######################################WWWWW#########################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
```

### M2 — Charco Raso (4 × 1,3 telas)
- **Papel:** a **aula da respiração** e a travessia dos Sapos.
- **Caminho (da direita):** logo depois da porta, o trecho das col. 80–90 com **uma boca** (col. 88) e um **toco de 2**
  (col. 83–84): ninguém luta aqui; a névoa sobe, o jogador espera no toco ou corre no calmo. Depois, o 1º lodo com um
  **tronco deitado** (col. 75–77), os dois **Sapos** (col. 64 e 38) e, no fim, o **Fungo** no toco da saída (col. 8–13).
- **Os dois anéis:** um **pilar quebrado** desce do teto (col. 47, até a linha 9) com **dois anéis de cogumelo claro**,
  um acima do outro (o sinal do Pulo Duplo); preso a ele, um **beiral** 6 acima do chão (col. 43–46, linha 10) com um
  **reservatório de Eco** (320, uma vez), e um **Fungo** que cospe em quem passa embaixo (dev, 27/12).
- **Saídas:** direita → M1; esquerda → M3.
- **Checklist:** Papel ✓ · Queda: lodos devolvem ✓ · Novo em lugar seguro: a névoa sem inimigo; o 1º Sapo em chão
  plano ✓ · Olho: o beiral com os anéis (visível e inalcançável) ✓ · Véu: — · Números ☐.

```
# coluna -6 linha -6
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................#................................................######
######...............................................2................................................######
######.............................................f.2................................................######
######...........................................----.................................................######
######................................................................................................######
............................................................................................................
................f...........................................................................................
..............######.....................................................................##.................
..............######wwwwwwwwwwwwww........wwswwww.................wwwwswwwwwww...---..,,,##,,,v,,..p........
##################################WWWWW###################WWWW##################WWWWW#######################
##################################WWWWW###################WWWW##################WWWWW#######################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### M3 — Academia Afundada (4 × 1,4 telas + galeria)
- **Papel:** **respiro** (depois do Charco): a fonte, a biblioteca, a Escuta. **Sem Âncora** e sem inimigo no caminho.
- **O que se vê:** entra por um terraço alto (direita, chão 15) e vê o **pátio** (chão 23) com a **fonte** no meio, a
  única água limpa do Pântano. À esquerda, a **biblioteca** (chão 19) e, **lá em cima**, a **galeria** (chão 10), onde
  **A Primeira da Turma** anda de um lado para o outro, vista de baixo.
- **A galeria (elite, fora do caminho):** a tábua da estante (col. 8–15, linha 16) fica 6 tiles abaixo da ponta
  da galeria (col. 12–19, linha 10). Sem Pulo Duplo ela é vista de baixo; com ele, sobe-se. Os dois anéis estão na beira.
  Antes da luta, se o jogador passa embaixo, ela vai até a beira e olha. Arena de 20 × 14 tiles. Prêmio: a Memória **Lição Decorada**.
- **A fonte (Elowen, etapas 1–2):** a `StillWater` (`F`) na água; com o Frasco de Cristal vazio aparece "Encher".
  A água que se vê é a da pintura da fonte; o retângulo do `StillWater` fica desligado (dev, 27/12).
  **Escuta** no banco da fonte (`z`, col. 43). O terraço da entrada não tem cama: as camas ficam no dormitório da Torre.
- **Lugar reservado (`e`):** mesa de estudante na biblioteca (Caderno de Aluna da Elowen, etapa 3). Lápide na col. 4.
- **Saídas:** direita → M2; esquerda (piso da biblioteca) → M4.
- **Checklist:** Papel ✓ · Queda: os beirais do terraço (col. 76–79) devolvem ao alto ✓ · Novo em lugar seguro: a
  elite fica fora do caminho ✓ · Olho: a elite na galeria (vista de baixo) ✓ · Véu: — · Números ☐.

```
# coluna -6 linha -10
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######....................##################################################################################
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######..........2.....................................................................................######
######......E...2.....................................................................................######
##################--------............................................................................######
######......................................................................................................
######......................................................................................................
######......................................................................................................
######........................................................................................p.............
......................................................................................######################
..............--------................................................................######################
..................................................................................----######################
..........l...e.......................................................................######################
######################................................................................######################
######################............................................................----######################
##########################...........................#..F...#.........................######################
##########################.......................z...########.........................######################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### M4 — Estufas de Esporos (3 × 1 telas + chaminé)
- **Papel:** o **cruzamento**: a Torre (o Rei) ou o Brejo (o Canal); a subida do Vale (Garra). A Âncora.
- **A Âncora (`k`, col. 64):** na **única estufa de vidro inteiro**, à direita, perto da porta da M3. Serve ao Rei (2 salas)
  e ao Canal. Longe da névoa e de inimigo (`anchor_safe_check`).
- **Caminho:** floreiras penduradas no meio (col. 44–51) e mais duas, nas linhas 9 e 6 (col. 51–54), para chegar à boca
  da chaminé. O alto continua pedindo a Garra. O **poço** no chão (col. 30–33) → M6; à esquerda, a **névoa**
  (col. 3–28, bocas nas col. 7 e 18) com duas **floreiras de 2** para esperar (col. 10–11 e 22–23) e o **Fungo** no chão
  (col. 16), que cospe mais dentro dela. Porta da esquerda → M5.
- **Gaiola de desafio** (opcional, selo na col. 48, chão 18): E no selo fecha as raízes da col. 34 à 62, do poço até
  antes da Âncora. Quatro ondas com Sapo, Fungo, Folhas, Libélula e Aluno. No fim, 400 de Eco, uma vez. Andar pelo
  chão não começa a prova.
- **A chaminé lisa:** col. 56–59, paredes lisas (`L`); no alto, a passagem (chão −10) → Vale (porta do contrato, fechada
  até o merge). **No meio da chaminé**, um nicho na parede da esquerda (col. 52–55, linhas −5 e −4) com o **Último Eco 2**:
  só com a Garra.
- **Checklist:** Papel ✓ · Queda: o poço desce para o Brejo e se sobe de volta pelo Sopro do Eco; quem segue volta pelo
  círculo (M7 → cripta → monta-cargas) ✓ · Novo em lugar seguro: a névoa já foi ensinada na M2 ✓ · Olho: a chaminé com céu lá em cima e o
  nicho (visível e inalcançável) ✓ · Véu: — · Números ☐.

```
# coluna -6 linha -16
####################################################################################
####################################################################################
##############################################################......................
##############################################################......................
#############################################################L......................
#############################################################L......................
#############################################################L....##################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
##########################################################........L#################
##########################################################.h......L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
######........................................................................######
######........................................................................######
######...................................................----.................######
######........................................................................######
######........................................................................######
######...................................................----.................######
######........................................................................######
######........................................................................######
######................................................----....................######
######........................................................................######
....................................................................................
..................................................----..............................
................##..........##......................................................
.........,,,,v,,##,,,,f,v,,,##,,,,,...........f.......................k...p.........
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
```

### M5 — Torre dos Alunos (1,3 × 3,5 telas, desce)
- **Papel:** a descida até o Trono; o Ivo; as Três Batidas; o atalho (monta-cargas); o quarto do alto (Pulo Duplo).
- **O que se vê:** entra-se **no meio** (direita, chão 0). Olhando para cima: **lajes penduradas por correntes** (linhas
  −2, −4, −6) e, **6 tiles acima da mais alta**, um **quarto com uma vela acesa** (um Fungo e um reservatório de Eco de 320; o
  caderno do Ivo não fica mais aqui). A mísula de pedra sob a ponta do quarto (col. 7) tem os **dois anéis**.
- **Caminho, 1ª vez (desce):** andar da entrada: o **1º Aluno, sozinho** (col. 9; anda só nas col. 8–18, sem chegar ao
  monta-cargas): a aula do parry, em chão plano → vão à esquerda → **dormitório** (chão 8): só as **Folhas Soltas** (a
  estreia delas, sem o Aluno junto), a **Escuta** do corredor e o **armário das Três
  Batidas** na parede da esquerda (o Vagante perdido, 5º de 12) → vão à direita → sala do **Ivo** (chão 16) → vão à
  esquerda → **salão de baixo** (chão 24) → porta da esquerda → **M8**.
- **O monta-cargas:** no poço das col. 24–27, **preso no andar da entrada**; a trava fica no salão de baixo. Solto, liga
  a entrada ao salão sem passar pelos andares (a corrida da seção 4.3) e traz de volta quem vem da cripta. Embaixo, a
  parede esquerda do poço abre nas linhas 22–23: sem isso o player (56 px) não sai da plataforma.
- **A cripta** (chão 30, embaixo do salão; sobe-se por um degrau de pedra e uma tábua, col. 12–15): o 2º **Aluno**, um
  **Veio de Âmbar** no túnel da esquerda, a lápide, a **parede escura** (Ninhal, fechada) e, à direita, a **porta de um
  lado só** (`D`, col. 29): da cripta ela está fechada; quem chega da **Lagoa** (M7) abre, e o círculo fecha.
- **Volta das quedas:** beirais presos às paredes (col. 0–3 e 19–22), de 3 em 3.
- **Saídas:** direita (chão 0) → M4; esquerda (chão 24) → M8; direita (chão 30) ← M7.
- **Checklist:** Papel ✓ · Queda: beirais de 3 em 3 ✓ · Novo em lugar seguro: o 1º Aluno sozinho na entrada; as 1as Folhas
  sozinhas no dormitório; os dois em chão plano ✓ · Olho: o quarto da vela, a parede escura ✓ · Véu: o armário (`knocking_wall`, com `secret_rect`) ✓ · Números ☐.

```
# coluna -6 linha -22
############################################
############################################
############################################
############################################
############################################
######................................######
######................................######
######................................######
######................................######
######...c............................######
##############........................######
######.......2........................######
######.......2........................######
######................................######
######................................######
######................................######
######.........====...................######
######................................######
######..............====....................
######......................................
######...................====...............
######.........u....................p.......
######........################.y..##########
######.......................#....##########
######----...................#....##########
######.......................#....##########
######.......................#....##########
######----...................#....##########
##...3.......................#....##########
##...3....t.t.t.....z........#....##########
#######################......#....##########
######.......................#....##########
######...................----#....##########
######.......................#....##########
######.......................#....##########
######...................----#....##########
######.......................#....##########
######............i..........#....##########
######......##################....##########
######.......................#....##########
######----...................#....##########
######.......................#....##########
.............................#....##########
......----...................#....##########
.............................#....##########
.............................#....##########
##################....########....##########
######................................######
N.................--........................
N...........................................
N...................##......................
N..a........l.......##....u........D........
############################################
############################################
############################################
############################################
############################################
############################################
############################################
############################################
```

### M6 — Brejo Profundo (3 × 1 telas)
- **Papel:** travessia no ritmo da respiração; um segredo; a cova que só se abre depois do Rei.
- **Sopro do Eco (dev, 23/12):** a boca da chegada (col. 30–33) se sobe de volta à M4 por quatro **prateleiras de raiz**
  (col. 34–37 nas linhas 11 e 5; col. 26–29 nas 8 e 2). Quem cai aqui e não consegue o pogo não fica preso. Na M4, sai
  pelo poço do chão com um empurrão para cima (entrada `do_brejo`).
- **Caminho:** cai do poço da estufa (col. 30–33). À esquerda, um lodo de 6 com um **tronco deitado** e o **Fungo**
  (col. 8). À direita, a **névoa** (col. 20–29, boca na col. 23) com um **toco de 2** (col. 26–27, com um **Sapo**) e o
  **lodo largo** (col. 38–49, 12 tiles) com **dois chapéus** (col. 42–43 e 46–47): pogo num, pogo no outro, e do outro
  lado. Depois a **cova** e o poço → M7.
- **A cova sob a névoa (col. 52–59):** um buraco de 3 (fundo na linha 17) coberto por uma névoa **que nunca baixa** (`:`).
  Entrar dói como a névoa comum; o fundo não se vê. **Com o Rei morto**, a névoa some e aparece o **Último Eco 1**.
- **Fragmento de Memória:** atrás da **parede falsa** no fim da sala, à esquerda (col. −1): a mesma pedra da parede,
  com uma mancha gasta; atrás, o nicho (`secret_rect`).
- **Saídas:** a boca (Sopro do Eco) → M4; o poço (col. 64–67) → M7.
- **Checklist:** Papel ✓ · Queda: o lodo devolve; o Sopro do Eco leva de volta à M4; a queda para a M7 é de mão única e
  **com saída** (o círculo) ✓ · Novo
  em lugar seguro: o 1º chapéu, sem inimigo em cima ✓ · Olho: a névoa que nunca baixa (volte depois) ✓ · Véu ✓ · Números ☐.

```
# coluna -6 linha -6
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################||||############################################
######........................................................................######
######........................................................................######
######..........................----..........................................######
######........................................................................######
######........................................................................######
######..................................----..................................######
######........................................................................######
######........................................................................######
######..........................----..........................................######
######........................................................................######
#....B........................................................................######
#....B..........................s.......----..................................######
#....B..........................##........................::::::::............######
#.r..B........f.......--..,,,v,,##,,.....p......OO..OO....::::::::.s..........######
####################WWWWWW##################WWWWWWWWWWWW####::::######....##########
####################WWWWWW##################WWWWWWWWWWWW####::::######....##########
############################################################:h::######....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
```

### M7 — Lagoa dos Sapos (3 × 1,2 telas)
- **Papel:** a lagoa dos Sapos; o Cálamo; a descida do Canal; a porta da cripta (fecha o círculo).
- **Caminho:** chega do alto (col. 64–67) na **névoa** da margem (col. 53–62, boca na col. 55, toco de 2 nas col. 58–59).
  A lagoa de lodo (col. 14–51) com **quatro pedras** (vãos de 5) e dois **Sapos**. Na margem oeste, o **Cálamo** (`C`,
  col. 10), com **folhas de papel no chão desde a M6** (a trilha dele), a **descida do Canal** (col. 4–7) e, além dela,
  a **porta para a cripta da Torre** (esquerda, chão 16).
- **Saídas:** a descida → M9; esquerda → M5, cripta (a porta de um lado só abre do lado de lá, ao chegar).
- **Checklist:** Papel ✓ · Queda: o lodo devolve ✓ · Novo em lugar seguro: nada novo ✓ · Olho: a trilha de folhas até o
  Cálamo ✓ · Véu: — · Números ☐.

```
# coluna -6 linha -6
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
######################################################################....##########
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
..............................................................................######
..............................................................................######
.................................s.................s............##............######
................C......####.....####.....####.....####.....,,v,,##,,,...p.....######
##########....######WWW####WWWWW####WWWWW####WWWWW####WWWW##########################
##########....######WWW####WWWWW####WWWWW####WWWWW####WWWW##########################
##########....######WWW####WWWWW####WWWWW####WWWWW####WWWW##########################
##########....######################################################################
##########....######################################################################
##########....######################################################################
```

### M8 — Trono dos Esporos (2,7 × 1,2 telas)
- **Papel:** chefe.
- **A porta anuncia o chefe:** da porta do salão da Torre, uma antessala curta e o **portão** (verga nas col. 52–53)
  **coberto de fungo que incha e murcha com a respiração**. Arena sem distração: chão largo, três **galerias** a 3 tiles
  (a névoa não chega) e uma a 6 no meio; o **trono** à esquerda.
- **Luta:** `inimigos_pantano.md` 6. **Vencido:** a respiração para; o fungo cai como neve; do corpo sobe o **esporo de luz**
  (`d`, Pulo Duplo); no trono rachado, o **Fragmento da Chama I** (`j`).
- **Checklist:** Papel ✓ · Queda: — · Novo em lugar seguro: o sopro do Rei é a respiração que o jogador já conhece ✓ ·
  Olho: o trono ✓ · Véu: — · Números ☐.

```
# coluna -6 linha -6
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######....................................................##..........######
######..............................------................##..........######
######..K.................................................##..........######
###########.................................................................
###########...------........--------..........------........................
###########.................................................................
###########...............d.....j...............................p...........
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
```

### M9 — Canal Velho (1,3 × 2,4 telas, desce)
- **Papel:** o caminho da Cidade Afundada (fechado); segredos: a Âncora escondida e a Lasca de Eco.
- **Caminho:** desce pelas passarelas dos canaleiros em zigue-zague (as **Folhas Soltas** na do meio) até o fundo de água rasa.
- **A Lasca de Eco** (a única da área) e o **caderno do Ivo**: no **túnel da grade** (chão 27), 6 tiles acima do fundo,
  sob a laje da comporta: só com o **Pulo Duplo**; os **dois anéis** estão na cara da laje, vistos do fundo. A grade não
  abre (Cidade, depois: trava `P`). Um Fungo na passarela do meio cospe no poço, e outro na passarela do alto, junto do teto.
- **A Âncora escondida:** no fundo, à esquerda, a **casa do canaleiro**, dentro da parede de pedra do canal, atrás de uma
  **parede falsa** (col. −1, a pedra do canal, sem rachadura). A pista é a **Escuta da comporta** (`z`, col. 2): *"O
  canaleiro foi embora?" / "Mora aí. Do outro lado da pedra."* Servirá à Cidade Afundada.
- **Saídas:** cima → M7 (pelas passarelas); túnel → Cidade (fechado).
- **Checklist:** Papel ✓ · Queda: do fundo ao alto pelas passarelas ✓ · Novo em lugar seguro: — · Olho: o túnel com a
  grade e o brilho da Lasca ✓ · Véu ✓ · Números ☐.

```
# coluna -6 linha -6
##########....##############################
##########....##############################
##########....##############################
##########....##############################
##########....##############################
##########....##############################
##########....##############################
######................................######
######...f............................######
######--------........................######
######................................######
######................................######
######......--------..................######
######................................######
######................................######
######--------........................######
######................................######
######........t.t.t...................######
######......--------..................######
######................................######
######................................######
######..............--------..........######
######................................######
######................................######
######........................--------######
##############........................######
##############...................f....######
#############2................--------######
#############2........................######
G.....................................######
G.............................--------######
G.....................................######
Gc.x..................................######
######........................--------######
######................................######
#....B................................######
#....B........................--------######
#....B................................######
#..k.B..z.....wwwwwwwwwwwwpwwwwwwwwwww######
############################################
############################################
############################################
############################################
############################################
############################################
```

## 6. Recompensas e Escuta
| O quê | Onde | Pede | Categoria (1.25) |
|---|---|---|---|
| Pulo Duplo e Fragmento da Chama I | M8 | o Rei | — |
| Fragmento de Memória | M6, parede falsa | achar | build |
| **Último Eco 1** | M6, a cova sob a névoa | o Rei vencido | vida |
| **Último Eco 2** | M4, nicho no meio da chaminé | Garra | vida |
| **Último Eco 3** | M10, acima do Veio | pogo no segundo lance | vida |
| **Lasca de Eco** (a única) | M9, túnel da grade | Pulo Duplo | arma |
| Memória Lição Decorada | M3, galeria da biblioteca | a elite | build |
| Veio de Âmbar | M5, cripta | descer | cura |
| Reservatório de Eco (320, aos golpes) | M2, beiral dos anéis | Pulo Duplo | Eco |
| Reservatório de Eco (320, aos golpes) | M5, quarto do alto | Pulo Duplo | Eco |
| Gaiola de desafio (400 de Eco) | M4, chão das estufas | opcional | Eco |
| Vagante perdido (5º de 12) | M5, armário do dormitório | ouvir as batidas | história |
| Âncora escondida | M9, casa do canaleiro | achar | mundo |
| Mapa | M7, Cálamo | seguir as folhas | mundo |
| Caderno do Ivo | M9, túnel da grade | Pulo Duplo | história |

**Escuta** (gravadas, aprovadas pelo dev em 23/12: `data/dialog/escuta_pantano_fonte`, `_dormitorio`, `_comporta`, com o
inglês no `en.po`; entram na sala com `listening()`):
- M3, banco da fonte: "Qual você apagou?" / "Não lembro." / "Então funcionou."
  Depois da água entregue à Elowen: "A água foi embora." / "A fonte ficou." / "Alguém levou o que a gente guardava."
- M3, biblioteca (col. 12, chão 19): "A lousa foi apagada." / "A frase ficou no pó." / "Ninguém leu em voz alta."
- M5, corredor do dormitório: "Quem dorme nessa cama?" / "Ninguém. Está sempre feita."
- M9, comporta: "O canaleiro foi embora?" / "Mora aí. Do outro lado da pedra." (pista da Âncora escondida)

**Fica para depois, com proposta própria ao dev:** a visão do Pântano, a cena do Rei, o Caderno de Aluna da Elowen, as falas do Ivo.

## 7. A área inteira (diretrizes 11.4 e 1.18)
- [x] 4–6 inimigos novos (Fungo, Sapo, Aluno, Folhas), **um anuncia o chefe** (o Fungo: o mesmo chapéu e a mesma chuva),
  **uma elite** (A Primeira da Turma).
- [x] Regra própria (a respiração) e perigo próprio (o lodo podre, sem pogo; os chapéus com pogo).
- [x] Até 2 Últimos Ecos: a cova da M6 (o Rei) e o nicho da M4 (**Garra**, habilidade futura). Fragmento de Memória: M6.
- [x] Cálamo escondido (M7, no fim da trilha de folhas; o mapa não é de graça).
- [x] Uma visão (proposta própria, depois), várias pistas pequenas (Escutas, lápides, o livro de pedra), NPCs que
  reaparecem (Ivo; Elowen pela fonte; Cálamo).
- [x] Pelo menos 3 lugares que se abrem com habilidades futuras: **Pulo Duplo** (beiral da M2, caderno da M5, túnel da
  M9), **Garra** (chaminé da M4: Vale e Último Eco), **Ninhal** (parede escura da M5), **Cidade** (grade da M9).
- [x] Âncora escondida (M9); Âncora fora da porta do chefe (M4, a 2 salas).
- **Se o jogador travar no Rei, pode:** ir à Vila ou às Cavernas (F2 também); fazer o Brejo e o Canal (Fragmento, Âncora
  escondida); buscar o Veio da cripta; falar com o Ivo; ouvir as Três Batidas. A elite e a Lição Decorada ficam para depois do Pulo Duplo, que o Rei entrega.
- **Salas de fronteira:** a S3 (do chat principal) ganha raízes, água e esporos; a M1 só ouve a respiração.
- **Fechaduras que mostram a chave:** os dois anéis (Pulo Duplo: M2, o quarto do Ivo e o túnel do Canal), os riscos de
  garra na chaminé (Garra), a parede escura com névoa (Ninhal), a grade com luz fria (Cidade).

## 8. Pulo Duplo
### 8.1 Altura
- O segundo pulo tem a **mesma força** do primeiro (−460, ~3,4 tiles); somados, até **~6,7 tiles** (216 px). Os lugares
  dele ficam 6 acima: a janela para o segundo pulo vai de **0,27 s a 0,67 s** depois do primeiro (larga).
- Altura variável igual ao primeiro (soltar corta × 0,5). Custo: a stamina do pulo (10).

### 8.2 Quando ele volta
| Situação | Volta? |
|---|---|
| Pousar no chão ou numa viga | sim |
| Agarrar uma parede lisa (Garra) | sim |
| **Pogo** (golpe para baixo que acerta) | **sim** (dev, 23/12: já devolve o dash; a luta do Rei é no alto) |
| Dash no ar | não devolve e não gasta |
| Levar dano no ar | não |
| Sair de uma beirada andando | o 1º aperto no tempo de coiote (0,1 s) é o pulo do chão; o seguinte é o Pulo Duplo |

O lodo não aceita pogo: assim o pogo + Pulo Duplo não atravessa a área quicando (só os chapéus).

**Código:** `scripts/player/player_double_jump.gd` (`PlayerDoubleJump`, nó `DoubleJump`), habilidade `&"pulo_duplo"` no
`PlayerAbilities` (vai no save pela lista `abilities`). O `player.gd` só **acrescenta** a criação do nó e a chamada
logo depois do `jump.update`. A volta no pogo e na Garra escuta os sinais que já existem (`pogo_bounced`, `clung`).

### 8.3 A cerimônia
1. O Rei cai (morte em duas partes). **O Pântano para de respirar**: silêncio, o fungo cai como neve. O portão abre.
2. Do corpo sobe um **esporo de luz** (dourado com miolo teal) e para no ar, ~2 tiles acima do chão: pega-se **pulando**.
3. `AbilityGetScreen`: "Pulo Duplo", "No ar, pule de novo.", a tecla pelo `ActionPrompt` (`jump`) e uma linha de lore
   (rascunho, para o dev): *"Os alunos chamavam de segunda tentativa. Errar o primeiro salto já não era cair."*
4. No trono rachado, o **Fragmento da Chama I** (`ScrollPickup` + `ItemGetSequence`).
5. A cena do Rei e a visão do Pântano: proposta própria, depois (prompt, decidido 10).

## 9. Peças de código (etapas 3 e 4, depois do ok)
| Peça | O que faz | Onde |
|---|---|---|
| Gerador | `build_pantano.gd` estende `level_builder.gd`; as letras do Pântano são tratadas **nele** | `tools/levels/` |
| Respiração | relógio comum (tempo de jogo); `PantanoBreath` por sala liga as névoas dos trechos `,` (2 tiles) e as bocas `v`; desliga com `pantano_respiracao_parada`; som de inspirar em todas as salas | `scripts/world/pantano_breath.gd`, `pantano_mist.gd` |
| Lodo (`W`) | perigo como os espinhos (`spikes.gd`): `tier` F2 (77), volta ao chão seguro, **fora** do grupo `pogo_obstacle` | `scripts/world/pantano_mud.gd` |
| Chapéu (`O`) | área no grupo `pogo_obstacle`, sem colisão de chão; incha e murcha com a respiração | `scripts/world/pantano_cap.gd` |
| Névoa da cova (`:`) | uma névoa da respiração sempre ligada até a marca do Rei; o Último Eco com `needs_flag` | reuso |
| Anéis (`2`) | decoração de cogumelo claro em pedra (o sinal do Pulo Duplo): M2, M5, M9 | no gerador |
| Sopro do Eco (`|`) | `shaft_up` na boca da M6 + `echo_draft`; entrada `do_brejo` na M4 com `launch_speed` | reuso |
| Porta de um lado só (`D`) | `one_way_door` com `open_side = +1` (abre de quem chega da M7) | reuso |
| Armário (`3`) | `knocking_wall` (Três Batidas) | reuso |
| Paredes falsas | `B` + `secret_rect` (M6, M9) | reuso |
| Monta-cargas | `MovingPlatform` + `ElevatorLock` + `ElevatorConsole`, trava embaixo | reuso |
| Fonte | `StillWater` (`needs_flag = elowen_pedido_frasco`, `fill_flag = agua_parada`) | reuso |
| Escuta | `listening()` nas três salas; textos em `data/dialog/escuta_pantano_*` | reuso |
| Inimigos | `pantano_fungo`, `pantano_sapo`, `pantano_aluno`, `pantano_folhas`, `pantano_primeira`, `pantano_rei` (`extends EnemyBase`) | `scripts/enemy/`, `scenes/enemy/` |
| Pulo Duplo | `player_double_jump.gd`; o `player.gd` só acrescenta | `scripts/player/` |
| Itens | `pulo_duplo` (ABILITY), `fragmento_chama_1`, `caderno_do_ivo` (KEY); Memória `licao_decorada` | `data/items/`, `memory_catalog.gd` (acrescentar) |
| Últimos Ecos | 2 novos em `last_echoes.gd` (acrescentar) | |
| Som | `AMBIENCE[&"pantano"]` com `"music": &"pantano"` (já pronta); sons dos inimigos, do lodo e da respiração | `audio_manager.gd` (acrescentar) |
| Testes | `tests/pantano_route_check.gd` (da porta da S3 ao Pulo Duplo); `tests/double_jump_check.gd`; o Rei no `boss_run_check.gd`; `pantano_enemies_check.gd`; `anchor_safe_check` | `tests/` |

## 10. Lore (aprovado em 23/12)
- **A academia** ensinava os Oráculos jovens a mexer em memórias. Os melhores treinavam em si mesmos; onde a memória
  saía, ficava um buraco úmido, e no buraco **cresceu o fungo**.
- **O Rei dos Esporos era o Reitor**, o primeiro a apagar a própria memória. Os alunos copiaram o mestre. **Ninguém diz o
  que ele apagou.** O fungo dele é o pulmão do brejo: por isso o Pântano respira com ele, e para quando ele cai.
- **O livro de pedra** (M1): o livro da academia, do tamanho de um monte, afundado até a metade.
- **A fonte** do pátio é a única água sem fungo: os alunos lavavam as mãos nela antes de mexer numa memória. Por isso a
  água parada da Elowen vem dela.
- **Ivo** (roteiro 3.6) mora na sala de aula do 2º andar e repete a mesma lição. Em 27/12 ele passou a procurar um caderno cuja letra "era minha", sem dizer onde está. O caderno continua no túnel do Canal.
- Textos (lápides, placas, Escutas, a linha do Pulo Duplo): pelo `guia_de_escrita.md`, com `Lang.t` e inglês, mostrados
  ao dev antes de gravar.

## 11. Pedidos ao chat principal (no fim, junto do merge)
1. **S3:** abrir a porta da esquerda (contrato: `pantano_01_margem.tscn`, entrada `porta_dir`) e pôr a fronteira nas
   últimas 20 colunas (raízes, água rasa, esporos, o som da respiração de longe).
2. **O sinal do Pulo Duplo** (os dois anéis de cogumelo claro) nos 4 lugares antigos: nicho da S3, beiral do Portão
   Branco e câmara do sino (S5), sacada da V2. A peça de decoração fica pronta aqui (`pantano_aneis`), para reusar.
3. **Ruínas, sala 3:** o Pulo Duplo não chega à sacada (seção 4.2).
4. A **janela do 5º Vagante** na Vila (o do armário da M5).
5. Tirar o nó do `demo_ending.gd` que encerra a demo antes do Pântano (se ainda estiver lá).
6. A ligação com o **Vale**: o lado do Pântano está pronto (24/12: a M4 leva a `vale_01_pe.tscn`, entrada `do_pantano`, e
   recebe pela `do_vale`); falta tirar o `close_passage(-6, -1, 17, 20)` da C1 no `build_vale.gd`.
7. ~~Incluir o Pântano no mapa do jogo.~~ Feito em 26/12: as 9 salas entram em `data/world_map.tres`.
8. O **merge**, só com o ok do dev.

## 12. Decisões do dev (23/12, respostas da 1ª passada)
1. **Dois Veios de Âmbar** na área (M2 e cripta). O "um por nível" do comentário do `amber_vein.gd` está desatualizado
   (o arquivo não é desta área: fica para o chat principal corrigir o comentário).
2. O lodo largo da M6 **pede o pogo**, com qualquer arma, e a M6 ganha o **Sopro do Eco** de volta à M4 (feito no mapa).
3. Sem Aluno na M4. O **1º Aluno estreia sozinho** no andar da entrada da M5 (col. 9, no lugar do Fungo, sem chegar ao
   monta-cargas); o dormitório fica **só com as Folhas** (feito no mapa).
4. O atalho fica como está: ~25 s pela conta, na meta; medir na sala pronta.
5. Os dois anéis também no **quarto do Ivo** e no **túnel do Canal** (feito no mapa).
6. As três Escutas **gravadas** como estão, com o inglês (feito).
