# Layout da Vila Cerrada

> **Status (17/12/2026): PROPOSTA v2, com as respostas do dev (seção 10). Aguarda o ok para construir.** Os mapas ASCII abaixo são os
> mesmos arquivos de `tools/levels/vila/` (1 caractere = 1 tile de 32 px); as cenas vão sair de
> `tools/levels/build_vila.gd`. Lore proposto: seção 8. Moradores: seção 9.
> **Para ver:** `layout_vila.png` (a Vila inteira), `layout_vila_salas.png` (V1–V4 e a Torre, de perto) e
> `layout_vila_ponte.png` (a Ponte em duas faixas), desenhados a partir dos mapas por
> `python3 tools/levels/vila/render_vila.py` (os mapas saem de `tools/levels/vila/gen_mapas.py`).

![A Vila Cerrada](layout_vila_salas.png)

![A Ponte Partida](layout_vila_ponte.png)
> Base: `mapa_mundo.md` (seção 4, salas V1–V5 do `mapa_mundo.json`), `inimigos_vila.md`, `planejamento_futuro.md`
> (2.4 e 3), `roteiro_subtexto.md` (3.6, Dália). Mesmo formato do `layout_santuario.md`.

> **22/12 (Fase 6):** Último Eco na V1: nicho dentro da muralha (cols. 54–56, chão 6), atrás de uma parede
> rachada na altura do adarve (col. 57).
>
> **22/12 (diretrizes HK, seção 7):** a Âncora da Vila fica na **V1** (col. 16, chão 12, entre as casas), uma sala antes
> da V2, que tem a porta do porão. A corrida até o Carrasco dá ~36 s jogando. O Partido do terraço B da V2 foi para a V1
> (agora cols. 36 e 48, longe da Âncora), para a corrida ter só 2 inimigos na V2. Vale sobre o que está escrito abaixo.

## 1. O que a Vila é

A vila da intro que **fecha as portas quando os Vagantes passam**. É a primeira vez que o jogador vê **gente viva**:
moradores com medo, atrás de portas e janelas, que o jogador **nunca** enfrenta. Os inimigos são aquilo de que a vila
tem medo: Vagantes que se apagaram (Vagante Partido, Lanterneiro Oco). Pouca luta: 5 inimigos comuns e o mini-chefe.
A emoção aqui é **ser o estranho**: o Santuário acolheu; a Vila tranca a porta. Fica no alto, ao ar livre, na
superfície, ao lado da Torre do Sino.

```
          (fundo: a Ponte Partida já aparece longe, a oeste)
  [V5] Ponte Partida ◄── [V3] Capela da Lótus ◄────────── [V2] Ruas de Lótus ◄────────── [V1] Portões Fechados ◄── S5 Torre do Sino
  13 telas, desafios    torre do sino           A ─┐ (entra pelo alto)          muralha + portão (abre por dentro)
  vão de 14 (Investida)  Fragmento no topo         B ─┐ (Lanterneiro no telhado)
                                                       C  Âncora ⚓ · casa do Coletor
                                                          │
                                                    [V4] Porão do Coletor
                                                     antessala → arena do Carrasco → câmara da pedra (Machado)
```

### Ordem em que o jogador vê as coisas (primeira visita)
1. **S5** (andar da Vila, no alto da Torre): a porta da esquerda leva à **V1**. Letreiro "Vila Cerrada" na 1ª entrada.
2. **V1**, do lado de fora: uma estrada no alto da encosta, céu aberto; ao fundo, a oeste, **a Ponte Partida**
   (silhueta no fundo, já inalcançável). Na frente, a **muralha da vila com o portão fechado** (selo da Lótus).
   Sobe-se pela **torre de vigia** caída ao lado e se pula para o alto da muralha.
3. Ao pular para dentro: **as portas e janelas da rua fecham uma a uma**, em onda, do perto para o longe (batidas de
   madeira, trincos, as luzes das janelas apagando). É o momento da área. Na rua larga, o **primeiro Vagante Partido**.
   Do lado de dentro, o portão **abre** ([E]): atalho de volta para a Torre.
4. **V2**: entra pelo terraço alto; a rua desce em três terraços para o oeste. No do meio, um **Lanterneiro Oco**
   no telhado de uma casa joga frascos de fogo. Embaixo: a **Âncora** na pracinha e, ao lado, a **casa do Coletor**, arrombada, do
   Coletor (grade aberta, escada quebrada). Acima da entrada, uma **sacada alta** com um brilho (Pulo Duplo).
5. Escolhe: **V4** (desce pelo porão: o Carrasco) ou **V3** (a capela, a oeste, e depois a ponte).
6. **V4**: antessala, portão da arena, **Carrasco**. Vencido: a **Chave do Elevador** (cerimônia) e, atrás dele, a
   **pedra com o machado** (Tarefa 4). Volta pelos beirais do poço e pela escada da casa.
7. **V3 → V5**: a capela e a sua torre; do alto da torre sai-se para a **Ponte Partida**: uma travessia de 13 telas
   com pequenos desafios (vãos, guarita, pilares, Partido, Lanterneiros) até onde ela quebra; o outro lado (o caminho do
   Vale) fica longe demais até para o dash.

### Tamanhos: mapa × jogo

| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| V1 Portões Fechados | 4 × 2 | 96 × 18 | 4 × 1,3 | a altura é só a muralha |
| V2 Ruas de Lótus | 5 × 3 | 120 × 23 | 5 × 1,7 | três terraços cabem em 1,7 telas; mais alto seria céu vazio |
| V3 Capela | 3 × 2 | 72 × 20 | 3 × 1,5 | igual na largura; a torre cabe em 1,5 |
| V4 Porão do Coletor | 3 × 2 | 72 × 16 (+ poço) | 3 × 1,2 | arena de chefe baixa e larga (o arremesso da corrente é horizontal) |
| V5 Ponte Partida | 13 × 1 | 312 × 13 | 13 × 1 | igual (dev, 17/12), com um desafio a cada 1–2 telas para não ser só andar  + **atalho da ronda** (23/12): alçapões na col. 64 (abre deste lado) e na col. 240 |

## 2. Inimigos (inimigo → ritmo → resposta)

Números e comportamento: `inimigos_vila.md`. Regra do dev (16/12): um em que o parry é a melhor resposta, um em que
outra mecânica é melhor.

| Inimigo | Ritmo | Pune | Resposta principal | Onde |
|---|---|---|---|---|
| **Vagante Partido** | golpe segurado (aviso sorteado 0,35–1,0 s) | parry no tempo "de sempre" | **parry** no tempo certo | V1 (rua larga, sem buraco: o 1º), V2 terraço A, V3 nave, V5 depois da guarita — sempre sozinho |
| **Lanterneiro Oco** | de longe + zona (frasco laranja, fogo 3 s) | ficar parado | **dash** para fechar a distância; pogo por cima do fogo | V2 no telhado (acima do jogador); V5 do outro lado do vão de 6 e na ponta da ponte (encurralado: buraco atrás) |
| **Carrasco** (mini-chefe) | segurado + lento que bate rápido + agarrão; corrente na metade da vida | pânico, ficar colado | ler o atraso, parry, pular a varredura, dash no agarrão | V4, arena |

Total: 4 Partidos, 3 Lanterneiros, 1 Carrasco. Os moradores não lutam.

## 3. Regras de design conferidas

| Regra | Como a Vila cumpre |
|---|---|
| Nada flutua | tábuas presas no andaime da torre de vigia (V1), na parede da capela (V3) e na parede do porão (V4); a sacada alta presa na parede (V2); a câmara do sino apoiada na parede da torre (V3); a ponte em pilares (V5). Decoração com o pé no chão (`deco()`) |
| Nada "recortado por um quadrado" | a casa do terraço B é uma casa (telhado + degrau de caixotes), não um bloco solto; as vergas da arena descem do teto |
| Quem cai sempre volta | V2: cada terraço tem um beiral para subir ao de cima; a porta da casa do Coletor leva à escada no alto do poço da V4; o poço tem beirais de volta até a escada. V5: o vale embaixo da ponte é `KillZone` (85 de dano e volta ao último chão, como nas Ruínas). V1: quem pulou a muralha sai pelo portão (abre por dentro) |
| Cura é rara | nenhum Veio de Âmbar na primeira visita; 1 na sacada alta da V2 (Pulo Duplo). A cura da área é a Âncora da V2 |
| Itens importantes têm cerimônia | Chave do Elevador (ItemGetSequence ao vencer o Carrasco); o Machado (a pedra, Tarefa 4) |
| Beco sem saída tem recompensa | V3 câmara do sino → Fragmento de Memória; V4 nicho atrás da parede rachada → Lasca de Âmbar + estela; V2 sacada alta (Pulo Duplo) → Veio de Âmbar |
| Mostrar antes de alcançar | a **Ponte Partida** no fundo da V1 e o vão dela na V5 (Investida); a sacada alta da V2 (Pulo Duplo) |
| Cada habilidade abre ≥ 3 lugares | a Investida abre aqui a Ponte (V5 → Vale); o Pulo Duplo, a sacada da V2 |
| Toda área: ≥ 2 entradas e atalho até uma Âncora | entradas: Torre do Sino e (depois) a Ponte. Atalho: o portão da V1 abre por dentro. Âncora na V2, a 20 tiles da porta da casa do Coletor (volta rápida ao chefe) |
| Parry útil + outra mecânica melhor | Partido (parry) e Lanterneiro (dash/pogo) |

## 4. Medidas usadas

As mesmas do Santuário: pulo sobe ~3,5 tiles (degrau seguro 3); vão sem dash ≤ ~6,5 tiles; com dash no alto do pulo
~8. `fy(r) = 11 + 32r` (topo do chão da linha r), player em pé em `fy(r) − 28`, centro da coluna `32c + 16`.
"Chão r" = a linha de pedra; o player fica na linha r − 1.
- **Pulo Duplo** (ainda não existe): a sacada da V2 está **6 tiles** acima do chão mais alto perto dela (como o nicho
  da S3).
- **Investida** (ainda não existe): o vão da Ponte tem **14 tiles** (o dash não passa de ~8). Ajustar quando ela existir.
- Conferido com um script (pulo 3, alcance 6 e 8): todos os inimigos, a Âncora e as saídas se alcançam; a sacada da
  V2 e o outro lado da Ponte **não**, nem com dash. O teste de rota de verdade vem na construção.

## 5. As salas

Legenda (a mesma das Ruínas e do Santuário, mais 3 letras novas): `#` pedra · `-` viga atravessável · `B` parede
rachada · `D` porta de um lado só · `p` onde o player nasce (testar a sala sozinha) · `a` Veio de Âmbar · `r` Fragmento
de Memória · `k` Âncora · **`v` Vagante Partido · `l` Lanterneiro Oco · `C` Carrasco**. A 1ª linha diz a coluna e a
linha do canto. Portas, poço, portões da arena, a pedra do machado, as fachadas das casas, estelas e decoração ficam no
código do gerador, como no Santuário.

### V1 — Portões Fechados (4 × 1,3 telas)
- **Objetivo:** apresentar a Vila (a vila fecha as portas), o primeiro Vagante Partido e um atalho de volta.
- **O que o jogador vê:** sai da Torre (direita, chão 12) numa estrada na encosta, céu aberto. No fundo, a oeste, a
  **Ponte Partida** (silhueta). Na frente, a **muralha** (col. 52–57) com o **portão fechado** (col. 55; selo da
  Lótus, um édito pregado nele: estela; ameias em cima). Ao lado, o **adarve** (col. 58–62, 6 tiles) e a **torre de
  vigia** de madeira (arte, col. 61–68) sobre um plinto de pedra.
- **Caminho:** as três tábuas da face direita da torre (3,0 / 5,5 / 8,1 tiles: as alturas da arte; dev, 18/12) → piso
  da cabine (10,2 tiles) → desce no adarve → sobe 3 tiles até o alto da muralha (linha 3) → cai do lado de dentro. Ao cair, **as portas fecham em onda** (seção 6,
  `VilaShutters`). Rua larga e plana (col. 0–51): o **Vagante Partido** (col. 26) sozinho, sem buracos, para aprender
  o atraso com calma.
- **Atalho:** do lado de dentro, o portão abre com [E] (`VilaGate`, uma `OneWayDoor` com a arte do portão; abre pela
  esquerda) e fica aberto (save).
- **Saídas:** direita → S5 (`santuario_05_torre.tscn`, entrada `porta_esq`, como manda o contrato); esquerda → V2.
- **Visível e inalcançável:** a Ponte Partida, no fundo.

```
# coluna -6 linha -12
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######....................................................######......................................######
######....................................................######......................................######
######....................................................######......................................######
######....................................................###########.................................######
######....................................................###########.................................######
................................................................#####.......................................
................................................................#####.......................................
................................................................#####.......................................
................................v............................D..#####...........................p...........
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### V2 — Ruas de Lótus (5 × 1,7 telas)
- **Objetivo:** o coração da Vila: as ruas em ladeira, o Lanterneiro, a Âncora e a descida ao porão.
- **O que o jogador vê:** a rua desce para o oeste em **três terraços**, cada um 6 tiles abaixo do outro, com fachadas
  de casas fechadas no fundo (janelas com luz que apaga quando ele passa; vozes atrás de algumas portas: seção 6).
  - **A** (col. 84–119, chão 11): entrada pela direita. Um Partido (col. 92). Acima da porta, a **sacada alta**
    (col. 114–119, linha 5) com um brilho: **Veio de Âmbar**, 6 tiles acima do chão (Pulo Duplo).
  - **B** (col. 40–83, chão 17): no meio, uma **casa** (col. 60–67, telhado na linha 13, degrau de caixotes nas col.
    68–69). O **Lanterneiro** está no telhado e joga frascos em quem chega pela direita (4 tiles acima do jogador). Ao
    chegar perto ele recua até a beira do telhado e, encurralado, bate com a lanterna.
  - **C** (col. 0–39, chão 23): a pracinha da **Âncora** (col. 30) e, ao lado, a **porta arrombada** ("Entrar", col. ~4) que desce ao porão,
    na frente da casa do Coletor (fachada grande, porta arrombada).
- **Caminho:** de A para B e de B para C, desce-se pulando a beirada. Para voltar, um beiral em cada degrau (col.
  80–83 linha 14; col. 36–39 linha 20).
- **Saídas:** direita (A) → V1; esquerda (C, chão 23) → V3; porta da casa do Coletor ↔ V4 (a escada no alto do poço). Sem buraco na rua (dev, 18/12: a boca do porão, um bloco por cima de um corte no chão, ficava feia; uma porta é o que a vista de lado mostra bem).
- **Visível e inalcançável:** a sacada alta (Pulo Duplo).

```
# coluna -6 linha -6
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
######........................................................................................................................######
######........................................................................................................................######
######........................................................................................................................######
######........................................................................................................................######
######.....................................................................................................................a..######
######..................................................................................................................------######
######........................................................................................................................######
######..............................................................................................................................
######..............................................................................................................................
######..............................................................................................................................
######............................................................................................v...................p.............
######....................................................................................##########################################
######...............................................................l....................##########################################
######............................................................########................##########################################
######............................................................########............----##########################################
######..........................................................############..............##########################################
######..........................................................############........k.....##########################################
######........................................######################################################################################
######........................................######################################################################################
..............................................######################################################################################
..........................................----######################################################################################
..............................................######################################################################################
..............................................######################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
####################################################################################################################################
```

### V3 — Capela da Lótus (3 × 1,5 telas)
- **Cálamo (dev, 22/12):** no fundo da nave, ao pé da torre do sino (col. 13). Folhas dele no chão da V2 (col. 1) e na
  porta da Capela (col. 67). Vende o mapa da Vila e a Promessa do Parry; depois deixa um bilhete e volta ao Santuário.
- **Objetivo:** um lugar calmo depois da rua (sem Lanterneiro), o caminho para a Ponte e um prêmio no alto.
- **O que o jogador vê:** a nave da capela (col. 20–71), alta, com o altar apagado e bancos virados; um
  confessionário com uma voz (seção 9). Nada aqui mexe no arco da Liriel.
  Um Partido na nave (col. 46). À esquerda, a **torre do sino** (col. 0–17), separada da nave por uma parede com
  passagem embaixo.
- **Caminho:** quatro beirais empilhados na parede esquerda da torre (linhas 17, 14, 11, 8). Do último sai-se para a
  esquerda (chão 8) → V5. Da linha 8 pula-se para a **câmara do sino** (col. 8–17, piso na linha 5): **Fragmento de
  Memória** (beco com recompensa).
- **Saídas:** direita (chão 20) → V2; esquerda, no alto da torre (chão 8) → V5.
- **Âncora escondida (dev, 22/12):** o teto da nave é grosso (linhas 0–5) e guarda o refúgio da irmã (col. 19–25, chão 5), com
  as velas que ela levou. A entrada é a parede do fundo da câmara do sino (col. 18), logo depois do Fragmento. Pista: a voz do
  confessionário. A 1ª versão, um bloco pendurado na torre com beirada própria, foi recusada: ficava óbvia.
- **Visível e inalcançável:** —

```
# coluna -6 linha -6
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
########................############################################################
########................#.......####################################################
########................B.......####################################################
########................B.......####################################################
....................r...B....k..####################################################
............########################################################################
............##############..................................................########
........................##..................................................########
######----..............##..................................................########
######..................##..................................................########
######..................##..................................................########
######----..............##..................................................########
######..................##..................................................########
######..................##..................................................########
######----..............##..................................................########
######..................##..................................................########
######..............................................................................
######----..........................................................................
######..............................................................................
######..............................................v...................p...........
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
```

### V4 — Porão do Coletor (3 × 1,2 telas + poço)
- **Objetivo:** a luta com o Carrasco; a Chave do Elevador; a pedra do machado.
- **O que o jogador vê:** chega pela escada a um **patamar** no alto do poço (col. 64–69, chão 5), desce o poço (col. 60–63) até uma **antessala** de pedra úmida (col. 54–63), com correntes
  e ganchos na parede e **caixas com números de casas** empilhadas (o que o Coletor recolhia: seção 8). À esquerda, debaixo de
  uma verga, a passagem para a **arena** (col. 8–49, 16 tiles de altura, chão liso: espaço para a varredura, o
  agarrão e a corrente na horizontal). No fundo da arena, atrás de outra verga, a **câmara da pedra** (col. 0–5).
- **Luta:** ao entrar na arena, o **portão** (`BossGate`, col. 52) fecha; barra de chefe e música. O Carrasco (col. 16)
  começa de costas, olhando a pedra. Fases, golpes e números: `inimigos_vila.md` 3. Golpe de misericórdia: o de chefe
  (por enquanto o da espada, `mercy_guardiao`; o próprio vem com a arte).
- **Vencido:** os dois portões abrem; a **Chave do Elevador** cai onde ele morreu (ItemGetSequence, "liga o elevador
  da Fenda Leste"). A câmara da pedra fica aberta: a **pedra com o Machado de Ásper** (`WeaponStone`: "Olhar" com ele vivo, "Puxar" depois; a
  cerimônia ensina a arma, que se equipa na Âncora; na volta, a pedra está vazia).
- **Segredo (marca "S" do mapa):** a parede da direita da antessala é **rachada** (col. 64, `B`): atrás, um nicho com
  uma **Lasca de Âmbar** e uma estela (o livro do Coletor). O Machado quebra em 1 golpe; a espada em 3.
- **Saída:** pelo poço, para cima: quatro beirais (col. 60–63, linhas 17, 14, 11, 8) até o patamar e a escada ("Subir") para a casa do Coletor.
- **Visível e inalcançável:** —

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
####################################################################################
######################################################################......########
##################################################################..........########
##################################################################..........########
######......####........................................####................########
######......####........................................####..........##############
######......####........................................####..........##############
######......####........................................####..........##############
######......####........................................####......----##############
######......####........................................####..........##############
######......####........................................####..........##############
######......####........................................####......----##############
######......####........................................####..........##############
######......####........................................####..........##############
######......####........................................####......----##############
######......####........................................####..........##############
######................................................................##############
######............................................................----B.....########
######................................................................B.....########
######................C........................................p......B.....########
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
```

### V5 — Ponte Partida (13 × 1 telas)
- **Objetivo:** ver o caminho do Vale e não poder ir (Investida). Primeiro "eu já vi isso!" da Investida. A travessia
  tem um desafio a cada 1–2 telas (dev, 17/12: "não ser uma ida somente").
- **O que o jogador vê:** sai do alto da torre da capela para o **tabuleiro de uma ponte de pedra** (chão 9) sobre um
  vale de névoa, apoiada em pilares. Da direita (V3) para a esquerda:
  1. **Cabeça da ponte** (col. 281–311): só a vista, para respirar.
  2. **Vão de 5** (col. 276–280): o tabuleiro caiu; pula-se. Ensina que embaixo é o vale.
  3. **Guarita** (col. 226–233): uma casinha de guarda sobre o tabuleiro, 7 tiles de altura; sobe-se por dois beirais
     na face direita (col. 234–236, linhas 6 e 3) e se desce do outro lado.
  4. **Vagante Partido** (col. 200), sozinho no tabuleiro estreito: o vale atrás dele deixa o recuo dele perigoso.
  5. **Vão de 7** (col. 186–192): **dash**.
  6. **De pilar em pilar** (col. 122–154): o tabuleiro inteiro caiu; restam os topos de 4 pilares (2 tiles abaixo do
     tabuleiro, vãos de 3 a 5). Pulos curtos, sem pressa.
  7. **Vão de 6 com Lanterneiro** (col. 64–69): o Lanterneiro (col. 56) fica do outro lado e joga frascos enquanto o
     jogador pula; o fogo cai na beirada de chegada.
  8. **A quebra** (col. 10–23): o 2º Lanterneiro (col. 27), encurralado entre o jogador e o buraco. Estela. Um vão de
     **14 tiles**, e do outro lado (col. 0–9) a ponta da ponte continua, com um lampião apagado e a estrada do Vale
     sumindo na névoa.
- **Câmera:** perto da quebra ela anda um pouco para a esquerda para mostrar o outro lado (como sob o alçapão da S4).
- **Quem cai:** o vale é `KillZone` (85 de dano e volta ao último chão, como nas Ruínas, com névoa no lugar do fogo).
- **Saídas:** direita (chão 9) → V3. Esquerda, do outro lado do vão → Vale, sala C1 (fechada até o Vale existir).
- **Visível e inalcançável:** o outro lado da ponte (Investida).
- Conferido com o script: sem dash não se passa do vão de 7; com dash chega-se à quebra; o outro lado, nunca.

```
# coluna -6 linha -6
####################################################################################################################################################################################################################################################################################################################################
####################################################################################################################################################################################################################################################################################################################################
####################################################################################################################################################################################################################################################################################################################################
####################################################################################################################################################################################################################################################################################################################################
####################################################################################################################################################################################################################################################################################################################################
####################################################################################################################################################################################################################################################################################################################################
######........................................................................................................................................................................................................................................................................................................................######
######........................................................................................................................................................................................................................................................................................................................######
######..................................................................................................................................................................................................................................########..............................................................................######
######..................................................................................................................................................................................................................................########---...........................................................................######
######..................................................................................................................................................................................................................................########..............................................................................######
######..................................................................................................................................................................................................................................########....................................................................................
######..................................................................................................................................................................................................................................########---.................................................................................
######..................................................................................................................................................................................................................................########....................................................................................
######...........................l............................l...............................................................................................................................................v.........................########........................................................................p...........
################..............#########################################.....####################################################.................................###############################.......###################################################################################.....#####################################
################..............#########################################.....####################################################.................................###############################.......###################################################################################.....#####################################
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
######....##........................##..................##............................##..................##.......................###.....###.....###.....###........##.............##............................##...........................................##..........##..........................##....................######
```

## 6. Peças novas de código

| Peça | O que faz | Onde |
|---|---|---|
| Gerador | `build_vila.gd` estende `level_builder.gd` (`out_dir`, `maps_dir`, `skin`), lê os `.txt`; letras novas `v`, `l`, `C` tratadas **no `build_vila.gd`** (o `level_builder.gd` só ganha funções novas no fim, se precisar) | `tools/levels/` |
| **Portas que fecham** (`VilaShutters`) | fachadas de casas (provisório desenhado em código: parede, porta, janela com luz); uma `Area2D` em cada uma: quando o player passa, a porta/janela bate (som + poeira), a luz apaga, uma depois da outra. Fica fechada (é o jeito da vila); é só visual, sem colisão | `scripts/world/vila_shutters.gd` |
| **Vozes atrás das portas** | em 4 portas, aviso "Escutar" (`WorldPrompt` / `ActionPrompt`): uma fala curta de morador com medo (caixa de diálogo comum, `data/dialog/vila_*`); sem menu, sem loja (seção 9) | `scripts/world/vila_door_voice.gd` |
| Ritmos no `EnemyBase` | `windup_min`/`windup_max` (aviso sorteado), estado HOLD com tremor, `feint_chance` (finta, sem uso nesta área); **só acrescentado**, Oco/Mariposa/Guardião iguais | `scripts/enemy/enemy_base.gd` (compartilhado) |
| Vagante Partido | `EnemyBase` + golpe segurado, 2º golpe (1 em 3), recuo depois de 2 golpes | `scenes/enemy/vila_partido.tscn`, `scripts/enemy/vila_partido*.gd` |
| Lanterneiro Oco | foge para 5–8 tiles, frasco em arco (laranja, não aparável), fogo no chão 3 s (dano como os espinhos), golpe fraco encurralado | `scenes/enemy/vila_lanterneiro.tscn`, `scripts/enemy/vila_lanterneiro*.gd`, `scenes/projectiles/vila_*`, `scripts/projectiles/vila_*` (frasco, fogo; ok do dev, 17/12) |
| Carrasco | chefe (como o Guardião): barra, música, 2 fases, misericórdia, `immune_to_hazards` | `scenes/enemy/vila_carrasco.tscn`, `scripts/enemy/vila_carrasco*.gd` |
| Chave do Elevador | o Carrasco entrega `chave_elevador` (o item-chave que o painel da S4 já pede) | já existe o painel; só dar o item |
| Câmera da Ponte | zona que desloca a câmera para a esquerda perto da quebra | `scripts/world/vila_camera_peek.gd` |
| Teste de rota | `tests/vila_route_check.gd`: da S5 (porta da Vila) → V1 (sobe a torre, pula a muralha, abre o portão) → V2 → V3 → V5 (até a quebra; o outro lado **não** se alcança) → V3 → V2 → Âncora → V4 (vence o Carrasco com o dano do teste) → chave no save → volta pelo poço e pela escada; a sacada da V2 **não** se alcança sem Pulo Duplo; nada flutua; nenhuma sala sem saída | `tests/` |


## 7. Assets

**Dá para construir tudo já, com placeholders legíveis** (como no Santuário: geometria primeiro, arte depois):
- terreno: o tileset das Ruínas (`skin "ruinas"`) tingido de **marrom mineral e cinza quente** (madeira e pedra de
  gente viva), só com a cor no nó, até a Vila ter o seu (regra da art_bible: cada área tem o próprio);
- fundo: o do Santuário (céu aberto) com a névoa ajustada, mais uma **silhueta provisória da Ponte Partida** desenhada
  em código na camada de longe;
- fachadas, portas, janelas, portão, torre de vigia, pedra do machado: provisórios em código (retângulos com
  contorno, como o elevador do Santuário);
- inimigos: placeholders a partir das folhas do Oco (tingidos: Partido cinza sem teal; Lanterneiro com uma lanterna
  laranja desenhada em código); Carrasco: placeholder grande desenhado em código até a folha de chefe.

**Prompts** (em inglês, paleta da art_bible, fundo liso): **já escritos** em `docs/05_ai_handoffs/prompts_arte_vila.md`:
tileset da Vila (molde M1), fundo em 6 camadas (C0–C5), fachadas e portas (aberta/fechada), portão e muralha, torre de
vigia, capela e sino, ponte e pilares, a boca do porão, a pedra; folhas do Partido, do Lanterneiro (+ frasco e fogo) e
do Carrasco. Música e sons: lista de candidatos (gratuitos, licença comercial) **antes** de baixar, para o seu ok.

## 8. Lore proposto (para o dev aprovar) — rascunho

O dev pediu uma sugestão (17/12). Tudo abaixo é proposta; os textos seguem o `guia_de_escrita.md` e passam pela sua
revisão antes de entrar no jogo. O herói do machado e a relação dele com o Carrasco ficam para a Tarefa 4 (pergunto lá).

**A ideia em uma frase:** a Vila fecha as portas porque **quem bate pode ser um dos seus**.

- **Os Vagantes são os filhos da Vila.** Quando alguém some e volta sem memória (vira Vagante), volta para casa: segue
  o cheiro das próprias coisas.
- **O Coletor** era o homem do Conclave na Vila. Quando alguém virava Vagante, ele passava de porta em porta e
  recolhia o que a família guardava da pessoa (roupa, carta, um brinquedo) "para a Chama limpar". Sem as coisas, o
  Vagante não acharia o caminho de casa. A Vila entregava: era o preço da proteção.
- **O que ele fazia de verdade:** não queimou nada. Guardou tudo no porão, em caixas com o número da casa. Por quê,
  ninguém diz (lacuna). É o tema do jogo escondido num porão: o Conclave manda **apagar**; o Coletor, sem coragem,
  **guardou tudo**, e escondeu.
- **O Carrasco:** como as coisas estão no porão, os Vagantes descem ao porão. O Conclave deixou o Carrasco lá embaixo
  para que nenhum subisse de volta até as portas. A casa do Coletor está arrombada; ele sumiu (lacuna).
- **O Lanterneiro Oco:** as famílias acendiam uma lanterna na janela para quem tinha ido (a vigília). O Conclave
  proibiu. O Lanterneiro é um Vagante que ainda carrega a lanterna da própria casa.
- **A Dália** (roteiro 3.6) é uma dessas mães. A caixa do filho dela está no porão: gancho para o arco dela, depois.

**Textos (rascunho):**

| Onde | Texto |
|---|---|
| Édito no portão (V1, estela) | "Por ordem do Conclave: / Não abra a quem bate depois do sino. / Não acenda lanterna para quem foi. / O que foi, a Chama limpa. / — Selo da Lótus" |
| Livro do Coletor (V4, nicho secreto) | "Casa 4: um gorro de lã. / Casa 9: duas cartas. Não abri. / Casa 12: nada. A mãe disse que não guardou nada. / Mentia. Todas mentem. Eu também. / — o Coletor" |
| Estela da quebra (V5) | "A ponte caiu no ano da Chama. / Ninguém mandou consertar. / Do outro lado a estrada ainda espera. / Estrada não sabe que ninguém vem." |
| Caixas no porão (V4, decoração) | só números pintados: 4, 9, 12, 17... (o jogador liga sozinho ao livro) |

## 9. Moradores: a sugestão (dev pediu, 17/12)

Os moradores aparecem **sem corpo**: portas, janelas, luz e voz. Nunca se luta com eles e eles nunca abrem a porta
nesta rodada. É barato, legível e é exatamente o que a intro promete.

1. **Portas que fecham em onda** (V1 e V2): o momento da área (seção 6, `VilaShutters`).
2. **Quatro vozes atrás de portas** ("Escutar", uma fala cada; `data/dialog/vila_*`):

| Onde | Quem | Fala (rascunho) |
|---|---|---|
| V1, postigo do portão (o "N" do mapa) | o vigia, antes de o jogador entrar | "Volte para a torre. Aqui não tem mais nada para levar." |
| V1, o mesmo postigo | depois de o portão abrir por dentro | "Quem abriu? Fecha. Fecha, por favor." |
| V2, terraço A | uma família | "Não é ele. Não é ele. Apaga a vela." |
| V2, porta da **Dália** (xícara virada no parapeito) | a mãe | "Se for você, espera. Eu ainda não consigo abrir." |
| V3, confessionário | um velho | "A irmã que rezava aqui subiu para a torre. Levou as velas. A gente ficou." |

3. **A Dália:** a porta e a voz dela entram **agora**; o **arco** dela (a caixa do filho, a xícara a mais na mesa)
   entra **depois**, com o sistema de conversas do chat A já mesclado.
4. **Um sinal pequeno depois do Carrasco:** vencido o Carrasco (marca na história), **uma** janela da V2 fica com a
   luz acesa quando o jogador passa. Ninguém abre, ninguém agradece. Custa uma linha de código.
5. A fala do confessionário **cita a Liriel** de longe (sem nome, sem tocar no arco dela). Se preferir, troco.

## 10. Respostas do dev (17/12)

1. V5 com as **13 telas do mapa**, com pequenos desafios no meio → seção 5 (V5).
2. A V3 se chama **Capela da Lótus**.
3. Lore do Coletor: "pode escrever a sugestão" → seção 8 (aguarda aprovação).
4. Moradores: "qual a sua sugestão?" → seção 9 (aguarda aprovação).
5. Projéteis do Lanterneiro em `scenes/projectiles/vila_*` e `scripts/projectiles/vila_*`: **ok**. E os prompts de
   **todos** os assets → `docs/05_ai_handoffs/prompts_arte_vila.md`.
6. Recompensas: **ok**.

## 11. Ajustes feitos na construção (17/12, achados pelo teste de rota)
O teste `tests/vila_route_check.gd` joga a rota com a física de verdade; três medidas do papel não funcionaram:
- **V1:** o pulo de 5 tiles da torre de vigia para a muralha não alcança, e quem caía entre as duas ficava preso.
  Agora há um **adarve** de pedra (col. 58–62, topo na linha 6) entre a muralha e a torre: desce-se da torre no adarve
  e sobe-se 2 tiles para a muralha (topo na linha 3). O arco do portão fica apoiado em dois pilares (decoração).
  A voz do vigia e o édito ficam à direita da torre (col. 71 e 76), na rua por onde o jogador chega.
- **V3:** a câmara do sino começa na col. 6 (era 8): o pulo do beiral de cima até ela era longo demais.
- **V5:** o vão do Lanterneiro tem **5** tiles (era 6): só pulando, sem dash, 6 tiles não passa.

- **V1 (18/12, volta):** o adarve virou passarela sobre uma **poterna** de 4 tiles livres (linhas 8–11) e o plinto da
  torre de vigia virou `one_way_collision`, permitindo voltar pelo portão aberto até a Torre do Sino (S5).
- **V5 (18/12, volta e névoa):** a guarita ganhou beirais espelhados na face esquerda (col. 223–225, linhas 6 e 3) e a
  `KillZone` do vale usa `fire = false` (só névoa escura, sem Fogo do Abismo).

## 12. O arco da Dália: "A xícara a mais" (✅ aprovado pelo dev, 18/12)

Arco **curto** (roteiro 3.8: encontrados pelo caminho fecham em poucas interações). Ela nunca aparece: é só a porta
da V2, a voz e a xícara no parapeito. Tudo cabe no que a Vila já tem (a voz atrás da porta, a caixa 17 com o
cavalinho no porão, a janela que fica acesa depois do Carrasco). Sem diário de missões: guiam a fala mais recente
dela e a descrição do item.

**O fio:** ela tranca a porta para não ver os Vagantes passarem, porque um deles pode ser o filho. O Coletor levou
as coisas do menino "para a Chama limpar". O arco é ela aceitar o que sobrou dele, sem que ele volte.

| Etapa | Quando | O que acontece | Fala |
|---|---|---|---|
| 1. Encontro (já existe) | sempre | "Escutar" na porta (`vila_dalia`) | "Se for você, espera. Eu ainda não consigo abrir." |
| 2. O pedido | ouviu a etapa 1 **e venceu o Carrasco** (`carrasco_vencido`; a janela dela já fica acesa) | a voz muda (`vila_dalia_pedido`): ela ouviu o barulho no porão | "Parou o barulho lá embaixo. / O Coletor levou as coisas do meu menino. Disse que era para a Chama. / Casa 17. Se ainda existir alguma coisa, eu não quero ver. / ... / Quero, sim." |
| 3. A caixa | etapa 2 ouvida (`vila_dalia_pedido`) | no porão (V4), a caixa 17 ganha "Pegar" (`VilaCaixa17`): o jogador leva o **Cavalinho de Madeira** (`dalia_cavalinho_pego`). Antes da etapa 2 a caixa é só cenário | — |
| 4. A soleira | com o cavalinho (`dalia_cavalinho_pego`) | na porta (`VilaDaliaDoor`), "Deixar na soleira" (ela não abre). Pequena pausa (`Timer`), a fala (`vila_dalia_soleira`), e o item sai do inventário (`dalia_soleira`) | "Ele dormia com esse cavalo. Tinha medo do escuro. / Não abre a porta. Eu pego depois." |
| 5. Desfecho | sair da V2 e voltar com `dalia_soleira` | marca `dalia_desfecho` (laço): a **porta fica entreaberta**, com luz quente, e a xícara no parapeito está **em pé**, ao lado de outra. "Escutar" troca para `vila_dalia_desfecho` e as antigas saem | "Deixei a porta assim. Se ele vier, entra. / Se não vier, tudo bem. A porta fica." |

**O item:** Cavalinho de Madeira (Objetos, `KEY`, `owned_flag = "dalia_cavalinho_pego"`, `gone_flag = "dalia_soleira"`).
- `description` (funcional): "Estava na caixa 17 do porão do Coletor. A Dália, da porta com a xícara na rua das casas, mora no número 17."
- `lore` (poético): "Uma perna mais curta que as outras. Alguém consertou com cera. Alguém tentou."

**Para os finais (roteiro 5.1):** o desfecho (`dalia_desfecho`) conta como **laço**. O arco não para sozinho: quem
nunca entrega o cavalinho deixa a Dália na etapa 2, esperando (conta como esquecimento, igual aos outros arcos parados).

**Arte nova:** só 1 peça (prompt **P1c** em `prompts_arte_vila.md`), uma variação da `porta_dalia`: porta entreaberta
com luz quente de dentro e **duas xícaras em pé** no parapeito. Até lá, a porta atual com fresta de luz e segunda
xícara desenhadas em código (`VilaDaliaDoor`). O ícone do cavalinho sai recortado de `caixa_17.png`.

**Decisões do dev (18/12):**
1. Arco curto em 5 etapas: **aprovado**.
2. Condição da etapa 2: **vencer o Carrasco (`carrasco_vencido`)**.
3. Filho ligado a um Vagante específico: **não agora** (mantém a lacuna).
4. Falas e textos do item: **aprovados**.
5. `RiteOfRelief.FRIENDS`: **não entra** (ela nunca viu o rosto do jogador).
6. Vender/perder o cavalinho: impossível — é item `KEY` controlado por `owned_flag`/`gone_flag`.
