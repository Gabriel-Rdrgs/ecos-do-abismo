# Layout da Vila Cerrada

> **Status (17/12/2026): PROPOSTA, aguardando o dev.** Nada é construído antes do ok. Os mapas ASCII abaixo são os
> mesmos arquivos de `tools/levels/vila/` (1 caractere = 1 tile de 32 px); as cenas vão sair de
> `tools/levels/build_vila.gd`. Perguntas ao dev: seção 8.
> Base: `mapa_mundo.md` (seção 4, salas V1–V5 do `mapa_mundo.json`), `inimigos_vila.md`, `planejamento_futuro.md`
> (2.4 e 3), `roteiro_subtexto.md` (3.6, Dália). Mesmo formato do `layout_santuario.md`.

## 1. O que a Vila é

A vila da intro que **fecha as portas quando os Vagantes passam**. É a primeira vez que o jogador vê **gente viva**:
moradores com medo, atrás de portas e janelas, que o jogador **nunca** enfrenta. Os inimigos são aquilo de que a vila
tem medo: Vagantes que se apagaram (Vagante Partido, Lanterneiro Oco). Pouca luta: 5 inimigos comuns e o mini-chefe.
A emoção aqui é **ser o estranho**: o Santuário acolheu; a Vila tranca a porta. Fica no alto, ao ar livre, na
superfície, ao lado da Torre do Sino.

```
          (fundo: a Ponte Partida já aparece longe, a oeste)
 [V5] Ponte Partida ◄── [V3] Capela ◄────────── [V2] Ruas de Lótus ◄────────── [V1] Portões Fechados ◄── S5 Torre do Sino
  vão de 14 (Investida)   torre do sino          A ─┐ (entra pelo alto)          muralha + portão (abre por dentro)
  └─► Vale (C1, depois)   Fragmento no topo         B ─┐ (Lanterneiro no telhado)
                                                       C  Âncora ⚓ · boca do porão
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
   no telhado de uma casa joga frascos de fogo. Embaixo: a **Âncora** na pracinha e, ao lado, a **boca do porão** do
   Coletor (grade aberta, escada quebrada). Acima da entrada, uma **sacada alta** com um brilho (Pulo Duplo).
5. Escolhe: **V4** (desce pelo porão: o Carrasco) ou **V3** (a capela, a oeste, e depois a ponte).
6. **V4**: antessala, portão da arena, **Carrasco**. Vencido: a **Chave do Elevador** (cerimônia) e, atrás dele, a
   **pedra com o machado** (Tarefa 4). Volta pelo poço (Sopro do Eco).
7. **V3 → V5**: a capela e a sua torre; do alto da torre sai-se para a **Ponte Partida**: anda-se até onde ela
   quebra e se vê o outro lado (o caminho do Vale), longe demais até para o dash.

### Tamanhos: mapa × jogo

| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| V1 Portões Fechados | 4 × 2 | 96 × 18 | 4 × 1,3 | a altura é só a muralha |
| V2 Ruas de Lótus | 5 × 3 | 120 × 23 | 5 × 1,7 | três terraços cabem em 1,7 telas; mais alto seria céu vazio |
| V3 Capela | 3 × 2 | 72 × 20 | 3 × 1,5 | igual na largura; a torre cabe em 1,5 |
| V4 Porão do Coletor | 3 × 2 | 72 × 16 (+ poço) | 3 × 1,2 | arena de chefe baixa e larga (o arremesso da corrente é horizontal) |
| V5 Ponte Partida | 13 × 1 | 96 × 13 | **4** × 1 | **pergunta 1**: 13 telas de ponte reta seriam ~40 s andando sem nada; o resto da ponte (o lado do Vale) aparece do outro lado do vão |

## 2. Inimigos (inimigo → ritmo → resposta)

Números e comportamento: `inimigos_vila.md`. Regra do dev (16/12): um em que o parry é a melhor resposta, um em que
outra mecânica é melhor.

| Inimigo | Ritmo | Pune | Resposta principal | Onde |
|---|---|---|---|---|
| **Vagante Partido** | golpe segurado (aviso sorteado 0,35–1,0 s) | parry no tempo "de sempre" | **parry** no tempo certo | V1 (rua larga, sem buraco: o 1º), V2 terraço A, V3 nave — sempre sozinho |
| **Lanterneiro Oco** | de longe + zona (frasco laranja, fogo 3 s) | ficar parado | **dash** para fechar a distância; pogo por cima do fogo | V2 no telhado (acima do jogador), V5 na ponta da ponte (encurralado: buraco atrás) |
| **Carrasco** (mini-chefe) | segurado + lento que bate rápido + agarrão; corrente na metade da vida | pânico, ficar colado | ler o atraso, parry, pular a varredura, dash no agarrão | V4, arena |

Total: 3 Partidos, 2 Lanterneiros, 1 Carrasco. Os moradores não lutam.

## 3. Regras de design conferidas

| Regra | Como a Vila cumpre |
|---|---|
| Nada flutua | beirais presos na torre de vigia (V1), na parede da capela (V3) e na parede do porão (V4); a sacada alta presa na parede (V2); a câmara do sino apoiada na parede da torre (V3); a ponte em pilares (V5). Decoração com o pé no chão (`deco()`) |
| Nada "recortado por um quadrado" | a casa do terraço B é uma casa (telhado + degrau de caixotes), não um bloco solto; as vergas da arena descem do teto |
| Quem cai sempre volta | V2: cada terraço tem um beiral para subir ao de cima; a boca do porão cai na antessala da V4, que tem beirais e o poço de volta (com Sopro do Eco). V5: o vale embaixo da ponte é `KillZone` (85 de dano e volta ao último chão, como nas Ruínas). V1: quem pulou a muralha sai pelo portão (abre por dentro) |
| Cura é rara | nenhum Veio de Âmbar na primeira visita; 1 na sacada alta da V2 (Pulo Duplo). A cura da área é a Âncora da V2 |
| Itens importantes têm cerimônia | Chave do Elevador (ItemGetSequence ao vencer o Carrasco); o Machado (a pedra, Tarefa 4) |
| Beco sem saída tem recompensa | V3 câmara do sino → Fragmento de Memória; V4 nicho atrás da parede rachada → Lasca de Âmbar + estela; V2 sacada alta (Pulo Duplo) → Veio de Âmbar |
| Mostrar antes de alcançar | a **Ponte Partida** no fundo da V1 e o vão dela na V5 (Investida); a sacada alta da V2 (Pulo Duplo) |
| Cada habilidade abre ≥ 3 lugares | a Investida abre aqui a Ponte (V5 → Vale); o Pulo Duplo, a sacada da V2 |
| Toda área: ≥ 2 entradas e atalho até uma Âncora | entradas: Torre do Sino e (depois) a Ponte. Atalho: o portão da V1 abre por dentro. Âncora na V2, a 15 tiles da boca do porão (volta rápida ao chefe) |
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
  Lótus, um édito pregado nele: estela). Ao lado, uma **torre de vigia** caída (col. 63–66).
- **Caminho:** três beirais na face direita da torre (col. 67–69, linhas 9, 6, 3) → topo da torre (linha 2) → pulo de
  5 tiles até o alto da muralha (linha 0) → cai do lado de dentro. Ao cair, **as portas fecham em onda** (seção 6,
  `VilaShutters`). Rua larga e plana (col. 0–51): o **Vagante Partido** (col. 26) sozinho, sem buracos, para aprender
  o atraso com calma.
- **Atalho:** do lado de dentro, o portão abre com [E] (`OneWayDoor`, abre pela esquerda) e fica aberto (save).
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
######....................................................######......................................######
######....................................................######......................................######
######....................................................######.....####.............................######
######....................................................######.....####---..........................######
######....................................................######.....####.............................######
######....................................................######.....####.............................######
######....................................................######.....####---..........................######
######....................................................######.....####.............................######
.....................................................................####...................................
.....................................................................####---................................
.....................................................................####...................................
................................v............................D.......####.......................p...........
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
  - **C** (col. 0–39, chão 23): a pracinha da **Âncora** (col. 30) e, ao lado, a **boca do porão** (col. 14–17),
    na frente da casa do Coletor (fachada grande, porta arrombada).
- **Caminho:** de A para B e de B para C, desce-se pulando a beirada. Para voltar, um beiral em cada degrau (col.
  80–83 linha 14; col. 36–39 linha 20).
- **Saídas:** direita (A) → V1; esquerda (C, chão 23) → V3; boca do porão → V4 (queda; volta pelo poço).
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
######............................................................##########..............##########################################
######............................................................##########..............##########################################
######........................................######################################################################################
######........................................######################################################################################
..............................................######################################################################################
..........................................----######################################################################################
..............................................######################################################################################
....................................k.........######################################################################################
####################....############################################################################################################
####################....############################################################################################################
####################....############################################################################################################
####################....############################################################################################################
####################....############################################################################################################
####################....############################################################################################################
```

### V3 — Capela (3 × 1,5 telas) — nome e papel: **pergunta 2**
- **Objetivo:** um lugar calmo depois da rua (sem Lanterneiro), o caminho para a Ponte e um prêmio no alto.
- **O que o jogador vê:** a nave de uma capela da Lótus (col. 20–71), alta, com o altar apagado e bancos virados.
  Um Partido na nave (col. 46). À esquerda, a **torre do sino** (col. 0–17), separada da nave por uma parede com
  passagem embaixo.
- **Caminho:** quatro beirais empilhados na parede esquerda da torre (linhas 17, 14, 11, 8). Do último sai-se para a
  esquerda (chão 8) → V5. Da linha 8 pula-se para a **câmara do sino** (col. 8–17, piso na linha 5): **Fragmento de
  Memória** (beco com recompensa).
- **Saídas:** direita (chão 20) → V2; esquerda, no alto da torre (chão 8) → V5.
- **Visível e inalcançável:** —

```
# coluna -6 linha -6
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
####################################################################################
######..................##....................................................######
######..................##....................................................######
######..................##....................................................######
######..................##....................................................######
....................r...##....................................................######
..............############....................................................######
..............############....................................................######
........................##....................................................######
######----..............##....................................................######
######..................##....................................................######
######..................##....................................................######
######----..............##....................................................######
######..................##....................................................######
######..................##....................................................######
######----..............##....................................................######
######..................##....................................................######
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
- **O que o jogador vê:** cai pelo poço (col. 60–63) numa **antessala** de pedra úmida (col. 54–63), com correntes
  e ganchos na parede (o lugar onde o Coletor guardava o que recolhia: lore na **pergunta 3**). À esquerda, debaixo de
  uma verga, a passagem para a **arena** (col. 8–49, 16 tiles de altura, chão liso: espaço para a varredura, o
  agarrão e a corrente na horizontal). No fundo da arena, atrás de outra verga, a **câmara da pedra** (col. 0–5).
- **Luta:** ao entrar na arena, o **portão** (`BossGate`, col. 52) fecha; barra de chefe e música. O Carrasco (col. 16)
  começa de costas, olhando a pedra. Fases, golpes e números: `inimigos_vila.md` 3. Golpe de misericórdia: o de chefe
  (por enquanto o da espada, `mercy_guardiao`; o próprio vem com a arte).
- **Vencido:** os dois portões abrem; a **Chave do Elevador** cai onde ele morreu (ItemGetSequence, "liga o elevador
  da Fenda Leste"). A câmara da pedra fica aberta: a **pedra com o machado** (Tarefa 4: "Olhar" antes, "Puxar" depois).
- **Segredo (marca "S" do mapa):** a parede da direita da antessala é **rachada** (col. 64, `B`): atrás, um nicho com
  uma **Lasca de Âmbar** e uma estela (o livro do Coletor). O Machado quebra em 1 golpe; a espada em 3.
- **Saída:** pelo poço, para cima: quatro beirais embaixo dele (col. 60–63, linhas 17, 14, 11, 8) e o **Sopro do Eco**.
- **Visível e inalcançável:** —

```
# coluna -6 linha -8
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
######......##..........................................####..........##############
######......##..........................................####..........##############
######......##..........................................####..........##############
######......##..........................................####..........##############
######......##..........................................####......----##############
######......##..........................................####..........##############
######......##..........................................####..........##############
######......##..........................................####......----##############
######......##..........................................####..........##############
######......##..........................................####..........##############
######......##..........................................####......----##############
######......##..........................................####..........##############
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

### V5 — Ponte Partida (4 × 1 telas) — tamanho: **pergunta 1**
- **Objetivo:** ver o caminho do Vale e não poder ir (Investida). Primeiro "eu já vi isso!" da Investida.
- **O que o jogador vê:** sai do alto da torre da capela para o **tabuleiro de uma ponte de pedra** (linha 9) sobre um
  vale de névoa, em pilares (col. 40, 64, 88). A ponte **quebra** na col. 23: um vão de **14 tiles**, e do outro lado
  (col. 0–9) a ponta da ponte continua, com um lampião apagado e a estrada do Vale sumindo na névoa. Perto da quebra,
  o **Lanterneiro** (col. 27), encurralado entre o jogador e o buraco: joga frascos enquanto o jogador atravessa a
  ponte (o fogo num tabuleiro estreito obriga a pular). Uma estela na quebra.
- **Câmera:** perto da quebra ela anda um pouco para a esquerda para mostrar o outro lado (como a câmera sobe sob o
  alçapão da S4).
- **Quem cai:** o vale é `KillZone` (85 de dano e volta ao tabuleiro, com o fogo do abismo trocado por névoa).
- **Saídas:** direita (chão 9) → V3. Esquerda, do outro lado do vão → Vale, sala C1 (fechada até o Vale existir).
- **Visível e inalcançável:** o outro lado da ponte.

```
# coluna -6 linha -6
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
######......................................................................................................
######......................................................................................................
######......................................................................................................
######...........................l..............................................................p...........
################..............##############################################################################
################..............##############################################################################
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
######....##..................................##......................##......................##......######
```

## 6. Peças novas de código

| Peça | O que faz | Onde |
|---|---|---|
| Gerador | `build_vila.gd` estende `level_builder.gd` (`out_dir`, `maps_dir`, `skin`), lê os `.txt`; letras novas `v`, `l`, `C` tratadas **no `build_vila.gd`** (o `level_builder.gd` só ganha funções novas no fim, se precisar) | `tools/levels/` |
| **Portas que fecham** (`VilaShutters`) | fachadas de casas (provisório desenhado em código: parede, porta, janela com luz); uma `Area2D` em cada uma: quando o player passa, a porta/janela bate (som + poeira), a luz apaga, uma depois da outra. Fica fechada (é o jeito da vila); é só visual, sem colisão | `scripts/world/vila_shutters.gd` |
| **Vozes atrás das portas** | em 2–3 portas, aviso "Escutar" (`WorldPrompt`): uma fala curta de morador com medo (caixa de diálogo comum, `data/dialog/vila_*`); sem menu, sem loja, sem NPC (pergunta 4) | `scripts/world/vila_door_voice.gd` |
| Ritmos no `EnemyBase` | `windup_min`/`windup_max` (aviso sorteado), estado HOLD com tremor, `feint_chance` (finta, sem uso nesta área); **só acrescentado**, Oco/Mariposa/Guardião iguais | `scripts/enemy/enemy_base.gd` (compartilhado) |
| Vagante Partido | `EnemyBase` + golpe segurado, 2º golpe (1 em 3), recuo depois de 2 golpes | `scenes/enemy/vila_partido.tscn`, `scripts/enemy/vila_partido*.gd` |
| Lanterneiro Oco | foge para 5–8 tiles, frasco em arco (laranja, não aparável), fogo no chão 3 s (dano como os espinhos), golpe fraco encurralado | `scenes/enemy/vila_lanterneiro.tscn`, `scripts/enemy/vila_lanterneiro*.gd`, `scenes/projectiles/` (frasco, fogo)* |
| Carrasco | chefe (como o Guardião): barra, música, 2 fases, misericórdia, `immune_to_hazards` | `scenes/enemy/vila_carrasco.tscn`, `scripts/enemy/vila_carrasco*.gd` |
| Chave do Elevador | o Carrasco entrega `chave_elevador` (o item-chave que o painel da S4 já pede) | já existe o painel; só dar o item |
| Câmera da Ponte | zona que desloca a câmera para a esquerda perto da quebra | `scripts/world/vila_camera_peek.gd` |
| Teste de rota | `tests/vila_route_check.gd`: da S5 (porta da Vila) → V1 (sobe a torre, pula a muralha, abre o portão) → V2 → V3 → V5 (até a quebra; o outro lado **não** se alcança) → V3 → V2 → Âncora → V4 (vence o Carrasco com o dano do teste) → chave no save → volta pelo poço; a sacada da V2 **não** se alcança sem Pulo Duplo; nada flutua; nenhuma sala sem saída | `tests/` |

\* `scenes/projectiles/vila_*` não está na lista de donos: pergunta 5.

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

**Prompts** (em inglês, paleta da art_bible, fundo liso) em `docs/05_ai_handoffs/prompts_arte_vila.md`, na Tarefa 2:
tileset da Vila (molde M1), fundo em 6 camadas (C0–C5), fachadas e portas (aberta/fechada), portão e muralha, torre de
vigia, capela e sino, ponte e pilares, a boca do porão, a pedra; folhas do Partido, do Lanterneiro (+ frasco e fogo) e
do Carrasco. Música e sons: lista de candidatos (gratuitos, licença comercial) **antes** de baixar, para o seu ok.

## 8. Perguntas ao dev

1. **Tamanho da V5 (Ponte Partida):** 4 telas no jogo em vez das 13 do mapa (o mapa não muda)? O vão de 14 tiles
   fica para a Investida.
2. **A V3 ("Capela de Liriel" no mapa):** a Liriel já mora no Santuário (e é do chat A). Proposta: a V3 é a **capela
   onde ela servia antes de subir**, hoje vazia: altar apagado, bancos virados, e **nada** dela que mexa no arco (sem
   vela, sem cinza). Nome: **(a)** "Capela Vazia", **(b)** "Capela da Lótus" ou **(c)** manter "Capela de Liriel"?
   Ou ela não tem ligação nenhuma com a Liriel?
3. **O Coletor:** quem era (o que ele "coletava" para o Conclave)? Isso vai na estela do nicho secreto e no nome do
   porão. Não escrevo o lore sem a sua resposta (e o herói do machado fica para a Tarefa 4, como combinado).
4. **Moradores:** "portas que fecham" + vozes atrás de 2–3 portas (falas curtas, `data/dialog/vila_*`) bastam nesta
   rodada? O mapa marca um **NPC na V1**: proposta, uma voz pelo olho-mágico do portão (um vigia com medo), sem menu.
   A **Dália** (roteiro 3.6) entra agora ou depois, com o arco dela?
5. **Projéteis do Lanterneiro** (frasco e fogo): posso criar `scenes/projectiles/vila_*` e `scripts/projectiles/vila_*`?
   Não estão na lista de donos.
6. **Recompensas** (seção 3): Veio de Âmbar na sacada (Pulo Duplo), Fragmento de Memória no sino da capela, Lasca de
   Âmbar no nicho secreto do porão. Ok?
