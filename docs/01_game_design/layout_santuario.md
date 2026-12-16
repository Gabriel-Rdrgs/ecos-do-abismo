# Layout do Santuário das Almas

> **Status (16/12/2026): APROVADO e CONSTRUÍDO (S1–S5).** A S6 fica para quando a Cidade Afundada existir. Os mapas
> ASCII abaixo são os mesmos arquivos de `tools/levels/santuario/` (1 caractere = 1 tile de 32 px); as cenas saem de
> `tools/levels/build_santuario.gd`. Respostas do dev e mudanças feitas na construção: seção 8.
> Base: `mapa_mundo.md` (seção 4 e mapa de salas S1–S6), GDD 3.3 (Santuário) e 2.3 (Liriel, Elowen, Eco-Sussurrante),
> `planejamento_futuro.md` (regras de 16/12). Mesmo formato do `layout_ruinas_cinzentas.md`.

## 1. O que o Santuário é

O hub do jogo: o lugar onde os Vagantes descansam, no alto, logo abaixo da superfície. É a **primeira vez que o jogador sai
do escuro**: as Ruínas foram descida e subida no subterrâneo; a Escada do Peregrino sobe até a luz e a Praça tem céu
aberto. Sem inimigos, sem morte por queda. A emoção aqui é **alívio e curiosidade**: a Âncora principal aos pés de um
Colosso sentado, lugares vazios onde alguém vai morar, e cinco caminhos que saem dali, dois deles visivelmente fechados.

```
                      [S5] Torre do Sino
           Vila ◄──── (porta, andar de cima) ────► Fortaleza (beiral alto: Pulo Duplo)
                          │  sino no topo (Pulo Duplo)
                          │  elevador interno (atalho que se destrava lá em cima)
 Pântano ◄── [S3] ──── [S2] Praça da Âncora ⚓ ──── [S4] Fenda Leste ──(vão de dash)──► Cavernas
  Passagem Oeste    (2 andares, Colosso sentado)        │ alçapão no teto (atalho da Fortaleza, só abre de cima)
  nicho no teto           │                             │ elevador parado (chave da Vila)
  (Pulo Duplo)            │                           [S6] Poço do Elevador ──► Cidade Afundada
                    [S1] Escada do Peregrino
                          │  (sobe 3,5 telas; vão de dash logo no início)
                    Ruínas, sala 9 (poço no teto, depois da visão)
```

### Ordem em que o jogador vê as coisas (primeira visita)
1. Sala 9 das Ruínas: depois da visão e do Dash, um **facho de luz desce de um poço no teto** (a passagem escura da direita
   sai). Dois beirais levam até ele.
2. **S1**: sobe em zigue-zague; logo no 1º andar um **vão de 7 tiles que só passa com dash** (o Dash recém-ganho já serve).
   Letreiro "Santuário das Almas — Escada do Peregrino" na primeira entrada.
3. **S2**: sai do poço do chão e dá de cara com a **Âncora principal**, aos pés de um Colosso sentado; o céu aberto em cima.
   Descansa. Os lugares dos NPCs estão vazios (lanternas apagadas).
4. Escolhe: **S3** (oeste, Pântano: rota segura), **S4** (leste: elevador parado, alçapão fechado, a Fenda) ou **S5**
   (a torre: Vila no alto, Fortaleza num beiral que não alcança).

### Tamanhos: mapa × jogo
O mapa do mundo é em telas e é aproximado (a sala 9 das Ruínas é 2 × 2 no mapa e 1 × 1 no jogo). Aqui o jogo segue o mapa,
exceto onde ficaria cansativo para um hub, que o jogador atravessa muitas vezes:

| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| S1 Escada do Peregrino | 1 × 4 | 24 × 44 | 1 × 3,3 | igual (o resto do mapa é a parede da escada) |
| S2 Praça da Âncora | 5 × 2 | 120 × 24 | 5 × 1,8 | igual |
| S3 Passagem Oeste | 4 × 1 | 96 × 9–11 | 4 × 0,8 | igual |
| S4 Fenda Leste | 4 × 1 | 96 × 10 | 4 × 0,75 | igual |
| S5 Torre do Sino | 2 × 6 | 48 × 70 | 2 × 5,2 | igual (com elevador interno, ver S5) |
| S6 Poço do Elevador | 1 × 12 | 24 × 82 | 1 × 6 | **metade**: 12 telas dariam ~26 s de viagem; com 6, ~13 s |

## 2. Inimigos (inimigo → ritmo → resposta)

| Inimigo | Ritmo | Resposta principal |
|---|---|---|
| — | — | — |

**O Santuário não tem inimigos** (decisão do mapa). Não há morte por queda nem abismo (`KillZone`): quem cai volta a pé.
A regra "parry útil + outra mecânica melhor" vale para as áreas que saem daqui (Pântano, Cavernas, Vila...).

## 3. Regras de design conferidas

| Regra | Como o Santuário cumpre |
|---|---|
| Nada flutua | beirais presos na parede; pisos largos apoiados na parede ou em colunas de sustentação (fundo); a ponte da Praça liga os dois terraços e passa pela cabeça do Colosso; lajes penduradas em viga/teto |
| Nada "recortado por um quadrado" | o teto da base da torre (S2) desce numa verga de porta; o teto baixo da S3 é parte do teto, com o nicho cavado nele; sem blocos soltos |
| Máx. ~4 correntes por tela | S1: 2 + 1 + 2 em telas diferentes; S5: 3 (uma laje fixa + uma que vira) na mesma tela; elevadores usam correntes como arte da plataforma, não como peças soltas |
| Quem cai sempre volta | todos os vãos caem no andar de baixo, com beirais para subir; o fundo da Fenda (S4) tem degrau; cair no poço da S1 leva à sala 9, que tem os beirais de volta |
| Cura é rara | 2 Veios de Âmbar no Santuário: um num desvio da S1 (alcançável já), um na câmara do sino (só com Pulo Duplo) |
| Itens importantes têm cerimônia | nada de item-chave aqui; a chave do elevador (Vila) e o Pulo Duplo (Pântano) têm a cerimônia deles lá |
| Beco sem saída tem recompensa | S1 nicho → Veio de Âmbar; S4 fundo da Fenda → lápide; S3 nicho (Pulo Duplo) → Fragmento de Memória; S5 sino (Pulo Duplo) → Veio de Âmbar |
| Mostrar antes de alcançar | S3 nicho no teto com brilho; S4 elevador parado + alçapão selado; S5 Portão Branco num beiral alto e o sino lá em cima |
| Cada habilidade abre ≥ 3 lugares, 1 numa área antiga | o **Pulo Duplo** abre aqui o nicho da S3, o Portão Branco e o sino (S5) |

## 4. Medidas usadas

Pulo sobe ~3,5 tiles (degrau seguro 3); vão sem dash ≤ ~6,5 tiles; com dash no alto do pulo ~8. Coordenadas como nas
Ruínas: `fy(r) = 11 + 32r` (topo do chão da linha r), player em pé em `fy(r) − 28`, centro da coluna `32c + 16`.
**Pulo Duplo** ainda não existe: os lugares dele foram postos a **6 tiles** acima do ponto mais alto que se alcança
(fora do alcance de 3,5 + dash; dentro de ~2 × 3,5). Ajustar quando ele existir.

## 5. As salas

Legenda dos mapas (a mesma das Ruínas): `#` pedra · `-` viga atravessável (sobe-se por baixo) · `=` laje de 2 correntes
(fixa) · `~` laje de 1 corrente (vira) · `p` onde o player nasce (só para testar a sala sozinha) · `a` Veio de Âmbar ·
`r` Fragmento de Memória · `k` Âncora. A 1ª linha diz a coluna e a linha do canto. Portas, poços de transição, elevadores,
alçapão, lugares dos NPCs, lápides e decoração ficam no código do gerador, como nas Ruínas.

### Sala 9 das Ruínas (mudança)
- **Objetivo:** ligar o fim das Ruínas ao Santuário sem a tela de "Fim da demonstração".
- **Muda:** a passagem escura da direita (`DemoEnd`) **fecha**; o teto ganha um **poço** (col. 19–22) com um facho de
  luz descendo, e a parede direita ganha **dois beirais** (linhas 1 e −2). Do 2º beiral se pula para dentro do poço e a
  sala troca para a base da S1 (transição para cima). Quem cai do poço da S1 aparece no alto deste e pousa no beiral.
- **Trava:** Dash ("depois do Guardião"): a sala 9 só existe depois do chefe, e o vão de dash vem logo na S1.
- Só a sala 9 é regerada; as outras voltam com `git checkout`.

```
# coluna -6 linha -12
#########################....#######
#########################....#######
#########################....#######
#########################....#######
#########################....#######
#########################....#######
######........................######
######........................######
######........................######
######........................######
######...................-----######
######........................######
#.............................######
#........................-----######
#...................###.......######
#.......p...........###.......######
####################################
####################################
####################################
####################################
####################################
####################################
####################################
```

### S1 — Escada do Peregrino (1 × 3,3 telas, sobe)
- **Objetivo:** a subida para a luz; **primeiro uso do Dash** fora da sala onde foi ganho.
- **O que o jogador vê:** um poço alto de pedra mais clara que a das Ruínas, degraus quebrados e beirais nas paredes,
  estátuas de peregrinos subindo esculpidas na parede (fundo), e **a luz ficando mais forte** a cada andar (facho que
  desce do poço de cima).
- **Caminho** (de baixo para cima; cada andar se atravessa de um jeito e se sobe pela parede do outro lado):
  - **Andar 0** (chão 4): sai do poço do chão (col. 19–22) e pousa à esquerda. Beirais na parede esquerda (linhas 1, −2).
  - **Andar 1** (chão −5): **vão de 7 tiles** (col. 9–15) — só com pulo + dash. Placa "Pulo + Dash: vãos largos" na
    beirada. Quem cai volta ao andar 0 e tenta de novo. Beirais na parede direita (−8, −11).
  - **Andar 2** (chão −14): vão de 6 com uma **laje fixa** no meio (col. 5–6, linha −16), para a esquerda. Quem cai
    pousa no andar 1, lado esquerdo (e repete o dash). Beirais na esquerda (−17, −20).
  - **Andar 3** (chão −23): vão de 6 com uma **laje que vira** (col. 14–15), para a direita. Quem cai pousa no andar 2.
    Beirais na direita (−26, −29, −32).
  - **Topo:** da última viga, uma **laje fixa** (col. 12–15, linha −34) e a **sacada** (col. 0–7, linha −36), embaixo do
    poço de cima (col. 4–7). Pula-se direto para dentro do poço → Praça.
- **Desvio (beco com recompensa):** do beiral −32 sobe-se a um beiral curto (−35) e dali a um **nicho cavado na parede
  direita** (col. 24–26, linha −38) com um **Veio de Âmbar**.
- **Saídas:** poço de baixo → sala 9 (cair); poço de cima → S2 (pular para cima). Quem cai da S2 aparece no alto deste
  poço e pousa na sacada.
- **Visível e inalcançável:** — (sala de subida).

```
# coluna -6 linha -46
##########....######################
##########....######################
##########....######################
##########....######################
##########....######################
##########....######################
######...........................###
######.........................a.###
######........................######
######........................######
##############................######
##############.............---######
######............====........######
######........................######
######....................----######
######........................######
######........................######
######....................----######
######........................######
######........................######
######....................----######
######........................######
######........................######
######----########..~~..############
######....########......############
######........................######
######---.....................######
######........................######
######........................######
######---.....................######
######.....==.................######
######........................######
#########......###########----######
#########......###########....######
######........................######
######....................----######
######........................######
######........................######
######....................----######
######........................######
######........................######
######----#####.......##############
######....#####.......##############
######........................######
######---.....................######
######........................######
######........................######
######---.....................######
######........................######
######..............p.........######
#########################....#######
#########################....#######
#########################....#######
#########################....#######
#########################....#######
#########################....#######
```

### S2 — Praça da Âncora (5 × 1,8 telas)
- **Objetivo:** o coração do hub: descanso, NPCs, e as três saídas à vista.
- **O que o jogador vê:** sai do poço do chão (col. 52–55) e a **Âncora principal** (col. 62) está logo ali, aos pés
  de um **Colosso sentado** (a cena `Colossus` das Ruínas, col. 66–75), com o céu aberto em cima (átrio sem teto) e um
  facho de luz sobre a Âncora (a "Âncora farol", ideia E7). Dos dois lados, terraços em arcos:
  - **embaixo à esquerda: a Capela** (sob o terraço) — lugar de **Liriel** (Ritos; vem da Vila);
  - **em cima à esquerda: o Leitoril** — lugar de **Elowen** (Arcana; vem do Arquivo), ao lado da porta para a S3;
  - **embaixo à direita: o Mercado** (sob o terraço) — lugar do **Cartógrafo** (vende mapas; nome a decidir), ao lado
    da porta para a S4;
  - **em cima à direita: a base da Torre** — 4º lugar reservado (Tecelão Kael, Guardião Vorath ou outro).
  Os lugares começam **vazios** (lanterna apagada, banco, objetos do ofício). O Eco-Sussurrante não vem ao Santuário
  (fica nas Fendas).
- **Caminho:** o Colosso é a escada do meio (degraus de 3 tiles do lado direito: entulho → mão → ombro → cabeça, como
  nas Ruínas). A cabeça (linha 12) fica no meio de uma **ponte de vigas** que liga os dois terraços. Do terraço da
  esquerda sai a **porta para a S3** (linha 12). O terraço da direita entra na **base da torre** por uma porta (verga nas
  col. 84–85); lá dentro, dois beirais na parede (linhas 9 e 6) e o **poço para a S5** (col. 116–119), para cima.
  A **porta para a S4** fica embaixo à direita, no chão da praça (linha 24).
- **Lápide:** perto da Âncora (col. ~47), "o que é o Santuário" (texto rascunhado a partir do GDD; você revisa).
- **Saídas:** S1 (poço no chão, cair), S3 (porta esquerda, em cima), S4 (porta direita, embaixo), S5 (poço no teto da
  base da torre, para cima).
- **Visível e inalcançável:** pelo átrio aberto, no **fundo (parallax)**, a Fortaleza da Lótus no alto de um penhasco e a
  torre do sino (precisa da arte do fundo, A6).

```
# coluna -6 linha -6
##########################################################################################################################....######
##########################################################################################################################....######
##########################################################################################################################....######
##########################################################################################################################....######
##########################################################################################################################....######
##########################################################################################################################....######
######....................................................................................################################....######
######....................................................................................################################....######
######....................................................................................##..................................######
######....................................................................................##..................................######
######....................................................................................##..................................######
######....................................................................................##..................................######
######....................................................................................##..............................----######
######....................................................................................##..................................######
..............................................................................................................................######
..........................................................................................................................----######
..............................................................................................................................######
..............................................................................................................................######
######----##################################--------------------------..........--------############################################
######....##################################............................................############################################
######........................................................................................................................######
######----....................................................................................................................######
######........................................................................................................................######
######........................................................................................................................######
######----....................................................................................................................######
######........................................................................................................................######
######..............................................................................................................................
######----..........................................................................................................................
######..............................................................................................................................
######.........................................................p....k...............................................................
##########################################################....######################################################################
##########################################################....######################################################################
##########################################################....######################################################################
##########################################################....######################################################################
##########################################################....######################################################################
##########################################################....######################################################################
```

### S3 — Passagem Oeste (4 × 0,8 telas)
- **Objetivo:** a saída "segura" para o Pântano (sem trava) e o primeiro **"eu já vi isso!"** do Pulo Duplo.
- **O que o jogador vê:** uma colunata coberta que **desce para o oeste**; quanto mais perto do Pântano, mais umidade,
  raízes e poças (decoração). No meio, o teto baixa e tem um **buraco com um brilho dourado** lá dentro.
- **Caminho:** da porta da Praça (direita, chão 8) para a esquerda. Uma **poça funda** (col. 61–65, 4 tiles abaixo do
  chão) se pula ou se atravessa por dentro (degrau para sair). O chão desce dois degraus (linha 9, depois 10) até a
  porta do Pântano (esquerda, chão 10).
- **Visível e inalcançável:** o **nicho no teto** (col. 44–52): a abertura (col. 44–47) fica 6 tiles acima do chão;
  dentro, sobre a rocha, um **Fragmento de Memória** (col. 50). Só com **Pulo Duplo** — que se ganha logo ali, no Pântano.
- **Saídas:** direita → S2 (terraço de cima); esquerda → Pântano, sala M1 (sem trava).

```
# coluna -6 linha -6
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
######......................................######.........####.......................................######
######......................................######.........####.......................................######
######......................................######......r..####.......................................######
######......................................######....#########.......................................######
######................................................................................................######
######......................................................................................................
######......................................................................................................
######......................................................................................................
######..........................................................................................p...........
######........................................#####################.....####################################
######..............................###############################.....####################################
####################################################################....####################################
####################################################################....####################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### S4 — Fenda Leste (4 × 0,75 telas)
- **Objetivo:** mostrar **duas coisas fechadas** (elevador e alçapão) e o caminho para as Cavernas, que pede dash.
- **O que o jogador vê:** uma galeria de pedra com máquinas antigas.
  - **Elevador parado** (col. 32–36): a plataforma de ferro está no nível do chão, presa por correntes, com o painel
    ao lado (col. ~30). Sem a chave, o painel diz **"Trancado — falta: Chave do Elevador"** (com o ícone da chave);
    com a chave, **"[E] Descer"**. A plataforma desce pelo chão (S6).
  - **Alçapão selado no teto** (col. 58–61): uma laje com o selo da Lótus e luz vazando pelas frestas. Embaixo dele, a
    mensagem **"Não abre deste lado"** (a mesma da porta de um lado só). É o **atalho de volta da Fortaleza** (sala F4):
    quando ela existir, abre-se lá de cima e se cai aqui.
  - **A Fenda** (col. 77–83): uma rachadura de 7 tiles no chão, com vento subindo. **Só passa com pulo + dash.**
- **Desvio:** quem cai na Fenda (4 tiles de fundo) acha uma **lápide** (col. 81) e sobe por um degrau de volta.
- **Saídas:** esquerda → S2 (embaixo); direita → Cavernas, sala K1 (depois da Fenda); elevador → S6 (chave);
  alçapão ← F4 (só de lá).
- **Visível e inalcançável:** o elevador parado e o alçapão. A Fenda, "se ainda não tiver Dash", não acontece na rota
  normal: quem chega ao Santuário já tem o Dash (a sala 9 dá o Dash e a S1 o exige). Por isso a Fenda vira o
  **segundo teste de dash**, não uma trava.

```
# coluna -6 linha -6
################################################################....########################################
################################################################....########################################
################################################################....########################################
############################################################################################################
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
......................................................................................................######
......................................................................................................######
......................................................................................................######
..............p.......................................................................................######
######################################.....########################################.......##################
######################################.....########################################.......##################
######################################.....########################################.......##################
######################################.....##########################################.....##################
######################################.....##########################################.....##################
######################################.....##########################################.....##################
######################################.....#################################################################
######################################.....#################################################################
```

### S5 — Torre do Sino (2 × 5,2 telas, sobe)
- **Objetivo:** subir até a **Vila Cerrada**; ver a **Fortaleza** sem poder entrar; guardar um segredo no topo.
- **O que o jogador vê:** o interior de uma torre de pedra clara, com janelas altas (fundo) e o **sino enorme**
  pendurado lá no alto, visível desde o meio da subida. À direita, uma **coluna de pedra com o poço do elevador interno**.
- **Caminho** (cinco lances, alternando os lados; cada queda leva só ao lance de baixo):
  - **A** (chão 4 → −7): beirais na parede esquerda (1, −2, −5).
  - **B** (−7 → −18): uma **laje fixa** (col. 25–27) e uma **laje que vira** (col. 31–33) no meio, um beiral na coluna
    (−16) e uma viga para subir.
  - **C** (−18 → −29): vão de 5 no piso (pula-se sem dash) e beirais na esquerda (−21, −24, −27).
  - **D** (−29 → −40): **vão de 7** (col. 15–21) — dash; beirais na coluna (−32, −35, −38).
  - **E** (−40 → −49): beirais na esquerda (−43, −46) até o **andar da Vila** (chão −49).
- **Elevador interno (proposta, ver pergunta 2):** no andar da Vila, a plataforma está presa por uma trava. **[E]
  Destravar** (uma vez; vai no save) e ela passa a descer e subir entre o andar da Vila e a base da torre (~8 s).
  Embaixo, antes de destravar, o painel diz "Preso lá em cima". É o atalho que abre de um lado só: subir a torre a pé
  só na primeira vez.
- **Saídas:** baixo → S2 (poço do chão, cair); esquerda, andar da Vila → **Vila Cerrada, sala V1**; direita, no
  **beiral 6 tiles acima** do andar da Vila → **Fortaleza, sala F1** (Pulo Duplo).
- **Visível e inalcançável:** o **Portão Branco** da Fortaleza, aberto, com luz branco-dourada (Conclave), no beiral
  (col. 43–47, linha −55) que o pulo não alcança; e a **câmara do sino** (piso de vigas na linha −59), que se alcança
  do beiral do Portão Branco com Pulo Duplo.
- **Recompensa do topo:** **Veio de Âmbar** na câmara do sino (col. 4). Proposta extra (barata): golpear o sino o faz
  **tocar** (som grave que se ouve em todo o Santuário), sem prêmio.

```
# coluna -6 linha -72
############################################################
############################################################
############################################################
############################################################
############################################################
############################################################
######................................................######
######................................................######
######................................................######
######................................................######
######................................................######
######................................................######
######....a...........................................######
######-------------------------------------...............##
######....................................................##
######....................................................##
######....................................................##
######...........................................###########
######...........................................###########
######................................................######
######................................................######
######................................................######
######................................................######
######----#######################################.....######
######....#######################################.....######
######.........................................##.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
###########################################----##.....######
###########################################....##.....######
######.....................................----##.....######
######.........................................##.....######
######.........................................##.....######
######.....................................----##.....######
######.........................................##.....######
######.........................................##.....######
######.....................................----##.....######
######.........................................##.....######
######.........................................##.....######
######----###########.......#####################.....######
######....###########.......#####################.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
#####################.....###########----------##.....######
#####################.....###########..........##.....######
######.........................................##.....######
######..................................-------##.....######
######.........................................##.....######
######.........................................##.....######
######..............................~~~........##.....######
######.........................................##.....######
######.........................===.............##.....######
######.........................................##.....######
######.........................................##.....######
######----#######################################.....######
######....#######################################.....######
######----.....................................##.....######
######.........................................##.....######
######.........................................##.....######
######----.....................................##.....######
######.........................................##.....######
######................................................######
######----............................................######
######................................................######
######................p...............................######
##########################....###################.....######
##########################....##############################
##########################....##############################
##########################....##############################
##########################....##############################
##########################....##############################
```

### S6 — Poço do Elevador (1 × 6 telas, desce)
- **Objetivo:** o atalho Santuário ↔ Cidade Afundada (chave da Vila).
- **O que o jogador vê:** a viagem: a plataforma desce por um poço largo (col. 3–20), passando por **camadas do mundo**
  (fundo): a fundação do Santuário, alvenaria dos Oráculos, manchas de água e limo perto da Cidade. Embaixo, uma
  estação com chão de pedra (linha 4).
- **Como funciona:** com a chave, **[E] Descer** no painel da S4. A plataforma afunda pelo chão da S4 e a sala troca
  para o topo da S6 **com o player em cima da plataforma, já andando**; ela desce sozinha (~13 s) até a estação.
  Na estação, **[E] Subir** faz o caminho de volta até a S4.
- **Saídas:** cima → S4 (pela plataforma); baixo → **Cidade Afundada, sala U3** (o poço continua para baixo quando a
  Cidade existir; até lá, a estação de baixo é o fim da linha).
- **Visível e inalcançável:** nada aqui (ninguém chega sem a chave). O teaser do elevador é a S4.

```
# coluna -6 linha -84
##############.....#################
##############.....#################
##############.....#################
##############.....#################
##############.....#################
##############.....#################
#########..................#########
#########..................#########
#########..................#########
#########..................#########
#########..................#########
#########..................#########
#########..................#########
(... o poço segue igual até a linha -7 ...)
#########..................#########
######........................######
######........................######
######........................######
######........................######
######........................######
######........................######
######........................######
######........................######
######........................######
######................p.......######
####################################
####################################
####################################
####################################
####################################
####################################
```

## 6. Peças novas de código

| Peça | O que faz | Onde |
|---|---|---|
| **Gerador compartilhado** | os helpers do `build_ruinas_v2.gd` (`begin`, `load_map`, `place_marks`, portas, `deco`, `hint`, `finish`...) passam para uma base `tools/levels/level_builder.gd`; o das Ruínas passa a herdar dela **sem mudar nenhuma sala** (confiro gerando de novo e comparando). O novo `build_santuario.gd` herda a mesma base, com `OUT` e `MAPS` próprios | `tools/levels/` |
| **Transição vertical** | para cima: `exit_up()` (saída larga e baixa no alto de um poço, sem andar sozinho); a `RoomEntry` ganha `launch_speed`: o player chega **pulando para fora do poço** e anda para o lado por um instante, pousando na beirada (como em Hollow Knight). Para baixo já existe (`drop_exit` + entrada com `walk_in_time` 0) | `room_entry.gd`, `game_manager.gd`, gerador |
| **`MovingPlatform`** | plataforma (`AnimatableBody2D`, Layer 16) que anda entre paradas, com aceleração e freio; sinal `arrived`. Uma peça só para o elevador da S4/S6 e o da torre (e depois Cidade, `combate_v2.md` seção 5) | `scripts/world/moving_platform.gd` |
| **Painel do elevador** | área com aviso "[E] Descer / Subir / Destravar" (`ActionPrompt`) ou "Trancado — falta: X" com o ícone do item. Lê o requisito (habilidade ou item-chave) | `scripts/world/elevator_console.gd` |
| **Viagem entre salas** | quando a plataforma (com o player) passa pela saída do fundo da S4, a sala troca e a S6 começa com a plataforma no alto, já descendo (e o contrário na subida) | elevador + `RoomExit` |
| **Item-chave** | lista nova `key_items` no save (o mesmo jeito das habilidades); `data/items/chave_elevador.tres`; aparece no Inventário em Itens só quando o jogador tiver. Nesta tarefa ninguém ganha a chave (ela vem da Vila); o teste dá a chave para conferir a viagem | `player`, `game_manager.gd`, `inventory_panel.gd` |
| **Alçapão selado** | tiles sólidos + arte do selo + zona "Não abre deste lado". A abertura por cima (F4) fica para quando a Fortaleza existir | `scripts/world/sealed_hatch.gd` |
| **Lugar de NPC** | `NpcSpot` (Marker2D, grupo `npc_spot`, `npc_id`) + objetos do lugar; vazio por enquanto. Quando o NPC existir, ele aparece no lugar dele conforme o progresso | `scripts/world/npc_spot.gd` |
| **Saídas para áreas que ainda não existem** | depende da pergunta 1 | gerador |
| Letreiro da área | `AreaTitle` "Santuário das Almas" na 1ª entrada da S1 | gerador |
| **Teste de rota** | `tests/santuario_route_check.gd`, como o `ruinas_critical_path_check`: bot com teclas simuladas da sala 9 → S1 → S2 (descansa) → S3 → volta → S4 (Fenda com dash, o desvio da Fenda) → volta → S5 até a porta da Vila; o desvio do Veio da S1; confere que o nicho da S3, o Portão Branco e o sino **não** se alcançam sem Pulo Duplo; elevador trancado sem chave; com a chave dada pelo teste, a viagem S4 → S6 → S4; decoração apoiada; nenhuma sala sem saída | `tests/` |

As travas do Santuário são de **três tipos**, cada uma com cara própria (regra 8 do mapa):
1. **Física, de habilidade**: o vão de 7 (dash) e o beiral alto (Pulo Duplo). O jogador vê o obstáculo; não precisa de texto.
2. **Item-chave**: o painel do elevador, que diz o que falta.
3. **Abre do outro lado**: o alçapão, com "Não abre deste lado" (o jogador já conhece das Ruínas).

## 7. Assets

**Dá para construir tudo já, com o que existe** (como foi nas Ruínas: geometria primeiro, arte depois):
- terreno: o tileset das Ruínas (`RuinTerrainArt`), com a pedra um pouco mais clara e quente (tom de "lugar cuidado"),
  só ajustando a cor no nó;
- fundo: o `ruin_backdrop` com menos névoa; frente: o `ruin_foreground`;
- Colosso sentado: a cena `Colossus` das Ruínas; Âncora: a `checkpoint.tscn` (a principal, maior: escala 1,4 + facho de luz);
- elevador, alçapão, sino e lugares dos NPCs: **provisórios desenhados em código** (retângulos de pedra/ferro com
  contorno), trocados quando a arte chegar.

**Faltam (prompts propostos no apêndice):**

| # | Asset | Usado em | Prioridade |
|---|---|---|---|
| A1 | Plataforma do elevador + painel com fechadura | S4, S5, S6 | alta (é a cara da trava) |
| A2 | Alçapão selado com o selo da Lótus | S4 | alta |
| A3 | Sino grande pendurado | S5 | média |
| A4 | Lugares dos NPCs (capela, leitoril, banca do cartógrafo, 4º lugar) | S2 | média |
| A5 | Altar da Âncora principal (maior, mais trabalhado) | S2 | média |
| A6 | Fundo do Santuário (céu da superfície, Fortaleza no penhasco, torre) | S2, S3, S5 | média |
| A7 | Tileset próprio do Santuário (pedra clara, juntas com dourado gasto), pelo mesmo molde M1 das Ruínas | todas | baixa (depois de jogar) |
| — | Sons: sino, vento aberto, elevador (corrente + engrenagem) | todas | baixa (dá para gerar no `gen_sfx.py`) |

## 8. Decisões do desenvolvedor (16/12) e mudanças na construção

### Respostas
1. **Fim da demonstração: sai.** "Feche essa saída e a demo deixará de existir; vamos seguir como o jogo completo." A
   passagem da direita da sala 9 foi fechada e o `DemoEnd` saiu do jogo (a tela de créditos fica para o fim do jogo).
   As saídas para áreas que ainda não existem (Pântano na S3, Cavernas na S4, Vila na S5) ficam **fechadas por
   entulho**, sem texto, até a área existir.
2. **Elevador interno da Torre: aprovado** e construído (S5).
3. **Recompensas: aprovadas.**
4. **4º lugar de NPC: sem dono por enquanto** (NPCs novos e sidequests vêm com a história).
5. **S6:** se é só uma viagem, vira **animação** (o tamanho no mapa não muda). Fica para quando houver a Cidade e a
   Chave do Elevador; por enquanto o elevador da S4 está parado e trancado ("Trancado: falta a Chave do Elevador").
6. **Arte provisória** agora; os prompts saem conforme as peças ficam prontas (`docs/05_ai_handoffs/prompts_arte_santuario.md`).

### Ideia nova do dev: subir de volta pelos poços (o "Sopro do Eco")
Como no Hollow Knight, toda passagem vertical que se alcança pulando é **de ida e volta**: quem caiu por um poço do chão
sobe de volta pulando nele (a sala de cima recebe o player com um impulso para fora do buraco, que pousa na beirada).
O nosso jeito: **toda passagem que dá para subir tem o Sopro do Eco** — uma coluna de fagulhas teal subindo pelo poço
(o eco dos Vagantes que subiram antes), com uma rajada em volta do player quando ele pula para dentro. Queda sem volta
não tem sopro. Peças: `shaft_up`/`shaft_down` no gerador, `RoomExit.push_up`, `RoomEntry.launch_speed`, `EchoDraft`.

### Mudanças feitas na construção (o teste de rota achou)
- **S2:** o chão da Âncora não tinha como subir (o Colosso tem as costas lisas para esse lado). Entraram **3 beirais na
  parede esquerda** (linhas 21, 18, 15) e o terraço da esquerda virou viga nas col. 0–3 (linha 12). A ponte ganhou
  **dois vãos** (col. 64–67 e 70–73), um de cada lado da cabeça do Colosso: é por eles que se desce do andar de cima.
- **S2:** os beirais da base da torre desceram para as linhas 9 e 6 (de 4 em 4 linhas não dava para pular).
- **S5 (lance B):** a laje que vira desceu para a linha −12 (col. 30–32) e o beiral da coluna para a linha −15 (col.
  34–40): subir 3 linhas com um vão de 3 tiles não alcançava.
- **S3:** a porta da esquerda (Pântano) e a da direita da S4 (Cavernas) estão fechadas por entulho.

## 9. Ordem de construção (feita)
1. Gerador compartilhado (as Ruínas não mudam: comparo as cenas antes e depois).
2. Transição vertical (para cima) + sala 9 com o poço + S1 e S2 ligadas. Testo a subida e a queda.
3. S3, S4, S5 (sem elevadores), saídas para as áreas futuras (pergunta 1), lápides, lugares dos NPCs.
4. `MovingPlatform` + painel + item-chave: elevador da Torre e S4 ↔ S6.
5. `tests/santuario_route_check.gd`, suíte inteira, docs (backlog, CHANGELOG, tech_design), commit — um commit por passo.

---

## Apêndice: prompts de arte (também em `docs/05_ai_handoffs/prompts_arte_santuario.md`)

Todos começam pelo mesmo guia de estilo das Ruínas (copie antes de cada prompt):

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. Accents only where asked: spectral teal (echo), white-gold (the Conclave), igneous orange (the Abyss).
Lighting: soft, from the upper left. Seen exactly from the side (no perspective, no top view).
Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.
```

**A1 — Elevador** (salvar `assets/source/santuario/elevador_folha.png`)
```
A sprite sheet with 3 separate objects on the magenta background, side view, same scale:
1) A heavy elevator platform, 5 game tiles wide (about 5:1 width to height including its frame): a thick slab of dark
   iron and old stone, riveted, with two heavy chains rising from its ends and a worn gold Lotus emblem on the front edge.
   The top surface is perfectly flat and level (characters stand on it).
2) A control lectern for the elevator, about 1.5 tiles tall: carved stone post with an iron lever and a round lock
   plate with an empty keyhole; small dull-gold details.
3) The same lectern, but the keyhole glows faintly spectral teal (the key is in).
Leave generous magenta space between the objects.
```

**A2 — Alçapão selado** (`assets/source/santuario/alcapao_selado.png`)
```
A sealed trapdoor seen from BELOW, set in a stone ceiling, side view: a 4-tile-wide slab of pale stone crossed by
two iron bands, a large circular seal of the Lotus of the Conclave in worn white-gold in the middle, and thin lines of
white-gold light leaking through the cracks around it. Width to height about 4:1. Only the trapdoor, no ceiling around it.
```

**A3 — Sino** (`assets/source/santuario/sino.png`)
```
A huge ancient bronze bell hanging from a thick wooden yoke with iron straps, side view, about 4 tiles wide and 5 tiles
tall including the yoke. Dark green-brown patina, worn gold rim, a crack running up from the lip, faded engraved runes.
Calm and heavy, no motion lines.
```

**A4 — Lugares dos NPCs** (`assets/source/santuario/lugares_npcs.png`)
```
A sprite sheet with 4 small scenes on the magenta background, side view, same scale (each 3 to 4 tiles wide, 2 to 3 tiles tall),
each standing on its own flat base line, empty of people, everything cold and unlit:
1) A humble shrine of the Conclave: a small white stone altar with a closed white lotus carving, two unlit candles, a folded cloth.
2) A scholar's reading lectern: an open heavy book, a stack of scrolls, a small glass jar with a faint memory mist inside (very subtle teal).
3) A cartographer's stall: a low wooden table with rolled maps, an unlit hanging lantern on a pole, a small stool.
4) A cold forge corner: an anvil on a stump, a quenching bucket, tools on a rack.
```

**A5 — Altar da Âncora principal** (`assets/source/santuario/altar_ancora_principal.png`)
```
A grand resting altar: a wide round stone base (about 3 tiles wide, 2 tiles tall) with three steps, carved rings of
runes and a central basin where a spectral teal flame will burn (draw the basin empty and dark). Older and larger than a
simple shrine, built at the feet of something enormous. Same style as the attached small altar.
```
(anexar `assets/sprites/world/altar_descanso.png` como referência)

**A6 — Fundo do Santuário** (3 camadas, como o parallax das Ruínas; `assets/source/santuario/fundo_*.png`)
```
Layer 1 (far): a pale overcast dawn sky over a ruined highland; a tall cliff on the right with the white Fortress of the
Lotus on top (spires, white-gold glints, tiny at this distance). Wide panorama, 3:1.
Layer 2 (middle): silhouettes of the Sanctuary's own rooftops, a bell tower and broken arches, in cold grey-blue, flat
colour with soft edges, magenta sky so it can be cut out.
Layer 3 (near haze): a horizontal band of soft pale mist, on magenta.
```

**A7 — Tileset do Santuário**: o mesmo procedimento do `prompts_arte_tileset_v2.md` (molde M1), trocando no prompt
"ruined masonry of a colossal ancient temple" por "well-kept pale limestone masonry of a sanctuary, with thin worn gold
inlays in the joints, a few cracks". Só depois de jogar as salas.
