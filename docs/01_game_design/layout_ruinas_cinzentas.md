# Layout das Ruínas Cinzentas

> **Status (15/12/2026):** o rascunho 1 (8 salas pequenas, mais abaixo) foi jogado e ficou **curto, fácil e "de plataforma solta"**.
> A **versão 2** logo abaixo foi **aprovada** (com a Mariposa de Cinza como inimigo novo e a ordem de construção proposta). **Áreas 1–9 construídas** (mapas em `tools/levels/ruinas_v2/`, gerador `tools/levels/build_ruinas_v2.gd`); falta jogar e ajustar.
> O tileset também será refeito (`docs/05_ai_handoffs/prompts_arte_tileset_v2.md`): peças pintadas já com as junções.

> **22/12 (Fase 6):** Estilhaço de Casca na sala 1: nicho no alto da parede da direita (linha −10), com parede lisa
> (Garra). A sala ganhou 8 linhas de céu em cima.
>
> **22/12 (diretrizes HK, Fase 5):** a Âncora da sala 7 foi para o topo da sala 6. Na sala 7 entrou a ponte que se
> solta (atalho sobre os fossos 2 e 3). O nome da sala 7 ficou. Vale sobre o que está escrito abaixo.

## Versão 2 — aprovada (14/12/2026)

### O que o teste do rascunho 1 mostrou
- Curto demais para um tutorial (cada sala tem pouco mais de 1 tela).
- Fácil demais; inimigos mal distribuídos.
- Plataformas flutuando no vazio não convencem (nem como jogo, nem como ruína).
- Placas muito próximas umas das outras.
- Falta verticalidade e falta um segundo tipo de inimigo.

### Princípios (a lição dos níveis iniciais de Hollow Knight, sem copiar mapa)
1. **Ensinar pelo espaço, não pela placa.** A placa aparece só onde o jogador precisa dela, e há **pelo menos 1 tela inteira** entre duas placas. Máximo de ~6 placas na área toda.
2. **Plataforma presa na arquitetura:** beirais saindo da parede, escadas quebradas, vigas, lajes penduradas por correntes. Laje solta no ar só de vez em quando.
3. **Cair quase nunca mata.** Cair leva a um andar de baixo (com inimigo, segredo ou caminho de volta). Abismo com morte (`KillZone`) só em 2–3 lugares bem marcados (névoa, bordas quebradas).
4. **Áreas grandes nos dois eixos:** cada área tem andar de cima e de baixo, 2–3 rotas e pelo menos um desvio com recompensa.
5. **Laços e atalhos:** o atalho grande (7 → 3) e mais 2 pequenos (portinha ou parede que se abre por um lado e volta para a Âncora).
6. **Segredos:** paredes rachadas que quebram com ataque, escondendo veio de âmbar ou memória.
7. **Ritmo:** calmo → inimigo → desafio de plataforma → descanso. Nada de duas placas, dois combates e dois buracos em sequência.
8. **Dificuldade por posição:** inimigo na beirada, em plataforma estreita, em dupla; voador sobre buraco. O Oco fica um pouco mais rápido.

### Tamanho
A tela no jogo mostra **24 × 13,5 tiles** (zoom 1,5). A área passa de ~1 tela por sala para **2 a 8 telas por área**.
Meta: **25–35 minutos** na primeira vez (antes: ~8).

```
 [1] Despertar ──(queda sem volta)──┐
                                    ▼
                         [2] Escadaria Partida (desce)
                                    │
                                    ▼
             ┌──────── [3] ⚓ Limiar ──────────► [4] Salão dos Colossos (2 andares)
             │          porta trancada                      │
             │                                              ▼
             │                                 [5] Ponte das Correntes (abismo)
             │                                              │
             │                                              ▼
             │                                 [6] Poço da Galeria (sobe) ★ Dash
             │                                              │
             └────── atalho ───── [7] ⚓ Colosso ◄──────────┘
                                         │ gates de dash
                                         ▼
                                 [8] ☠ Arena ── [9] Visão ──► Santuário
```

| # | Área | Telas (L × A) | O que acontece | Inimigos | Coletáveis / segredos | Placas |
|---|---|---|---|---|---|---|
| 1 | **Despertar** | 3 × 1 | Acorda; rampa de entulho, degraus altos, estátua gigante ao fundo. Termina numa **queda sem volta** para a área 2. | — | — | A/D no início; Espaço no 1º degrau alto (1 tela depois) |
| 2 | **Escadaria Partida** | 2 × 3 | Desce em zigue-zague por escadas quebradas. **1º Oco sozinho** num patamar largo. Um buraco leva ao andar de baixo (não mata). | 2 Ocos (separados) | Parede rachada com **Veio de Âmbar** | J antes do 1º Oco |
| 3 | **Âncora do Limiar** ⚓ | 2 × 2 | Primeira Âncora. Porta trancada (atalho que abre de 7). | — | — | E perto da Âncora |
| 4 | **Salão dos Colossos** | 4 × 2 | Andar de cima por beirais e vigas (voadores); andar de baixo com Ocos em dupla, para quem cai. Os dois se juntam no fim. Desvio alto. | 3 Ocos + 2 voadores | **Fragmento de Memória** (desvio alto) | Q (âmbar) depois da 1ª luta |
| 5 | **Ponte das Correntes** | 4 × 1,5 | Abismo com morte (o único grande): lajes penduradas, ponte estreita. Ensina a sombra de eco. | 1 Oco na ponte + 2 voadores sobre o abismo | Parede rachada → atalho de volta | K (magia), para o voador |
| 6 | **Poço da Galeria** | 2 × 4 | Sobe por beirais nas paredes e estátuas; 1 desvio. No topo, a **Estátua do Colosso Veloz → Dash**. | 2 Ocos + 1 voador | — | Shift ao ganhar o dash |
| 7 | **Âncora do Colosso** ⚓ | 3 × 2 | Segunda Âncora. 3 gates de dash, cada um mais difícil. Abre o **atalho para 3**. | 2 Ocos | — | — |
| 8 | **Arena do Guardião** ☠ | 2 × 1,5 | Chefe: Guardião das Sombras (`boss_guardiao.tscn`). | Chefe | — | — |
| 9 | **Câmara da Visão** | 1 × 1 | Visão animada; saída para o Santuário. | — | **Lança Cristalina** | — |

### Inimigo novo — escolhido: A, Mariposa de Cinza
- **A — Mariposa de Cinza (voadora)** — *recomendado.* Flutua em onda; vê o player, recua (aviso) e **mergulha em linha reta**; erra e sobe de novo. 2–3 golpes. Ensina atacar no ar, usar magia e esquivar para o lado. Funciona sobre buracos e no andar de cima: é ela que dá sentido à verticalidade.
- **B — Oco Escudeiro.** Escudo na frente bloqueia; só toma dano por trás ou depois de golpear. Ensina paciência (bem Souls), mas é mais um inimigo de chão.
- **C — Rastejante de Ruína.** Anda pelo chão, paredes e tetos dos blocos; não ataca, machuca no contato. Simples, bom para "povoar" plataformas.

### Como as áreas 1–4 ficaram (rascunho v2, para jogar e ajustar)
- **1 Despertar** (~3 telas): começa no chão baixo (placa A/D); rampa de entulho; placa Espaço antes do degrau alto (3 tiles); fosso raso com **espinhos** (ensina que não matam: devolvem à beirada); no fim o chão quebra num buraco — a **queda sem volta** para a Escadaria.
- **2 Escadaria Partida** (2 × 3 telas): cai do teto no 1º patamar (placa J); escada quebrada até o patamar largo do **1º Oco**; o buraco no fim do patamar cai no andar do meio, ao lado da **parede rachada** (Veio de Âmbar atrás); o andar do meio tem o 2º Oco e outro buraco; desce até o chão e a porta da direita.
- **3 Âncora do Limiar** (2 × 2 telas): Âncora no chão; beirais no pilar central (3 pulos) até as vigas de cima; à esquerda, a **porta trancada** (atalho da sala 7, "Não abre deste lado"); saída para o Salão no alto, à direita.
- **4 Salão dos Colossos** (4 × 2 telas): em cima, 8 lajes presas por correntes com 2 Mariposas nos vãos; quem cai vai ao chão de baixo, com Ocos (dupla + 1); as duas rotas se juntam à direita (placa Q) antes da porta para o Corredor. **Desvio alto:** beirais na parede da entrada levam à viga com o **Fragmento de Memória**, guardada por uma Mariposa.
- Diferenças do plano: a área 3 não tem placa E (a própria Âncora já mostra "[E] Descansar"); o Fragmento da sala 6 do rascunho 1 continua lá até as áreas 5–9 serem refeitas.

### Como as áreas 5–9 ficaram (rascunho v2, 15/12/2026)
- **5 Ponte das Correntes** (4 × 2 telas, refeita em 15/12): o grande abismo (tira vida e devolve à ponte). **Dois caminhos:**
  - **Principal (até o chefe):** ponte partida em três vãos sobre pilares que somem na névoa; entre eles, lajes penduradas
    (fixa, que vira, fixa, que vira). 1 Oco na ponte, 2 Mariposas sobre o vazio, placa K. Do patamar da saída se anda até a porta
    (a coluna que fechava a passagem saiu: era um beco sem saída).
  - **Opcional (mais difícil, recompensa):** no 2º pilar, a laje que vira (linha −3) e a laje fixa (linha −6) sobem até um
    alçapão no teto. A **galeria de cima** (6 tiles de altura, sobre a ponte) tem um fosso de espinhos de 7 tiles (só com
    pogo), uma Mariposa e a parede rachada que guarda o **Fôlego do Colosso** (stamina recupera 40% mais rápido) — a única
    relíquia do nível (decisão do dev, 15/12: o Coração de Âmbar e o Olhar Faminto ficam para áreas futuras). A galeria termina num buraco que só desce, no patamar da saída. O túnel antigo, que voltava à entrada, saiu.
  - Ideia para o nível todo: cada sala com um caminho principal e um opcional mais difícil com recompensa.
- **6 Poço da Galeria** (1,8 × 3,6 telas): quatro andares, cada um com um desafio (laje fixa sobre um buraco, fosso de espinhos,
  laje que vira com a Mariposa em cima) e beirais na parede do outro lado para subir. Cair leva só ao andar de baixo.
  No topo, a Estátua do Colosso Veloz dá o **Dash**. (O nicho da parede rachada do andar 2 foi fechado; o Olhar Faminto foi para áreas futuras.)
  2 Ocos + 1 Mariposa. O Fragmento de Memória do rascunho 1 saiu (o nível fica com os das áreas 2 e 4).
- **7 Âncora do Colosso** (2,7 × 2 telas): a Âncora logo na entrada; **três vãos que só passam com dash**, sobre espinhos (7 tiles
  reto; 6 subindo 2; 7 saindo de uma laje que vira). Medido: o pulo sem dash cobre no máximo ~6,5 tiles (mesmo usando o tempo de
  coiote); com o dash no alto do pulo, ~8. O único **Veio de Âmbar** do nível fica logo depois do 1º vão. (O nicho no teto, sobre a
  Âncora, foi fechado; o Fôlego foi para a sala 5.) **Atalho:** um poço no último patamar desce à
  passagem que sai na sala 3, atrás da porta trancada da sacada (que se abre por este lado). 2 Ocos.
- **8 Arena**: chão largo com duas lajes fixas (para fugir da investida); a porta da direita só abre com o chefe morto.
- **9 Câmara da Visão**: a Lança Cristalina num pedestal; placa provisória da visão.

### Mecânicas novas que a versão 2 pede
- **Parede rachada** (quebra com 2–3 ataques; vai no save).
- **Portinha de um lado só** (o mesmo código do atalho 7 → 3).
- **Inimigo novo** (IA + arte pelo ChatGPT/Gemini; antes disso, com placeholder).
- Arte: **beiral preso na parede** e **laje com correntes** (prompt novo para o tileset).
- Oco: perseguição 90 → 110 px/s (feito; ajuste fino depois de jogar).

### Ordem de construção (aprovada)
1. Parede rachada + portinha de um lado + dash travado até ganhar (tudo com save).
2. Inimigo novo com placeholder.
3. Áreas 1–4 com a geometria nova → você joga e ajusta. *(construídas; aguardando o teste)*
4. Áreas 5–9 → você joga e ajusta.
5. Arte (inimigo novo, Guardião, visão, parallax). O tileset novo (com beiral e correntes) entra assim que as imagens chegarem, em paralelo.

---

## Rascunho 1 (construído em `scenes/world/ruinas/`, será substituído pela versão 2)

Base no GDD 3.2: bioma tutorial da Era dos Colossos, introdução ao Eco, chefe **Guardião das Sombras**,
habilidade **Dash**, primeira visão (falha do Eco Perfeito), saída para o **Santuário das Almas**.

Meta: **10–15 minutos** na primeira vez, **8 salas + arena**, 2 Âncoras, tudo ensinado sem texto longo
(só placas de tecla, como o "[E] Descansar").

## Medidas que guiam o desenho
| Medida | Valor | Em tiles de 32 px |
|---|---|---|
| Altura do player | 64 px | 2 |
| Altura do pulo | ~110 px | 3,5 (degrau seguro: 3) |
| Buraco que dá para pular | 120 px | ~4 |
| Dash (420 px/s × 0,18 s) | ~75 px a mais | buraco com dash: ~6 (só com dash: 5–6) |
| Tela visível (zoom 1,5) | 768 × 432 | 24 × 13,5 |

## Mapa

```
                                   [6] Galeria das Estátuas (vertical)
                                    │      ╲ (desvio alto: memória)
 [1]──[2]──[3]⚓──[4]──[5]──────────┘       [7]⚓──[8]☠ Arena──[9] Visão ──► Santuário
 Despertar   Âncora   Salão               Âncora     Guardião
            do Limiar dos Ocos            do Colosso das Sombras
                  ▲                          │
                  └──── atalho (porta que só abre por dentro, de [7] para [3]) ◄┘
```

## As salas

| # | Sala | O que ensina / acontece | Inimigos | Coletáveis |
|---|---|---|---|---|
| 1 | **Despertar** | O Eco-Vagante acorda. Andar e pular (placas A/D e Espaço). Degrau de 2 tiles, depois 3. Fundo com estátua grande (D2). | — | — |
| 2 | **Escadaria Quebrada** | Buraco de 3 tiles (pular), plataforma atravessável (pular por baixo). Boneco de treino: placa J (atacar) e K (magia). | Dummy | — |
| 3 | **Âncora do Limiar** ⚓ | Primeira Âncora: placa E, despertar, letreiro, menu. Porta trancada à direita = atalho futuro (vem de 7). | — | — |
| 4 | **Salão dos Ocos** | **Encontro guiado** (ver abaixo). Plataforma alta opcional com Veio de Âmbar. | 1 Oco + 2 Ocos | Veio de Âmbar |
| 5 | **Corredor Partido** | Placa Q (Âmbar) logo depois da luta. Buraco largo com KillZone: quem cai perde o eco e aprende a sombra. | 1 Oco perto da borda | — |
| 6 | **Galeria das Estátuas** | Sala vertical: subir por plataformas entre estátuas caídas. Desvio no alto com memória. No topo, a **Estátua do Colosso Veloz**: o player ganha o **Dash** (letreiro + placa Shift). | 2 Ocos em plataformas | **Fragmento de Memória**, **Olhar Faminto** (desvio), **Dash** |
| 7 | **Âncora do Colosso** ⚓ | Segunda Âncora. Abre o **atalho** para a sala 3 (porta que só abre deste lado). Para chegar à arena: um **vão largo que só passa com Dash** (pulo + dash) — o primeiro gate de habilidade. | — | **Fôlego do Colosso** |
| 8 | **Arena do Guardião** ☠ | Chefe. A porta fecha ao entrar e abre ao vencer. A **investida** dele se esquiva com o Dash recém-ganho. Morreu: volta para 7, corrida curta e sem inimigos até a arena. | Guardião das Sombras | — |
| 9 | **Câmara da Visão** | Depois do chefe: a **primeira visão animada** (camadas geradas no Gemini, ver `docs/05_ai_handoffs/prompts_arte_visao.md`). Saída para o Santuário (fim da fatia). | — | **Lança Cristalina** (recompensa) |

A **Coração de Âmbar** e o **Olhar Faminto** ficam para áreas futuras; a única relíquia das Ruínas é o **Fôlego do Colosso** (sala 5).

### Encontro guiado (sala 4)
1. Entrada no alto de uma rampa: o jogador **vê o Oco de longe**, patrulhando de costas, antes de ser visto.
2. Primeiro Oco **sozinho** em chão plano e largo: espaço para errar, ver a **pose de aviso** e
   aprender a esquivar (dash para trás) e bater na **recuperação**.
3. Depois de matar: o eco ganho aparece na HUD (primeiro eco do jogo).
4. Mais à frente, **dois Ocos** espaçados: o segundo só percebe o player quando o primeiro está quase morto.

### Guardião das Sombras (proposta)
> **Atualizado em 15/12/2026:** o moveset valendo (golpe largo, investida, corte ascendente anti-pogo; fase 2 com combo e passo de sombra) e os prompts de arte estão em `docs/05_ai_handoffs/prompts_arte_guardiao.md`. A lista abaixo é a ideia original.

Cavaleiro de sombra, maior que o Oco (~1,5×), como se fosse o eco de um guardião dos Colossos.
- **Golpe largo** (aviso longo, igual ao Oco, mas alcance maior).
- **Investida** pela arena (aviso: se agacha e brilha teal; desviar com dash ou pulo).
- Fase 2 (50% de vida): o golpe vira combo de 2 e ele some e reaparece atrás do player uma vez por ciclo.
- Vida pensada para ~2 min numa primeira tentativa com o Vagante Cinzento nível 1–3.

## Decisões (14/12/2026)
1. **Dash**: o player começa **sem** dash e o ganha na sala 6, perto do chefe; a sala 7 tem o gate de dash.
   (Precisa de código: travar o dash até ganhar, e guardar no save.)
2. **Inimigos**: área tutorial — sem inimigo novo. Só o Oco Cinzento, o boneco de treino e o chefe.
3. **Tamanho**: 8 salas + arena, como acima.
4. **Atalho 7 → 3**: aprovado (porta que só abre por dentro).
5. **Visão**: entra agora, animada (prompts em `prompts_arte_visao.md`).

## Ainda em aberto
- **Guardião das Sombras**: a proposta acima (cavaleiro de sombra, golpe largo, investida, fase 2) está valendo até você dizer o contrário.

## Ordem de construção sugerida
1. ~~**Rascunho jogável das 8 salas**~~ (feito) com o tileset que já existe (geometria, portas, Âncoras, Ocos, coletáveis; o chefe pode ser um Oco grande provisório). Jogar de ponta a ponta e ajustar distâncias.
2. Dash como habilidade ganha (trava + save) e o gate da sala 7.
3. Atalho (porta de um lado só, guardada no save).
4. Guardião das Sombras (arte + IA).
5. Visão animada.
6. Passe de arte: fundo em camadas com parallax, névoa, partículas, sujeira na tela.
