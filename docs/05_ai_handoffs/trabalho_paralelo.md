# Trabalho em paralelo (17/12): quem mexe em quê

Três chats de código trabalham ao mesmo tempo, cada um na sua branch, saindo da `master`. O dev mescla um por vez,
depois de conferir (checklist no fim). **Ordem de merge: A → B → C** (o C precisa do sistema de armas do B).

| Chat | Branch | Frente |
|---|---|---|
| A | `feat/santuario-polish` | Santuário (arco da Liriel, etapas 1–2, e polimento) |
| B | `feat/vila` | área nova **Vila Cerrada** (5 salas, inimigos, Carrasco, chave do elevador), o sistema de armas (`WeaponData`) e o **Machado** |
| C | `feat/cavernas` | área nova **Cavernas de Cristal** (salas, inimigos, Lapidário, Cristal Vivo → Garra) e as **Lâminas Gêmeas** |

## Como as áreas se ligam ao Santuário (contrato)
As portas do Santuário são do chat A. Cada área nova já deixa a sua primeira sala pronta para receber a porta:
- **Vila:** `scenes/world/vila/vila_01_<nome>.tscn`, com porta à **direita** (`door_right`) que volta para
  `res://scenes/world/santuario/santuario_05_torre.tscn`, entrada `porta_esq` (o andar da Vila, no alto da Torre).
- **Cavernas:** `scenes/world/cavernas/cavernas_01_<nome>.tscn`, com porta à **esquerda** (`door_left`) que volta para
  `res://scenes/world/santuario/santuario_04_fenda.tscn`, entrada `porta_dir` (a saída das Cavernas, depois da Fenda).
- Depois de cada merge, o chat A (ou o dev) abre a passagem no Santuário (hoje desmoronada) e regenera o mapa do mundo.
- O Rito do Alívio da Liriel já reage à primeira sala de qualquer pasta nova em `scenes/world/<área>/`: use a pasta
  `vila/` ou `cavernas/` (sem subpastas).

## Donos (só o dono edita; os outros só leem)

**A — Santuário**
- `scenes/world/santuario/**`, `scenes/world/santuario_backdrop.tscn`, `scenes/world/santuario_foreground.tscn`
- `tools/levels/build_santuario.gd`, `tools/levels/santuario/**`, `scripts/world/santuario_*.gd`
- `assets/sprites/world/santuario/**`, `assets/tilesets/santuario/**`, sons novos do Santuário em `assets/audio/`
- NPCs do Santuário (Liriel, Elowen, Cálamo): `scenes/npc/**`, `scripts/npc/**`, `data/talks/**`,
  `data/dialog/liriel_*`, `elowen_*`, `calamo_*`, `*_esquecido`; `scripts/systems/rite_of_relief.gd`

**B — Vila Cerrada**
- `scenes/world/vila/**`, `tools/levels/build_vila.gd`, `tools/levels/vila/**`, `docs/01_game_design/layout_vila.md`
- `assets/sprites/world/vila/**`, `assets/tilesets/vila/**`, `scripts/world/vila_*.gd`
- Inimigos da Vila: `scenes/enemy/vila_*`, `scripts/enemy/vila_*`, `assets/sprites/enemy/vila_*`, o Carrasco
- Sistema de armas: `scripts/player/**`, `scripts/systems/combat_calculator.gd`, `scripts/systems/weapon_data.gd`
  (novo), `data/weapons/**` (novo), o menu da Âncora (`scripts/ui/rest_menu.gd`, `memory_panel.gd`), a arma no
  inventário (`scripts/ui/inventory_*.gd`)
- Machado: `scenes/world/weapon_stone.tscn` + `scripts/world/weapon_stone.gd` (novos); falas novas da Vila
  (`data/dialog/vila_*`)

**C — Cavernas de Cristal**
- `scenes/world/cavernas/**`, `tools/levels/build_cavernas.gd`, `tools/levels/cavernas/**`,
  `docs/01_game_design/layout_cavernas.md`, `docs/01_game_design/inimigos_cavernas.md`
- `assets/sprites/world/cavernas/**`, `assets/tilesets/cavernas/**`, `scripts/world/cavernas_*.gd`
- Inimigos das Cavernas: `scenes/enemy/cavernas_*`, `scripts/enemy/cavernas_*`, `assets/sprites/enemy/cavernas_*`,
  o Lapidário e o Cristal Vivo
- A habilidade Garra (`scripts/player/**` **só depois do merge do B**, e só o trecho da Garra)
- Lâminas: `scenes/world/twin_blades_tomb.tscn` + `scripts/world/twin_blades_tomb.gd` (novos), e
  `data/weapons/laminas_gemeas.tres` depois do merge do B; falas novas das Cavernas (`data/dialog/cavernas_*`)

## Arquivos compartilhados (mudança mínima, sempre avisada no commit e no resumo ao dev)
| Arquivo | Quem pode | Regra |
|---|---|---|
| `scripts/autoload/game_manager.gd` | A: hooks do rito (`begin_level`, `on_player_death`, `clear_flag`). B: a arma no save (`_player_data` / `_apply_player_data`) | só nesses trechos |
| `scripts/enemy/enemy_base.gd` | B (ritmos dos inimigos, planejamento 2.4) | só **acrescentar**; C não mexe: se precisar, pede ao dev |
| `scripts/systems/npc_talks.gd`, `scripts/npc/talking_npc.gd` | A | B e C não mexem; um NPC novo usa as classes como estão |
| `scenes/world/checkpoint.tscn`, `scripts/world/checkpoint.gd` | A (a chama da Âncora) | B e C usam a Âncora como está |
| `scripts/autoload/audio_manager.gd` | todos | só **acrescentar** a entrada da sua área em `AMBIENCE`/`MUSIC`; nunca mudar as dos outros |
| `tools/levels/level_builder.gd` | todos | só **funções novas no fim do arquivo**; não mudar as que existem |
| `scripts/systems/item_catalog.gd` (`ORDER`) | B e C | cada um acrescenta o seu id **numa linha nova, no fim da lista** |
| `scripts/systems/cartographer_maps.gd` | ninguém nesta rodada | os mapas do Cálamo das áreas novas vêm com o arco dele |
| `data/world_map.tres`, `tools/map/build_world_map.gd` | quem cria salas | o mapa é gerado: em conflito, gere de novo depois do merge; no gerador, só acrescentar |
| `project.godot` | ninguém, salvo necessidade real | avisar antes; autoload novo só com o ok do dev |
| `CREDITS.md`, `CHANGELOG.md`, backlog | todos | cada um escreve **só na seção da sua branch** (já criadas) |
| `docs/02_technical/tech_design.md` | todos | prefira um parágrafo novo na seção do assunto; não reescreva parágrafos dos outros |
| `scripts/ui/credits_data.gd` | ninguém nesta rodada | o dev atualiza depois dos merges, a partir do `CREDITS.md` |

O que não está em nenhuma lista: pergunte ao dev antes.

## Checklist de merge (o dev confere antes de unir cada branch)
1. A branch saiu da `master` e foi atualizada com ela logo antes do merge (`git merge master`, conflitos resolvidos).
2. `git diff master --stat`: só arquivos do dono, mais os compartilhados da tabela, cada um avisado no resumo do chat.
3. Nenhum `.uid` / `.import` editado à mão (os novos, gerados pelo Godot, podem entrar). `project.godot` sem mudança não avisada.
4. O projeto abre no Godot sem erro novo no painel Output.
5. Os testes ligados à frente passam (`FALHAS: 0`), e o chat diz quais rodou. Antes do merge de B (mexe no player):
   a bateria inteira.
6. `world_map_check` passa (se não, gerar o mapa de novo).
7. Cada asset novo está no `CREDITS.md` (autor, link, licença comercial), na seção da branch; o original fica em
   `assets/source/terceiros/`.
8. CHANGELOG e backlog atualizados, cada um na sua seção.
9. Teste manual que o chat descreveu, feito pelo dev (cena, teclas, resultado).
10. Commits pequenos, no padrão Conventional Commits.
11. Depois do merge de uma área: abrir a passagem dela no Santuário e regenerar o mapa do mundo.
