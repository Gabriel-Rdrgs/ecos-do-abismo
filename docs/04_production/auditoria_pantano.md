# Auditoria do Pântano da Podridão — 26/12/2026

> Tarefa 1. Nada de jogo foi alterado: só este diagnóstico.
> Base: cenas `scenes/world/pantano/pantano_01` … `09`, mapas `tools/levels/pantano/*.txt`,
> `tools/levels/build_pantano.gd`, scripts do Pântano, `layout_pantano.md`, `inimigos_pantano.md`,
> diretrizes HK (seções 0, 4.3, 7, 8, 9 e 11) e o CHANGELOG de 26/12.
> Commit de referência: `b213698` (Pântano já na `master`).
>
> Como ler as posições: tile de 32 px. Topo do chão da linha `r` = `fy(r) = 11 + 32·r`.
> Uma peça bem apoiada tem os pés em `fy(linha do chão) + 2`. Inimigo com os pés em `fy(linha da letra + 1)`.
> O Godot não estava instalado neste ambiente, então os testes automáticos **não rodaram**. Os números abaixo
> saem das cenas e dos mapas, não de uma partida jogada.

---

## 0. O que esta auditoria corrige no pedido

O pedido diz que o chefe e outras entidades do Pântano ainda são formas geométricas feitas pelo código.
**Isso já não é verdade para os corpos.** Fungo, Sapo, Aluno, Folhas, Primeira da Turma, Rei e a folha do Ivo
usam PNG de verdade. O que ainda é desenho de código está na seção 12 (cuspe, poça, água, bolhas, língua,
avisos do Rei, brilho dos anéis).

O protótipo aparece em outro lugar: salas vazias, NPCs que não foram colocados, paredes falsas sem véu,
chefe preso no trono, música da luta que não existe, e o mapa do mundo sem o Pântano.

---

## 1. Progressão (a área inteira)

### 1.1 Grafo

```
S3 Santuário  ↔  M1 Margem  ↔  M2 Charco  ↔  M3 Academia  ↔  M4 Estufas ⚓
                                                      │ poço
                                                      ▼
                         M5 Torre  ←————————————  M6 Brejo
                           │ porta esquerda              │ poço
                           ▼                             ▼
                         M8 Trono (Rei)               M7 Lagoa  ↔  cripta da M5
                                                         │ descida
                                                         ▼
                                                       M9 Canal
```

Outras saídas da M4:
- chaminé lisa (só com a Garra) → Vale dos Colossos (`vale_01_pe.tscn`);
- parede `N` da M5 → Ninhal, fechada (sólida, sem porta).

### 1.2 Ponto de partida

O jogador entra pela S3, porta da esquerda, e nasce na M1 pela direita (`PortaDir`, chão 12).
A S3 **só ganhou a porta**. O layout pedia, nas últimas colunas da S3, raízes, água rasa, esporos e a
primeira respiração ouvida de longe. A cena `santuario_03_passagem.tscn` não tem esses nós. A fronteira
não anuncia o Pântano.

### 1.3 Trava e chave de cada passagem

| Passagem | Trava | Chave |
|---|---|---|
| S3 ↔ M1 | nenhuma | livre |
| M1 ↔ M2 ↔ M3 ↔ M4 | nenhuma | livre |
| M4 → M6 | poço, queda de mão única | livre (Sopro do Eco sobe de volta) |
| M6 → M7 | poço | livre |
| M7 → cripta M5 | porta de um lado só (`PortaTrancada1`, `open_side` padrão = 1, abre pela direita) | chegar pela Lagoa |
| M5 → M4 | monta-cargas preso | alavanca no salão de baixo (chão 24) |
| M5 → M8 | nenhuma, depois de descer a Torre | livre |
| M7 → M9 | poço | livre |
| M4 → Vale | parede lisa | Garra |
| M2 beiral, M5 caderno, M9 Lasca | altura | Pulo Duplo (só **depois** do Rei) |
| M6 cova | névoa permanente | vencer o Rei (`pantano_respiracao_parada`) |
| M6 Fragmento, M9 Âncora | parede falsa | golpe pesado / Impacto |
| M9 grade | sólida | Cidade Afundada, ainda fechada |

### 1.4 Onde ganha o Pulo Duplo

Só na M8, **depois** de vencer o Rei. Pickup `PuloDuplo` em `(656, 487)`, escondido até a morte.
Antes disso, os anéis da M2 `(1520, 315)`, o caderno da M5 (letra `c`, **não colocado**) e a Lasca da M9
`(−80, 853)` são lugares visíveis e inalcançáveis. Isso está certo como pista. Fica confuso porque o
caderno e o Ivo não existem na sala, e nada na M4 ou na M5 diz “o chefe está descendo a Torre, à esquerda”.

### 1.5 Âncora, corrida e atalho (seção 7)

- Âncora da corrida: M4, `(2064, 587)`, col. 64. Fica **2 salas** antes da M8 (M4 → M5 → M8). Não é vizinha da porta do chefe. Regra 1: ok no papel.
- Corrida estimada no layout: ~25 s do robô, ~33 s de uma pessoa, 1 Fungo no caminho. **Não medida.** `tests/boss_run_check.gd` não cita o Pântano nem o Rei.
- Atalho da primeira passagem: monta-cargas da M5. O ganho combinado é pular o Aluno e as Folhas, não encurtar muito o tempo.
- Âncora escondida: M9, `(−80, 1067)`, atrás da parede falsa. Serve à Cidade, não à corrida do Rei.
- Na primeira ida ao Rei, o jogador ainda **não** soltou o monta-cargas se foi direto M4 → M5 → M8. Aí a corrida passa pelo Aluno e pelas Folhas. O layout aceitou isso.

### 1.6 Perigos obrigatórios (seção 8)

- Perigo próprio: lodo podre, 77, sem pogo. Presente na M1, M2, M6, M7.
- Chapéus com pogo: só na M6, sobre o lodo largo.
- Névoa: M2, M4, M6, M7. Dano de apoio 46. A M8 usa a mesma névoa, controlada pelo Rei.
- Cerco (seção 8.3): **não existe**. A regra pede um por área, fora do caminho obrigatório.

### 1.7 Últimos Ecos e Vigor (seção 9)

| Eco | Sala | Posição | Pede |
|---|---|---|---|
| `pantano_chamine` | M4 | `(1712, −108)` | Garra |
| `pantano_cova` | M6 | `(1776, 532)` | vencer o Rei (`needs_flag` está na cena) |

São 2, o máximo. Um depende de habilidade futura (Garra). Não há pickup de Vigor no Pântano; o Vigor vem do nível, como no resto do jogo.
A Lasca de Eco da M9 é outra coisa (cura), e pede Pulo Duplo.

### 1.8 Liberdade de rota (seção 1.18)

Dentro do Pântano, antes do Rei, dá para ir ao Brejo (M6–M7–M9) em vez de descer a Torre. Dá para voltar à S3.
O Vale pede Garra. A Cidade está fechada. Se o jogador travar no Rei, o Brejo e as outras áreas F2 (Vila, Cavernas, Santuário) continuam abertos.
O que falta para a rota ficar legível: Ivo, Elowen, letreiro ou vista que aponte a Torre como caminho do chefe, e o mapa do mundo.

### 1.9 Mapa do mundo

`tools/map/build_world_map.gd` lista Ruínas, Santuário, Vila, Cavernas e Vale. **O Pântano não entra.**
`data/world_map.tres` não tem nenhuma sala `pantano_*`. A tecla do mapa não mostra a área.

---

## 2. S3 ↔ M1 (passagem)

- A porta esquerda da S3 aponta para `pantano_01_margem.tscn`, entrada `porta_dir`. A volta da M1 aponta para a S3.
- Não há decoração de fronteira, água, raiz nem som de respiração na S3.
- Problema: a chegada não prepara o jogador. Prioridade P1, sala do Santuário (combinar com quem cuida da S3).

---

## 3. M1 — Margem

**Arquivo:** `pantano_01_margem.tscn` · mapa `01_margem.txt` · 72 × 18 tiles · câmera `(−32, −5)`–`(2336, 571)`.

### Mapa do layout

```
chão 12 (direita, entrada da S3)     lápide, letreiro, spawn
        desce
chão 14 (monte de raízes, Fungo)
chão 16 (lama)     água rasa     LODO 5 tiles     água rasa
esquerda → M2
```

Entradas: `PortaEsq (−78, 495)`, `PortaDir (2382, 367)`.
Saídas: `ParaEsquerda (−44, 459)` → M2; `ParaDireita (2348, 331)` → S3.

### Elementos

| O quê | Nó | Posição | Nota |
|---|---|---|---|
| Cogumelos | DecorBack/Cogumelos0 | (400, 525) | pés = fy(16)+2, apoiado |
| Juncos | DecorBack/Juncos1 | (656, 461) | apoiado no chão 14 |
| Cogumelos | DecorBack/Cogumelos2 | (1584, 461) | apoiado |
| Juncos | DecorBack/Juncos3 | (2416, 397) | apoiado no chão 12 |
| Juncos | Decor/Juncos4 | (80, 525) | apoiado |
| Juncos | Decor/Juncos5 | (880, 525) | apoiado |
| Livros | Decor/Livros6 | (1296, 525) | apoiado |
| Placa | Decor/Placa7 | (1872, 397) | apoiado |
| Água rasa | Agua1, Agua2, Agua3 | y = 523 | desenho de código |
| Lápide | Lapide_pantano_margem | (2000, 395) | |
| Fungo | Enemies/Fungo | (592, 459) | col. 18, chão 14, lugar seguro |
| Lodo | Lodo1 | (1024, 523) | 5 tiles, sem inimigo perto |
| Letreiro | Letreiro | sala | título da área |
| Respiração | Respiracao | sala | só o som; sem névoa, como o layout pede |

Nenhum NPC, pickup, Âncora ou parede falsa.

### Problemas

- **Apoio:** as 8 peças medidas estão com os pés 2 px abaixo do chão certo. Nesta sala, nada flutua.
- **Vazio:** 8 peças em 72 tiles. O trecho do chão 14, cols. ~24–45, e a estrada do chão 12, cols. ~64–72, quase não têm nada além de chão. A água rasa é só desenho.
- **Inimigo:** um Fungo só, bem posto, separado do lodo. Pouco para uma sala de 3 telas, mas o papel é ensinar. Um segundo encontro leve no fim da estrada pode esperar o preenchimento (P1).
- **Olho:** o livro de pedra existe no parallax (`pantano_livro.png`). Vale conferir jogando se ele aparece grande na M1; o layout pede o gigante da área visível daqui.
- Câmera cobre o chão mais baixo (fy 16 = 523, limite 571). Parallax e névoa de fundo (`fog_amount` 0,85 / 0,7) estão ligados. Ambiente: `pantano` (vento das Ruínas + leito do brejo + música `pantano`).
- Escala das peças: 0,5, porque a arte está em 2×. Correto.

### Checklist 11.1

| Item | Estado |
|---|---|
| Papel claro (passagem, ensina Fungo e lodo) | sim |
| Quem cai volta (lodo devolve) | sim, pelo script do lodo; não jogado aqui |
| Novo em lugar seguro | sim: Fungo e lodo separados |
| Algo para o olho | livro no fundo; falta conferir na tela |
| Véu | não se aplica |
| Números (`difficulty_check`) | o teste **não inclui** salas do Pântano |

---

## 4. M2 — Charco Raso

**Arquivo:** `pantano_02_charco.tscn` · 96 × 18 · câmera até `(3104, 571)`.
O jogador entra pela direita, vindo da M1.

### Mapa do layout

```
direita: porta M1
névoa cols ~80–90, boca, toco de espera
tronco sobre o 1º lodo
Sapo, lodo, Sapo
pilar com anéis e beiral (Pulo Duplo) no meio
Fungo no toco da saída esquerda → M3
```

### Elementos

| O quê | Nó | Posição |
|---|---|---|
| Anéis | AneisDoPuloDuplo1 | (1520, 315) |
| Veio de Âmbar | VeioDeAmbar1 | (1424, 311), beiral, só com Pulo Duplo |
| Cogumelos / juncos / livros / toco | 8 peças | todas com pés = chão+2 (525 ou o chão local) |
| Água | Agua1–3 | y = 523 |
| Fungo | (336, 459) | toco da saída, col. 10 |
| Sapo1 | (1232, 523) | col. 38, em cima da água rasa (a água não machuca) |
| Sapo2 | (2064, 523) | col. 64, água rasa |
| Lodo | Lodo1 (896, 523) 14 tiles; Lodo2 (1664, 523) 7; Lodo3 (2368, 523) 12 |
| Névoa | Nevoa1 (2560, 523) largura 3, **sem boca**; Nevoa2 (2720, 523) largura 6, boca no índice 3 |

### Problemas

- **Apoio:** peças apoiadas. O toco de espera da névoa existe (`Toco3` em 2688, 525).
- **Aula da respiração:** o layout pede ninguém lutando no trecho da névoa. Os Sapos estão nas cols. 38 e 64, fora da névoa. Ok.
- **Névoa partida:** a boca `v` ficou só na segunda faixa. A primeira faixa (3 tiles) sobe névoa sem boca visível. O jogador não vê de onde ela sai.
- **Sapos na água:** os pés estão no chão certo (fy 16 = 523). A lâmina de água é desenho por cima. Não é flutuação. O salto do Sapo (até 192 px) cabe no chão plano entre os lodos; o Sapo evita pousar no lodo pelo próprio script.
- **Vazio:** 96 tiles, 8 peças, 3 inimigos. Entre o Fungo (col. 10) e o Sapo1 (col. 38) o chão é uma travessia longa com pouca coisa para o olho, além do lodo.
- **Inimigo:** Sapo2 na col. 64 fica perto do tronco do primeiro lodo. Dá para passar, mas o primeiro Sapo da área não está sozinho num chão largo e limpo como o layout descreveu (“o 1º Sapo em chão plano”). Conferir jogando.
- Anéis e veio no alto: pista correta, inalcançável sem Pulo Duplo.

### Checklist 11.1

Papel sim · Queda (lodo) sim · Névoa ensinada sem inimigo em cima: sim, com a ressalva da boca · Olho: anéis sim · Véu: não se aplica · Números: `difficulty_check` não cobre o Pântano.

---

## 5. M3 — Academia Afundada

**Arquivo:** `pantano_03_academia.tscn` · 96 × 19 + galeria · câmera `(−32, −133)`–`(3104, 763)`.

### Mapa do layout

```
direita: terraço chão 15 → desce ao pátio chão 23 (fonte no meio)
esquerda: biblioteca chão 19, galeria chão 10 (Primeira da Turma)
saída esquerda → M4
```

### Elementos

| O quê | Posição | Nota |
|---|---|---|
| Fonte (sprite) | (1632, 741) | afunda 26 px na bacia **de propósito** (`_fountain`) |
| StillWater | (1632, 715) | `needs_flag` padrão `elowen_pedido_frasco` |
| Elowen | — | letra `e` na col. 8, chão 19. O gerador **apaga** a letra. NPC ausente |
| Primeira da Turma | (208, 331) | galeria, vida 520, ameaça forte |
| Lição Decorada | (112, 308) | prêmio da elite, escondido até ela cair |
| Lápide | (144, 619) | |
| Escuta da fonte | (1392, 747) | |
| Estantes, carteiras, lousas, cama, cogumelos | 13 peças | pés no chão certo, salvo a fonte |

Sem névoa, sem lodo, sem Âncora. Papel de respiro: o caminho do pátio não tem inimigo. A elite fica no alto, fora do caminho.

### Problemas

- **Vazio grave no pátio:** do chão 23, cols. ~45–74, a fonte é o único ponto. A biblioteca tem móveis; o pátio parece um corredor.
- **Elowen ausente.** A fonte existe e já espera o pedido do frasco, mas ninguém entrega o pedido. O backlog ainda marca isso como aberto.
- **Primeira:** galeria de ~18 tiles, coleira de 300 px (~9 tiles). Cabe. O avanço com o livro precisa ser conferido jogando, para ela não cair da galeria.
- Letra `e` reservada e sala sem a NPC: o respiro não tem quem fale.

### Checklist 11.1

Papel sim · Queda: plataformas da biblioteca, conferir volta · Novo em lugar seguro: a elite é vista de baixo, ok · Olho: fonte e galeria sim · Véu: não se aplica · Números: não rodados.

---

## 6. M4 — Estufas de Esporos

**Arquivo:** `pantano_04_estufas.tscn` · 72 × 14 + chaminé · câmera até y −325 e 699.
Fundo interno da estufa (`pantano_estufa_backdrop.tscn`).

### Mapa do layout

```
esquerda: névoa + Fungo + floreiras de espera     poço → M6
direita: Âncora dentro da estufa de vidro
cima: chaminé lisa → Vale (Garra), Último Eco no nicho
esquerda → M5     direita → M3
```

### Elementos

| O quê | Posição |
|---|---|
| Âncora | (2064, 587) |
| Estufa | (2080, 589), atrás, apoiada |
| Último Eco | (1712, −108), chaminé |
| Fungo | (528, 587), dentro da névoa |
| Névoa | Nevoa1 (96, 587) largura 7, boca; Nevoa2 (384, 587) largura 10, boca; Nevoa3 (768, 587) largura 5, **sem boca** |
| Floreiras, cogumelos, tocos, livros | 10 peças, pés no chão 18 |
| Paredes lisas | TravaLisa + dois nós sem nome `@Node2D@63` e `@Node2D@64` |
| Saídas | M5, M3, poço M6, Vale |

### Problemas

- **Apoio:** peças ok.
- **Cruzamento sem placa:** quatro caminhos (M5, M6, chaminé, volta M3) e nenhum sinal de qual desce ao chefe. A Torre fica à esquerda; o poço do Brejo é uma queda no meio. Quem chega da M3 não lê a sala.
- **Névoa3 sem boca.**
- **Fungo dentro da névoa:** o layout aceita (o Fungo cospe mais rápido na névoa). As floreiras de 2 tiles existem para esperar. Ok se as floreiras estiverem a até 6 tiles de cada ponto da névoa; conferir jogando o trecho da Nevoa2 (10 tiles).
- Nós `@Node2D@63/64`: a parede lisa funciona, mas o nome perdido dificulta achar a chaminé no editor.
- Lado direito, da poço até a Âncora: pouca decoração. A estufa marca a Âncora; o resto do chão 18 é longo.
- A Âncora está longe da névoa (névoa acaba antes da col. ~30; Âncora na 64). Regra de descanso seguro: ok no papel. `anchor_safe_check` não foi rodado aqui.

### Checklist 11.1

Papel sim (cruzamento + Âncora) · Queda do poço é mão única avisada pelo buraco, com Sopro de volta · Névoa com lugar alto · Olho: estufa e chaminé · Véu: não se aplica · Números: não rodados.

---

## 7. M5 — Torre dos Alunos

**Arquivo:** `pantano_05_torre.tscn` · 32 × 47 · câmera até y −517 e 1083.
Fundo interno `pantano_torre_backdrop.tscn`.

### Mapa do layout

```
chão 0   entrada da M4, Aluno, monta-cargas preso
chão 8   dormitório, Folhas, armário das Três Batidas, Escuta
chão 16  andar do Ivo (letra i) — Ivo NÃO está na sala
         caderno (letra c) no alto, Pulo Duplo — NÃO está na sala
chão 24  salão, alavanca do monta-cargas, saída esquerda → M8
chão 30  cripta, Aluno, lápide, Veio, porta de um lado só ← M7
```

### Elementos

| O quê | Posição |
|---|---|
| Aluno1 | (304, 11), chão 0 |
| Folhas (3) | (208, 267), dormitório |
| Aluno2 | (656, 971), cripta |
| Monta-cargas | (832, 11) |
| Porta de um lado só | (944, 907) |
| Veio | (−80, 951) |
| Lápide da cripta | (208, 971) |
| Escuta do dormitório | (464, 267) |
| Armário | (−32, 269), só sprite |
| Anéis | (240, −293), quarto alto |
| Lajes | 3 lajes penduradas |
| Móveis | 10 peças, pés no chão certo |
| Ivo, caderno, Três Batidas jogável | **ausentes** |

### Problemas

- **NPC mal disposto, porque não foi disposto.** A letra `i` está no mapa (col. 12, linha 15). O gerador apaga `i`, `c` e `e` com o comentário “esperam a etapa dos NPCs”. A folha `ivo.png` e a voz já existem.
- **Armário só de enfeite.** As letras `3` viram parede sólida (`_solid_marks("N3G")`). Não há `ParedeDasBatidas` nem `secret_rect`. O 5º Vagante perdido não pode ser encontrado. O layout deixou isso para o merge com a Vila; continua aberto.
- **Caderno do Ivo** (pista do Pulo Duplo) não existe. Os anéis do quarto alto existem, sem o caderno embaixo.
- **Aluno1** no andar da entrada: o layout pede que ele não alcance o monta-cargas. Coleira do Aluno: conferir jogando. Posição no chão está certa (pés em fy 0 = 11).
- **Progressão:** a porta esquerda do salão (chão 24) leva ao Rei, e nada na sala diz isso. Sem Ivo, a Torre parece só uma descida.
- Andares longos com 1 peça ou nenhuma. A Torre é estreita, então o vazio pesa menos que na M3, mas o dormitório sem as batidas perde o ponto de interesse.

### Checklist 11.1

Papel sim (descida ao chefe + atalho) · Queda: beirais de volta, conferir · Novo: Aluno e Folhas estreiam aqui, em andares próprios · Olho: quarto alto e anéis sim; caderno não · Véu: armário e caderno falham · Números: não rodados.

---

## 8. M6 — Brejo Profundo

**Arquivo:** `pantano_06_brejo.tscn` · 72 × 14 · câmera `(−32, −5)`–`(2336, 507)`.

### Mapa do layout

```
sobe: Sopro do Eco → M4
esquerda: parede falsa → Fragmento
Fungo, lodo, névoa, toco, Sapo no toco
lodo largo com 2 chapéus
cova com névoa permanente e Último Eco
direita: Sapo, poço → M7
```

### Elementos

| O quê | Posição |
|---|---|
| Fungo | (272, 459) |
| Sapo1 | (848, 395), **em cima do toco de espera** |
| Sapo2 | (1968, 459), perto do poço |
| Lodo1 | (448, 459), 6 tiles |
| Lodo2 | (1216, 459), 12 tiles |
| Chapéus | (1376, 459) e (1504, 459) |
| Névoa | Nevoa1 (640, 459) largura 6, boca; Nevoa2 (896, 459) largura 2, sem boca |
| Névoa da cova | (1664, 555), sempre ligada até o Rei |
| Último Eco | (1776, 532), `needs_flag = pantano_respiracao_parada` |
| Fragmento | (−112, 436), atrás da parede |
| Parede falsa | `ParedeRachada1`, células `(-1, 10, 1, 4)`, **sem `secret_rect`** |
| Folhas do Cálamo | (1872, 459) |
| Sopro | (1024, 459) |
| Peças | 7, pés no chão 14 |

### Problemas

- **Câmera corta a cova.** `limit_bottom = 507`. O chão da cova está em fy(16) = 523, e o Último Eco em y = 532. A câmera não desce até lá. O fundo da cova e o Eco ficam fora do quadro. Isso bloqueia a leitura do prêmio.
- **Sapo1 no toco.** O toco de 2 tiles é o lugar de esperar a névoa. O Sapo ocupa esse lugar. Na expiração, o jogador não tem o pouso seguro que o layout prometeu.
- **Parede falsa sem véu e sem silêncio.** As outras áreas gravam `secret_rect`. Aqui a parede quebra, mas não há véu nem `SecretHush`.
- Sapo2 a ~3 tiles do poço: salto de 192 px pode jogar o jogador ou o próprio Sapo para perto da queda. Conferir.
- Chapéus: o primeiro está no lodo largo, sem inimigo em cima. Ok.
- Névoa2 sem boca.

### Checklist 11.1

Papel sim · Queda no poço com volta · Novo: chapéu ensinado no lodo largo · Olho: cova e parede · **Véu: não** · Números: não rodados · Câmera: falha.

---

## 9. M7 — Lagoa dos Sapos

**Arquivo:** `pantano_07_lagoa.tscn` · 72 × 16 · câmera até `(2336, 571)`.

### Mapa do layout

```
queda da M6 no alto à direita
margem oeste: Cálamo
4 pedras sobre o lodo, 2 Sapos nas pedras
névoa no fim
esquerda → cripta M5     baixo → M9
```

### Elementos

| O quê | Posição | Chão debaixo |
|---|---|---|
| Cálamo | (336, 523) | pedra, pés em fy(16). Ok |
| Sapo1 | (880, 491) | pedra, topo fy(15) = 491. Ok |
| Sapo2 | (1456, 491) | pedra, ok |
| Lodo1–5 | y = 523 | entre as pedras |
| Névoa1 | (1696, 523), boca | |
| Névoa2 | (1920, 523), sem boca | |
| Folhas do Cálamo | (1488, 523) | |
| Cogumelos | (656, 525) | col. 20: o topo da pedra é fy(15) = 491. Pés **34 px abaixo** do topo. A peça afunda na pedra |
| Juncos | (1168, 525) | col. 36: mesmo erro, 34 px |
| Cogumelos | (2000, 525) | chão 16, ok |
| Juncos | (2224, 525) | ok |
| Toco, juncos, livros | (1888, 525), (48, 525), (432, 525) | ok |

### Problemas

- **Duas peças afundadas** (problema 1 do pedido, confirmado por medida): o gerador plantou cogumelo e junco na linha 16, mas nessas colunas a linha 15 é o topo da pedra. Os pés ficam na base da pedra, não em cima dela.
- Sapos nas pedras: posição certa. O salto entre pedras é o desafio da sala. Lodo embaixo devolve ao chão seguro.
- Cálamo na margem, alcançável, com trilha desde a M6. Ok.
- Névoa2 sem boca.
- Pouca decoração nas margens. As pedras e o lodo já enchem o meio; as pontas estão vazias.

### Checklist 11.1

Papel sim · Queda no lodo devolve · Sapos em pedra, não no primeiro contato da área · Olho: Cálamo · Véu: não se aplica · Números: não rodados.

---

## 10. M8 — Trono dos Esporos

**Arquivo:** `pantano_08_trono.tscn` · 64 × 16 · câmera até `(2080, 571)`.
Fundo `pantano_auditorio_backdrop.tscn`.

### Mapa do layout

```
esquerda: trono (chão 12), Rei em (80, 395)
chão da arena: linha 16, fy = 523, cols. 5–51
galerias a 3 tiles (linha 13) e uma a 6 (linha 10)
portão cols. 52–53, x = 1696
antessala cols. 54–63, porta direita → M5
```

Largura útil da luta: ~47 tiles (~1500 px). Altura do chão ao teto: ~10 tiles.

### Elementos

| O quê | Posição |
|---|---|
| Rei | (80, 395), vida 1300, postura no script, Eco 700 |
| Trono | (96, 397), pés no chão 12 |
| Portão | (1696, 523), **invisível** até a luta começar |
| Névoa da arena | (160, 523), largura 47, sem boca, controle manual |
| Pulo Duplo | (656, 487), revelado na vitória |
| Fragmento da Chama I | (848, 507), revelado na vitória |
| Spawn de teste | col. ~58 |

Nenhuma outra decoração. O layout pede arena sem distração; a antessala também está vazia.

### O chefe hoje

Duas fases, troca em 50%.

- Fase 1: sentado, não anda. Chuva, esporo teal, respirar, raiz, sacudida.
- Fase 2: levanta e anda a **30 px/s**. O trono é o chão 12 (y = 395). O chão da arena é y = 523, **128 px abaixo**. Andando para a direita, o Rei sai da laje do trono (só ~5 tiles) e cai no chão da arena. A luta de corpo a corpo acontece embaixo, devagar, e o jogador que fica na galeria puxa o salto.
- Não há fase 3.
- Dano no script: cetro 110 (1,2 × 92), raiz e pisão 92, salto 83, chuva e teal 74, sacudida 55, névoa 46. Isso bate com a faixa F2 (chefe 92, mais forte até 110, varredura 74). Vida 1300: quantos golpes o jogador precisa depende da arma e dos atributos; **não medi** nesta auditoria.
- Avisos: o script tem estados de preparo. Os avisos de raiz e onda são **retângulos desenhados em código**. Os sons dos golpes são emprestados: `pantano_fungo_aviso`, `parry`, `swing`, `wall_break`. A morte usa `pantano_rei_death` = `ia_ability_get` (som de pegar habilidade).
- **Música:** ao acordar, o Rei chama `play_music(&"boss_guardiao")`. Esse id **não existe** em `AudioManager.MUSIC` (existem `guardiao_1` e `guardiao_2`). `play_music` apaga a música da área e, como o id não está na lista, **não toca nada**. A luta fica sem música. A música própria do Rei (M7 do áudio, duas fases) ainda não foi gerada.
- Portão: o nó nasce invisível. O layout pede o portão visível antes da luta, com fungo que incha. Hoje o jogador atravessa a antessala e o Rei acorda; o portão só aparece quando fecha.

### Problemas

- O Rei não usa a arena. Fase 1 no trono está certa. Fase 2 anda 30 px/s e começa numa laje estreita. O pedido de 3 fases, centro e arena larga é uma mudança de desenho: está na seção 13, para aprovar antes.
- Arena atual (~47 tiles de chão) cabe uma luta de duas fases. Para a fase 2 no centro e a fase 3 na arena inteira, a largura precisa ser revista junto com o redesenho. Não alargar agora.
- Sem música, sem sons próprios, portão que não anuncia, avisos em retângulo.
- `pantano_rei` está como `memory_id` na cena, mas `fallen_memories.gd` **não tem** a entrada do Rei.
- `tests/pantano_rooms_check.gd` abre M1–M7 e M9. **Não abre a M8.**
- `tests/pantano_rei_check.gd` existe e confere fases, portão e recompensa. Não confere música, 3 fases nem corrida.

### Checklist 11.3 (chefe)

| Item | Estado |
|---|---|
| Diz o que testa (lutar no alto, parry sorteado) | sim, no desenho |
| 3–6 ataques, fase 2 que muda o ritmo, golpe que não é só parry | sim, nas duas fases atuais |
| Dano na faixa | pesos batem com a F2; `difficulty_check` não foi rodado e não lista o Pântano |
| Âncora a 1–2 salas, corrida 20–40 s, atalho | 2 salas e atalho existem; corrida **não medida** |
| Porta anuncia o chefe; arena sem distração | portão invisível antes da luta; arena vazia |
| Nada acerta sem aviso | preparos existem; aviso visual da raiz/onda ainda é retângulo; som emprestado |

---

## 11. M9 — Canal Velho

**Arquivo:** `pantano_09_canal.tscn` · 32 × 32 · câmera até `(1056, 1115)`.
Fundo interno `pantano_canal_backdrop.tscn`.

### Mapa do layout

```
alto: sobe para a M7, Sopro do Eco
passarelas em zigue-zague, Folhas na passarela do meio
túnel da grade (esquerda): Lasca, anéis, grade fechada
fundo: água rasa, Escuta, parede falsa, casa do canaleiro, Âncora
```

### Elementos

| O quê | Posição | Nota |
|---|---|---|
| Folhas | (336, 395) | passarela, ok |
| Lasca de Eco | (−80, 853) | túnel, Pulo Duplo |
| Anéis | (240, 731) | |
| Escuta | (80, 1067) | |
| Âncora | (−80, 1067) | atrás da parede |
| Parede falsa | células `(-1, 29, 1, 4)`, **sem `secret_rect`** |
| Casa do canaleiro | (−80, 1069) | pés no chão 33. Ok |
| Grade | (−150, 909) | sprite da grade fechada |
| Cogumelos | (208, 1101) | gerador usou linha **34**; o chão pisável é a linha **33** (fy 1067). Pés 34 px dentro do chão |
| Juncos | (880, 1101) e (400, 1101) | mesmo erro |
| Livros | (656, 1101) | mesmo erro |
| Água | (256, 1067) e (672, 1067) | ok |

### Problemas

- **Quatro peças afundadas** no fundo do canal. Causa: `_props` da M9 passa a linha 34, e a linha 34 já é miolo sólido. O topo pisável é a linha 33.
- Parede falsa sem véu. A pista (Escuta) existe; o véu e o silêncio, não.
- Passarelas: o zigue-zague é o conteúdo. O fundo, antes da parede falsa, tem peças enterradas e pouca leitura.
- Grade fechada: ok, a Cidade ainda não abre.

### Checklist 11.1

Papel sim · Queda pelas passarelas com volta ao alto · Folhas no meio, não na chegada · Olho: anéis e grade · **Véu: não** · Números: não rodados.

---

## 12. Sprites e desenhos a trocar

### 12.1 Já são arte de verdade (não redesenhar agora)

| Arquivo | Tamanho | Uso |
|---|---|---|
| `pantano_fungo_sheet.png` | 544×728 | Fungo |
| `pantano_sapo_sheet.png` | 848×1386 | Sapo (corpo) |
| `pantano_aluno_sheet.png` | 624×1096 | Aluno |
| `pantano_folhas_sheet.png` | 192×232 | Folhas |
| `pantano_primeira_sheet.png` | 704×1976 | Elite |
| `pantano_rei_sheet.png` | 896×4704 | Rei (corpo) |
| `ivo.png` | 616×420 | Ivo, ainda fora da sala |
| `pantano_projetil_esporo.png` | 28×28 | existe, o cuspe **não usa** |
| `pantano_projetil_esporo_grande.png` | 44×44 | existe |
| `pantano_projetil_esporo_teal.png` | 32×32 | esporo teal do Rei |
| `pantano_projetil_pagina.png` | 60×19 | página da elite |
| peças `assets/sprites/world/pantano/*.png` | ver pasta | cenário |
| parallax C0–C5 e CI1–CI4 | 1700 px de largura nas faixas | fundos |

### 12.2 Ainda desenhado pelo código

| O quê | Onde | Tamanho no jogo | Uso |
|---|---|---|---|
| Cuspe do Fungo e chuva do Rei | `pantano_cuspe.gd` `_draw` | círculo ~8 px | projétil. O PNG 28×28 já está na pasta |
| Poça de esporos | `pantano_nuvem.gd` `_draw` | largura da poça, baixa | dano no chão |
| Água rasa | `pantano_water.gd` | faixa de 10 px × largura | só visual |
| Bolhas do lodo | `pantano_mud.gd` | círculos pequenos | o corpo do lodo já usa `pantano_lodo.png` |
| Névoa | `pantano_mist.gd` | bolhas + textura de névoa | a boca já usa `pantano_boca_nevoa.png` |
| Brilho dos anéis | `pantano_rings.gd` | círculo em volta | a arte `pantano_aneis.png` (73×136) já é desenhada |
| Língua do Sapo | `pantano_sapo_visuals.gd` | `pantano_sapo_lingua.png` esticada até o alcance (27/12) | o corpo é a folha |
| Raiz e onda do Rei | `pantano_rei_visuals.gd` | rachadura, raiz e onda em PNG (27/12) | aviso e golpe |
| Água parada | `still_water.gd` | polígonos | fonte da Elowen |
| Silhuetas antigas | `pantano_silhouettes.gd` | — | **sem uso**; o fundo já é PNG |

Cuspe, poça, língua, raiz e onda já têm arte. Ainda em código: água rasa, bolhas do lodo, brilho dos anéis e a água parada.

O agente não gera imagem. Os prompts em inglês ficam para a Tarefa 2e, depois do ok.

---

## 13. Chefe: proposta de 3 fases (não implementar sem ok)

O pedido já fixou a fase 1 e a fase 2. A fase 3 abaixo é proposta.

**Fase 1 (100% → ~66%).** Continua sentado no trono. Chuva, esporo teal, respiração, raiz, sacudida. Sem andar.

**Fase 2 (~66% → ~33%).** Salta para o **meio** do chão da arena e fica ali. Cetro, pisão com onda, salto curto se o jogador subir na galeria. Anda pouco: o centro é o posto dele.

**Fase 3 (~33% → 0), proposta.** O trono já rachou. O Rei usa a arena inteira: salta de ponta a ponta, a respiração cobre o chão por mais tempo, e uma sequência de raízes marca o chão em três lugares, uma depois da outra, sempre com o mesmo lampejo branco de 0,2 s. Nenhum golpe novo sai da faixa: o mais forte continua 110, a varredura 74, a névoa 46. A fase 3 muda o ritmo e o espaço, não o dano.

**Arena.** A largura atual (~47 tiles de chão) serve para discutir. Alargar é mudança de mapa e fica para o ok, junto com esta proposta.

**Música.** A luta hoje fica muda (id inexistente). A faixa do Rei ainda não existe. O prompt atual pede duas fases. Com três fases, o corte da música precisa de uma terceira parte. Isso também espera o ok, e a geração do áudio é do dev.

**Sons.** Cada golpe ganha id com prefixo `pantano_rei_` (aviso e impacto). Os arquivos PA-R1–PA-R11 ainda faltam; até chegarem, o código pode apontar para ids próprios com fallback, sem inventar WAV.

---

## 14. Checklists da área (11.2 e 11.4)

### 11.2 Inimigos

| | Fungo | Sapo | Aluno | Folhas | Primeira |
|---|---|---|---|---|---|
| Faixa e dano da tabela | F2 comum, pesos no script | língua 77, pouso 61 | 77 | fraco 58 | forte 92 / 74 |
| Aviso visual e sonoro | chapéu + som emprestado | agacha, papo, som emprestado | duas batidas + som emprestado | farfalhar emprestado | régua, página, livro, som emprestado |
| Resposta anotada | dash, pogo, magia | sair de perto | parry | golpe largo | variar o golpe |
| Som próprio de verdade | ids existem, arquivos são de outros inimigos | idem | idem | idem | idem |
| Vencer sem dano | não conferido jogando | não | não | não | não |

Corpos em sprite: sim. O checklist de som próprio ainda falha.

### 11.4 Área

| Item | Estado |
|---|---|
| 4–6 inimigos novos, um anuncia o chefe, uma elite | sim: Fungo anuncia, Primeira é a elite |
| Regra própria e perigo próprio | respiração e lodo: sim |
| Até 2 Últimos Ecos, 1 de habilidade futura | sim |
| Fragmento de Memória | sim, M6 |
| Cálamo escondido | sim, M7, com trilha |
| Uma visão | não. Backlog deixa para depois |
| Pistas pequenas | lápides, escutas, anéis: sim. Ivo e Elowen: não |
| NPCs que reaparecem | Cálamo sim. Ivo e Elowen não estão na sala |
| 3 lugares de habilidade futura | Garra (chaminé), Pulo Duplo (3 lugares), parede falsa: sim no mapa |
| Um Cerco fora do caminho | **não** |
| Mapa do mundo | **não inclui o Pântano** |

---

## 15. Sugestões priorizadas

Esforço: **P** = um ajuste local; **M** = uma sala ou um sistema pequeno; **G** = mapa, chefe ou conteúdo novo.
Nada disto começa antes do ok.

### P0 — bloqueia a área pronta

| # | Sugestão | Esforço | Por quê |
|---|---|---|---|
| 1 | Corrigir a música da luta: o id `boss_guardiao` não existe e a luta fica muda. Enquanto a M7 de áudio não chega, apontar para uma música que exista, ou silêncio de propósito, e registrar | P | hoje a luta perde a música da área e não ganha outra |
| 2 | Descer a câmera da M6 para mostrar a cova e o Último Eco (`limit_bottom` 507, chão da cova 523) | P | o prêmio fica fora do quadro |
| 3 | Tirar o Sapo1 da M6 de cima do toco de espera | P | a névoa fica sem o lugar alto prometido |
| 4 | Recolocar as peças afundadas: M7 cols. 20 e 36 na linha 15; M9 fundo na linha 33 | P | pés 34 px dentro da pedra |
| 5 | Pôr véu (`secret_rect`) nas paredes falsas da M6 e da M9 | P | checklist 11.1; sem véu e sem silêncio |
| 6 | Colocar o Ivo na M5 (letra `i`) e a Elowen na M3 (letra `e`), com o caderno quando o Pulo Duplo existir | M | a folha, a voz e a fonte já existem; a rota não tem quem explique |
| 7 | Incluir o Pântano no mapa do mundo e medir a corrida do Rei no `boss_run_check` | M | seção 7 e mapa conquistado |

### P1 — importante

| # | Sugestão | Esforço |
|---|---|---|
| 8 | Encher os vazios: M1 estrada e chão 14; M2 entre o Fungo e o primeiro Sapo; M3 pátio; M4 lado da Âncora; M5 andares sem NPC; M8 antessala. Camadas: fundo, peça, frente. Sem tapar perigo nem porta | G |
| 9 | Portão da M8 visível antes da luta, com o fungo que respira | M |
| 10 | Boca visível em toda faixa de névoa que hoje tem `vents` vazio (M2, M4, M6, M7) | P |
| 11 | Placa ou vista na M4 dizendo Torre = chefe, poço = Brejo, chaminé = Garra | P |
| 12 | Fronteira da S3: raízes, água, esporos, respiração ao longe | M |
| 13 | Redesenhar o Rei em 3 fases, com a proposta da seção 13, depois do ok dessa proposta | G |
| 14 | Sons próprios do Rei, da elite e dos comuns, quando os WAV chegarem. Enquanto isso, ids próprios | M |
| 15 | Vestígios do Rei em `fallen_memories.gd` | P |
| 16 | Cerco do Pântano, fora do caminho (seção 8.3). O lugar é decisão de desenho: propor antes | G |
| 17 | Três Batidas jogável, quando o 5º Vagante puder entrar | M |
| 18 | Rodar `difficulty_check` depois de incluir as cenas do Pântano, e `pantano_rooms_check` incluindo a M8 | P |

### P2 — polimento

| # | Sugestão | Esforço |
|---|---|---|
| 19 | Trocar cuspe, poça, língua, raiz e onda por PNG (prompts na Tarefa 2e) | M |
| 20 | Água, bolhas, brilho dos anéis e névoa com arte, no lugar do desenho de código | M |
| 21 | Luz local na fonte, na estufa e no trono; esporos mais legíveis na inspiração | M |
| 22 | Leito ambiente sem o vento das Ruínas, se o dev quiser o brejo sozinho | P |
| 23 | Renomear os nós `@Node2D@63/64` da chaminé | P |
| 24 | Atualizar `LEIAME.md` de assets e o comentário velho do gerador (“arte provisória”) | P |
| 25 | Visão do Pântano: proposta à parte, como o backlog pede | G |

---

## 16. Ordem sugerida depois do ok

A ordem do pedido continua valendo, com os P0 de câmera, música muda e peças afundadas na frente do preenchimento:

1. P0 de posição e câmera (sugestões 2, 3, 4, 5).
2. Música muda (sugestão 1), sem esperar o redesenho do chefe.
3. NPCs (sugestão 6).
4. Preencher vazios (sugestão 8), uma sala por vez.
5. Progressão legível: portão, placas, S3, mapa (9, 11, 12, 7).
6. Chefe em 3 fases, só depois do ok da seção 13.
7. Sprites que ainda são código.
8. Polimento.

A fase 3 do Rei, o alargamento da arena, o lugar do Cerco e qualquer mudança de rota esperam resposta. O resto da lista P0 pode seguir na ordem acima quando vier o ok.
