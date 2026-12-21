# Diretrizes "Hollow Knight" — o que faz o jogo ser amado e como trazemos para o Ecos do Abismo

> **Status:** documento de direção, **aprovado pelo dev em 21/12/2026** (decisões na seção 3).
> Vale para **todo chat e toda ferramenta** que trabalhar no jogo (Claude Code, Antigravity, Codex, chats de arte).
> Leia a seção 0 inteira antes de criar ou mudar uma área, uma sala, um inimigo, um chefe ou um número de combate.
> Os números da seção 4 são o **ponto de partida**: o dev ajusta jogando, e a tabela aqui é atualizada junto.

---

## 0. Como usar este documento (resumo para quem tem pressa)

1. **O que queremos:** o Ecos do Abismo já tem mecânicas que o Hollow Knight (HK) não tem: stamina, parry, postura,
   golpe pesado e de misericórdia, três armas, magia com mana, atributos e níveis. **Isso fica.** O que falta é o
   **equilíbrio e a estrutura** que fazem o HK ser lembrado: ele é difícil, mas justo; cada morte ensina; explorar sempre
   paga; o mundo fala pouco e diz muito.
2. **Pegamos princípios, não conteúdo.** Nada de nomes, personagens, artes, músicas, salas ou chefes do HK. Pegamos o
   *porquê* das decisões dele e aplicamos ao nosso mundo.
3. **As regras curtas que valem sempre** (detalhe nas seções seguintes):
   - **Golpes para morrer** (seção 4): na Área 1, um inimigo comum mata em **~7 golpes** e o chefe em **5–6**; no fim
     do jogo, **4–5** e **4**. Todo dano de inimigo novo sai da tabela da seção 4.3, nunca "de cabeça".
   - **Cura é ganha lutando** (seção 5): as Lascas de Âmbar curam **30% da vida**, levam **0,9 s** e **golpes acertados
     recarregam** lascas gastas (~15 golpes da espada = 1 lasca).
   - **A morte pesa** (seção 6): o Eco fica com a **Sombra do Eco**, que **luta**; enquanto ela existir, a **mana
     máxima cai 1/3**.
   - **A Âncora não fica na porta do chefe** (seção 7): fica 1–2 salas antes, com um **atalho** que encurta a volta.
   - **Perigos de verdade** (seção 8): espinhos, cristais cortantes, cristais que caem. Tiram **um golpe comum da
     faixa** e devolvem o jogador ao **último chão seguro**; aparecem em **toda área**, não só na Vila.
   - **A vida cresce mais explorando do que subindo de nível** (seção 9): o Vigor rende menos depois de 20, e os
     **Fragmentos de Casca** (nome provisório) escondidos no mundo dão vida extra.
   - **Toda sala, inimigo, chefe e área nova passa pelos checklists da seção 11** antes de ser dada como pronta.
4. **O plano de implementação** está na seção 12 e no `backlog.md` (seção "P0 — Pacote Hollow Knight"). Uma fase por
   sessão; cada fase diz quais testes mudar.

---

## 1. Por que o Hollow Knight é tão amado (e o que isso pede de nós)

Cada pilar tem quatro partes: **o que o HK faz**, **por que funciona**, **como estamos hoje** e **a regra para nós**.
Os pilares estão em ordem de impacto para o nosso jogo agora.

### 1.1 Dificuldade alta, mas justa
- **HK:** o cavaleiro começa com 5 máscaras de vida. Quase todo golpe tira 1, e alguns golpes de chefe tiram 2. Morre-se
  em poucos erros. Ainda assim, quase toda morte parece culpa do jogador: os ataques são telegrafados, os padrões são
  aprendíveis e o controle responde na hora.
- **Por que funciona:** o jogador presta atenção em tudo, porque cada erro custa caro. Vencer um chefe depois de várias
  tentativas é a maior recompensa do jogo, e isso só existe porque o risco é real.
- **Nós hoje (medido em 21/12):** vida inicial 340; um Oco tira 40, ou seja, **~8,5 golpes** para morrer. As 3 Lascas
  de Âmbar curam 150 cada (**450, mais que a vida inteira**), em só 0,45 s. Na prática, o jogador aguenta ~20 golpes
  de um inimigo comum antes de morrer. No Guardião, os golpes tiram 55–70 (5–6 golpes), mas as curas dobram a margem.
  **É fácil demais por causa da margem, não por causa dos inimigos.**
- **Regra:**
  - números de dano saem da tabela da seção 4;
  - **todo golpe tem aviso** (telegraph: pose, brilho, som) e o aviso é **maior quanto maior o dano**;
  - nenhum dano "de surpresa": um ataque sem aviso tira no máximo metade de um golpe comum;
  - **morte justa:** se o testador morreu e não sabe por quê, o ataque está errado, não o jogador.

### 1.2 A cura é uma decisão arriscada
- **HK:** a cura gasta Alma, e a Alma se ganha **batendo nos inimigos**. Curar leva cerca de 1 s parado e devolve 1
  máscara. Curar no meio da luta é uma aposta.
- **Por que funciona:** o jogador defensivo fica sem cura; o agressivo é recompensado. A luta tem ritmo: bater para
  encher, achar uma janela, curar.
- **Nós hoje:** lascas fixas (3), que só voltam ao descansar. Curam muito e rápido, e não há ligação com o ataque.
- **Regra (decisão do dev):** cura **híbrida**, detalhada na seção 5. As lascas continuam (identidade Souls), mas
  curam menos, levam mais tempo e **se recarregam batendo**.

### 1.3 A morte tem peso, mas não é cruel
- **HK:** ao morrer, o dinheiro fica com uma **sombra** do personagem no lugar da morte. A sombra **luta**. Enquanto ela
  existe, o jogador tem **menos Alma máxima**. Morrer de novo antes de recuperar perde o dinheiro de vez.
- **Por que funciona:** a volta ao lugar da morte vira um mini-desafio com tensão própria. O custo da morte é sentido,
  mas é recuperável.
- **Nós hoje:** o Eco fica numa sombra **parada** (placeholder: um quadrado teal) e basta tocar nela.
- **Regra (decisão do dev):** a Sombra do Eco luta, e a mana máxima cai 1/3 enquanto ela existir. Detalhes na seção 6
  e prompts de arte em `docs/05_ai_handoffs/prompts_arte_sombra.md` (**urgente**).

### 1.4 Corrida até o chefe e atalhos que se abrem
- **HK:** o banco fica, em geral, um pouco longe do chefe. Na primeira passagem, o jogador abre portas, alavancas e
  elevadores que encurtam a volta.
- **Por que funciona:** cada tentativa custa um pouco de tempo e de vida, o que dá peso à luta. Abrir um atalho é uma
  pequena vitória, e o mundo fica cada vez mais "seu".
- **Nós hoje:** as Âncoras ficam **coladas** nos chefes: a da sala 7 das Ruínas, antes do Guardião, e a da K5, antes do
  Cristal Vivo. A volta custa zero.
- **Regra:** seção 7.

### 1.5 Explorar sempre paga
- **HK:** paredes falsas, caminhos escondidos, coisas **visíveis e inalcançáveis** que voltam depois com uma
  habilidade. Becos sem saída têm recompensa: um fragmento de máscara, um amuleto, Geo, uma larva para salvar.
- **Por que funciona:** a curiosidade é recompensada sempre, e o jogador aprende a desconfiar de toda parede.
- **Nós hoje:** já é regra nossa (`mapa_mundo.md`, seção 1): beco tem recompensa, mostrar antes de alcançar, paredes
  falsas com o véu de tijolos (`secret_rect`).
- **Regra:** continua. O que muda: os **Fragmentos de Casca** (seção 9) viram a recompensa principal de exploração,
  porque **vida extra é o melhor prêmio que existe** num jogo difícil.

### 1.6 O mapa é conquistado
- **HK:** o jogador compra o mapa de cada área de um cartógrafo escondido nela; o mapa só se completa ao descansar; um
  amuleto mostra onde o jogador está. Às vezes se anda perdido, e isso é parte do jogo.
- **Nós hoje:** já temos o Cálamo (mapa comprado), o rascunho automático e a marca de destino da visão
  (`mapa_no_jogo.md`). Está alinhado.
- **Regra:** nenhuma área nova entrega o mapa de graça (o Santuário é a exceção). O Cálamo é achado **dentro** da área,
  não na entrada.

### 1.7 Build por amuletos (nossas Memórias)
- **HK:** cerca de 40 amuletos, cada um ocupa espaços (os entalhes), e só se troca no banco. Há sinergias e trocas
  ("mais dano, menos vida"). Também se pode **sobrecarregar** (passar do limite de espaços e levar dano dobrado).
- **Nós hoje:** as Memórias têm espaços de 1 a 3 e se trocam na Âncora. É o mesmo princípio.
- **Regra:** toda Memória nova tem um **custo ou uma troca** clara (não só "+10%"). Pelo menos uma por área muda o
  **jeito de jogar** (ex.: o dash deixa um rastro que corta). Ideia para o dev decidir depois: **sobrecarga** (passar
  1 espaço do limite = levar ×1,5 de dano).

### 1.8 Chefes como provas de habilidade
- **HK:** cada chefe testa uma habilidade ou ideia. Os padrões são aprendíveis, as arenas são simples e a música é
  própria. Os opcionais são os mais difíceis, e há versões mais fortes depois.
- **Nós hoje:** os chefes já têm telegraph, fases e postura (Guardião, Carrasco, Lapidário, Cristal Vivo).
- **Regra:**
  - cada chefe novo diz, no documento da área, **qual habilidade ele testa**;
  - 3–6 ataques e, no mínimo, uma **fase 2** que muda o ritmo;
  - **pelo menos um ataque pede uma resposta que não é o parry** (regra já existente);
  - arena sem distração: nada de plataforma decorativa que engane o pulo.
  - **ideia aprovada para depois:** "Ecos dos Chefes" no Santuário, revanches mais difíceis no fim do jogo (como os
    panteões do HK, com outro nome e forma).

### 1.9 Inimigos com identidade
- **HK:** cada área tem inimigos próprios, que **ensinam** algo antes do chefe usar a mesma ideia. Há elites raras e
  inimigos que existem só para um trecho.
- **Nós hoje:** já é regra ("inimigo → ritmo → resposta principal", `planejamento_futuro.md`, seção 2).
- **Regra:**
  - 4–6 inimigos novos por área (2–3 nas áreas pequenas);
  - um deles **anuncia** a mecânica do chefe da área;
  - uma **elite** por área: uma versão maior e mais rara, que guarda um prêmio.

### 1.10 Perigos e desafios de plataforma
- **HK:** espinhos, ácido, serras. Encostar tira 1 máscara e devolve o jogador ao último chão seguro (não volta ao
  banco). Desafios opcionais de plataforma muito difíceis guardam prêmios e até um final.
- **Por que funciona:** dá para fazer desafios de precisão sem punir com a morte a cada erro, e o jogador tenta de novo
  na hora.
- **Nós hoje:** os **espinhos já existem** (`scripts/world/spikes.gd`: tiram 85 fixos, devolvem ao último chão seguro,
  aceitam pogo, matam com pouca vida), mas só aparecem na ponte da Vila. Os desafios das outras áreas são só vãos.
- **Regra:** seção 8. A **Trilha dos Penitentes** (`mapa_mundo.md`) é o nosso "desafio mais difícil" de plataforma.

### 1.11 Movimento como progressão
- **HK:** cada habilidade de movimento muda o mundo inteiro: abre caminhos em áreas antigas e muda as lutas.
- **Nós hoje:** já é o nosso modelo (Dash, Garra, Pulo Duplo, Investida, Dash Aéreo...).
- **Regra:** toda habilidade nova abre **pelo menos 3 lugares** em áreas já visitadas, e **um deles** é uma recompensa
  grande (Fragmento de Casca, Memória ou arma).

### 1.12 O mundo conta a história sem falar
- **HK:** quase não há cutscenes. A história está em placas, inscrições, cadáveres, NPCs que aparecem e somem, e no
  que o jogador junta. Melancolia, silêncio, música que entra só quando importa.
- **Nós hoje:** lápides de lore, cristais que repetem vozes, visões por área, NPCs com arcos (`npcs_interativos.md`).
- **Regra:** nenhuma tela de texto longa sem o jogador pedir (ler é opcional). Cada área tem **uma** visão e **várias**
  pistas pequenas. Os NPCs **reaparecem** em lugares diferentes e mudam com o tempo.

### 1.13 Sensação dos golpes ("game feel")
- **HK:** cada golpe acertado dá uma pausa mínima (hitstop), faíscas, som seco e **recuo** (o golpe empurra o inimigo e
  também o cavaleiro um pouco para trás). Levar dano congela a tela por um instante e empurra o jogador.
- **Nós hoje:** já temos hitstop, tremor da tela, faíscas e sons.
- **Regra:** todo inimigo novo tem som de golpe, som de dano e som de morte próprios, e reage ao golpe (pisca, recua ou
  perde postura). **Ideia para testar:** recuo do jogador ao acertar golpes no ar (como o pogo, mas de lado).

### 1.14 Coleções, NPCs e mundo que cresce
- **HK:** larvas para salvar (com prêmios do pai delas), um diário de caçador com cada inimigo (e a lore dele), estações
  de viagem rápida e uma cidade-base que se enche de gente conforme o jogo avança.
- **Nós hoje:** o Santuário enche com o tempo, há NPCs com arcos e consumíveis.
- **Regra / ideias aprovadas para planejar** (cada uma vira uma proposta própria, para o dev aprovar o desenho):
  - **Registro de Ecos** (o nosso diário): cada inimigo vencido entra; vencer N de um tipo libera a lore dele.
  - **Ecos Presos:** almas presas em cristal ou cinza, espalhadas pelo mundo; libertá-las dá prêmios de um NPC no
    Santuário.
  - **Viagem rápida** entre Âncoras principais, liberada no meio do jogo, nunca no começo.

### 1.15 Economia que obriga a escolher
- **HK:** o dinheiro compra mapas, amuletos e melhorias da arma (que pedem um minério raro). Tudo é caro o bastante
  para o jogador escolher.
- **Nós hoje:** o Eco compra níveis e itens; a Marta afina armas com Lascas de Eco.
- **Regra:** o preço de uma melhoria grande equivale a **~2 áreas de Eco**. As melhorias de arma pedem um material raro
  (Lascas de Eco), que só existe **em lugares escondidos ou difíceis**, nunca à venda sem limite.

---

## 2. O que é nosso e fica (não "vire HK")
- **Stamina:** fica. Mas o jogo não pode ficar **mais lento** que o HK: o jogador agressivo e preciso tem que ter
  stamina para pressionar. Se um teste mostrar que a stamina acaba no meio de um combo básico, o problema é a stamina,
  não o jogador.
- **Parry, postura, golpe pesado e de misericórdia:** ficam. São a nossa assinatura.
- **Mana só volta descansando** (decisão anterior). A cura híbrida usa as lascas, não a mana.
- **Atributos, níveis e classes:** ficam, com retorno menor do Vigor (seção 9).
- **Três armas:** ficam. A recarga de cura (seção 5) é balanceada por arma.
- **Sem dano de contato:** encostar no corpo de um inimigo **não** machuca. O dev não escolheu essa opção em 21/12; ela
  fica para reavaliar depois dos testes de jogo.

---

## 3. Decisões do dev (21/12/2026)
| Tema | Decisão |
|---|---|
| Meta de dificuldade | "**Um pouco mais leve que o HK**": Área 1: comum mata em **7 golpes**, chefe em **5–6**; fim do jogo: comum **4–5**, chefe **4** |
| Cura | **Híbrida:** as lascas ficam; cada uma cura ~**30%** da vida em ~**0,9 s**; golpes acertados recarregam lascas gastas: ~**15 golpes = 1 lasca**, com balanço **por arma** |
| Morte | A **Sombra do Eco luta** (3–4 golpes para devolver o Eco). Enquanto ela existir, **mana máxima −1/3**. Morrer de novo antes de recuperar perde o Eco de vez. **Prompts de arte da Sombra: urgente** |
| Corrida até o chefe | **Sim:** Âncora 1–2 salas antes do chefe, com atalho que se abre |
| Perigos | **Sim:** espinhos e perigos de área. Sugestão do dev: **cristais que caem** |
| Nível | **Retorno menor do Vigor:** a vida cresce mais explorando do que subindo de nível |
| Dano de contato | **Não adotado** (reavaliar depois) |
| Pedido geral | Buscar **tudo** o que faz o HK ser amado (seção 1) e trazer, sem se prender à dificuldade |

---

## 4. Os números: golpes para morrer e dano dos inimigos

### 4.1 A ideia
O que o jogador sente não é "o inimigo tira 49". É **"eu aguento 7 golpes"**. Então definimos a meta em golpes e
calculamos o dano:

```
dano do inimigo = vida esperada do jogador naquela faixa ÷ golpes para morrer
```

A **vida esperada** é a de um jogador que explorou de forma normal (sem farmar e sem pular tudo).

### 4.2 As faixas do jogo
| Faixa | Áreas | Vigor esperado | Fragmentos de Casca esperados | Vida esperada |
|---|---|---|---|---|
| **F1** | Ruínas Cinzentas | 12 | 0 | **340** |
| **F2** | Santuário, Vila Cerrada, Cavernas de Cristal | 16 | 1 | **460** |
| **F3** | Pântano, Vale dos Colossos, Fortaleza, Cidade Afundada | 22 | 2 | **600** |
| **F4** | Abismo Ígneo e as áreas finais | 28 | 4 | **740** |
| **Opcional** | conteúdo opcional difícil (Trilha dos Penitentes, revanches) | — | — | usa a vida da F4 |

Vida = fórmula da seção 9 (`100 + Vigor com retorno menor + 40 por Fragmento de Casca completo`).

### 4.3 Metas de golpes e dano-alvo
| Faixa | Golpes: inimigo fraco | Golpes: comum | Golpes: forte/elite | Golpes: chefe | Dano fraco | Dano comum | Dano forte | Dano chefe |
|---|---|---|---|---|---|---|---|---|
| F1 | 9 | **7** | 6 | **5–6** | 38 | **49** | 57 | **57–68** |
| F2 | 8 | 6 | 5 | 5 | 58 | 77 | 92 | 92 |
| F3 | 7 | 5 | 4,5 | 4,5 | 86 | 120 | 133 | 133 |
| F4 | 6 | **4–5** | 4 | **4** | 123 | 148–185 | 185 | **185** |
| Opcional | 5 | 3,5 | 3 | 3–3,5 | 148 | 211 | 247 | 211–247 |

- **Fraco:** feito para aparecer em grupo ou distrair (mariposa, morcego).
- **Comum:** a base da área.
- **Forte/elite:** grande, raro, guarda caminho ou prêmio.
- **Chefe:** o golpe **mais forte** de um chefe pode passar 20% do valor; o **mais fraco** fica no mínimo 20% abaixo.
  Varie o dano entre os golpes, para o jogador aprender quais doem mais.
- **Golpes "de varredura"** (feixes longos, golpes que pegam a tela toda) ficam com **80%** do dano da linha, porque
  são mais difíceis de evitar.

### 4.4 Auditoria do que já existe (dano atual × alvo)
Valores lidos do código em 21/12. **Ajustar na Fase 1 do plano (seção 12).**

| Inimigo | Área (faixa) | Classe | Dano hoje | Alvo | Mudança |
|---|---|---|---|---|---|
| Oco (`enemy_basic`) | Ruínas (F1) | comum | 40 | 49 | +22% |
| Mariposa de Cinza (`enemy_moth`) | Ruínas (F1) | fraco | 30 | 38 | +27% |
| Guardião das Sombras (chefe) | Ruínas (F1) | chefe | 55–70 | 57–68 | ok (já está na meta; a facilidade vinha da cura) |
| Lanterneiro (`vila_lanterneiro`) | Vila (F2) | comum | 34 | 77 | +126% |
| Carrasco (chefe) | Vila (F2) | chefe | 56–75 | 74–110 | +30% em média |
| Eco Retido | Cavernas (F2) | comum | 44 | 77 | +75% |
| Prisma Vigia (feixe / pulso) | Cavernas (F2) | comum, de longe | 42 / 26 | 62 (varredura) / 46 | +48% / +77% |
| Golem de Cristal (golpe / tremor) | Cavernas (F2) | forte | 78 / 36 | 92 / 58 | +18% / +61% |
| Reflexo / Mão de Cristal | Cavernas (F2) | comum | 45 / 70 | 77 / 77 | +71% / +10% |
| Lapidário (chefe) | Cavernas (F2) | chefe | 36–68 | 74–110 | ~+60% |
| Cristal Vivo (chefe) | Cavernas (F2) | chefe | 48–55 | 74–110 | ~+70% |

A vida dos inimigos e o dano do jogador **não mudam** nesta etapa: o tempo para matar já está próximo do HK (um Oco
morre com 4 golpes de espada; o Guardião, com ~35). O que muda é o que o jogador **aguenta**.

### 4.5 Como manter isso no código (para os agentes)
- Cada inimigo declara a **faixa** e a **classe** dele (exports novos `tier` e `threat_class`, na Fase 1). O dano é
  calculado por uma função estática nova do `CombatCalculator` (`enemy_damage(tier, class, weight)`), com `weight`
  para o golpe (1,0 normal; 0,8 varredura; 1,2 o golpe mais forte do chefe).
- Um teste novo, `tests/difficulty_check.gd`, abre cada cena de inimigo, lê os danos e confere: **golpes para morrer
  com a vida esperada da faixa = meta ± 1**. Quem criar inimigo novo roda esse teste.
- Valores fixos no código (`attack_damage = 40`) somem aos poucos; enquanto não sumirem, o teste trava os números.

---

## 5. Cura híbrida (Lascas de Âmbar)

| | Hoje | Novo |
|---|---|---|
| Lascas no começo | 3 | 3 |
| Quanto cura | 150 fixos (44% da vida) | **30% da vida máxima** (arredondado; 102 com 340) |
| Tempo exposto até curar | 0,45 s | **0,9 s** (andando a 25% da velocidade, como hoje) |
| Dano antes de curar | interrompe e perde a lasca | igual |
| Como volta | só descansando | descansando (todas) **e lutando** (uma de cada vez) |

**Recarga lutando:**
- Todo dano causado a um **inimigo** (com HurtBox de inimigo; não conta boneco de treino, objetos nem a Sombra) enche a
  **carga** da próxima lasca gasta.
- **1 lasca = dano equivalente a 15 golpes leves da espada no seu nível atual**
  (`carga_por_lasca = 15 × CombatCalculator.calculate_physical_damage(stats, espada)`).
  Como a carga é contada em **dano**, ela se equilibra sozinha entre as armas:
  - o machado bate forte e devagar, então enche com ~10 golpes;
  - as lâminas batem fraco e rápido, então pedem ~27 golpes;
  - o **tempo** de luta para encher é parecido nas três armas.
- **Magia** conta **50%** do dano (senão o jogador cura de longe, sem risco).
- **Parry perfeito** dá um bônus de 1 golpe de carga. O **golpe de misericórdia** conta inteiro.
- A carga **persiste** entre salas, **zera** ao morrer e **não passa** do máximo de lascas.
- **HUD:** a lasca gasta mostra a carga se enchendo por dentro (como um vidro enchendo de âmbar). Quando enche, faz um
  brilho curto e um som. O jogador **precisa ver** que bater está enchendo a cura.
- Os números (30%, 0,9 s, 15 golpes) ficam em `@export` no `PlayerAmber`, para o dev ajustar jogando.

---

## 6. A Sombra do Eco (morte)

### 6.1 Regras
1. Ao morrer, nasce a **Sombra do Eco** no **último chão seguro** antes da morte (`last_grounded_position`; nunca em
   cima de um perigo nem dentro de um poço). Ela guarda **todo o Eco** que o jogador tinha.
   - **Proposta (padrão):** a Sombra nasce **mesmo com 0 de Eco**, para a morte sempre pesar (a mana cai do mesmo
     jeito). O dev pode mudar para "só com Eco".
2. Enquanto a Sombra existir, a **mana máxima** do jogador fica em **2/3**. A HUD mostra o último terço da barra
   rachado, em cinza.
3. A Sombra fica **parada e quieta** até o jogador chegar a ~250 px. Aí ela **desperta** e luta.
4. **Vida da Sombra:** **4 golpes leves** da arma equipada (ou 3 pesados), calculado no momento em que ela desperta.
   Ela não tem postura, mas o **parry** funciona (desfaz o golpe dela e a atordoa por 0,8 s).
5. **Ataques** (dano = **50%** do dano "comum" da faixa da área; ela fere, mas não é um chefe):
   - **Corte de Cinza:** para, ergue a lâmina-fantasma (0,7 s de aviso, a lâmina acende em teal) e corta à frente.
   - **Avanço:** recua um pouco (0,5 s de aviso, o corpo se estica para trás) e avança em linha reta, atravessando o
     jogador.
   - Entre os ataques, flutua devagar na direção do jogador. **Atravessa o terreno** (é um eco), mas não se afasta mais
     de ~300 px do lugar onde nasceu.
6. **Vencida:** ela se desfaz numa chuva de cinza com brilho teal. O jogador recebe o Eco de volta e a mana máxima volta
   ao normal (a mana **atual** não enche).
7. **Morrer de novo** antes de vencer a Sombra: a Sombra antiga some com o Eco dela (perdido de vez), e nasce uma nova
   com o Eco atual (como hoje).
8. **Rito do Alívio:** com ele, o Eco não cai, mas a Sombra **nasce mesmo assim**, sem Eco, para cobrar a mana. O preço
   do rito continua.
9. Descansar numa Âncora **não** remove a Sombra.

### 6.2 O visual (sem copiar o HK)
A Sombra é o **eco perdido do próprio Eco-Vagante**: a mesma silhueta (capuz, capa, espada), feita de **cinza e vidro
escuro rachado**. Da cintura para baixo, ela vira um pano de fumaça que se desfaz. Dentro do capuz, dois pontos teal. A
espada é uma lâmina partida de **luz teal**. Ela não tem pernas, flutua e solta cinza.

Prompts em `docs/05_ai_handoffs/prompts_arte_sombra.md`. Até a arte chegar, o código usa uma silhueta do player
escurecida, com transparência.

---

## 7. Corrida até o chefe (runback) e atalhos

1. A Âncora que serve a um chefe fica **1–2 salas antes** da arena, **nunca na sala vizinha à porta**.
2. A corrida dura **20–40 s** para quem já conhece o caminho, com **no máximo 1–2 inimigos** e **nenhum** perigo
   que mate. Ela cansa, mas não deve irritar.
3. Na primeira passagem, o jogador **abre um atalho**: porta de um lado só, alavanca, ponte que desce, elevador. O
   atalho deixa a corrida em **~15–20 s**.
4. A porta da arena mostra que é um chefe (grade, névoa, estátuas, etc.), para o jogador não entrar sem querer.
5. **Revisão das áreas prontas (Fase 3):**
   - **Ruínas:** a Âncora da sala 7 fica no começo da sala, longe da arena, com o piso selado no meio. Medir a corrida.
     Se ficar curta demais (< 15 s), a Âncora passa para a sala 6 e a sala 7 ganha uma porta de um lado só como
     atalho.
   - **Cavernas:** a Âncora da K5 fica ao lado da queda para o chefe. Proposta: a Âncora vai para a K4 (Laboratório) e
     a K5 ganha um atalho (uma viga que desce) depois da primeira passagem.
   - **Vila:** medir a corrida até o Carrasco e decidir com o dev.
   - As mudanças de layout passam pelo dev antes (`AskUserQuestion`), como no polimento sala a sala.

---

## 8. Perigos de ambiente

### 8.1 Regra geral
- A base já existe: os **espinhos** (`scripts/world/spikes.gd`, teste `spikes_check.gd`). Todo perigo novo segue o
  mesmo comportamento: tira vida, o player some e volta ao **último chão seguro** (nunca em cima do perigo), fica com
  i-frames, e o perigo aceita **pogo** (quica sem dano e devolve stamina).
- **Dano:** hoje é 85 fixo. Passa a ser **o dano de um golpe "comum" da faixa da área** (seção 4.3: F1 49, F2 77,
  F3 120, F4 165), com um export `tier` igual ao dos inimigos. Continua fixo dentro da área (decisão anterior do dev:
  não depende da vida máxima), mas acompanha o jogo.
- **Não mata na hora.** Com pouca vida, mata como qualquer dano (já é assim).
- Salas com perigo podem pôr pontos de volta fixos (`HazardRespawn`, novo), para o jogador não voltar a um lugar ruim.
- **Inimigos** que caem num perigo morrem (`HazardKill`, já existe; chefes são imunes). Isso vale para jogar inimigos
  em espinhos com o pesado ou com o empurrão do machado.
- Todo perigo tem **cor de perigo** própria em cada área e um **som** ao tocar. Não pode existir perigo que se confunda
  com decoração.

### 8.2 Perigos por área (propostas, uma por área)
| Área | Perigo | Como funciona |
|---|---|---|
| Ruínas | **Estacas de ferro** (os espinhos atuais) | fixas, no fundo de fossos opcionais e em desafios de pogo |
| Cavernas | **Cristais cortantes** | fixos, nas paredes e no chão (vermelho-alaranjado, para não confundir com os cristais teal) |
| Cavernas | **Cristais que caem** (sugestão do dev) | pendem do teto. Quando o jogador passa embaixo, tremem (0,6 s de aviso, poeira e som de rachadura) e caem. Quebram no chão em lascas, que somem. Voltam ao descansar. Dá para derrubar com um golpe para cima, de propósito, para usar contra inimigos embaixo |
| Pântano | **Lodo podre** | poças que machucam; o Pulo Duplo atravessa (definição do chat do Pântano) |
| Vale | **Pedras que rolam** dos colossos | aviso de poeira, caem em linha |
| Fortaleza | **Lâminas de guarda** | lâminas que giram e passam em trilhos (estilo armadilha da fortaleza) |
| Abismo Ígneo | **Cinza ardente** | chão que esquenta (fica laranja) e queima depois de 1 s parado |
| Trilha dos Penitentes | todos os anteriores, combinados | o desafio mais difícil de plataforma, com prêmio de final secreto |

---

## 9. Vida: Vigor com retorno menor e Fragmentos de Casca

### 9.1 Fórmula nova da vida
```
HP = 100
   + 20 × min(VIG, 20)              (até 20 de Vigor: +20 por ponto, como hoje)
   + 10 × clamp(VIG − 20, 0, 15)    (de 21 a 35: +10 por ponto)
   +  4 × max(VIG − 35, 0)          (acima de 35: +4 por ponto)
   + 40 × fragmentos_completos      (cada 4 Fragmentos de Casca = 1 completo)
```
- Com o Vigor inicial (12), a vida continua **340**. Ninguém perde nada.
- **Por quê:** no HK, a vida cresce **só** explorando (fragmentos de máscara). Nós mantemos os níveis (é Souls), mas
  depois de 20 de Vigor vale mais procurar fragmentos do que farmar Eco.

### 9.2 Fragmentos de Casca (nome provisório: o dev decide o nome final)
- **4 fragmentos = +40 de vida.** **16 no jogo** (+160 no total), escondidos em: becos com desafio, segredos atrás de
  paredes falsas, prêmio de elite, recompensa de NPC, lojas (1 ou 2, caros).
- No máximo **2 por área**, e **pelo menos 1 depende** de uma habilidade ganha depois (para incentivar a volta).
- Cerimônia própria (pegar um item importante tem cerimônia; o quarto fragmento tem uma maior).
- **Não confundir** com o Fragmento de Memória (que dá espaço de Memória) nem com os Fragmentos da Chama (história).

---

## 10. Outras lições do HK que viram regra
1. **Mostrar o perigo antes:** a primeira vez que um inimigo, perigo ou mecânica aparece, é num lugar **seguro**
   (sem queda, sem outro inimigo).
2. **Ensinar sem texto:** nenhuma tela de tutorial no meio do jogo. O nível ensina (como o eco do Colosso na sala 9).
   As teclas aparecem só na tela de "Nova habilidade".
3. **Respiros:** depois de um trecho difícil vem uma sala calma (lore, vista bonita, Âncora, NPC).
4. **Silêncio é recurso:** a música da área some em salas de segredo e volta na saída. Chefes têm tema próprio.
5. **Cada área tem uma regra própria** (escuro e Lamparina, vento, água que sobe, cinza que queima...). Não é só
   "a mesma coisa com outra cor".
6. **Sem perda de progresso injusta:** quedas e perigos nunca mandam o jogador de volta à Âncora. Só a morte manda.
7. **Recompensa proporcional ao desafio:** o caminho mais difícil leva ao poder (regra já existente).
8. **Nada de "parede invisível":** se o jogador não pode passar, ele **vê** o porquê (névoa, grade, gelo, vão grande
   demais).

---

## 11. Checklists (copie e marque no documento de layout de cada área)

### 11.1 Sala nova
- [ ] Tem um papel claro: passagem, luta, desafio, segredo, respiro ou chefe.
- [ ] Quem cai sempre tem como voltar (ou é uma queda de mão única **avisada** e **com saída**).
- [ ] Perigos e inimigos novos aparecem primeiro em lugar seguro.
- [ ] Tem algo para o olho: uma pista, um segredo, uma coisa visível e inalcançável ou uma vista.
- [ ] Paredes falsas usam o véu (`secret_rect`).
- [ ] Os números dos inimigos batem com a faixa (rodar `difficulty_check`).

### 11.2 Inimigo novo
- [ ] Faixa e classe definidas (seção 4); dano calculado, não inventado.
- [ ] Todo ataque tem aviso visual **e** sonoro; aviso maior para golpe maior.
- [ ] A resposta principal está anotada (parry, esquiva, distância, pesado, pogo, magia).
- [ ] Sons de golpe, de dano e de morte próprios; reage ao golpe.
- [ ] Testado: dá para vencer sem levar dano (o padrão é aprendível).

### 11.3 Chefe novo
- [ ] Diz qual habilidade testa.
- [ ] 3–6 ataques, fase 2 que muda o ritmo, pelo menos um ataque que não se resolve com parry.
- [ ] Dano na faixa (golpes para morrer: meta da seção 4.3).
- [ ] Âncora a 1–2 salas, corrida de 20–40 s, atalho na primeira passagem.
- [ ] Porta da arena anuncia o chefe; arena sem distração.
- [ ] Sem dano injusto: nada acerta sem aviso, nada nasce em cima do jogador.

### 11.4 Área nova
- [ ] 4–6 inimigos novos, um anuncia o chefe, uma elite.
- [ ] Uma regra própria da área (seção 10.5) e um perigo próprio (seção 8.2).
- [ ] Até 2 Fragmentos de Casca (1 depende de habilidade futura), Fragmento de Memória se o mapa do mundo pedir.
- [ ] Cálamo escondido na área (mapa não é de graça).
- [ ] Uma visão, várias pistas pequenas, NPCs que reaparecem.
- [ ] Pelo menos 3 lugares que se abrem com habilidades futuras.

---

## 12. Plano de implementação (uma fase por sessão)

Cada fase é pequena, jogável e testável. A ordem leva em conta o que mais muda a sensação do jogo. As fases também
estão no `backlog.md`.

| Fase | O quê | Arquivos principais | Testes |
|---|---|---|---|
| **1. Dano por faixa** | exports `tier`/`threat_class`; `CombatCalculator.enemy_damage()`; aplicar a tabela 4.4 em todos os inimigos atuais | `combat_calculator.gd`, `enemy_base.gd`, scripts dos inimigos | novo `difficulty_check.gd`; rodar os testes de cada inimigo |
| **2. Cura híbrida** | 30% da vida, 0,9 s, carga por dano, HUD da carga | `player_amber.gd`, `hud.gd` | `belt_check.gd` (usa a cura) + novo `amber_charge_check.gd` |
| **3. Sombra do Eco que luta** | inimigo novo `EcoShade` (substitui o `eco_shadow.gd`), mana máxima −1/3, HUD rachada | `scripts/world/eco_shadow.gd` → `scripts/enemy/eco_shade.gd`, `game_manager.gd`, `hud.gd` | `room_transition_check.gd` (usa o Eco perdido) + novo `eco_shade_check.gd` (despertar, golpes, devolve Eco e mana, morrer duas vezes) |
| **4. Perigos** | dano dos espinhos por faixa (`tier`), `HazardRespawn`, `FallingCrystal` (cristal que cai), cristais cortantes; espalhar perigos em todas as áreas prontas (com o dev) | `scripts/world/spikes.gd`, `falling_crystal.gd`, builders | `spikes_check.gd`, `hazard_kill_check.gd`, novo caso do cristal que cai |
| **5. Corridas até os chefes** | rever Âncoras das Ruínas, Vila e Cavernas (com o dev); atalhos | builders das áreas | testes de rota das áreas |
| **6. Vida nova** | fórmula com retorno menor; Fragmentos de Casca (item, cerimônia, save, HUD); espalhar os primeiros | `player_stats.gd`, item novo, builders | novo `vitality_check.gd` (fórmula) + testes de rota das áreas |
| **7. Coleções e extras** | Registro de Ecos, Ecos Presos, viagem rápida (cada um com proposta própria antes) | — | — |

**Importante para quem implementar:**
- As fases 1 e 2 mudam o jogo inteiro: rode a **bateria completa** antes do commit (regra do CLAUDE.md para mudanças
  compartilhadas).
- Os testes que travam números antigos (ex.: um teste que espera "cura de 150") **mudam junto**, com o motivo no
  CHANGELOG. **Nunca** desligue um teste para passar.
- Depois de cada fase, o dev joga a área afetada e diz se ficou difícil demais ou de menos. Esta tabela é atualizada.
