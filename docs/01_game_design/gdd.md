# GDD — Ecos do Abismo

Status: Ativo  
Versão: 0.1  
Última atualização: 2026-05-12

Este documento consolida a visão macro de design do jogo e evolui a partir do planejamento inicial do projeto.

# Ecos do Abismo - Planning

## 1. Visão Geral

### 1.1. Nome e Pitch

- Título de trabalho: **Ecos do Abismo** (inglês: *Abyssal Echoes*).
- Gênero: Metroidvânia 2D com elementos Souls (Soulsvania).
- Fantasia principal:
  - Você é um **Eco-Vagante**, um fragmento de alma que acorda nas profundezas de um mundo em ruínas.
  - Precisa absorver **Ecos** (memórias/vidas fragmentadas) para recuperar sua forma, descobrir a história de civilizações passadas e decidir o futuro do mundo.
- Duração alvo: 8–12h (7 biomas principais, ~15–20 mini-bosses, 5–7 chefes grandes).

### 1.2. Pilares de Design

- Exploração metroidvânia:
  - Mapa interconectado, com gating por habilidades de movimento e alguns gates de história.
  - Backtracking significativo: novas habilidades recontextualizam áreas antigas.
- Combate Souls-like:
  - Gestão de **vida**, **stamina** e **mana**; o **Eco** (ganho dos inimigos) é perdido na morte e precisa ser recuperado.
  - Rolagens/dash com i-frames, leitura de padrões de inimigos, punição justa.
- Builds significativas:
  - Atributos STR / DEX / INT / FTH com escalas claras em armas e magias.
  - Classes iniciais diferentes, mas todas podendo convergir em qualquer build.
- Narrativa filosófica, ambígua:
  - Várias eras/civilizações, revisões de memória e “verdade”.
  - Decisões do jogador moldam finais diferentes, nenhum explicitamente “certo”.

---

## 2. Lore e Estrutura de História

### 2.1. Tema Central

- Perguntas principais:
  - “O que é um mundo sem memória?”
  - “É melhor manter uma ordem estável baseada em meias-verdades, ou libertar toda a verdade mesmo que isso destrua o mundo?”
- Os **Ecos** são fragmentos de memória/vida, usados por civilizações diferentes para:
  - Poder bruto, controle mental, apagamento de traumas, reescrita de história.

### 2.2. Eras do Mundo

1. **Era dos Colossos**
   - Gigantes (tipo colossos/dragões/homens fera) viviam em relativa harmonia com os Ecos.
   - Construíram as profundezas e o **Abismo**, onde ecos brutos se acumulavam.
   - Tentaram criar um **Eco Perfeito** (ser que concentraria todos os Ecos do mundo).
   - O experimento enlouquece, leva ao colapso da civilização.

2. **Era dos Oráculos**
   - Civilização erudita que estuda Ecos cientificamente.
   - Descobre como **extrair, editar e implantar memórias** em pessoas.
   - Constrói cidades-criptas subterrâneas (Cavernas de Cristal, Cidade Afundada).
   - Promovem “paz” apagando memórias de guerras, mas criam indivíduos sem identidade.
   - Contestação interna: manipular memórias é escravizar mentes.

3. **Era do Conclave de Luz (Conclave da Lótus Branca)**
   - Ordem religiosa conclui que memórias são perigosas.
   - Cria a **Grande Chama Branca**, artefato que queima ecos “impuros” e reescreve a história.
   - Sela o Abismo e apaga Colossos/Oráculos da narrativa oficial.
   - População vive sob narrativa controlada e ignorância “protetora”.

4. **Era do Estilhaçamento**
   - Facção interna do Conclave tenta usar a Chama para reescrever o mundo perfeito.
   - Ritual falha, Chama Branca se fragmenta em **seis grandes Fragmentos**, cada um distorcendo uma região.
   - Guerra civil, ruínas, surgimento de monstros híbridos.
   - Nasce o fenômeno dos **Eco-Vagantes** (almas fragmentadas que retornam do Abismo).

5. **Presente (tempo de jogo)**
   - Mundo em ruínas, facções remanescentes disputam o controle dos Fragmentos.
   - Jogador desperta como Eco-Vagante quase vazio, capaz de absorver memórias de todas as eras.
   - Suas escolhas definem como (e se) o mundo será reconstruído.

### 2.3. Facções Principais

1. **Conclave da Lótus Branca (Luz)**
   - Objetivo: restaurar a Chama Branca, apagar memórias “perigosas” e reestabelecer ordem estável.
   - Filosofia: “memórias não curadas são veneno; melhor um mundo estável com meias-verdades do que caos total”.
   - NPCs:
     - **Irmã Liriel** – curandeira austera; vende ritos (magias de fé), empurra o jogador para estabilidade.
     - **Guardião Vorath** – cavaleiro fanático; vende armas pesadas, quer eliminar influências do Abismo.

2. **Oráculos de Profundália (Oráculos)**
   - Objetivo: controlar os Ecos para editar/remodelar o mundo e as pessoas em nome de um “bem maior”.
   - Filosofia: “ninguém deve ser prisioneiro do próprio passado; memórias podem e devem ser editadas”.
   - NPCs:
     - **Sábia Elowen** – estudiosa enigmática, vende magias arcanas; recebe pergaminhos para desbloquear novas magias.
     - **Tecelão Kael** – inventor, trabalha com itens híbridos, pede ecos “corrompidos” para criar artefatos.

3. **Voz do Vazio (Abismo / Colossos)**
   - Objetivo: libertar todos os Ecos, sem controle central.
   - Filosofia: “tudo deve ser lembrado, mesmo que doa; liberdade exige carregar todo o peso do passado”.
   - NPCs:
     - **Eco-Sussurrante** – entidade sem forma; aparece em pontos profundos, oferecendo quests para libertar memórias seladas.
     - **Titã Remanescente** – último colosso ferido, encontrado no fim; dá visão da Era dos Colossos e buffs STR.

### 2.4. Finais

✅ Revisado pelo dev em 17/12 (detalhe e cuidados em `docs/01_game_design/roteiro_subtexto.md`, seção 5.1).
O final não depende de uma escolha só: o jogo soma, sem mostrar, os **laços** (arcos de personagem fechados,
ajudas dadas) e os **esquecimentos** (usos do Rito do Alívio, arcos abandonados). A escolha com os Fragmentos diz
**o que** o Vagante faz; os laços dizem **como** termina. Finais **ruins** vêm de esquecer e de carregar tudo
sozinho; finais **bons**, de seguir em frente apesar das tragédias (inclusive com o Vagante). Nenhum final mostra
o fim como alívio ou paz; cada final ruim deixa uma fresta.

1. **Chama Restaurada** (ruim)
   - O Vagante entrega os fragmentos ao Conclave; a Chama Branca volta.
   - Mundo estável e sem cor; eras inteiras apagadas.
   - Os amigos passam pelo Vagante sem reconhecê-lo.

2. **Reescrita** (ruim)
   - Aliança com os Oráculos: os fragmentos reescrevem passado e identidades.
   - Tragédias evitadas, mas o mundo fica artificial; o Vagante vira "editor" da realidade.
   - O Cálamo desenha um mapa sem nenhuma marca da Lira e não sabe por que a mão para.

3. **Eco Silencioso** (ruim; antes "secreto")
   - O Vagante absorve os fragmentos em si, sozinho, sem usá-los.
   - Fica imóvel e vira pedra, como os Colossos; um novo Vagante acorda e caminha sobre ele. O ciclo se repete.

4. **Abismo Desencadeado** (bom com laços, ruim sem)
   - Os fragmentos se dissolvem no Abismo: todos lembram de tudo.
   - Sem laços: o barulho de tudo lembrado é insuportável e o Vagante fica parado no meio dele.
   - Com laços: as pessoas se seguram umas nas outras e seguem, o Vagante entre elas.

5. **O Eco que Respondeu** (bom; novo)
   - Pede muitos laços e nenhum (ou quase nenhum) Rito do Alívio.
   - O Vagante divide os fragmentos: cada um que ele ajudou carrega uma parte.
   - Há perda (a Lira não volta; o Vagante pode perder forma, voz ou memória), mas o mundo segue e ele também.

Depois de qualquer final: a mensagem discreta de apoio (créditos, CVV).

---

## 3. Mundo, Biomas e Rotas

### 3.1. Estrutura Geral

- Mapa com **7 biomas principais** interconectados via **Santuário das Almas** (hub).
- Rotas:
  - Rota segura (linha geral recomendada).
  - Rotas alternativas e “loucuras” que permitem entrar em áreas difíceis cedo (estilo Catacumbas/New Londo).
- Gating:
  - **Soft gates**: dificuldade alta, inimigos fortes, terreno hostil.
  - **Hard gates de habilidade**: pulo duplo, wall cling, ground pound, air dash.
  - **Hard gates de história**: barreiras de eco/luz destravadas com o **Cálice dos Ecos Fraturados** + fragmentos.

### 3.2. Biomas

1. **Ruínas Cinzentas**  
   - Era: Colossos.  
   - Função: tutorial + introdução ao Eco.  
   - Visual: pedra colossal rachada, estátuas quebradas, ecos flutuando.  
   - Chefe: **Guardião das Sombras** (tutorial).  
   - Habilidade: **Dash horizontal** (recompensa do chefe: a fase e a luta são feitas sem ele — decisão de 15/12).  
   - Primeira visão: falha do Eco Perfeito e colapso dos Colossos (sala 9, ao entrar depois do chefe).  
   - Começo do jogo: intro de imagens ("O que o Abismo lembra") e despertar na sala 0, Leito de Cinzas (roteiro em `roteiro_cutscenes.md`).  
   - Conecta ao Santuário das Almas.

2. **Pântano da Podridão**  
   - Era: Oráculos (ruínas acadêmicas tomadas por fungos tóxicos).  
   - Rota segura a partir do Santuário.  
   - Inimigos: fungos venenosos, sapos saltadores, ex-alunos enlouquecidos.  
   - Chefe: **Rei dos Esporos** (fase 1 ranged venenosa, fase 2 melee).  
   - Habilidade: **Pulo Duplo**.  
   - Visão: Oráculos usando edição de memórias para “apagar” guerras, criando indivíduos sem passado.

3. **Cavernas de Cristal**  
   - Era: Oráculos (laboratórios e criptas cristalinas).  
   - Acessos:
     - Rota a partir do Pântano (2) após Pulo Duplo, ou rota alternativa técnica a partir do Santuário com gate leve.  
   - Inimigos: golemas de cristal, fantasmas, cristais que refletem projéteis.  
   - Chefe: **Cristal Vivo** (usa reflexo de ataques, quebra cristais na arena).  
   - Habilidade: **Wall Cling / Wall Slide**.  
   - Visão: degeneração dos Oráculos diante do peso das memórias reprimidas.

4. **Fortaleza da Lótus**  
   - Era: Conclave da Lótus Branca.  
   - Visual: castelo branco-dourado, bandeiras com símbolo de lótus, templos.  
   - Acessos:
     - Mais alta, exigindo Pulo Duplo ou outra habilidade de movimento a partir do Santuário.  
   - Inimigos: cavaleiros de lótus, clérigos, golems de luz.  
   - Chefe: **Senhor da Lótus** (cavaleiro com escudo flamejante).  
   - Recompensa:
     - **Cálice dos Ecos Fraturados** (equivalente ao Lordvessel: quebra grandes barreiras de eco/luz).  
   - Visão: Conclave usando Chama Branca para apagar história, selar Abismo.

5. **Cidade Afundada dos Oráculos**  
   - Era: Oráculos misturados com influência do Abismo.  
   - Função: bioma conector, “New Londo” do jogo.  
   - Acesso:
     - Elevador no Santuário (ativado por item simples do tutorial).  
     - Soft gate: inimigos fortes, estrutura vertical, risco de queda em água mortal.  
   - Liga vários biomas:
     - Pântano (2), Cavernas (3), Fortaleza (4), Abismo Ígneo (6).  
   - Recompensas cedo:
     - Armas/magias fortes para builds INT/FTH/híbridas.

6. **Abismo Ígneo**  
   - Era: Estilhaçamento (mistura de ruínas de todas as eras, lava e void).  
   - Acessos:
     - Bloqueado por grande barreira de eco/luz → só entra com Cálice dos Ecos Fraturados.  
     - Entradas secundárias via Cidade Afundada/Cavernas.  
   - Inimigos: elites híbridos, elementais de fogo/void.  
   - Chefe: **Titã das Chamas**.  
   - Habilidades:
     - **Ground Pound** (quebra pisos) e/ou **Air Dash** (mobilidade máxima).  
   - Visão: ritual falho que estilhaçou a Chama Branca.

7. **Núcleo do Vazio**  
   - Era: síntese de todas.  
   - Acesso final:
     - Exige Cálice, certa quantidade de Fragmentos da Chama, e combinação de habilidades de movimento (pulo duplo + air dash).  
   - Inimigos: sombras das facções, ecos das versões alternativas do jogador.  
   - Chefe final: **Eco Primordial**, adaptando moveset à build do jogador.  
   - Visão final: ciclo completo, sugerindo futuros ciclos.

### 3.3. Santuário das Almas (Hub)

- Centro:
  - A **Âncora de Eco** principal do jogo (ver 7.5). Subir de nível e trocar a build funcionam em qualquer Âncora; o Santuário concentra NPCs, comércio e serviços.
  - NPCs principais: Liriel, Elowen; outros aparecem conforme progresso.
- Saídas:
  - Para Pântano (2): rota segura, sem gate duro.
  - Para Cidade Afundada (5): elevador com item simples + soft gate de dificuldade.
  - Para Cavernas (3): fenda com gate leve (Dash ou chave).
  - Para Fortaleza (4): caminho visível, hard gate de pulo futuro.
  - Para Abismo Ígneo (6): grande barreira de eco/luz, hard gate de história (Cálice).

---

## 4. Personagem, Atributos e Classes

### 4.1. Atributos

> **Atualização 21/12:** o Vigor passa a render menos depois de 20; a vida cresce também com Estilhaços de Casca
> (`diretrizes_hollow_knight.md`, seção 9).

- **VIG** – Vida.
- **STA** – Stamina.
- **STR** – Força física.
- **DEX** – Destreza.
- **INT** – Magia arcana (conhecimento dos Ecos).
- **FTH** – Fé/ligação espiritual com o Vazio.

Fórmulas iniciais:

- HP máximo: `HP = 100 + 20×min(VIG,20) + 10×clamp(VIG−20,0,15) + 4×max(VIG−35,0) + 40×(cascas completas; 4 Estilhaços de Casca = 1)`
- Stamina máxima: `STA_MAX = 50 + STA * 10`
- Mana máxima: `MANA_MAX = 20 + (INT + FTH) * 4` (a mana é só para magia e só enche ao descansar ou renascer; o Eco é outro recurso, ver seção 7). O Vagante Cinzento começa com 96: quatro Dardos de Eco. Cada ponto de INT ou FTH dá +4.

(Dados para protótipo, ajustáveis por playtest.)

### 4.2. Classes Iniciais

Todas começam no nível 1, com 10 em cada atributo de base + redistribuição de 10 pontos.

1. **Vagante Cinzento** (melee equilibrado)
   - Lore: eco de guerreiro sem causa, perdido nas Ruínas Cinzentas.
   - Atributos: VIG 12, STA 11, STR 12, DEX 11, INT 10, FTH 9.
   - Equipamento:
     - Espada Longa Cinzenta.
     - Escudo Quebrado.
     - Armadura de Couro Rígido.
   - Função: classe “universal”, boa para iniciantes.

2. **Martelo do Colosso** (STR puro)
   - Lore: fragmento de soldado da Era dos Colossos.
   - Atributos: VIG 13, STA 12, STR 14, DEX 8, INT 8, FTH 9.
   - Equipamento:
     - Martelo de Eco Antigo.
     - Armadura Pesada Trincada.
   - Função: cavaleiro pesado, ritmo lento, alto dano.

3. **Lâmina Profanada** (DEX/INT híbrido)
   - Lore: agente dos Oráculos que “podava” memórias com lâminas encantadas.
   - Atributos: VIG 10, STA 11, STR 9, DEX 13, INT 13, FTH 8.
   - Equipamento:
     - Adaga Arcana de Profundália.
     - Grimório Rachado.
     - Manto dos Oráculos.
   - Função: spellblade rápido, híbrido melee + magia.

4. **Portador da Lótus** (STR/FTH paladino)
   - Lore: cavaleiro devoto do Conclave.
   - Atributos: VIG 12, STA 10, STR 13, DEX 9, INT 8, FTH 13.
   - Equipamento:
     - Espada Larga da Lótus.
     - Talismã de Lótus (cura/buff).
     - Cota Branca Gasta.
   - Função: paladino, meio tank com cura e buffs.

5. **Teurgo do Abismo** (INT/FTH caster)
   - Lore: místico que ouve a Voz do Vazio.
   - Atributos: VIG 9, STA 9, STR 8, DEX 9, INT 14, FTH 14.
   - Equipamento:
     - Cajado do Eco Vazio.
     - Túnica Espectral.
   - Função: mago glass cannon.

6. **Degradado** (all 10, “wretch”)
   - Lore: eco sem rosto, nu, jogado no Abismo.
   - Atributos: tudo 10.
   - Equipamento:
     - Clava Quebrada, sem armadura.
   - Função: início mais difícil, máxima liberdade de build.

---

## 5. Armas, Escalonamento e Armaduras

### 5.1. Armas Iniciais

1. **Espada Longa Cinzenta**
   - Tipo: espada média.
   - Dano base físico: 40.
   - Scaling:
     - STR: C (0.6)
     - DEX: C (0.6)
   - Peso: 5.
   - Custo stamina (leve/pesado): 12 / 20.
   - Função: referência de balance.

2. **Martelo de Eco Antigo**
   - Tipo: arma pesada.
   - Dano base físico: 70.
   - Scaling:
     - STR: B (0.9)
     - DEX: E (0.2)
   - Peso: 9.
   - Custo stamina: 20 / 35.
   - Extra: quebra paredes rachadas específicas.

3. **Adaga Arcana de Profundália**
   - Tipo: arma leve híbrida.
   - Dano base físico: 25.
   - Dano base mágico: 15.
   - Scaling:
     - DEX: B (0.9)
     - INT: C (0.6)
   - Peso: 2.
   - Custo stamina: 8 / 14.

4. **Cajado do Eco Vazio**
   - Tipo: catalisador.
   - Dano físico: 10 (irrelevante).
   - Scaling mágico:
     - INT: B (0.9)
     - FTH: B (0.9)
   - Peso: 3.
   - Custo stamina por cast: 8.

(Armas futuras seguirão mesma lógica de dano base + scaling por atributo.)

> **Revisão 14/12** (`combate_v2.md`): as armas corpo a corpo do jogo passam a ser **Espada Longa
> Cinzenta** (equilibrada, desde o início), **Machado do Carrasco** (no lugar do Martelo: lento,
> muito dano de postura) e **Lâminas Gêmeas** (no lugar da Adaga: rápidas, combo longo, pouca
> postura). Troca só na Âncora. Machado e lâminas entram mais adiante no jogo.

### 5.2. Armaduras (conceito)

- Categorias:
  - Leve: baixa defesa, maior velocidade, roll mais longo.
  - Média: balanço entre defesa e mobilidade.
  - Pesada: alta defesa, roll curto, pode afetar altura do pulo e custo de stamina.

---

## 6. Magia e Catalisadores

### 6.1. Escolas de Magia

1. **Arcana (INT)**
   - Projéteis, lasers, controle de espaço.
   - Escala principalmente com INT.

2. **Ritos (FTH)**
   - Cura, buffs, dano sagrado/relâmpago.
   - Escala principalmente com FTH.

3. **Chamas do Abismo (INT + FTH)**
   - Fogo, void, magias de risco (consomem HP ou têm efeitos colaterais).
   - Escala com INT e FTH juntos.

### 6.2. Aquisição de Magias

- Professores:
  - **Elowen** – ensina Arcana, desbloqueia novas magias com pergaminhos de estudo.
  - **Clérigo do Conclave (Liriel ou outro)** – ensina Ritos.
  - **NPC do Vazio** – ensina Chamas do Abismo.
- Pergaminhos:
  - Espalhados pelos biomas (torres Oráculos, templos Conclave, áreas do Abismo).
  - Entregar pergaminho a professor adiciona novas magias ao seu inventário de ensino.
  - Potencial para variações dependendo de quem recebe o pergaminho (mesmo feitiço, flavor/custos diferentes).

### 6.3. Magias Básicas (Números Iniciais)

1. **Dardo de Eco** (Arcana)
   - Req: INT ≥ 10.
   - Custo de mana: 24.
   - Custo Stamina: 8.
   - Dano base: 35 + INT * 0.7.
   - Projétil rápido, alcance curto (280 px, ~9 tiles): no fim se desfaz.

2. **Lança Cristalina** (Arcana)
   - Req: INT ≥ 14.
   - Custo de mana: 48.
   - Custo Stamina: 12.
   - Dano base: 70 + INT * 0.9.
   - Projétil mais lento, perfura inimigos, alcance 360 px.

3. **Luz Reconfortante** (Ritos)
   - Req: FTH ≥ 12.
   - Custo de mana: 15 (a rever no mesmo equilíbrio das outras).
   - Custo Stamina: 5.
   - Cura: 60 HP em 6 segundos (10/s).

4. **Lâmina Sagrada** (Ritos)
   - Req: FTH ≥ 12.
   - Custo Eco: 18.
   - Custo Stamina: 8.
   - Efeito: +20% dano da arma por 20 s.

(Depois: adicionar Chamas do Abismo como próxima iteração.)

---

## 7. Sistema de Eco (Morte e Progressão)

### 7.1. Morte

> **Atualização 21/12:** a Sombra do Eco passa a **lutar** e, enquanto existe, a mana máxima cai 1/3. Regras em
> `diretrizes_hollow_knight.md`, seção 6 (valem sobre o texto abaixo).

- Ao morrer:
  - Jogador deixa um **Eco da Alma** no local.
  - Eco contém:
    - 100% da experiência não gasta.
    - Parte dos recursos (ouro, materiais).
- Enquanto o Eco não for recuperado:
  - Pequena penalidade (ex.: -10% em HP máximo ou dano causado).
- Se morrer novamente antes de recuperar:
  - Perde 20–30% do valor acumulado naquele Eco (valor ajustável/dificuldade).
  - Novo Eco substitui o anterior.

### 7.2. Recuperação do Eco

Duas opções (decidir na implementação):

1. Eco “estático”:
   - Orbe no chão; interagir recupera tudo e remove penalidade.

2. Eco inimigo (estilo Hollow Knight):
   - Eco vira sombra do jogador com moveset limitado.
   - Ao derrotar, recupera 100% da experiência + remove penalidade.

### 7.3. Integração com Exploração

- Ecos podem ficar em lugares arriscados, incentivando o jogador a aprender rotas seguras.
- Inimigos especiais podem “devorar” ecos se o jogador demorar muito, reduzindo valor.
- NPCs/facções podem oferecer:
  - Apagar Eco por uma taxa (descartar penalidade sem recuperar recursos).
  - Transformar Ecos em itens especiais.

---

### 7.4. Cura: Âmbar dos Colossos

> **Atualização 21/12:** cura híbrida: cada lasca cura 30% da vida em 0,9 s e golpes acertados recarregam lascas gastas.
> Regras em `diretrizes_hollow_knight.md`, seção 5 (valem sobre o texto abaixo).

- **Conceito:** os Colossos choravam uma seiva que endurecia em âmbar e guardava memórias da era de harmonia com os Ecos. O Eco-Vagante esmaga uma **Lasca de Âmbar** contra a runa do peito e absorve essa memória: as rachaduras do corpo se fecham.
- **Lascas de Âmbar** (cargas de cura): começam em 3; cada uma cura 30% da vida máxima depois de 0,9 s exposto (dano interrompe e a lasca se perde). Recarregam todas ao descansar numa Âncora de Eco e, lutando, uma de cada vez: o dano causado a inimigos enche a próxima (15 golpes leves de espada = 1 lasca; magia conta metade). Detalhes: `diretrizes_hollow_knight.md`, seção 5.
- **Veio de Âmbar** (upgrade, raro: um por nível): encontrado em restos de colossos; dá um **Âmbar de Colosso** (fica na bolsa, coletado uma vez só). Só ao **queimá-lo numa Âncora de Eco** (opção do menu da Âncora) ele vira +1 lasca para sempre: a memória do colosso é oferecida à chama.
- Cor da cura: **âmbar quente**, distinta do teal (Eco), do azul (mana) e do vermelho (vida).
- Arte: `docs/05_ai_handoffs/arquivo/prompts_arte_ambar.md`.
- **Eco Residual:** ao levar dano, a parte perdida fica como rastro claro na barra de vida por **2 s** (cada novo dano reinicia); cada golpe de espada nesse tempo recupera **25% do dano causado**, até o rastro acabar. Incentiva contra-atacar em vez de fugir. A magia não recupera.

---

### 7.5. Âncoras de Eco (descanso)

- **Conceito:** pontos onde o Eco-Vagante consegue "se ancorar" no Abismo sem se dissolver. Linha mista Souls + Hollow Knight: descansar restaura e reinicia o mundo; o menu da Âncora é o único lugar para crescer e mudar a build.
- **Ritual:** o Eco-Vagante se ajoelha diante da Âncora (fica protegido enquanto ajoelhado). Na primeira vez a Âncora **desperta** (a luz se junta, a chama nasce, letreiro "Âncora de Eco desperta"); nas outras a chama pulsa. Depois o menu surge; ao sair, ele se levanta.
- **Descansar (E):** vida, stamina, mana e Lascas de Âmbar cheias; vira o ponto de renascimento; os inimigos da fase voltam; o jogo salva. O Eco carregado não muda.
- **Menu da Âncora** (o jogo pausa):
  1. **Subir de nível** — gasta Eco. Cada nível dá +1 em um atributo (VIG, STA, STR, DEX, INT, FTH). Escolhe-se vários pontos de uma vez e só ao confirmar o Eco é gasto; a tela mostra o efeito na vida, stamina, mana e dano.
     - Custo ("curva Souls"): `custo(nível) = 80 × 1,1^(nível − 2)` (arredondado). Nível 2: 80 · 3: 88 · 5: 106 · 10: 171 · 20: 444. Atributo máximo: 99. Valores para protótipo, ajustáveis por playtest.
  2. **Queimar âmbar** (só com Âmbar de Colosso na bolsa) — oferece o âmbar à chama: +1 Lasca de Âmbar máxima.
  3. **Memórias** — organizar a build. Tudo que define a build só troca numa Âncora: magias preparadas, relíquias em uso e, no futuro, armas.
     - **Espaços de memória:** cada magia/relíquia ocupa de 1 a 3 espaços (como os amuletos de Hollow Knight).
     - **Capacidade:** `3 + 1 a cada 4 pontos de INT+FTH acima de 19 (o inicial) + Fragmentos de Memória`. Ex.: INT+FTH 23 → 4, 27 → 5.
     - Magias têm requisito de atributo para equipar (Dardo INT 10, Lança INT 14).
     - Em combate, todas as magias equipadas ficam numa roda: **R** troca a magia ativa (a HUD mostra o nome).
     - **Memórias perdidas** ficam no mundo como redemoinhos de luz; ao tocar, o Eco-Vagante aprende (não equipa). **Fragmento de Memória:** +1 espaço, para sempre.
     - Conteúdo atual:

       | Memória | Tipo | Espaços | Efeito |
       |---|---|---|---|
       | Dardo de Eco | Magia (Arcana) | 1 | 35 + INT×0,7, um alvo, alcance curto; mana 24 (começa equipada) |
       | Lança Cristalina | Magia (Arcana) | 2 | 70 + INT×0,9, lenta, atravessa inimigos; mana 48, INT 14 |
       | Olhar Faminto | Relíquia | 1 | +25% Eco dos inimigos |
       | Fôlego do Colosso | Relíquia | 2 | stamina recupera 40% mais rápido |
       | Coração de Âmbar | Relíquia | 2 | Lascas de Âmbar curam 40% mais |
  3. **Levantar** — fecha o menu.

---

## 8. Habilidades de Movimento e Gating

### 8.1. Habilidades

1. Dash Horizontal
2. Pulo Duplo
3. Wall Cling / Wall Slide
4. Ground Pound
5. Air Dash (late game)

Golpes direcionais: além do golpe de lado, há golpe para cima e golpe para baixo no ar; o golpe
para baixo que acerta algo faz o Vagante quicar (pogo, desde o início).
Ground Pound: no ar, **S + K** (botão de magia/habilidade para baixo); despenca, atordoa em volta,
quebra piso selado e afunda placas; custa stamina. Antes de ganhar, S + K conjura a magia.
Decisões de combate (golpe pesado em L desde o início, postura, três armas, Técnicas carregadas,
espinhos que não matam): `combate_v2.md`, seção 6.

### 8.2. Gating

- Soft gates:
  - Inimigos fortes, plataformas difíceis, layout que “desencoraja” early entry mas não impede.
- Hard gates:
  - Layouts impossíveis sem habilidades (abismos grandes, paredes lisas, pisos quebráveis).
  - Barreiras de eco/luz ligadas ao **Cálice dos Ecos Fraturados**.

---

## 9. Fluxo Macro do Jogo (Rota Sugerida)

1. Ruínas Cinzentas → Santuário das Almas.
2. Pântano da Podridão (rota segura) → ganha Pulo Duplo.
3. Cavernas de Cristal **ou** Fortaleza da Lótus (ordem flexível).
4. Cidade Afundada pode ser explorada cedo ou mid game (rota difícil/atalhos).
5. Chefe da Fortaleza concede Cálice → libera Abismo Ígneo.
6. Abismo Ígneo → novas habilidades → acesso ao Núcleo do Vazio.
7. Núcleo do Vazio → chefe final + finais conforme decisões (facções, uso de fragmentos).

---

## 10. Próximos Passos de Desenvolvimento

1. Prototipagem em Godot:
   - Criar cena `Player` com:
     - Atributos + barras de HP/Stamina/Eco.
     - Ataque leve com Espada Longa.
     - Roll/dash com custo de stamina.
     - Magia simples (Dardo de Eco).
2. Prototipar inimigo básico:
   - HP, dano, hitbox, knockback.
3. Testar parâmetros:
   - Velocidade, i-frames, consumo de stamina, dano médio por acerto.
