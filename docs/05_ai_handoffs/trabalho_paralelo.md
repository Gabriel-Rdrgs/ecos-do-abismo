# Trabalho em paralelo (17/12): quem mexe em quê

Três chats de código trabalham ao mesmo tempo, cada um na sua branch, saindo da `master`. O dev mescla um por vez,
depois de conferir (checklist no fim). **Ordem de merge: A → B → C.**

| Chat | Branch | Frente |
|---|---|---|
| A | `feat/santuario-polish` | Santuário (arco da Liriel, etapas 1–2, e polimento) |
| B | `feat/inimigos-npcs` | inimigos, NPCs, o sistema de armas (`WeaponData`) e o Machado |
| C | `feat/cenario` | cenário fora do Santuário (Ruínas, props e efeitos comuns) e as Lâminas Gêmeas |

## Donos (só o dono edita; os outros só leem)

**A — Santuário**
- `scenes/world/santuario/**`, `scenes/world/santuario_backdrop.tscn`, `scenes/world/santuario_foreground.tscn`
- `tools/levels/build_santuario.gd`, `tools/levels/santuario/**`, `scripts/world/santuario_*.gd`
- `assets/sprites/world/santuario/**`, `assets/tilesets/santuario/**`, sons novos do Santuário em `assets/audio/`
- Arco da Liriel: `data/talks/liriel.tres`, `data/dialog/liriel_*.tres`, `data/dialog/*_esquecido.tres`,
  `scripts/systems/rite_of_relief.gd` (Rito do Alívio)

**B — Inimigos e NPCs**
- `scenes/enemy/**`, `scripts/enemy/**`, `assets/sprites/enemy/**`
- `scenes/npc/**`, `scripts/npc/**`, `assets/sprites/npc/**` (exceto o trecho do rito em `talking_npc.gd`, ver abaixo)
- Falas e conversas dos NPCs, **menos** as da Liriel (acima) e as `*_esquecido`
- Sistema de armas: `scripts/player/**`, `scripts/systems/combat_calculator.gd`, `scripts/systems/weapon_data.gd`
  (novo), `data/weapons/**` (novo), o menu da Âncora (`scripts/ui/rest_menu.gd`, `memory_panel.gd`)
- Machado: `scenes/world/weapon_stone.tscn` + `scripts/world/weapon_stone.gd` (novos)

**C — Cenário**
- `scenes/world/ruinas/**`, `tools/levels/build_ruinas_v2.gd`, `tools/levels/ruinas_v2/**`
- `scenes/world/ruin_*.tscn`, `scripts/world/ruin_*.gd`, `assets/sprites/world/ruinas/**`, `assets/tilesets/ruinas/**`
- Props e efeitos de cenário **novos** em `scenes/world/` e `scripts/world/` (fora os listados de A e B)
- `assets/shaders/**`, `assets/vfx/ambiente/**`, `tools/map/**`, `tools/art/**`
- Lâminas Gêmeas: `scenes/world/twin_blades_tomb.tscn` + `scripts/world/twin_blades_tomb.gd` (novos)

## Arquivos compartilhados (mudança mínima, sempre avisada no commit e no resumo ao dev)
| Arquivo | Quem pode | Regra |
|---|---|---|
| `scripts/autoload/game_manager.gd` | A: hooks do rito em `begin_level`, `on_player_death`, `clear_flag`. B: a arma no save (`_player_data` / `_apply_player_data`) | só nesses trechos |
| `scripts/systems/npc_talks.gd` | A (o "esquecido" do rito) | B não mexe nesta rodada |
| `scripts/npc/talking_npc.gd` | A: só o menu do rito (`open_rite`, opção `&"rite"`). B: o resto | B não reescreve `open_menu` |
| `scenes/world/checkpoint.tscn`, `scripts/world/checkpoint.gd` | A (a chama da Âncora) | C e B não mexem |
| `scripts/autoload/audio_manager.gd` | A: a entrada `&"santuario"` de `AMBIENCE`. B e C: só **acrescentar** linhas novas em `AMBIENCE`/`MUSIC`/sons | nunca mudar as dos outros |
| `tools/levels/level_builder.gd` | A e C | só **funções novas no fim do arquivo**; não mudar as que existem |
| `scripts/systems/item_catalog.gd` (`ORDER`) | B e C | cada um acrescenta o seu id **numa linha nova, no fim da lista** |
| `data/world_map.tres` | quem mexe em geometria de sala | gerado: em conflito, rode `tools/map/build_world_map.gd` de novo depois do merge |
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
