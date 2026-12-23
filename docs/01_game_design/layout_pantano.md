# Layout do Pântano da Podridão

> **Atualização (23/12): aprovado com as mudanças de `revisao_pantano.md`.** Onde os dois discordarem, vale a revisão
> (faixa F2, Âncora na M4, respiração, elite, números). Falta passar as mudanças para este arquivo.
>
> **Status (21/12/2026): PROPOSTA, aguardando o ok do dev para construir (Tarefa 1).** Nada foi construído.
> Os mapas ASCII abaixo são os mesmos arquivos de `tools/levels/pantano/` (1 caractere = 1 tile de 32 px); saem de
> `python3 tools/levels/pantano/gerar_mapas.py` e as cenas vão sair de `tools/levels/build_pantano.gd`.
> **Conferido por script:** `python3 tools/levels/pantano/conferir_alcance.py` simula a física do player (pulo, dash,
> Pulo Duplo) sobre os mapas e diz o que se alcança com e sem o Pulo Duplo (seção 4).
> Base: `mapa_mundo.md` (seção 4 e as salas M1–M9 do `mapa_mundo.json`), GDD 3.2 (item 2), `planejamento_futuro.md`
> (seção 2), `roteiro_subtexto.md` (3.6 Ivo; 3.8 Elowen etapas 1–2), `prompts_chats_pantano_vale.md` (contrato das
> portas). Inimigos em detalhe: `inimigos_pantano.md`. Mesmo formato do `layout_vila.md`. Perguntas ao dev: seção 9.

## 1. O que o Pântano é

A **escola dos Oráculos**: uma academia que afundou num brejo. Aqui os Oráculos jovens aprendiam a mexer em memórias,
e os mais aplicados **testaram em si mesmos**: tiraram o que doía, corrigiram o que tinham errado. O que sobrou deles é
fungo. As Cavernas são a oficina dos Oráculos; o Pântano é a sala de aula. A emoção é **abafamento e pena**: tudo é
úmido, lento e meio vivo, e cada inimigo foi um aluno que queria acertar.

É a **rota segura** do jogo: entra direto pelo Santuário (S3, Passagem Oeste), sem trava, e os inimigos são um degrau
abaixo das Cavernas. Fica a oeste e um pouco abaixo do Santuário. Desce em dois braços a partir das Estufas: o braço
da **Torre dos Alunos**, que leva ao Rei dos Esporos, e o braço do **Brejo**, que desce até o Canal Velho (o caminho
da Cidade Afundada, que pede o Pulo Duplo).

```
                         Vale dos Colossos (porta do contrato, fechada até o merge)
                                ▲ subida lisa (Garra)
                                │
 [M5] Torre dos Alunos ◄──── [M4] Estufas de Esporos ◄── [M3] Academia Afundada ⚓ ◄── [M2] Charco Raso ◄── [M1] Margem ◄── S3 Passagem Oeste
  quarto do alto (Pulo Duplo)    │ poço no chão               fonte (água parada)
  Ivo (2º andar)                 ▼                            biblioteca
  monta-cargas (atalho)      [M6] Brejo Profundo (segredo: parede rachada)
  cripta: parede escura          │ poço
  (Ninhal, fechada)              ▼
    │ porta                  [M7] Lagoa dos Sapos (lugar do Cálamo, etapa 3)
    ▼                            │ descida
 [M8] Trono dos Esporos          ▼
  Rei dos Esporos            [M9] Canal Velho ──(túnel, Pulo Duplo)──► grade da Cidade Afundada (fechada)
  → Pulo Duplo + Fragmento I
```

### Ordem em que o jogador vê as coisas (primeira visita)
1. **S3**: a porta da esquerda (hoje com entulho; o chat principal abre depois do merge) leva à **M1**.
2. **M1 Margem**: letreiro "Pântano da Podridão". O fim de uma estrada de pedra da academia desce para a lama; ao longe,
   a silhueta da academia afundada. O primeiro **Fungo Cuspidor**, num monte de raízes, cospe de longe. O primeiro
   **poço fundo** (lama podre: dói e devolve à margem, não mata).
3. **M2 Charco Raso**: ilhas de lama e três poços; os primeiros **Sapos Saltadores**.
4. **M3 Academia Afundada**: o pátio da escola, com a **fonte** no meio (água parada) e a **Âncora** ao lado. O
   primeiro **Aluno Enlouquecido**, sozinho no pátio largo (a aula do parry). A biblioteca à esquerda.
5. **M4 Estufas de Esporos**: estufas de vidro quebrado. Uma **chaminé de pedra lisa** sobe do teto com luz do céu lá
   em cima (o Vale, com a Garra). Escolhe: a porta da esquerda (Torre) ou o **poço do chão** (Brejo).
6. **M5 Torre dos Alunos**: entra-se no meio da torre. **Lá em cima, um quarto com uma vela acesa**, alto demais
   (Pulo Duplo). Desce-se andar por andar; no 2º andar, **Ivo**, repetindo a mesma lição. No salão de baixo, a porta do
   Trono e o **monta-cargas** preso lá em cima (a trava fica embaixo: o atalho). Embaixo do salão, a cripta, com uma
   **parede rachada escura** que não cede (o Ninhal).
7. **M8 Trono dos Esporos**: o **Rei dos Esporos**. Vencido: o **Pulo Duplo** e o **Fragmento da Chama I**.
8. Na volta: o monta-cargas sobe; o **quarto do alto** da Torre (o caderno do Ivo) agora se alcança. Ivo lê.
9. O braço do Brejo (M6 → M7 → M9) pode ser feito antes ou depois do chefe. No fundo do Canal, a boca de um túnel
   com uma grade fica 6 tiles acima da lama: só com o Pulo Duplo (e a grade só abre quando a Cidade existir).

### Tamanhos: mapa × jogo
Como nas Cavernas, as salas ficam **menores no jogo que no mapa do mundo**: a graça aqui é a luta e a descida, não
atravessar.

| Sala | Mapa (telas) | Jogo (tiles de dentro) | Jogo (telas) | Por quê |
|---|---|---|---|---|
| M1 Margem | 5 × 2 | 72 × 18 | 3 × 1,3 | a porta da área; uma luta só |
| M2 Charco Raso | 6 × 2 | 96 × 18 | 4 × 1,3 | travessia de ilhas, baixa e comprida |
| M3 Academia Afundada | 7 × 3 | 96 × 19 | 4 × 1,4 | o pátio, a fonte e a biblioteca cabem em 4 telas |
| M4 Estufas de Esporos | 6 × 3 | 72 × 14 (+ chaminé de 18) | 3 × 1 (+1,3) | a altura do mapa é a chaminé do Vale |
| M5 Torre dos Alunos | 3 × 7 | 32 × 47 | 1,3 × 3,5 | **metade**, como o K3: a descida fica em ~20 s |
| M6 Brejo Profundo | 5 × 2 | 72 × 14 | 3 × 1 | |
| M7 Lagoa dos Sapos | 5 × 2 | 72 × 16 | 3 × 1,2 | |
| M8 Trono dos Esporos | 6 × 3 | 64 × 16 | 2,7 × 1,2 | arena de chefe (52) + antessala (12) |
| M9 Canal Velho | 2 × 6 | 32 × 32 | 1,3 × 2,4 | **metade** |

## 2. Inimigos (inimigo → ritmo → resposta)

Regra do dev (16/12): um inimigo em que o **parry é a melhor resposta** e um em que **outra mecânica é melhor**.
Detalhe e números: `inimigos_pantano.md`. Nomes provisórios.

| Inimigo | Ritmo | Pune | Resposta principal | Onde |
|---|---|---|---|---|
| **Fungo Cuspidor** | **de longe** (cuspe laranja em arco) + zona pequena (a poça de esporos) | ficar parado; trocar golpes de frente quando ele fecha o chapéu | **dash** para fechar a distância; **pogo** no chapéu; magia | M1, M2, M3 (sacada), M4 (floreira), M5, M6 |
| **Sapo Saltador** | **agarrão** (a língua, laranja) + salto em arco | ficar colado; tentar aparar | **dash para trás / pular por cima** quando o papo incha; bater na língua presa; **pogo** no salto | M2, M6, M7 |
| **Aluno Enlouquecido** | **lento que bate rápido**, sempre no mesmo compasso ("a lição decorada") | esquivar por pânico; ficar colado sem ler o tique | **parry** no compasso (atordoa na hora); quem não apara: distância e entrar depois | M3 (pátio: a aula), M4, M5 |
| **Rei dos Esporos** (chefe, M8) | de longe + zona (o chão vira névoa) + segurado + lento que bate rápido | ficar no chão; ficar no mesmo lugar | subir nas galerias; **parry** no esporo teal (volta nele) e no cetro; pular o pisão | M8 |

Total: 6 Fungos, 7 Sapos, 4 Alunos, 1 Rei. Em cada sala com luta há um de cada tipo ou só um tipo, nunca o mesmo
problema repetido três vezes seguidas.

## 3. Regras de design conferidas

| Regra | Como o Pântano cumpre |
|---|---|
| Nada flutua | as vigas `-` são **troncos caídos** (M2, M6), **floreiras penduradas** por correntes do teto da estufa (M4), **estantes** e **beirais de madeira** presos nas paredes da Torre (M5) e do Canal (M9), **galerias** de pedra presas na parede da arena (M8). As pedras da lagoa (M7) saem do fundo |
| Nada "recortado por um quadrado" | o monte de raízes (M1) e o toco (M2) são raízes; a fonte (M3) tem borda e fundo; o beiral sobre o túnel do Canal (M9) é a laje da antiga comporta |
| Quem cai sempre volta | a **lama funda** (`W`) é um `KillZone` sem fogo (85 de dano e volta ao último chão firme, como os espinhos; nunca mata). Toda queda de andar (Torre, Canal) tem beirais de 3 em 3 para subir; os poços entre salas (M4→M6, M6→M7, M7→M9) têm o **Sopro do Eco** de volta, como nas Cavernas |
| Cura é rara | 2 Veios de Âmbar: a cripta da Torre (beco, ao lado da parede escura) e o túnel do Canal (Pulo Duplo). A cura da área é a Âncora da M3 |
| Itens importantes têm cerimônia | **Pulo Duplo** (tela de habilidade) e **Fragmento da Chama I** (M8); o caderno do Ivo (`ItemGetSequence`, como o Frasco da Elowen) |
| Beco sem saída tem recompensa | M6 atrás da parede rachada → Fragmento de Memória; M5 cripta → Veio de Âmbar + lápide; M5 quarto do alto → o caderno do Ivo; M9 túnel → Veio de Âmbar |
| Mostrar antes de alcançar | M4 a chaminé lisa com o céu do Vale lá em cima (Garra); M5 o quarto do alto com a vela (Pulo Duplo) e a parede rachada escura (Ninhal); M9 a grade da Cidade no túnel alto (Pulo Duplo) |
| Cada habilidade abre ≥ 3 lugares, 1 numa área antiga | **Pulo Duplo**: aqui o quarto do alto (M5) e o túnel do Canal (M9); fora, o nicho da S3, o Portão Branco e o sino da S5, a sacada da V2 (conferido, seção 4). **Garra**: a chaminé do Vale (M4) |
| Toda área: ≥ 2 entradas e atalho até uma Âncora | entradas: S3 (agora), Vale (Garra) e Cidade (Pulo Duplo), as duas depois dos merges. Atalho: o **monta-cargas** da Torre (destrava-se embaixo; depois liga o andar da entrada ao salão do Trono). Da Âncora (M3) ao Rei: M3 → M4 (só atravessar) → monta-cargas → porta do Trono |
| Parry útil + outra mecânica melhor | Aluno (parry) e Fungo/Sapo (dash, pogo, distância) |
| Travas legíveis | parede lisa (Garra): a pedra polida das Cavernas, com riscos; parede rachada escura (Ninhal): a parede rachada comum, mas preta e com névoa (`N`, não quebra nesta rodada); a grade do Canal: ferro com limo |

## 4. Medidas usadas

As do Santuário e das Cavernas: o pulo sobe ~3,4 tiles, mas um **bloco sólido** sobe no máximo **2** (3 só passando
por uma viga `-`); vão sem dash ≤ ~6,5; com dash no alto do pulo ~8. `fy(r) = 11 + 32r` (topo do chão da linha r),
player em pé em `fy(r) − 28`, centro da coluna `32c + 16`. Poço com Sopro do Eco: o beiral de baixo 3 linhas abaixo da boca.
- **Pulo Duplo**: os lugares dele ficam **6 tiles** acima do ponto mais alto que se alcança sem ele (como a S3, a S5 e a V2).
- **Garra**: a saída do Vale fica 15 linhas acima do ponto mais alto que se alcança sem ela (mesmo com Pulo Duplo).
- **Lama funda** (`W`): a água fica **no nível da margem ou abaixo** (nunca acima do chão onde se pisa).

**Conferido com o script** (`conferir_alcance.py`, física do player: corpo 20 × 56, pulo −460, gravidade 980, dash
420 px/s por 0,18 s, segundo pulo −460):
- Pântano: todos os inimigos, a Âncora, a fonte, o Ivo, os lugares do Cálamo e da Elowen e todas as portas se alcançam
  **sem** Pulo Duplo; **só com** Pulo Duplo: o caderno do Ivo (M5) e o túnel da grade (M9); **nunca** sem a Garra: a
  saída do Vale (M4). Da cripta e do salão de baixo da Torre volta-se à entrada pelos beirais; do fundo do Canal, ao
  alto. A galeria do meio da arena (a mais alta) se alcança.
- Outras áreas, com o Pulo Duplo proposto (seção 7): **S3** nicho do teto → **alcança** (sem ele, não). **S5** beiral do
  Portão Branco → **alcança**; a câmara do sino, a partir do beiral → **alcança**. **V2** sacada alta → **alcança**.
  **Ruínas, sala 3** (a sacada da Cripta do Limiar) → **NÃO alcança, nem com o Pulo Duplo** (seção 7.4).

## 5. As salas

Legenda (a das Ruínas e das Cavernas, mais as letras do Pântano): `#` pedra · `-` viga/beiral atravessável ·
`B` parede rachada · `p` onde o player nasce (só para testar a sala sozinha) · `a` Veio de Âmbar · `r` Fragmento de
Memória · `k` Âncora · `l` lápide. **Novas:** `W` lama funda (`KillZone` sem fogo) · `w` água rasa (só o desenho) ·
`L` parede lisa (Garra) · `N` parede rachada escura (Ninhal, fechada) · `G` grade do Canal (Cidade, fechada) ·
`f` Fungo Cuspidor · `s` Sapo Saltador · `u` Aluno Enlouquecido · `K` Rei dos Esporos · `h` Pulo Duplo ·
`j` Fragmento da Chama I · `i` Ivo · `c` o caderno do Ivo · `F` a fonte (água parada da Elowen) · `e` lugar reservado
(Caderno de Aluna da Elowen, etapa 3) · `C` lugar do Cálamo (etapa 3) · `y` o monta-cargas da Torre.
Portas, poços, Sopro do Eco, letreiros, lápides, o portão da arena e a decoração ficam no código do gerador, como nas
outras áreas. A 1ª linha de cada mapa diz a coluna e a linha do canto.

### M1 — Margem (3 × 1,3 telas)
- **Objetivo:** a porta da área. Ensinar as duas coisas novas do Pântano com calma: o **Fungo** que cospe de longe e
  a **lama funda** que dói e devolve.
- **O que o jogador vê:** sai da porta (direita, chão 12) no fim de uma **estrada de pedra** da academia, que desce em
  dois degraus para a lama (chão 14 e 16). Água rasa, raízes, juncos; ao longe (fundo), a academia afundada e a Torre.
  Letreiro "Pântano da Podridão" (`AreaTitleTrigger`) e uma **lápide** no começo (col. 62).
- **Caminho:** desce da estrada; no meio da margem, um **monte de raízes** (col. 16–21, chão 14) com o primeiro **Fungo
  Cuspidor** em cima; ele cospe quem desce a estrada (alcance de ~10 tiles). Depois, o **primeiro poço fundo** (col.
  32–36, 5 tiles: pula-se). Quem cai leva 85 e volta à beirada.
- **Saídas:** direita → **S3** (`santuario_03_passagem.tscn`, entrada `porta_esq`: o contrato); esquerda → M2.
- **Visível e inalcançável:** —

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
- **Objetivo:** atravessar o charco; os primeiros **Sapos Saltadores** (com espaço para aprender o salto e a língua).
- **O que o jogador vê:** um charco largo e raso, com ilhas de lama e troncos; três **poços fundos** (5, 4 e 5 tiles).
- **Caminho:** da direita para a esquerda. Sobre o 1º poço, um **tronco caído** (viga, col. 73–79) para quem não quer
  pular rente à água. Um **Sapo** em cada trecho entre os poços (col. 64 e 42): o salto dele atravessa os poços, o do
  jogador também. No fim, um **toco** (col. 8–13, chão 14) com um **Fungo** que cobre a saída.
- **Saídas:** direita → M1; esquerda → M3.
- **Visível e inalcançável:** —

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
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
######................................................................................................######
............................................................................................................
................f..............................................................-------......................
..............######........................................................................................
..............######wwwwwwwwwwwwww........wwwwwwswwwwwwww.........wwwwswwwwwww..................p...........
##################################WWWWW###################WWWW##################WWWWW#######################
##################################WWWWW###################WWWW##################WWWWW#######################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### M3 — Academia Afundada (4 × 1,4 telas)
- **Objetivo:** o coração da área: a **Âncora**, a **fonte** da Elowen, o primeiro **Aluno** (a aula do parry) e a biblioteca.
- **O que o jogador vê:** entra por um **terraço** alto (direita, chão 15) e vê o **pátio** da escola embaixo (chão 23):
  arcos quebrados no teto, colunas cobertas de fungo, e no meio a **fonte**, com a água parada e escura (a única água
  limpa do Pântano: não tem fungo; seção 8). Ao lado da fonte, a **Âncora** (col. 36). À esquerda, a fachada da
  **biblioteca** (piso alto, chão 19).
- **Caminho:** desce do terraço (beirais de volta nas col. 76–79, linhas 20 e 17). No pátio largo, o **Aluno
  Enlouquecido** (col. 66), sozinho: chão plano e espaço para errar o parry e tentar de novo, perto da Âncora. Numa
  **sacada** da academia (col. 28–33, linha 20), um **Fungo** cospe no pátio. A fonte tem borda de 2 tiles (sobe-se).
  A biblioteca sobe em dois degraus (col. 16–19).
- **A fonte (Elowen, etapas 1–2):** a `StillWater` (`F`, col. 48–53) fica **na água da fonte**. Com o Frasco de
  Cristal vazio, aparece "Encher"; sem ele, nada (como o `tech_design` descreve).
- **Lugar reservado (`e`, col. 8):** na biblioteca, uma mesa de estudante, para o **Caderno de Aluna** da Elowen
  (etapa 3 do arco dela, roteiro 3.8). Nesta rodada só o `Marker2D` do grupo `lugar_quest` (como o `LugarCristalNara`).
- **Lápide** (col. 4): o que a academia ensinava (texto depois, pelo guia de escrita).
- **Saídas:** direita → M2; esquerda (biblioteca, chão 19) → M4.
- **Visível e inalcançável:** —

```
# coluna -6 linha -4
############################################################################################################
############################################################################################################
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
######......................................................................................................
######......................................................................................................
######......................................................................................................
######........................................................................................p.............
......................................................................................######################
......................................................................................######################
..................................................................................----######################
..........l...e.......................................................................######################
######################..............f.................................................######################
######################............------..........................................----######################
##########################...........................#..F...#.........................######################
##########################................k..........########...........u.............######################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################
```

### M4 — Estufas de Esporos (3 × 1 telas + chaminé)
- **Objetivo:** o cruzamento da área: a Torre (o chefe) ou o Brejo (o Canal); a subida para o Vale (Garra).
- **O que o jogador vê:** uma estufa comprida de ferro e vidro quebrado, cheia de canteiros de fungo que soltam
  esporos devagar (partículas). No teto, à direita, uma **chaminé de pedra lisa** (col. 56–59) sobe 16 linhas; lá em
  cima entra **luz de céu aberto** e vento (o Vale).
- **Caminho:** um **Aluno** perto da porta da esquerda (col. 18) e um **Fungo** numa **floreira** pendurada (col.
  50–53, linha 12) que cobre o chão. Duas **floreiras** (vigas) levam até a boca da chaminé: dali dá para olhar para
  cima, não para subir (as paredes são lisas).
- **Poço no chão** (col. 30–33) → M6 (Sopro do Eco para voltar).
- **A subida lisa (contrato Pântano ↔ Vale):** chaminé de 4 tiles com paredes lisas (`L`); no alto, uma passagem
  (chão −10) até a **porta da direita** → `res://scenes/world/vale/vale_01_<nome>.tscn`, entrada `do_pantano`. A volta
  do Vale chega aqui pela entrada **`do_vale`**, em cima da passagem. **Até o merge**, a porta fica com entulho (como a
  S3 fazia), porque o arquivo do Vale ainda não existe; o chat principal liga os dois lados.
- **Saídas:** direita → M3; esquerda (chão 18) → M5; poço → M6; alto da chaminé → Vale (Garra).
- **Visível e inalcançável:** a chaminé lisa com o céu lá em cima (Garra).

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
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
#############################################################L....L#################
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######........................................................................######
######...................................................f....................######
######..................................................----..................######
######........................................................................######
....................................................................................
....................................................----............................
....................................................................................
........................u...............................................p...........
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
- **Objetivo:** descer até o Trono; conhecer o **Ivo**; mostrar o quarto do alto (Pulo Duplo) e a parede escura (Ninhal).
- **O que o jogador vê:** o dormitório dos alunos, uma torre estreita de andares de madeira, com camas, estantes e
  lousas riscadas. Entra-se **no meio** (direita, chão 0). Olhando para cima: estantes subindo pela parede e, **6 tiles
  acima da estante mais alta**, um **quarto com uma vela acesa** (o quarto antigo do Ivo; ninguém sobe lá há muito).
- **Caminho (desce):** andar da entrada (chão 0, um **Fungo**) → vão à esquerda → **1º andar** (chão 8, um **Aluno**)
  → vão à direita → **2º andar** (chão 16): a sala do **Ivo** (col. 12), uma sala de aula com uma lousa cheia; ele
  repete a mesma lição (seção 8) → vão à esquerda → **salão de baixo** (chão 24, um **Aluno** guardando a porta do
  Trono). Cada queda leva só ao andar de cima por beirais de 3 em 3 (col. 4–7, 17–20, 2–5).
- **O monta-cargas (atalho):** no poço das col. 24–27 (paredes nas col. 23 e 28–31), entre o andar da entrada e o
  salão de baixo. Na 1ª visita está **preso no andar da entrada** (é o chão por onde se entra); o painel diz "Preso: a
  trava é lá embaixo". No salão de baixo, ao lado do poço, a **trava** ("Destravar", vai no save): a plataforma desce e
  daí em diante anda entre os dois andares (`MovingPlatform` + `ElevatorLock` + `ElevatorConsole`, como o elevador da
  Torre do Sino, com a trava do outro lado). Com a plataforma embaixo, o poço fica aberto no andar da entrada (4 tiles:
  pula-se, ou cai-se direto no salão de baixo).
- **A cripta** (embaixo do salão, chão 30; desce-se pelo vão das col. 12–15, beiral de volta na linha 27): uma
  **lápide** (col. 6), um **Veio de Âmbar** (col. −3, num nicho) e, no fundo do nicho, a **parede rachada escura**
  (`N`, col. −6): preta, com névoa saindo das rachaduras; golpes não quebram ("Escuro demais. Algo responde lá dentro."
  como placa, ❓ texto). É a entrada do Ninhal (Lamparina + parede rachada, futuro).
- **O quarto do alto** (chão −12, col. 0–7): o **caderno do Ivo** (`c`). Da estante mais alta (linha −6) são 6 tiles:
  só com **Pulo Duplo** (conferido). É o primeiro lugar em que o jogador usa o Pulo Duplo, logo na volta do chefe.
- **Saídas:** direita (chão 0) → M4; esquerda (salão de baixo, chão 24) → M8.
- **Visível e inalcançável:** o quarto do alto (Pulo Duplo); a parede rachada escura (Ninhal).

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
######................................######
######................................######
######................................######
######................................######
######................................######
######..........----..................######
######................................######
######......................................
######................----..................
######......................................
######..............f...............p.......
######........################.y..##########
######.......................#....##########
######....----...............#....##########
######.......................#....##########
######.......................#....##########
######....----...............#....##########
######.......................#....##########
######..........u............#....##########
#######################......#....##########
######.......................#....##########
######.................----..#....##########
######.......................#....##########
######.......................#....##########
######.................----..#....##########
######.......................#....##########
######............i..........#....##########
######......##################....##########
######.......................#....##########
######..----.................#....##########
######.......................#....##########
.............................#....##########
........----.................#....##########
.............................#....##########
..........................u..#....##########
##################....########....##########
######................................######
N.....................................######
N.................----................######
N.....................................######
N..a........l.........................######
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
- **Objetivo:** o braço do Canal: um brejo de lama funda, troncos e Sapos; um segredo.
- **O que o jogador vê:** cai do poço da estufa (col. 30–33) num brejo escuro, coberto de raízes. Dois trechos de **lama
  funda** de 6 tiles com um **tronco** em cima de cada (viga, 3 acima do chão).
- **Caminho:** dois **Sapos** (col. 26 e 50) e um **Fungo** na ponta esquerda (col. 8). O poço da direita (col. 60–63)
  desce para a M7.
- **Segredo (parede rachada `B`, col. −1):** na parede esquerda, uma rachadura comum (3 golpes de espada); atrás, um
  nicho com um **Fragmento de Memória**.
- **Saídas:** cima (poço) → M4 (Sopro do Eco); poço da direita → M7.
- **Visível e inalcançável:** —

```
# coluna -6 linha -6
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
####################################....############################################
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
#....B........................................................................######
#....B...............----..................----...............................######
#....B........................................................................######
#.r..B........f.................s...p...................s.....................######
####################WWWWWW################WWWWWW##################....##############
####################WWWWWW################WWWWWW##################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
```

### M7 — Lagoa dos Sapos (3 × 1,2 telas)
- **Objetivo:** a lagoa dos Sapos (três, saltando de pedra em pedra) e a beira da descida para o Canal.
- **O que o jogador vê:** chega do alto (col. 60–63) numa margem; à esquerda, uma **lagoa funda** (col. 12–51) com
  **quatro pedras** (1 tile acima da margem, vãos de 5). Na outra margem, à esquerda, a **boca do Canal Velho**
  (col. 0–3), um buraco de pedra trabalhada que desce no escuro.
- **Caminho:** de pedra em pedra; dois **Sapos** nas pedras (col. 26 e 44) e um na margem da chegada (col. 58).
- **Lugar do Cálamo (`C`, col. 8):** na beira da descida, um `NpcSpot` com id próprio (`calamo_pantano`, nunca o id
  do Santuário), para a **etapa 3** do arco dele (roteiro 3.8: "Vim até a borda. A borda eu sei desenhar."). Nesta
  rodada fica **vazio** (as falas e a 3ª marca da Lira são de outra rodada) ❓.
- **Saídas:** cima → M6 (Sopro do Eco); a descida (col. 0–3) → M9.
- **Visível e inalcançável:** —

```
# coluna -6 linha -6
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
##################################################################....##############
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
######........................................................................######
######........................................................................######
######..........................s.................s...........................######
######........C.......####.....####.....####.....####...........s...p.........######
######....########WWWW####WWWWW####WWWWW####WWWWW####WWWWW##########################
######....########WWWW####WWWWW####WWWWW####WWWWW####WWWWW##########################
######....########WWWW####WWWWW####WWWWW####WWWWW####WWWWW##########################
######....##########################################################################
######....##########################################################################
######....##########################################################################
```

### M8 — Trono dos Esporos (2,7 × 1,2 telas)
- **Objetivo:** a luta com o **Rei dos Esporos**; o **Pulo Duplo** e o **Fragmento da Chama I**.
- **O que o jogador vê:** da porta do salão da Torre, uma **antessala** curta (col. 54–63) e o **portão** (verga nas
  col. 52–53). A arena é o antigo **auditório** da academia: chão largo, três **galerias** de pedra presas na parede
  (col. 8–13, 22–29, 40–45, 3 tiles acima do chão) e uma **mais alta** no meio (col. 30–35, linha 10). No fundo, à
  esquerda, o **trono** (col. 0–4, 4 tiles de altura) tomado por um fungo enorme: o Rei, sentado.
- **Luta:** ao entrar, o portão fecha (`BossGate`); barra de chefe ("Rei dos Esporos") e música. **Fase 1** de longe,
  do trono; a **névoa** cobre o chão (até 2 tiles de altura) por alguns segundos: é a hora de **lutar no alto**, nas
  galerias. **Fase 2** (50%): ele levanta do trono e luta de perto. Golpes e números: `inimigos_pantano.md` 4.
  Golpe de misericórdia: o de chefe (por enquanto o do Guardião, `mercy_guardiao`, como o Carrasco).
- **Vencido (a cerimônia, seção 7.3):** o fungo seca e cai como neve; o portão abre. Do corpo sobe um **esporo de luz**
  que para no ar (`h`, ~2 tiles acima do chão: pega-se pulando) → **Pulo Duplo** (`AbilityGetScreen`). No trono
  rachado, o **Fragmento da Chama I** (`j`, `ScrollPickup` + `ItemGetSequence`). ❓ a visão do Pântano (seção 9).
- **Saídas:** direita → M5 (salão de baixo). Beco: a arena é o fim do braço.
- **Visível e inalcançável:** —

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
###########...............h.....j...............................p...........
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
############################################################################
```

### M9 — Canal Velho (1,3 × 2,4 telas, desce)
- **Objetivo:** o caminho da Cidade Afundada (fechado nesta rodada) e o 2º lugar do Pulo Duplo no Pântano.
- **O que o jogador vê:** um canal de pedra, alto e seco no alto, que desce até um fundo de água rasa. Beirais de
  madeira (as passarelas dos canaleiros) em zigue-zague. Embaixo, à esquerda, sob a **laje da comporta** (o beiral das
  col. 0–7, linhas 19–22), a boca de um **túnel** (chão 27) com uma **grade** de ferro no fundo e uma luz fria atrás
  (a Cidade), e um **Veio de Âmbar** no túnel.
- **Caminho:** desce pelos beirais (ou cai direto no fundo). Do fundo, o túnel fica **6 tiles acima**; a laje da
  comporta impede de chegar nele por cima. Só com **Pulo Duplo** (conferido). A grade não abre (Cidade, depois:
  `mapa_mundo.json` M9 ↔ U1, trava `P`).
- **Saídas:** cima → M7 (Sopro do Eco); túnel → Cidade Afundada (fechado).
- **Visível e inalcançável:** o túnel com a grade e o brilho do Veio (Pulo Duplo).

```
# coluna -6 linha -6
######....##################################
######....##################################
######....##################################
######....##################################
######....##################################
######....##################################
######....##################################
######................................######
######................................######
######--------........................######
######................................######
######................................######
######......--------..................######
######................................######
######................................######
######--------........................######
######................................######
######................................######
######......--------..................######
######................................######
######................................######
######..............--------..........######
######................................######
######................................######
######........................--------######
##############........................######
##############........................######
##############................--------######
##############........................######
G.....................................######
G.............................--------######
G.....................................######
G..a..................................######
######........................--------######
######................................######
######................................######
######........................--------######
######................................######
######........wwwwwwwwwwwwpwwwwwwwwwww######
############################################
############################################
############################################
############################################
############################################
############################################
```

## 6. Peças novas de código (Tarefa 2, depois do ok)

| Peça | O que faz | Onde |
|---|---|---|
| Gerador | `build_pantano.gd` estende `level_builder.gd` (`out_dir`, `maps_dir`, `skin`), lê os `.txt`; as letras do Pântano são tratadas **no `build_pantano.gd`** (o `level_builder.gd` só ganha funções novas no fim, se precisar) | `tools/levels/` |
| Lama funda (`W`) | um `KillZone` por trecho, com `fire = false` e névoa verde-escura no lugar do fogo; o topo da área fica alguns px abaixo da superfície (encostar na borda não conta) | reuso de `scripts/world/kill_zone.gd` |
| Água rasa (`w`) | só o desenho: faixa de água com reflexo, na frente dos pés | `scripts/world/pantano_water.gd` |
| Esporos no ar | partículas lentas nas estufas e no trono (`CPUParticles2D`, como a poeira do facho) | no gerador |
| Parede escura (`N`) | parede rachada preta com névoa; não quebra (`can_break()` falso por enquanto, como o `SealedFloor`); placa ao chegar perto | `scripts/world/pantano_dark_wall.gd` |
| Grade do Canal (`G`) | grade fechada com a luz fria da Cidade atrás; placa "Fechada" | `scripts/world/pantano_grate.gd` |
| Monta-cargas | `MovingPlatform` + `ElevatorLock` + `ElevatorConsole` (já existem), com a trava **embaixo**; se o `MovingPlatform` não aceitar começar na parada de cima presa, acrescento um export no fim (`start_stop`) | reuso |
| Fonte da Elowen | a `StillWater` (já existe) na água da fonte, com `needs_flag = elowen_pedido_frasco` e `fill_flag = agua_parada` | reuso |
| Inimigos | `PantanoFungo`, `PantanoSapo`, `PantanoAluno`, `PantanoReiEsporos` (todos `extends EnemyBase`, sem mexer nele); projéteis `pantano_cuspe` e `pantano_esporo` e a `pantano_nuvem` (zona de dano por tique, Layer 32 / Mask 4) | `scripts/enemy/pantano_*`, `scenes/enemy/pantano_*`, `scripts/projectiles/pantano_*` |
| Pulo Duplo | `PlayerDoubleJump` (script novo); o `player.gd` só **acrescenta** as linhas que ligam | `scripts/player/player_double_jump.gd` (seção 7) |
| Itens | `pulo_duplo` (ABILITY, aba Habilidades), `fragmento_chama_1` (como o II), `caderno_do_ivo` (KEY) | `data/items/` |
| Ivo | cena com o `TalkingNpc` (como a Liriel), `data/talks/ivo.tres`, falas em `data/dialog/ivo_*` (Tarefa 3, falas antes de gravar) | `scenes/npc/ivo.tscn` |
| Som | `AudioManager`: ambiente `&"pantano"` e os sons dos inimigos, **acrescentados no fim** (provisórios com arquivos que já existem) | `scripts/autoload/audio_manager.gd` |
| Mapa no jogo | incluir `res://scenes/world/pantano/` em `AREAS` do `tools/map/build_world_map.gd` quando a porta da S3 for aberta (como as Cavernas) ❓ quem faz | `tools/map/` |
| Testes | `tests/pantano_route_check.gd` (da porta da S3 até o Pulo Duplo, com a física de verdade: M1 → M2 → M3 (descansa) → M4 → M5 → destrava o monta-cargas → M8 (vence o Rei com o dano do teste) → Pulo Duplo e Fragmento no save → sobe pelo monta-cargas → pega o caderno; o caderno e o túnel do Canal **não** se alcançam sem o Pulo Duplo; a saída do Vale nunca sem a Garra; nada flutua; nenhuma sala sem saída); `tests/double_jump_check.gd` (seção 7); as fases do Ivo e da Elowen no `tests/npc_talks_check.gd` (ou num teste novo, para não mexer no que é de todos) | `tests/` |

## 7. Pulo Duplo (proposta)

### 7.1 Altura
- **O segundo pulo tem a mesma força do primeiro** (−460, ~3,4 tiles). Somados, no máximo **~6,7 tiles** (216 px),
  quando o segundo sai no alto do primeiro.
- Os lugares que ele abre ficam **6 tiles** acima (S3, S5, V2 e os dois do Pântano). Com esta força, o segundo pulo
  pode sair **de 0,27 s a 0,67 s** depois do primeiro (o alto é em 0,47 s): uma janela larga, que não pede precisão.
  Comparando: com 90% da força (−420) o máximo seria 6,2 tiles e a janela 0,41–0,53 s, apertada demais.
- **Altura variável igual ao primeiro:** soltar o botão na subida corta (× 0,5). Toque curto = pulinho no ar.
- **Custo:** a mesma stamina do pulo (10). Sem stamina, não sai.

### 7.2 Quando ele volta (proposta)

| Situação | Volta o Pulo Duplo? | Por quê |
|---|---|---|
| Pousar no chão (ou numa viga) | **sim** | o normal |
| Agarrar uma parede lisa (**Garra**) | **sim** | quem se segura recomeça; a subida das chaminés fica mais livre |
| Pulo da parede (Garra) | **não gasta** | o pulo da parede é "do chão" |
| **Pogo** (golpe para baixo que acerta) | **sim** ❓ | o pogo já devolve o dash; quicar e pular de novo é o jeito do jogo de "lutar no alto" (a luta do Rei pede isso) |
| **Dash** no ar | **não devolve e não gasta** | dá para pular, dar dash e pular de novo (ou o contrário), uma vez cada |
| Levar dano no ar | não | |
| Sair de uma beirada andando | o 1º aperto dentro do tempo de coiote (0,1 s) é o pulo **do chão**; depois dele, é o Pulo Duplo | quem cai de uma beirada tem um pulo no ar, como esperado |

**Código:** `scripts/player/player_double_jump.gd` (`class_name PlayerDoubleJump`, nó `DoubleJump`), habilidade
`&"pulo_duplo"` no `PlayerAbilities` (vai no save pela lista `abilities` que já está no `_player_data`: não precisa
mexer no `GameManager`). O `player.gd` só **acrescenta**: criar o nó (como a `Claw`) e chamar
`double_jump.update(pode_agir)` logo depois do `jump.update`. O `PlayerJump` ganha **uma** função pequena (saber se o
aperto deste quadro já virou pulo do chão), sem mudar o pulo de hoje. A volta no pogo e na Garra escuta os sinais
que já existem (`pogo_bounced`, `clung`). Visual provisório: um anel de esporos dourado-teal sob os pés e o quadro do
pulo de novo; a arte própria (uma pirueta curta) vai nos prompts.

### 7.3 A cerimônia de ganhar
1. O Rei cai (morte em duas partes, como o Guardião). O fungo da arena **seca e cai devagar, como neve**; a névoa do
   chão some. O portão abre.
2. Do corpo sobe um **esporo de luz** (dourado com o miolo teal) e **para no ar**, ~2 tiles acima do chão,
   pulsando. É o `AbilityPickup` do `pulo_duplo` (como a Garra). Para pegá-lo, **pula-se**: o primeiro gesto da
   habilidade é o pulo.
3. Tocou: a tela **`AbilityGetScreen`** (a mesma do Dash), com o medalhão novo, o título "Pulo Duplo", a descrição
   "No ar, pule de novo." e a tecla pelo `ActionPrompt` (`jump`), e a linha de lore (rascunho, pelo guia de escrita):
   *"Os alunos chamavam de segunda tentativa. Errar o primeiro salto já não era cair."* ❓
4. No trono rachado, o **Fragmento da Chama I** (`ScrollPickup` + `ItemGetSequence`, como o II nas Cavernas).
5. ❓ A **visão** do Pântano (GDD 3.2: "Oráculos usando edição de memórias para apagar guerras, criando indivíduos sem
   passado"): um `VisionTrigger` com quadros provisórios, como nas Cavernas. Proponho deixar **para depois** desta
   rodada (o texto e a arte pedem a sua aprovação); a sala já fica com o lugar.
6. Na volta, o **primeiro uso de verdade** é logo ali: o quarto do alto da Torre (o caderno do Ivo).

### 7.4 O que ele abre em outras áreas (conferido pelo script; NÃO mexi nessas salas)
| Lugar | Altura pedida | Resultado |
|---|---|---|
| S3, nicho do teto (Fragmento de Memória) | 6 tiles acima do chão sob a abertura | **alcança** com o Pulo Duplo; sem ele, não |
| S5, beiral do Portão Branco (porta da Fortaleza) | 6 tiles acima do andar da Vila | **alcança** |
| S5, câmara do sino (Veio de Âmbar) | 4 tiles acima do beiral, 7 para o lado | **alcança** (a partir do beiral) |
| V2, sacada alta (Veio de Âmbar) | 6 tiles acima do terraço A | **alcança** |
| **Ruínas, sala 3: a sacada da porta trancada (Cripta do Limiar)** | — | **NÃO alcança, nem com o Pulo Duplo.** A sacada (col. −5..8, piso na linha −6) só se liga ao resto da sala por uma **fresta de 1 tile** (linha −7) embaixo do teto das col. 9–33; o player tem 1,75 tile de altura e não passa. O ponto mais alto que se alcança na sala é o chão da saída (linha −6, col. 37–52), na **mesma altura** da sacada, do outro lado da fresta. A "passagem escura acima" que o `mapa_mundo.md` cita ainda não existe. Para o Pulo Duplo abrir a Cripta, a sala 3 precisa de uma mudança (por exemplo, abrir o teto das col. 9–12 nas linhas −9 e −8, para se subir do alto da laje até a fresta). Fica para quem cuida das Ruínas. |

## 8. Lore proposto (para o dev aprovar) — rascunho

**A ideia em uma frase:** a escola onde se aprendia a **corrigir** a memória, e os alunos que corrigiram demais.

- **A academia** ensinava os Oráculos jovens a mexer em memórias dos outros. Os melhores alunos treinavam **em si
  mesmos**: tiravam um erro, uma vergonha, um medo. Onde a memória saía, ficava um buraco úmido, e no buraco
  **cresceu o fungo**. O Pântano é a academia depois que o fungo ganhou.
- **O Fungo Cuspidor** foi um aluno que tirou tanto de si que só sobrou a raiz. Não anda: ficou onde estava estudando.
  Cospe o que ainda tem dentro.
- **O Aluno Enlouquecido** ainda está no meio da lição: anda com o livro aberto e repete o mesmo gesto, no mesmo
  compasso, porque apagou o erro e não sabe onde errou. (É o mesmo tema do Ivo, visto de fora.)
- **O Sapo Saltador** não é aluno: é bicho do brejo, que engorda comendo esporos. Nem tudo no Pântano foi gente.
- **O Rei dos Esporos** ❓: proposta, o **Reitor** da academia. Foi o primeiro a testar em si mesmo, e os alunos
  copiaram o mestre. O fungo dele é o maior porque ele apagou mais. A coroa é o chapéu do fungo; o cetro, o bastão
  de reitor. (Lacuna: ninguém diz o que ele apagou.)
- **A fonte** do pátio é a única água sem fungo do Pântano: os alunos lavavam as mãos nela antes de mexer numa memória
  ("não se mexe em ninguém de mãos sujas"). Por isso a água parada da Elowen vem dela.
- **Ivo** (roteiro 3.6) mora no 2º andar da Torre, numa sala de aula. Ele apagou cada erro e repete a mesma lição todo
  dia. O caderno antigo dele ficou no quarto do alto, onde ele morava antes; ele não lembra de ter morado lá. As falas
  e o desfecho vêm na Tarefa 3, para você aprovar antes de gravar.
- **Textos (lápides, placas):** escritos na Tarefa 2, pelo guia de escrita, e mostrados antes de gravar.

## 9. Perguntas para o dev

1. **O inimigo do parry.** O `planejamento_futuro.md` pôs o Aluno como "lento que bate rápido" (resposta: distância), o
   Sapo como agarrão e o Fungo como "de longe": nenhum dos três é de parry. Proponho que o Aluno seja o duelista
   **sem mudar o ritmo dele**: o golpe é rápido (aviso curto), mas vem **sempre no mesmo compasso** (a "lição
   decorada"), então quem aprende o tique apara e atordoa na hora; quem não aprende usa a distância. Ok?
2. **Mini-chefe.** O `mapa_mundo.json` marca um mini-chefe (`b`) nas Estufas (M4), mas o pedido desta rodada não fala
   dele. Proponho **não** ter mini-chefe agora (a M4 fica como cruzamento). Ou quer um?
3. **Visão do Pântano** (GDD 3.2): fazer agora, com quadros provisórios e o texto para você aprovar, ou deixar para
   depois (proposta: depois)?
4. **Veneno.** Não existe veneno no jogo. Proponho que "venenoso" seja **zona**: poças e névoa de esporos que dão dano
   por tique enquanto o jogador está dentro (como o fogo do Lanterneiro), sem um estado novo no player. Ok, ou quer
   um veneno que continua depois de sair (mais código, e mexe no player)?
5. **Pogo devolve o Pulo Duplo?** (seção 7.2; proponho sim).
6. **Atalho da Torre:** o monta-cargas que destrava embaixo (proposta) ou uma 2ª Âncora no salão de baixo, perto do
   Trono (mais simples, menos "lugar")?
7. **O Rei era o Reitor** da academia (seção 8)? E os outros pontos do lore da seção 8.
8. **Lugares de outras etapas:** reservo o `NpcSpot` vazio do Cálamo (`calamo_pantano`, M7) e o lugar do Caderno de
   Aluna da Elowen (etapa 3, M3), sem falas nem itens. Ok?
9. **Ruínas, sala 3:** o Pulo Duplo não chega à sacada (seção 7.4). Quer que eu proponha a mudança (num documento,
   sem mexer na sala), ou fica com o chat principal?
10. **Música:** até você aprovar uma lista de candidatas (gratuitas, licença comercial), a área usa o ambiente do
    Santuário e a luta usa a música do Guardião. Ok?
