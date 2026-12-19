# Prompts dos chats em paralelo — 2ª rodada (19/12): Técnicas e Brás

Duas frentes da proposta aprovada em `docs/01_game_design/npcs_interativos.md`, cada uma na sua branch, saindo da
`master` atualizada. Cole cada bloco num chat novo.

| Chat | Ferramenta | Branch | Frente |
|---|---|---|---|
| D | Claude Code | `feat/tecnicas` | as Técnicas (Estocada e Impacto): mexe no player, precisa da bateria de testes |
| E | Antigravity | `feat/bras` | Brás, o Invicto: a figura cômica, as aparições nas áreas prontas e os Preceitos |

Ordem de merge: qualquer uma. As duas não dividem arquivos (tabela de donos abaixo, repetida nos prompts).

## Donos nesta rodada
| Arquivos | D (Técnicas) | E (Brás) |
|---|---|---|
| `scripts/player/**`, `scripts/systems/combat_calculator.gd`, `posture_component.gd`, `heavy_ground_wave.gd` | ✅ | ✗ |
| `scripts/ui/inventory_*.gd`, `ability_get_screen*`, a aba Habilidades | ✅ | ✗ |
| `scripts/autoload/game_manager.gd` | só `_player_data` / `_apply_player_data` (as Técnicas no save) | ✗ (usa `set_flag` / `has_flag` como estão) |
| `scenes/npc/bras*`, `scripts/npc/bras*`, `data/talks/bras.tres`, `data/dialog/bras_*`, `assets/sprites/npc/bras*` | ✗ | ✅ |
| `tools/levels/build_ruinas_v2.gd`, `build_vila.gd`, `build_cavernas.gd` e as salas geradas | ✗ | só **acrescentar** as linhas do Brás |
| `scripts/systems/item_catalog.gd` (`ORDER`) | ✗ | seu id numa linha **nova, no fim** |
| `scripts/npc/talking_npc.gd`, `scripts/systems/npc_talks.gd`, `talk_phase.gd` | ✗ | usar como estão; se precisar mudar, perguntar ao dev |
| `project.godot`, autoloads, InputMap | ✗ (pergunte) | ✗ |
| CHANGELOG, backlog | só a sua seção nova | só a sua seção nova |

---

## Chat D — As Técnicas (`feat/tecnicas`, Claude Code)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls. Agora é construir peças já
decididas, não redesenhar. Outro chat (E, Antigravity, branch feat/bras) trabalha ao mesmo tempo no NPC Brás:
ele mexe em NPCs, falas e nas salas; você mexe no player. Vocês não dividem arquivos.

Antes de tudo, leia: CLAUDE.md, docs/05_ai_handoffs/prompts_chats_npcs.md (a tabela de donos),
docs/04_production/backlog.md, docs/02_technical/tech_design.md, docs/01_game_design/combate_v2.md (seções 2, 4 e 6:
postura e Técnicas), docs/01_game_design/planejamento_futuro.md (seção 3: as armas e o que cada uma muda nas
Técnicas), docs/01_game_design/npcs_interativos.md (seção 1.4: os mestres que vão ensinar as Técnicas),
docs/03_art_animation/animation_bible.md. Depois me resuma em poucas linhas o que entendeu.

# Branch
Crie e use `feat/tecnicas`, saindo da master atualizada. Push só nela.

# O que já está decidido (não redesenhe)
- Técnicas são golpes carregados, ganhos no mundo, e NÃO ocupam espaço de Memória (combate_v2 §6.5).
- Estocada: segurar J ~0,6 s. Avança ~3 tiles com a lâmina e atravessa vãos curtos.
- Impacto: segurar L ~1 s, no chão. Onda curta à frente que atordoa (postura) e quebra piso rachado.
  NÃO é o Ground Pound (S + K no ar), que é outra coisa e fica para depois.
- Quem ensina (dev, 19/12): a Mestra Isolda (Estocada, Fortaleza da Lótus) e o Gorm (Impacto, Vale dos
  Colossos), com um teste curto na sala. Essas áreas ainda não existem: os mestres NÃO entram agora.
- A técnica combinada (Estocada que termina em Impacto) é opcional e fica para depois.

# Escopo: pode tocar
scripts/player/**, scripts/systems/combat_calculator.gd, posture_component.gd, heavy_ground_wave.gd,
data/weapons/** (os números das Técnicas por arma), a aba Habilidades do inventário (scripts/ui/inventory_*.gd),
a tela de habilidade nova (AbilityGetScreen), game_manager.gd SÓ em _player_data / _apply_player_data,
uma sala de teste nova em scenes/world/ (ex.: test_tecnicas.tscn), tests/ novos, docs.

# Escopo: NÃO pode tocar
NPCs, falas, data/talks/**, data/dialog/**, as salas das áreas (Ruínas, Santuário, Vila, Cavernas) e os
builders delas, item_catalog.gd, project.godot, autoloads e o InputMap. As teclas são travadas por
tests/controls_check.gd: as Técnicas usam J e L como estão, sem tecla nova.

# Tarefa 1 — Proposta de controle (para eu aprovar ANTES de programar)
Hoje o J ataca ao apertar. Me mostre, numa tabela curta, como o segurar convive com isso:
- o golpe normal sai ao apertar e o carregar começa se continuar segurando? ou o golpe sai ao soltar?
  (diga o que muda na sensação e no tempo de resposta do ataque normal: ele NÃO pode ficar mais lento);
- o aviso de carga: brilho teal na lâmina, som, um pequeno tremor quando fica pronta;
- o que cancela a carga (tomar dano, dash, pular, soltar cedo);
- custo (stamina? quanto?), dano (pelo CombatCalculator, quantas vezes o golpe normal), dano de postura;
- no ar: a Estocada funciona? o Impacto não (só no chão);
- o que muda com o Machado e as Lâminas (planejamento §3.2): proponha, mas implemente só a espada agora.
Pare e me mostre. Só programe depois do meu ok.

# Tarefa 2 — As duas Técnicas, com a espada
- Scripts pequenos e com responsabilidade única (ex.: scripts/player/player_techniques.gd). O player.gd só integra.
- As Técnicas ficam no save, como habilidades aprendidas (ex.: ids `tecnica_estocada`, `tecnica_impacto`).
  Sem a Técnica, segurar não faz nada além do golpe normal.
- Uma função pública para aprender a Técnica (o mestre vai chamá-la no futuro), que mostra a tela de
  habilidade nova (no estilo da AbilityGetScreen) e põe a Técnica na aba Habilidades, com o texto de como usar
  (teclas sempre por ActionPrompt, nunca a letra escrita à mão).
- Impacto: reaproveite o que der do heavy_ground_wave.gd; quebra o piso rachado comum; atordoa pela postura.
- Uma sala de teste (scenes/world/test_tecnicas.tscn) com vãos curtos, piso rachado e um inimigo com postura,
  e um jeito simples de ganhar as duas Técnicas ali (ex.: duas placas de "aprender" provisórias, só nessa sala).
- Arte: use os quadros que já existem mais efeitos no código (brilho, rastro, onda). Escreva os prompts das
  poses novas (carga, Estocada, Impacto) em inglês em docs/05_ai_handoffs/prompts_arte_tecnicas.md
  (paleta da art_bible, fundo liso). Eu gero as imagens depois.

# Testes
- tests/techniques_check.gd: sem a Técnica, segurar = golpe normal; com ela, a carga, a Estocada atravessa um vão,
  o Impacto quebra o piso e atordoa; o golpe normal continua igual; a Técnica vai e volta no save.
- Rode ANTES e DEPOIS: tests/parry_check.gd, posture_check.gd, controls_check.gd, game_feel_check.gd.
- Você mexeu no player: rode a bateria inteira antes de pedir o merge.

# Regras
- GDScript tipado, sinais, Timer (não await create_timer), dano pelo CombatCalculator.
- Não edite .uid nem .import à mão. Não faça commit de código que não abre no Godot.
- Commits pequenos (Conventional Commits, em português), ex.: "feat(player): carga das Técnicas".
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.
- CHANGELOG e backlog: crie a seção "Técnicas (feat/tecnicas)" e escreva só nela. Marque no backlog o item
  "Técnicas" (seção Combate v2) só quando a parte da espada estiver pronta. tech_design: descreva o sistema.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos, o dev é júnior), os testes
rodados com o resultado, os arquivos compartilhados que tocou, e como testar no Godot (cena, teclas, o que deve
acontecer). Dúvida de design: pergunte, não suponha.
```

---

## Chat E — Brás, o Invicto (`feat/bras`, Antigravity)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls sobre cair, voltar e continuar.
Agora é construir peças já decididas, não redesenhar. Outro chat (D, Claude Code, branch feat/tecnicas) trabalha
ao mesmo tempo nas Técnicas: ele mexe no player e no inventário; você mexe em NPC, falas e salas. Vocês não
dividem arquivos.

Antes de tudo, leia (nesta ordem): CLAUDE.md (as regras valem para você também), docs/05_ai_handoffs/
prompts_chats_npcs.md (a tabela de donos), docs/01_game_design/npcs_interativos.md (seção 1.3: o Brás),
docs/01_game_design/roteiro_subtexto.md (seções 0, 1 e 3: o tom e como os arcos são escritos),
docs/guia_de_escrita.md, docs/02_technical/tech_design.md (busque "Conversas por fase", "TalkingNpc", "NpcSpot",
"Liriel e Elowen"), docs/04_production/backlog.md. Veja como a Liriel é feita: scenes/npc/liriel.tscn,
scripts/npc/talking_npc.gd, data/talks/liriel.tres, data/dialog/liriel_*.tres.
Depois me resuma em poucas linhas o que entendeu do Brás e do sistema de NPCs.

# Branch
Crie e use `feat/bras`, saindo da master atualizada. Push só nela.

# Quem é o Brás (decidido pelo dev, não mude)
Um Vagante que jura que NUNCA CAIU. Fala alto, dá conselhos errados, chama todo inimigo de "um desafio à minha
altura". Vive em apuros; o Vagante o salva, e ele diz que "estava só descansando a estratégia". A cada salvamento
dita um Preceito (ex.: "Preceito 4: quem olha para trás vê o próprio passado. Por isso eu ando de costas.").
É o respiro cômico de um jogo pesado. Mais tarde no jogo (NÃO agora), num momento sério, ele decide tornar
verdade a própria lenda e ajuda contra a Mãe-Mariposa, uma área que ainda não existe. Nesta rodada, faça só a
parte cômica, nas áreas que já estão prontas. Ele nunca morre e nunca some de um jeito que pareça morte.

# Escopo: pode tocar
scenes/npc/bras*, scripts/npc/bras* (se o TalkingNpc não bastar), data/talks/bras.tres, data/dialog/bras_*,
assets/sprites/npc/bras*, o item ou a lore dos Preceitos (data/items/ ou data/lore/, arquivos novos com "bras"
no nome), uma linha nova NO FIM do ORDER em scripts/systems/item_catalog.gd, e as linhas do Brás nos builders
das salas (tools/levels/build_ruinas_v2.gd, build_vila.gd, build_cavernas.gd), só ACRESCENTANDO, e as salas
geradas de novo (use ONLY_ROOMS=<sala>.tscn para gerar só as que mudaram), tests/ novos, docs.

# Escopo: NÃO pode tocar
scripts/player/**, combat_calculator.gd, o inventário (scripts/ui/inventory_*.gd), game_manager.gd (use
set_flag / has_flag como estão), talking_npc.gd, npc_talks.gd e talk_phase.gd (se precisar mudar algo neles,
me pergunte antes), project.godot, autoloads, InputMap, e os NPCs dos outros (Liriel, Elowen, Cálamo, Dália, Nara).

# Tarefa 1 — Proposta (para eu aprovar ANTES de construir)
Uma tabela com 3 ou 4 aparições do Brás, uma por área pronta (Ruínas, Vila, Cavernas; o Santuário fica para o
fim do arco). Para cada uma:
- a sala e o lugar exato, de preferência fora do caminho principal, mas à vista (o jogador acha sem guia);
- o apuro e como o Vagante o salva, usando só o que já existe no jogo. Ideias para partir:
  cercado de Mariposas de Cinza (Ruínas: vencer as mariposas), pendurado numa beirada (Vila: chegar até ele e
  interagir para puxar), preso num cristal (Cavernas: golpear o cristal);
- as falas (3 a 5 por aparição: o pedido de "ajuda" que não admite que é pedido, a desculpa, o Preceito), no
  tom do guia_de_escrita.md: frases curtas, humor seco, nada de piada moderna;
- a marca da história gravada (ex.: `bras_salvo_ruinas`) e o Preceito ganho.
Proponha também como os Preceitos aparecem para o jogador (sem mexer no inventário): um item-chave
"Os Preceitos de Brás" cuja descrição lista os ganhos, ou uma entrada de lore por Preceito. Diga qual é mais
simples com o que já existe.
Pare e me mostre a tabela. Só construa depois do meu ok.

# Tarefa 2 — O Brás no jogo
- A cena do NPC (scenes/npc/bras.tscn), usando o TalkingNpc se ele bastar, com as conversas por fase em
  data/talks/bras.tres (uma fase por aparição, ligada à marca do salvamento anterior).
- Arte: eu gero as imagens. Use um placeholder legível (silhueta clara, de lado) e escreva os prompts em
  INGLÊS em docs/05_ai_handoffs/prompts_arte_bras.md: um Vagante de armadura amassada e grande demais para ele,
  postura de herói, paleta da art_bible (cinzas frios, dourado gasto), fundo sólido liso, as mesmas poses da
  folha da Liriel (parado, notou, falando) mais uma pose "em apuro" por aparição.
- Cada aparição: o apuro, o salvamento, as falas, a marca e o Preceito. Teclas na tela sempre por
  ActionPrompt / WorldPrompt, nunca a letra escrita à mão.
- Depois de salvo, ele some daquela sala de um jeito claro e cômico (sai andando, contando vantagem), e
  aparece na próxima área. Nunca pode parecer que morreu.

# Testes
- tests/bras_check.gd: as fases abrem na ordem certa, cada salvamento grava a marca e o Preceito, e as marcas
  vão e voltam no save.
- Rode também: npc_talks_check, item_catalog_check (se mexeu no ORDER) e as rotas das áreas que você tocou
  (ruinas_critical_path_check, vila_route_check, cavernas_route_check). Cada teste abre o Godot:
  godot --headless --path . -s res://tests/<nome>.gd. Leva alguns minutos; as rotas longas podem passar de 4 min.

# Regras
- GDScript tipado, sinais, Timer (não await create_timer).
- Não edite arquivos .uid nem .import à mão (o Godot cria sozinho). Não faça commit de nada que não abre no Godot.
- Salas: nunca edite os .tscn das salas à mão; mude o builder e gere de novo.
- Commits pequenos (Conventional Commits, em português), ex.: "feat(npc): Brás nas Ruínas".
- Assets de fora: só gratuitos com licença comercial; ANTES de baixar, me liste o que quer usar e espere o ok.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.
- CHANGELOG e backlog: crie a seção "Brás (feat/bras)" e escreva só nela. Marque no backlog o item
  "Brás: aparições cômicas e Preceitos". tech_design: descreva o NPC.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos, o dev é júnior), os testes
rodados com o resultado, e como testar no Godot (cena, teclas, o que deve acontecer). Dúvida de lore, tom
ou estilo: pergunte, não suponha.
```
