# Prompts dos chats em paralelo (17/12)

Cole cada bloco num chat novo de código. As regras de quem mexe em quê ficam em
`docs/05_ai_handoffs/trabalho_paralelo.md` (os prompts mandam ler).

---

## Chat B — Inimigos e NPCs (`feat/inimigos-npcs`)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado). Lore e jogabilidade estão fechadas: a fase é de polimento
e de juntar peças já decididas, não de redesenhar. Dois outros chats trabalham ao mesmo tempo:
A (feat/santuario-polish: Santuário e o arco da Liriel) e C (feat/cenario: cenário e as Lâminas Gêmeas).

Antes de tudo, leia: CLAUDE.md, README.md, docs/05_ai_handoffs/trabalho_paralelo.md (OBRIGATÓRIO: donos dos
arquivos e checklist de merge), docs/04_production/backlog.md, docs/02_technical/tech_design.md,
docs/01_game_design/combate_v2.md (seção 3), docs/01_game_design/planejamento_futuro.md (seção 3, "As duas armas
novas"), docs/01_game_design/inimigos_vila.md e docs/guia_de_escrita.md. Depois me resuma em poucas linhas o que
entendeu do sistema de armas já decidido.

# Branch
Crie e use `feat/inimigos-npcs`, saindo da master atualizada. Push só nela.

# Escopo: pode tocar
- scenes/enemy/**, scripts/enemy/**, assets/sprites/enemy/**
- scenes/npc/**, scripts/npc/**, assets/sprites/npc/** (em scripts/npc/talking_npc.gd NÃO mexa no menu do
  Rito do Alívio: open_menu, opção &"rite", open_rite — é do chat A)
- falas e conversas dos NPCs, MENOS data/talks/liriel.tres, data/dialog/liriel_*.tres e data/dialog/*_esquecido.tres
- sistema de armas: scripts/player/**, scripts/systems/combat_calculator.gd, scripts/systems/weapon_data.gd (novo),
  data/weapons/** (novo), menu da Âncora (scripts/ui/rest_menu.gd, scripts/ui/memory_panel.gd), a arma no
  inventário (scripts/ui/inventory_*.gd)
- o Machado: scenes/world/weapon_stone.tscn + scripts/world/weapon_stone.gd (novos), uma sala de teste em
  scenes/world/test_rooms/, tests/ novos

# Escopo: NÃO pode tocar
- scenes/world/santuario/**, tools/levels/build_santuario.gd, tools/levels/santuario/** (chat A)
- scenes/world/ruinas/**, tools/levels/build_ruinas_v2.gd, props e shaders de cenário, tools/map/** (chat C)
- scripts/systems/npc_talks.gd, scenes/world/checkpoint.tscn, scripts/world/checkpoint.gd (chat A)
- scripts/systems/rite_of_relief.gd e o arco da Liriel (chat A)

# Regras anti-conflito
- Compartilhados (tabela do trabalho_paralelo.md): mudança mínima, só nos trechos permitidos, avisada no commit
  e no resumo. game_manager.gd: só _player_data / _apply_player_data (a arma no save). item_catalog.gd: seu id
  numa linha NOVA, no fim de ORDER. audio_manager.gd: só acrescentar linhas.
- project.godot e autoloads: não mexa. Se for estritamente necessário, me pergunte antes.
- CHANGELOG, backlog e CREDITS.md: escreva só na seção "Inimigos e NPCs (feat/inimigos-npcs)", que já existe.
  Não edite scripts/ui/credits_data.gd (eu atualizo depois do merge).
- Não edite .uid nem .import à mão.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.

# Tarefa 1 — Sistema de armas (base, sem mudar o jogo)
Conforme planejamento_futuro.md 3.6 e 3.7 passo 1:
- WeaponData (Resource, data/weapons/*.tres) com os números da tabela 3.1 (combo, dano, postura, preparo,
  recuperação, stamina, alcance, escala, extras) e o nome das animações.
- A Espada Longa Cinzenta vira o primeiro WeaponData. PlayerCombat lê a arma equipada em vez de números fixos.
  O jogo com a espada tem de ficar IDÊNTICO: rode os testes de combate antes e depois (heavy_attack,
  directional_attack, damage_types, game_feel, jump_feel, magic_balance e os que mexem no player).
- Dano continua passando pelo CombatCalculator (estático, não é autoload).
- A arma vai no save (versão do save + conversão de saves antigos: sem arma = espada).
- Troca de arma SÓ na Âncora (menu da Âncora ganha "Arma"), como as memórias. Com a regra do lore: o eco
  "aprende a forma" da arma; as três têm o mesmo brilho teal.
- tests/weapon_check.gd: cada arma com dano, postura, stamina, combo; o Machado quebra parede rachada em 1
  golpe; espada igual à de hoje.

# Tarefa 2 — O Machado (decisão do dev, 17/12: juntar o planejado com a pedra)
- Onde: Vila Cerrada, Porão do Coletor (sala V4). O mini-chefe Carrasco (o Conclave o deixou guardando o porão)
  continua lá. Vencido o Carrasco, atrás dele está o machado de um herói lendário, cravado numa pedra. A Vila
  ainda não existe: faça a cena reutilizável e uma sala de teste; o lugar real entra quando a Vila for feita.
- Antes de escrever o lore, ME PERGUNTE: o nome do herói, a relação dele com o Carrasco (ex.: o Conclave tomou o
  machado do herói e o usou nas execuções?) e se a arma continua "Machado do Carrasco". Proponha 2 ou 3 opções
  curtas no tom do guia_de_escrita.md. Não decida sozinho.
- Cena de obtenção (scenes/world/weapon_stone.tscn): a pedra com o machado cravado. Export `requires_flag`
  (ex.: "carrasco_vencido"; sem ela, a pedra só mostra "Olhar" e uma frase). Com a marca: "Puxar" (prompt via
  WorldPrompt / ActionPrompt, nunca a letra à mão). E segura: pequena cerimônia (ItemGetSequence, tremor
  pela GameFeel, som), depois a tela de "nova arma" (no estilo da AbilityGetScreen) dizendo que a troca é na Âncora.
  Marca na história e vai no save; a pedra fica vazia (o buraco) ao voltar.
- Item: ItemData do machado (descrição: o que faz e onde se troca; lore separado da descrição), no inventário.
  Combate: números da tabela 3.1 e ações da 3.2 (combo de 2, pesado que afunda no chão, parry mais lento e
  forte, pogo alto e lento, armadura no preparo, quebra parede rachada).
- Arte: caminho B (planejamento 3.4) — o dev gera as imagens. Use um placeholder legível (a espada tingida ou
  formas simples) e escreva os prompts de arte em inglês, com a paleta da art_bible e fundo liso, em
  docs/05_ai_handoffs/prompts_arte_machado.md (pedra com o machado, ícone, tela de nova arma, quadros da 3.5).
- O Carrasco (mini-chefe) NÃO entra nesta tarefa: precisa de arte. Deixe só a marca "carrasco_vencido" prevista.

# Assets
Só gratuitos com licença comercial (CC0, CC-BY...), de preferência OpenGameArt, itch.io ou Kenney. ANTES de
baixar, me liste o que pretende usar e por quê, e espere o meu ok. Original em assets/source/terceiros/,
registro em CREDITS.md (autor, link, licença, onde está no jogo).

# Commits
Conventional Commits, pequenos e em português, ex.: "feat(armas): WeaponData e a espada como dados",
"test(armas): weapon_check", "refactor(player): combate lê a arma equipada". Não faça commit de código que não
abre no Godot.

# Critérios de aceite
- Com a espada, o combate está idêntico ao da master (testes de combate passam sem mudar os números).
- Na sala de teste: com "carrasco_vencido", E puxa o machado com cerimônia; sem ela, não puxa.
- Na Âncora dá para trocar espada <-> machado; fora dela não. A arma volta certa ao continuar o jogo.
- Com o machado: 2 golpes, mais lento, mais postura, quebra parede rachada em 1 golpe.
- tests/weapon_check.gd passa. A bateria inteira passa antes do merge (você mexeu no player).
- Docs: tech_design (WeaponData, a pedra), backlog e CHANGELOG na sua seção.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos), os testes rodados com o
resultado, os arquivos compartilhados que tocou e como testar no Godot (cena, teclas, o que deve acontecer).
Dúvida de lore ou estilo: pergunte, não suponha.
```

---

## Chat C — Cenário (`feat/cenario`)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado). Lore e jogabilidade estão fechadas: a fase é de
polimento e imersão, não de redesenhar. Dois outros chats trabalham ao mesmo tempo:
A (feat/santuario-polish: o Santuário inteiro) e B (feat/inimigos-npcs: inimigos, NPCs, o sistema de armas
WeaponData e o Machado).

Antes de tudo, leia: CLAUDE.md, README.md, docs/05_ai_handoffs/trabalho_paralelo.md (OBRIGATÓRIO: donos dos
arquivos e checklist de merge), docs/04_production/backlog.md, docs/02_technical/tech_design.md,
docs/03_art_animation/art_bible.md, docs/01_game_design/layout_ruinas_cinzentas.md,
docs/01_game_design/planejamento_futuro.md (seção 3, "As duas armas novas") e docs/guia_de_escrita.md.
Depois me resuma em poucas linhas o que entendeu das Ruínas e das Lâminas Gêmeas.

# Branch
Crie e use `feat/cenario`, saindo da master atualizada. Push só nela.

# Escopo: pode tocar
- scenes/world/ruinas/**, tools/levels/build_ruinas_v2.gd, tools/levels/ruinas_v2/**
- scenes/world/ruin_*.tscn, scripts/world/ruin_*.gd, assets/sprites/world/ruinas/**, assets/tilesets/ruinas/**
- props e efeitos de cenário NOVOS em scenes/world/ e scripts/world/ (os que não são de A nem de B)
- assets/shaders/**, assets/vfx/ambiente/**, tools/map/**, tools/art/**
- Lâminas: scenes/world/twin_blades_tomb.tscn + scripts/world/twin_blades_tomb.gd (novos), uma sala de teste
  em scenes/world/test_rooms/, tests/ novos

# Escopo: NÃO pode tocar
- tudo do Santuário: scenes/world/santuario/**, santuario_backdrop/foreground, tools/levels/build_santuario.gd,
  tools/levels/santuario/**, assets/sprites/world/santuario/** (chat A)
- scenes/world/checkpoint.tscn, scripts/world/checkpoint.gd, o arco da Liriel e o Rito do Alívio (chat A)
- scenes/enemy/**, scenes/npc/**, scripts/player/**, combat_calculator.gd, data/weapons/** até o B ser
  mesclado, o menu da Âncora e o inventário (chat B)
- salas já definidas: não mude o layout delas (o dev não quer retrabalho). Polimento sim; geometria nova, só
  com o meu ok.

# Regras anti-conflito
- Compartilhados (tabela do trabalho_paralelo.md): mudança mínima, avisada no commit e no resumo.
  level_builder.gd: só funções NOVAS no fim do arquivo. item_catalog.gd: seu id numa linha NOVA, no fim de
  ORDER. audio_manager.gd: só acrescentar linhas. data/world_map.tres: gerado; em conflito, gere de novo.
- Regerar uma sala das Ruínas pelo construtor muda outras coisas (deriva nos parâmetros dos inimigos): regere só
  o necessário (variável ONLY_ROOMS=a.tscn,b.tscn) e confira o diff.
- project.godot e autoloads: não mexa. Se for estritamente necessário, me pergunte antes.
- CHANGELOG, backlog e CREDITS.md: escreva só na seção "Cenário (feat/cenario)". Não edite
  scripts/ui/credits_data.gd.
- Não edite .uid nem .import à mão.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.

# Tarefa 1 — Polimento do cenário (fora do Santuário)
Com o máximo cuidado, nas Ruínas Cinzentas e nos props comuns:
- atmosfera: poeira, brasas, névoa em camadas, luz que treme, animações sutis, sons de ambiente;
- estética: paleta da art_bible (cinzas frios, preto desbotado, off-white envelhecido, dourado gasto, marrom
  mineral; teal = eco, laranja = Abismo), escala, camadas de profundidade, acabamento de tiles e props;
- detalhes: colisões, z-index, bordas de tiles, transições entre salas, desempenho (partículas com limite,
  nada de luz demais por tela).
Tire fotos antes/depois de cada sala (Godot com xvfb) e me mostre.

# Tarefa 2 — As Lâminas Gêmeas (decisão do dev, 17/12: juntar o planejado com o túmulo)
- Onde: Cavernas de Cristal, Mina dos Lapidários (sala K2). O mini-chefe Lapidário (dos Oráculos, cortava
  memórias com duas lâminas) continua guardando a mina. Vencido, abre-se o túmulo de alguém, e as lâminas estão
  nele. As Cavernas ainda não existem: faça a cena reutilizável e uma sala de teste.
- Antes de escrever o lore, ME PERGUNTE: de quem é o túmulo e a relação com o Lapidário. Proponha 2 ou 3 opções
  curtas no tom do guia_de_escrita.md. Não decida sozinho.
- Cena (scenes/world/twin_blades_tomb.tscn): o túmulo, export `requires_flag` (ex.: "lapidario_vencido"), lápide
  legível com "Ler" (como LoreStone) e "Tomar" com a marca; pequena cerimônia (ItemGetSequence, som, luz teal
  do eco aprendendo a forma), depois a tela de "nova arma" que o B fizer (troca só na Âncora). Marca na história
  e no save; o túmulo fica aberto ao voltar.
- Item: ItemData das lâminas (descrição: o que faz e onde se troca; lore separado).
- Integração com o combate: DEPENDE do WeaponData do chat B. Faça agora a cena, o item, a lápide, os efeitos, a
  sala de teste e os prompts de arte. Quando o B estiver na master: git merge master, crie
  data/weapons/laminas_gemeas.tres com a tabela 3.1 e as ações da 3.2 (combo de 5, pesado que avança, parry
  mais rápido, pogo baixo e rápido, cancelar o fim do combo com dash) e ligue a pickup à arma. Até lá, não toque
  no player.
- Arte: caminho B (planejamento 3.4), o dev gera. Placeholder legível e prompts em inglês (paleta da
  art_bible, fundo liso) em docs/05_ai_handoffs/prompts_arte_laminas.md (túmulo, lâminas, ícone, quadros da 3.5).

# Assets
Só gratuitos com licença comercial (CC0, CC-BY...), de preferência OpenGameArt, itch.io ou Kenney (já usamos
"Particle Pack" do Kenney e "Fire FX" do Mikodrak). ANTES de baixar, me liste o que pretende usar e por quê,
e espere o meu ok. Original em assets/source/terceiros/, registro em CREDITS.md (autor, link, licença, onde
está no jogo). Arte pintada combina mais com efeitos feitos no código (shader, partículas, luz) do que com
pixel art de fora.

# Commits
Conventional Commits, pequenos e em português, ex.: "feat(ruinas): brasas e névoa na sala 4",
"fix(ruinas): z-index da coluna da sala 2", "feat(laminas): túmulo e lápide". Não faça commit de código que não
abre no Godot.

# Critérios de aceite
- Ruínas: nenhuma rota mudou (ruinas_critical_path_check, ruinas_v2_route_check e ruinas_layout_check passam);
  a sala roda liso (sem queda de FPS visível) com os efeitos novos.
- Na sala de teste: com "lapidario_vencido", ler a lápide e tomar as lâminas com cerimônia; sem a marca, só ler.
- Depois do merge do B: trocar para as Lâminas na Âncora e jogar com elas (5 golpes, rápidas, pouca postura).
- Testes novos para o túmulo; world_map_check passa.
- Docs: tech_design, backlog e CHANGELOG na sua seção.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos), os testes rodados com o
resultado, os arquivos compartilhados que tocou e como testar no Godot (cena, teclas, o que deve acontecer).
Dúvida de lore ou estilo: pergunte, não suponha.
```
