# Prompts dos chats em paralelo (17/12)

Cole cada bloco num chat novo de código (uma sessão nova do Claude Code no mesmo repositório, na `master`).
As regras de quem mexe em quê ficam em `docs/05_ai_handoffs/trabalho_paralelo.md` (os prompts mandam ler).

---

## Chat B — Vila Cerrada (`feat/vila`)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls. Lore e jogabilidade estão fechadas:
agora é construir as peças já decididas, não redesenhar. Dois outros chats trabalham ao mesmo tempo:
A (feat/santuario-polish: o Santuário e os NPCs Liriel, Elowen e Cálamo) e C (feat/cavernas: as Cavernas de
Cristal e as Lâminas Gêmeas).

Antes de tudo, leia: CLAUDE.md, README.md, docs/05_ai_handoffs/trabalho_paralelo.md (OBRIGATÓRIO: donos dos
arquivos, o contrato da porta com o Santuário e o checklist de merge), docs/04_production/backlog.md,
docs/02_technical/tech_design.md, docs/01_game_design/mapa_mundo.md (Vila Cerrada), docs/01_game_design/inimigos_vila.md,
docs/01_game_design/planejamento_futuro.md (seções 2 e 3: ritmos dos inimigos e as duas armas novas),
docs/01_game_design/combate_v2.md (seção 3), docs/01_game_design/layout_santuario.md (como exemplo de documento
de layout e das medidas), docs/03_art_animation/art_bible.md e docs/guia_de_escrita.md.
Depois me resuma em poucas linhas o que entendeu da Vila e do sistema de armas.

# Branch
Crie e use `feat/vila`, saindo da master atualizada. Push só nela.

# Escopo: pode tocar
- scenes/world/vila/**, tools/levels/build_vila.gd + tools/levels/vila/** (mapas ASCII, como os do Santuário),
  docs/01_game_design/layout_vila.md, assets/sprites/world/vila/**, assets/tilesets/vila/**, scripts/world/vila_*.gd
- inimigos da Vila: scenes/enemy/vila_*, scripts/enemy/vila_*, assets/sprites/enemy/vila_* (e o Carrasco)
- sistema de armas: scripts/player/**, scripts/systems/combat_calculator.gd, scripts/systems/weapon_data.gd (novo),
  data/weapons/** (novo), o menu da Âncora (scripts/ui/rest_menu.gd, memory_panel.gd), a arma no inventário
  (scripts/ui/inventory_*.gd)
- o Machado: scenes/world/weapon_stone.tscn + scripts/world/weapon_stone.gd (novos); falas data/dialog/vila_*
- tests/ novos

# Escopo: NÃO pode tocar
- o Santuário inteiro e os NPCs dele (scenes/world/santuario/**, build_santuario.gd, scenes/npc/**, scripts/npc/**,
  data/talks/**, falas liriel_/elowen_/calamo_), o Rito do Alívio, checkpoint.tscn/.gd (chat A)
- scenes/world/cavernas/** e tudo das Cavernas (chat C)
- as salas das Ruínas (já definidas)

# Regras anti-conflito
- Compartilhados (tabela do trabalho_paralelo.md): mudança mínima, só nos trechos permitidos, avisada no commit
  e no resumo. game_manager.gd: só _player_data / _apply_player_data (a arma no save). enemy_base.gd: só
  acrescentar (você é o único que mexe nele nesta rodada). item_catalog.gd: seu id numa linha NOVA no fim de
  ORDER. audio_manager.gd e level_builder.gd: só acrescentar.
- A porta com o Santuário segue o contrato do trabalho_paralelo.md (vila_01_<nome>.tscn, porta à direita para
  santuario_05_torre.tscn, entrada porta_esq). Não abra a passagem do lado do Santuário: isso é do chat A.
- project.godot e autoloads: não mexa. Se for estritamente necessário, me pergunte antes.
- CHANGELOG, backlog e CREDITS.md: escreva só na seção "Vila Cerrada (feat/vila)", que já existe. Não edite
  scripts/ui/credits_data.gd.
- Não edite .uid nem .import à mão.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.

# Tarefa 1 — Layout da Vila (para eu aprovar ANTES de construir)
docs/01_game_design/layout_vila.md, no mesmo formato do layout_santuario.md: o que a área é, ordem em que o
jogador vê as coisas, tabela de tamanhos, inimigos (inimigos_vila.md), regras de design conferidas, medidas e
cada sala com mapa ASCII. O que já está decidido (mapa_mundo.md, planejamento_futuro.md): 5 salas; a vila que
"fecha as portas quando os Vagantes passam"; moradores vivos e com medo (o jogador não luta com eles); pouca luta;
o mini-chefe Carrasco no Porão do Coletor (sala V4) dá a **chave do elevador** (liga o elevador parado da Fenda
Leste do Santuário); a **Ponte Partida** para o Vale aparece logo, inalcançável (Investida). Pare e me mostre o
layout; só construa depois do meu ok.

# Tarefa 2 — As salas e os inimigos
- Gerador tools/levels/build_vila.gd (estende level_builder.gd, lê os .txt), cenas em scenes/world/vila/.
- Vagante Partido e Lanterneiro Oco (inimigos_vila.md), com os ritmos do planejamento 2.4 no EnemyBase.
- O Carrasco (mini-chefe, inimigos_vila.md): arena, fases, barra de chefe, música, misericórdia.
- Arte: o dev gera as imagens. Use placeholders legíveis e escreva os prompts em inglês (paleta da art_bible,
  fundo liso) em docs/05_ai_handoffs/prompts_arte_vila.md.
- Teste de rota (como tests/santuario_route_check.gd) do Santuário até a chave do elevador.

# Tarefa 3 — Sistema de armas (sem mudar o jogo)
Conforme planejamento_futuro.md 3.6 e 3.7 passo 1:
- WeaponData (Resource, data/weapons/*.tres) com os números da tabela 3.1 e o nome das animações. A Espada Longa
  Cinzenta vira o primeiro WeaponData; PlayerCombat lê a arma equipada em vez de números fixos. Com a espada, o
  jogo fica IDÊNTICO (rode os testes de combate antes e depois). Dano sempre pelo CombatCalculator.
- A arma vai no save (saves antigos: espada). Troca SÓ na Âncora (o menu ganha "Arma"), como as memórias.
  Lore: o eco "aprende a forma" da arma; as três têm o mesmo brilho teal.
- tests/weapon_check.gd. Este sistema também será usado pelo chat C (as Lâminas): deixe-o pronto para receber
  outra arma só com um .tres novo, e descreva isso no tech_design.

# Tarefa 4 — O Machado (decisão do dev, 17/12)
- Onde: Porão do Coletor (V4). Vencido o Carrasco, atrás dele está o machado de um herói lendário, cravado numa
  pedra. ANTES de escrever o lore, ME PERGUNTE: o nome do herói, a relação dele com o Carrasco e se a arma continua
  "Machado do Carrasco" (proponha 2 ou 3 opções curtas no tom do guia_de_escrita.md).
- Cena (scenes/world/weapon_stone.tscn): a pedra com o machado. Sem o Carrasco vencido, só "Olhar". Depois,
  "Puxar" (WorldPrompt / ActionPrompt, nunca a letra escrita à mão): cerimônia (ItemGetSequence, tremor pela
  GameFeel, som), tela de "nova arma" (no estilo da AbilityGetScreen) dizendo que a troca é na Âncora. Marca na
  história e no save; a pedra fica vazia ao voltar.
- Item: ItemData do machado (descrição: o que faz e onde se troca; lore separado). Combate: tabela 3.1 e ações
  da 3.2 (combo de 2, pesado que afunda no chão, parry mais lento e forte, pogo alto e lento, armadura no
  preparo, quebra parede rachada em 1 golpe). Arte pelo caminho B (3.4): placeholder + prompts em
  docs/05_ai_handoffs/prompts_arte_machado.md.

# Assets
Só gratuitos com licença comercial (CC0, CC-BY...), de preferência OpenGameArt, itch.io ou Kenney. ANTES de
baixar, me liste o que pretende usar e por quê, e espere o meu ok. Original em assets/source/terceiros/,
registro em CREDITS.md (autor, link, licença, onde está no jogo). Arte pintada combina mais com efeitos feitos no
código (shader, partículas, luz) do que com pixel art de fora.

# Commits
Conventional Commits, pequenos e em português, ex.: "docs(vila): layout das 5 salas", "feat(vila): sala V1",
"feat(inimigos): Vagante Partido", "refactor(player): combate lê a arma equipada". Não faça commit de código que
não abre no Godot.

# Critérios de aceite
- Layout aprovado por mim antes das salas. As 5 salas abrem, ligadas entre si; da sala 1 dá para voltar ao
  Santuário (a porta do lado de lá eu ligo depois do merge).
- Nada flutua, quem cai sempre volta, regras do layout conferidas (como no layout_santuario.md).
- Carrasco vencível; a chave do elevador vai no save. Teste de rota passa.
- Com a espada, o combate está idêntico ao da master. Na Âncora troca-se espada <-> machado; fora dela não.
- tests/weapon_check.gd e os testes novos passam; a bateria inteira passa antes do merge (você mexeu no player).
- Docs: tech_design, backlog e CHANGELOG na sua seção.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos), os testes rodados com o resultado,
os arquivos compartilhados que tocou e como testar no Godot (cena, teclas, o que deve acontecer). Dúvida de lore
ou estilo: pergunte, não suponha.
```

---

## Chat C — Cavernas de Cristal (`feat/cavernas`)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls. Lore e jogabilidade estão fechadas:
agora é construir as peças já decididas, não redesenhar. Dois outros chats trabalham ao mesmo tempo:
A (feat/santuario-polish: o Santuário e os NPCs Liriel, Elowen e Cálamo) e B (feat/vila: a Vila Cerrada, o
sistema de armas WeaponData e o Machado).

Antes de tudo, leia: CLAUDE.md, README.md, docs/05_ai_handoffs/trabalho_paralelo.md (OBRIGATÓRIO: donos dos
arquivos, o contrato da porta com o Santuário e o checklist de merge), docs/04_production/backlog.md,
docs/02_technical/tech_design.md, docs/01_game_design/mapa_mundo.md (Cavernas de Cristal e a Garra),
docs/01_game_design/planejamento_futuro.md (seções 2 e 3: ritmos dos inimigos e as duas armas novas),
docs/01_game_design/roteiro_subtexto.md (3.6 "Nara" e 3.8 etapa 4 da Elowen), docs/01_game_design/layout_santuario.md
(como exemplo de documento de layout e das medidas), docs/03_art_animation/art_bible.md e docs/guia_de_escrita.md.
Depois me resuma em poucas linhas o que entendeu das Cavernas e das Lâminas Gêmeas.

# Branch
Crie e use `feat/cavernas`, saindo da master atualizada. Push só nela.

# Escopo: pode tocar
- scenes/world/cavernas/**, tools/levels/build_cavernas.gd + tools/levels/cavernas/** (mapas ASCII),
  docs/01_game_design/layout_cavernas.md, docs/01_game_design/inimigos_cavernas.md,
  assets/sprites/world/cavernas/**, assets/tilesets/cavernas/**, scripts/world/cavernas_*.gd
- inimigos das Cavernas: scenes/enemy/cavernas_*, scripts/enemy/cavernas_*, assets/sprites/enemy/cavernas_*
  (e o Lapidário e o Cristal Vivo)
- as Lâminas: scenes/world/twin_blades_tomb.tscn + scripts/world/twin_blades_tomb.gd (novos); falas
  data/dialog/cavernas_*; tests/ novos
- DEPOIS do merge do chat B: data/weapons/laminas_gemeas.tres e o trecho da Garra em scripts/player/

# Escopo: NÃO pode tocar
- o Santuário inteiro e os NPCs dele (scenes/world/santuario/**, build_santuario.gd, scenes/npc/**, scripts/npc/**,
  data/talks/**, falas liriel_/elowen_/calamo_), o Rito do Alívio, checkpoint.tscn/.gd (chat A)
- scenes/world/vila/**, scripts/enemy/enemy_base.gd, o sistema de armas e scripts/player/** antes do merge do B
  (chat B)
- as salas das Ruínas (já definidas)

# Regras anti-conflito
- Compartilhados (tabela do trabalho_paralelo.md): mudança mínima, avisada no commit e no resumo.
  enemy_base.gd é do B nesta rodada: se precisar de algo lá, faça na sua subclasse ou me pergunte.
  item_catalog.gd: seu id numa linha NOVA no fim de ORDER. audio_manager.gd e level_builder.gd: só acrescentar.
- A porta com o Santuário segue o contrato do trabalho_paralelo.md (cavernas_01_<nome>.tscn, porta à esquerda
  para santuario_04_fenda.tscn, entrada porta_dir). Não abra a passagem do lado do Santuário: isso é do chat A.
- project.godot e autoloads: não mexa. Se for estritamente necessário, me pergunte antes.
- CHANGELOG, backlog e CREDITS.md: escreva só na seção "Cavernas de Cristal (feat/cavernas)", que já existe. Não
  edite scripts/ui/credits_data.gd.
- Não edite .uid nem .import à mão.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos (o B entra antes de você).

# Tarefa 1 — Layout e inimigos das Cavernas (para eu aprovar ANTES de construir)
- docs/01_game_design/layout_cavernas.md, no formato do layout_santuario.md (cada sala com mapa ASCII). Decidido
  (mapa_mundo.md): laboratórios dos Oráculos, onde memórias eram cristalizadas e os cristais ainda repetem vozes;
  8 salas; entrada pelo leste do Santuário (depois da Fenda, precisa de Dash); chefe **Cristal Vivo** → **Garra**
  (parede) + Fragmento II; a **Mina dos Lapidários (sala K2)** com o mini-chefe Lapidário; o Poço Cristalino para o
  Arquivo (Garra) e a Descida Fria para a Cidade, só mostrados.
- docs/01_game_design/inimigos_cavernas.md, no formato do inimigos_vila.md: golem de cristal, fantasma, cristal
  que reflete magia, o Lapidário e o Cristal Vivo (ritmo, o que pune, a resposta; regra do dev: um em que o
  parry é a melhor resposta e um em que outra mecânica é melhor).
- Lugares dos arcos já decididos, só marcados no layout: a Elowen diante do cristal que reflete (roteiro 3.8,
  etapa 4) e a Nara (3.6). As falas e as fases deles são do chat A depois: não as escreva.
- Pare e me mostre os dois documentos; só construa depois do meu ok.

# Tarefa 2 — As salas, os inimigos e os chefes
- Gerador tools/levels/build_cavernas.gd (estende level_builder.gd), cenas em scenes/world/cavernas/.
- Inimigos, o Lapidário e o Cristal Vivo, com a habilidade Garra. A Garra mexe no player: faça a parte do chefe,
  da sala e da cerimônia agora, e o movimento da Garra no player só depois do merge do B (git merge master).
- Arte: o dev gera as imagens. Placeholders legíveis e prompts em inglês (paleta da art_bible, teal = eco,
  fundo liso) em docs/05_ai_handoffs/prompts_arte_cavernas.md.
- Teste de rota do Santuário até o Cristal Vivo.

# Tarefa 3 — As Lâminas Gêmeas (decisão do dev, 17/12)
- Onde: Mina dos Lapidários (K2). Vencido o Lapidário (um Oráculo que cortava memórias com duas lâminas), abre-se
  o túmulo de alguém, e as lâminas estão nele. ANTES de escrever o lore, ME PERGUNTE de quem é o túmulo e a
  relação com o Lapidário (proponha 2 ou 3 opções curtas no tom do guia_de_escrita.md).
- Cena (scenes/world/twin_blades_tomb.tscn): o túmulo; lápide legível com "Ler" (como LoreStone); com o Lapidário
  vencido, "Tomar" (WorldPrompt / ActionPrompt): cerimônia (ItemGetSequence, som, luz teal do eco aprendendo a
  forma) e a tela de "nova arma" do chat B (troca só na Âncora). Marca na história e no save; o túmulo fica
  aberto ao voltar.
- Item: ItemData das lâminas (descrição: o que faz e onde se troca; lore separado).
- Combate: DEPENDE do WeaponData do B. Faça agora o túmulo, o item, a lápide e os prompts de arte
  (docs/05_ai_handoffs/prompts_arte_laminas.md). Quando o B estiver na master: git merge master, crie
  data/weapons/laminas_gemeas.tres com a tabela 3.1 e as ações da 3.2 (combo de 5, pesado que avança, parry mais
  rápido, pogo baixo e rápido, cancelar o fim do combo com dash) e ligue a pickup à arma.

# Assets
Só gratuitos com licença comercial (CC0, CC-BY...), de preferência OpenGameArt, itch.io ou Kenney (já usamos
"Particle Pack" do Kenney e "Fire FX" do Mikodrak). ANTES de baixar, me liste o que pretende usar e por quê, e
espere o meu ok. Original em assets/source/terceiros/, registro em CREDITS.md (autor, link, licença, onde está no
jogo). Arte pintada combina mais com efeitos feitos no código (shader, partículas, luz) do que com pixel art de fora.

# Commits
Conventional Commits, pequenos e em português, ex.: "docs(cavernas): layout das 8 salas", "feat(cavernas): sala K2",
"feat(inimigos): golem de cristal", "feat(laminas): túmulo e lápide". Não faça commit de código que não abre no Godot.

# Critérios de aceite
- Layout e inimigos aprovados por mim antes das salas. As salas abrem, ligadas entre si; da primeira dá para voltar
  ao Santuário (a porta do lado de lá eu ligo depois do merge).
- Nada flutua, quem cai sempre volta, regras do layout conferidas.
- Lapidário e Cristal Vivo vencíveis; a Garra funciona e vai no save. Teste de rota passa.
- Depois do merge do B: trocar para as Lâminas na Âncora e jogar com elas (5 golpes, rápidas, pouca postura).
- Testes novos passam; world_map_check passa; a bateria inteira antes do merge (a Garra mexe no player).
- Docs: tech_design, backlog e CHANGELOG na sua seção.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos), os testes rodados com o resultado,
os arquivos compartilhados que tocou e como testar no Godot (cena, teclas, o que deve acontecer). Dúvida de lore
ou estilo: pergunte, não suponha.
```


## Chat B2 — Vila: o arco da Dália e o acabamento (`feat/vila-dalia`, 18/12)

Para abrir depois do merge da Vila na master (18/12). A passagem da Torre do Sino para a Vila já está aberta e o
mapa do mundo já inclui as 5 salas da Vila.

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls. A Vila Cerrada já está na master:
5 salas (scenes/world/vila/), Vagante Partido, Lanterneiro Oco, o Carrasco, o Machado de Ásper e o sistema de
armas. A porta do alto da Torre do Sino (Santuário) já leva à Vila. Agora é FECHAR a Vila: o arco da Dália e o
acabamento. Lore e jogabilidade estão decididas: construa o que foi aprovado, não redesenhe. Em paralelo, outro
chat pode estar nas Cavernas de Cristal (feat/cavernas).

Antes de tudo, leia: CLAUDE.md, docs/05_ai_handoffs/trabalho_paralelo.md (donos dos arquivos, checklist de
merge), docs/04_production/backlog.md (seção Vila Cerrada), docs/01_game_design/layout_vila.md (INTEIRO, em
especial a seção 12: a proposta do arco da Dália, "A xícara a mais"), docs/01_game_design/roteiro_subtexto.md
(3.6 Dália, 3.8 regras dos arcos curtos, 5.1 laços e esquecimento nos finais), docs/guia_de_escrita.md,
docs/02_technical/tech_design.md (NpcTalks/TalkPhase, ItemData com owned_flag/gone_flag, VilaShutters,
Rito do Alívio) e docs/03_art_animation/art_bible.md.
Depois me resuma em poucas linhas o arco da Dália e o que falta na Vila.

# Branch
Crie e use `feat/vila-dalia`, saindo da master atualizada. Push só nela.

# Escopo: pode tocar
- scenes/world/vila/**, tools/levels/build_vila.gd, tools/levels/vila/**, docs/01_game_design/layout_vila.md,
  assets/sprites/world/vila/**, assets/tilesets/vila/**, scripts/world/vila_*.gd
- inimigos da Vila (scenes/enemy/vila_*, scripts/enemy/vila_*, assets/sprites/enemy/vila_*) e o Carrasco
- falas data/dialog/vila_*, data/talks/dalia.tres (novo, se usar NpcTalks), data/items/cavalinho_de_madeira.tres
  (novo), assets/ui/objetos/icone_cavalinho_de_madeira.png (novo)
- docs/05_ai_handoffs/prompts_arte_vila.md, tests/ novos (e os tests/vila_*)

# Escopo: NÃO pode tocar
- o Santuário e os NPCs dele (scenes/world/santuario/**, build_santuario.gd, scenes/npc/**, scripts/npc/**,
  data/talks/liriel|elowen|calamo, falas liriel_/elowen_/calamo_), as Ruínas, as Cavernas
- scripts/systems/rite_of_relief.gd, npc_talks.gd, talk_phase.gd: se o arco precisar de algo neles, me pergunte
  antes e faça a mudança mínima, só acrescentando
- project.godot e autoloads

# Regras anti-conflito
- Compartilhados: mudança mínima, avisada no commit e no resumo. item_catalog.gd: o id do cavalinho numa linha
  NOVA no fim de ORDER. game_manager.gd: evite (o estado do arco vai em marcas da história, set_flag/has_flag).
- Se mudar uma sala, gere de novo o mapa do mundo (godot --headless --path . -s res://tools/map/build_world_map.gd)
  e rode tests/world_map_check.gd. O gerador agora só lê arquivos de sala (<área>_NN_<nome>.tscn); os fundos e
  frentes podem ficar na pasta.
- Já na master (18/12), não desfaça: o limite de baixo da câmera da Capela (V3) é fy(23), não fy(23.5), para ela
  não pisar no Porão no mapa (build_vila.gd e vila_03_capela.tscn).
- CHANGELOG, backlog e CREDITS.md: só na seção "Vila Cerrada". Não edite scripts/ui/credits_data.gd.
- Não edite .uid nem .import à mão. Antes de pedir o merge: git merge master e resolva os conflitos.

# Tarefa 0 — Caminhos de volta (BUGS: faça antes de tudo, achados pelo dev jogando em 18/12)
A Vila foi testada só no sentido da ida: em dois pontos o jogador fica PRESO e não volta ao Santuário.
1. V1, o portão: o adarve (col. 58–62, bloco maciço do chão até a linha 6) fica colado no portão. Quem abre o
   portão por dentro e sai dá de cara com uma parede de 6 tiles: o atalho não leva a nada e não há volta para a
   Torre do Sino. Solução aprovada: uma POTERNA, um arco de 4 tiles livres na base do adarve (o adarve vira uma
   passarela de pedra sobre o arco). A ida pela torre de vigia e pela muralha continua igual; quem vem de fora
   sem o portão aberto bate no portão fechado (nada se pula). Arte: um arco escuro desenhado em código até a arte
   nova (escreva o prompt da face do adarve com o arco em prompts_arte_vila.md).
2. V5, a guarita (col. 226–233, 7 tiles de altura): os dois beirais (linhas 6 e 3) estão só na face DIREITA. Quem
   desce do outro lado (esquerda) não consegue voltar. Ponha beirais também na face esquerda (mesmas alturas), ou
   outro jeito de subir pelo lado de lá, que caiba no desenho da guarita.
3. V5, o vale: o layout pede "névoa no lugar do fogo", mas o vale está com o Fogo do Abismo das Ruínas. Desligue o
   fogo na KillZone da Ponte (`fire = false`, export novo da KillZone, 18/12: só a névoa escura). O fogo e a névoa
   agora ficam atrás do terreno (nunca por cima do tabuleiro); não mude isso.
4. O teste de rota (tests/vila_route_check.gd) passa a fazer também a VOLTA: de cada sala até a V1 e, pela porta
   da direita da V1, até a Torre do Sino (veja tests/vila_passage_check.gd). Regra para tudo o que você construir
   daqui em diante: todo caminho de ida tem volta (ou é um atalho de mão única que leva a um lugar com saída).
Antes de corrigir, procure outros pontos sem volta em todas as salas e me liste.

# Tarefa 1 — Fechar a proposta da Dália COMIGO (antes de construir)
A seção 12 do layout_vila.md tem 4 perguntas abertas. Faça-as de novo, uma de cada vez, com a sua recomendação:
1. O arco (5 etapas, curto) está bom?
2. A condição da etapa 2: vencer o Carrasco, ou só ter descido ao porão?
3. Ligar o filho a um Vagante específico agora? (sugestão do layout: não; fica a lacuna)
4. As falas estão no tom? (mostre todas juntas, com o guia_de_escrita.md ao lado)
E duas a mais, que a proposta não cobre:
5. O Rito do Alívio da Liriel faz os NPCs que conhecem o jogador "esquecerem" na morte (RiteOfRelief.FRIENDS).
   A Dália entra nessa lista? (ela nunca viu o rosto do jogador: proponha sim ou não, com o porquê)
6. O que acontece se o jogador vender/perder o cavalinho? (proposta: ele é KEY, não sai do inventário até a soleira)
Só construa depois das respostas.

# Tarefa 2 — O arco da Dália
- Use o que já existe: a voz atrás da porta da V2 (data/dialog/vila_dalia.tres), a caixa 17 com o cavalinho no
  porão (V4), a janela que fica acesa com carrasco_vencido (VilaShutters.keep_lit_flag).
- Estado só em marcas da história (como os arcos do Santuário). Conversas por fase com NpcTalks/TalkPhase
  (data/talks/dalia.tres), se couber; a fala mais recente dela e a descrição do item guiam o jogador (sem diário).
- Caixa 17: "Pegar" só depois da etapa 2. Porta: "Deixar na soleira" só com o cavalinho; o item sai do inventário
  (gone_flag). Desfecho: sair da V2 e voltar mostra a porta entreaberta com luz e as duas xícaras em pé; até a arte
  chegar, a fresta de luz desenhada em código (como a proposta diz).
- Marca do desfecho para os finais (laço), com nome no padrão dos outros arcos (ex.: dalia_desfecho).
- Ícone do cavalinho: recorte do sprite que já existe na caixa 17 (64 x 64, como os ícones de assets/ui/objetos/).
- tests/vila_dalia_check.gd: as 5 etapas na ordem, a caixa que só abre na etapa 2, o item que entra e sai, o save
  (marcas) e o desfecho só depois de sair e voltar.

# Tarefa 3 — Acabamento da Vila
1. Arte que falta (backlog: "Arte da Vila"): liste o que ainda é provisório e escreva os prompts que faltam em
   prompts_arte_vila.md (em inglês, paleta da art_bible, fundo liso; uma peça por prompt). Inclua a porta
   entreaberta da Dália com as duas xícaras. Eu gero as imagens; você integra.
2. Revisão sala por sala, com capturas de antes e depois: decoração flutuando, z-index, beiradas de tile, colisão,
   transições de porta (inclusive a da Torre do Sino ↔ V1, nos dois sentidos), câmera, desempenho (luzes e
   partículas por sala). Corrija o que for da Vila; o que for do Santuário, só me avise.
3. Atmosfera viva no tom da Vila ("a vila que fecha as portas"): o que já existe (vento com pó, janelas que
   fecham) mais pequenos detalhes coerentes. Me proponha a lista ANTES de fazer; nada que mude mecânica,
   balanceamento ou lore.

# Tarefa 4 — Mais inimigos, bem colocados (pedido do dev, 18/12)
A Vila tem pouca luta: o jogador passa muito tempo só andando. A ideia NÃO é aumentar a dificuldade à força, e sim
deixar cada trecho mais divertido, com inimigos em lugares que pedem uma decisão (pular, esperar, fazer parry,
dar a volta). Use os inimigos que já existem; nada de inimigo novo nem mudança de números.
1. Torre de vigia da V1: um **Lanterneiro Oco** em cima da cabine, jogando frascos em quem sobe as tábuas e
   desce no adarve (é o caminho obrigatório da ida: ele precisa ser vencível ou evitável sem dano por quem
   presta atenção, e não pode derrubar o jogador num lugar sem volta).
2. Mais inimigos espalhados pelas 5 salas, em pontos estratégicos (ex.: um Vagante Partido num terraço estreito da
   V2, um Lanterneiro do outro lado de um vão), respeitando o ritmo do layout_vila.md: um desafio a cada 1–2 telas,
   respiros antes da Âncora e do Carrasco, nada em cima de quem acaba de entrar por uma porta.
3. As **Mariposas** das Ruínas também na Vila (scenes/enemy/enemy_moth.tscn, o inimigo voador; não confundir com
   as mariposas de enfeite do Santuário, MothSwarm), perto das janelas acesas, dos lampiões e da capela.
ANTES de colocar: me mostre uma tabela (sala, coluna/linha, inimigo, o que ele pede do jogador, por que ali) e só
construa depois do meu ok. Depois: o teste de rota continua passando (com o dano do teste), inimigos não nascem
em cima de porta nem de beiral, e o Eco que cada um dá é o mesmo das outras áreas.

# Assets
Só gratuitos com uso comercial (CC0 de preferência): OpenGameArt, itch.io, Kenney. Me mostre a lista antes de
baixar. Original em assets/source/terceiros/; autor, link e licença no CREDITS.md (seção Vila).

# Commits
Pequenos, Conventional Commits (feat(vila): ..., fix(vila): ..., docs(vila): ...). Não faça commit de código que
não abre no Godot.

# Critérios de aceite
- Dá para voltar de qualquer sala da Vila até a Torre do Sino (teste de rota com a volta) e nenhum trecho prende.
- O arco da Dália jogável do começo ao fim, e o teste dele com FALHAS: 0.
- Passam: tests/vila_route_check.gd (ida e volta), vila_passage_check, vila_carrasco_check, vila_wind_check, weapon_check, world_map_check,
  item_catalog_check, inventory_screen_check, liriel_arc_check (o Rito com a Vila como área nova).
- Nenhuma mudança de mecânica, balanceamento ou lore fora do aprovado.

# Como reportar
No fim: o que mudou (em português, passos curtos), os testes que rodou e o resultado, como testar à mão (cena,
teclas, o que deve acontecer) e o checklist de merge do trabalho_paralelo.md conferido item por item.
```


## Chat B2, 2ª mensagem — o Carrasco justo e as portas com profundidade (18/12)

Para mandar ao chat B2 (`feat/vila-dalia`) **depois** que ele terminar as tarefas 0 a 4 da primeira mensagem.
Feedback do dev jogando a luta (vídeo de 18/12).

```text
# Contexto
Terminadas as pendências, há dois problemas que o dev achou jogando a Vila. Leia de novo
docs/01_game_design/inimigos_vila.md (o Carrasco), docs/01_game_design/combate_v2.md, scripts/enemy/vila_carrasco.gd
e vila_carrasco_visuals.gd, e a seção "Feedback" e "Legibilidade" da art_bible. Mesma branch, mesmas regras de
escopo da primeira mensagem.

# Tarefa 5 — O Carrasco: todo golpe que acerta precisa ser VISTO acertando
Problema (palavras do dev): "Não há nenhum sinalizador do trajeto do golpe, ou onda de choque, então simplesmente
parece que ele nos acertou de longe. Isso dá a sensação de injustiça: você não vê nada te acertando, só o dano."
No vídeo: o golpe de cima (chop), a varrida (sweep) e o agarrão (grab) tiram vida sem que nada visível chegue ao
jogador. Só a corrente (o machado arremessado, com a linha pontilhada) se lê bem.
1. Rastro do golpe: em cada golpe, um arco/rastro desenhado no caminho do machado (o "smear" dos jogos de ação),
   no tom da art_bible (aço frio + laranja ígneo do Abismo), aparecendo no quadro ativo e sumindo rápido. A área
   que machuca (hitbox) tem que ficar DENTRO do que esse rastro mostra: se o rastro não encostou, não pode doer.
2. Golpe no chão: se o golpe de cima continua a acertar à frente do machado depois que ele bate no chão, isso vira
   uma ONDA DE CHOQUE visível (rachadura/poeira/faísca correndo pelo chão, com o alcance exato dela). Se não deve
   ir além do machado, tire o dano além do machado.
3. Agarrão: a mão/corrente precisa ser vista indo até o jogador (hoje parece que ele puxa de longe).
4. Aviso antes do golpe (o "telegraph"): confira que cada golpe tem pose de preparo legível + um sinal curto
   (brilho no gume, som) e que os não aparáveis (agarrão, corrente) têm o sinal laranja de "não aparável" de
   sempre. Nada de aviso só por som.
5. Reduzir o alcance (pedido do dev): hoje chop_range 96, sweep_range 110, grab_distance 70, mais as hitboxes de
   cada golpe. Meça na arte até onde o machado vai em cada golpe e proponha os números novos numa tabela (atual →
   proposto, e o porquê), com as hitboxes encostando no desenho do machado. Me mostre ANTES de mudar. O dano, a
   vida e os tempos de preparo ficam como estão (só alcance e hitbox).
6. O arremesso pela corrente (pedido do dev: "essa sinalização do arremesso está muito feia"): hoje o aviso é um
   círculo laranja chapado em volta dele e, no voo, uma linha de pontinhos até o machado. Troque por algo que
   pareça parte do mundo, no estilo pintado. Me mostre 2 ou 3 opções em captura antes de escolher, por exemplo:
   a) no preparo, ele gira o machado pela corrente ao lado do corpo (o arco do giro é o aviso) e o gume acende em
      laranja; no voo, a corrente desenhada como corrente de verdade (elos, com peso e um leve balanço), com
      faíscas onde ela raspa o chão;
   b) no preparo, uma faixa estreita e translúcida na altura da corrente (onde ela vai passar), que se enche do pé
      dele para a frente como calor no ar, e some quando o machado sai;
   c) só pose e som (o machado puxado para trás, a corrente esticando e rangendo), sem desenho por cima, se a pose
      for legível sozinha na arte.
   O aviso continua dizendo "não aparável: pule ou passe por baixo" (o mesmo código de cor dos outros golpes não
   aparáveis do jogo) e dura o mesmo tempo de hoje (chain_windup).
7. Para conferir: uma captura por golpe com a hitbox desenhada por cima da arte (modo debug ou um script de
   captura), antes e depois. Teste novo (ou no vila_carrasco_check): parado um pouco além do novo alcance, nenhum
   golpe acerta; dentro dele, acerta. Rode também enemy_rhythm_check e weapon_check.

# Tarefa 6 — Portas com profundidade (o jogador entra nelas, não passa por cima)
Problema (palavras do dev): "esses portais têm que ter um aspecto meio 3D, com o personagem passando por dentro
deles, não os atravessando assim." No vídeo, as portas de grade (moldura de pedra com grade) do Porão e as portas
de saída ficam todas ATRÁS do jogador: ele anda por cima do desenho, como se a porta fosse um quadro na parede.
1. Liste todas as portas e passagens da Vila (saídas de sala, portas da arena, a porta da casa do Coletor, o
   portão da V1 e a poterna nova) e me mostre uma captura de cada uma. Confirme comigo quais são "esses portais".
2. Proposta de profundidade, no estilo pintado do jogo: a moldura/umbral dividida em duas camadas (a parte de trás
   e o vão escuro ATRÁS do jogador; o batente da frente, ou o arco, NA FRENTE dele), sombra/escuro dentro do vão,
   e ao entrar o jogador escurece e some no escuro do vão (em vez de só sair pela borda da tela). Na chegada, o
   contrário: sai do escuro. O passo automático de entrada/saída das portas (walk_in_time) continua.
3. Faça primeiro UMA porta e me mostre (captura e um GIF curto, ou passos para eu ver no jogo). Só depois as outras.
   Se precisar de arte nova (batente da frente separado), escreva o prompt em prompts_arte_vila.md e use um
   recorte provisório da arte atual até lá.
4. As portas do Santuário e das Ruínas são de outros chats: não mexa nelas. Se a solução for um nó/script
   reutilizável (ex.: scripts/world/door_depth.gd), descreva no tech_design para usarmos depois nas outras áreas.

# Critérios de aceite
- Nenhum dano do Carrasco sem algo visível encostando no jogador; alcances reduzidos com o meu ok.
- O aviso e o voo do arremesso trocados pela opção que eu escolher.
- A porta escolhida aprovada por mim, depois as outras; nada de mudança de mecânica nas portas.
- Testes da Vila e do combate passando; resumo no formato de sempre (o que mudou, testes, como testar à mão,
  checklist de merge).
```
