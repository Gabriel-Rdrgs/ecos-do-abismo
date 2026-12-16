# Tech Design — Ecos do Abismo

## Objetivo
Definir a organização técnica do projeto em Godot 4, incluindo estrutura de pastas, responsabilidades por sistema, convenções e prioridades de implementação.

---

## Stack
- Engine: Godot 4
- Linguagem: GDScript
- Tipo de jogo: 2D Metroidvânia com elementos Souls

---

## Estrutura de pastas atual
```
res://
├── scenes/
│   ├── player/
│   ├── enemy/
│   ├── ui/
│   ├── world/          (test_rooms/: salas de teste da transição)
│   ├── cutscenes/      (intro.tscn)
│   └── projectiles/
├── scripts/
│   ├── player/
│   ├── enemy/
│   ├── ui/
│   ├── cutscene/       (motor de cutscene: dados + tocador)
│   └── world/
├── data/            (lore/, items/, memories/, cutscenes/: recursos .tres editáveis no Inspector)
├── assets/          (tilesets/: TileSet e texturas do cenário; cutscenes/: artes da intro e da visão)
├── tests/           (testes headless)
└── docs/
```

## Estrutura de pastas desejada
```
res://
├── scenes/
│   ├── player/
│   ├── enemies/
│   ├── ui/
│   ├── world/
│   ├── combat/
│   ├── projectiles/
│   └── test/
├── scripts/
│   ├── player/
│   ├── enemies/
│   ├── ui/
│   ├── combat/
│   ├── systems/
│   └── world/
├── autoloads/
├── assets/
│   ├── sprites/
│   ├── textures/
│   ├── vfx/
│   └── ui/
└── docs/
```

---

## Sistemas e arquivos principais

### Player
- `scenes/player/player.tscn` — cena principal do player
- `scripts/player/player.gd` — controller principal (movimento, input, integração)
- `scripts/player/player_abilities.gd` — `class_name PlayerAbilities`, nó `Abilities`: habilidades ganhas no mundo (`DASH`). `has(id)`, `unlock(id)` (sinal `ability_unlocked`), `to_list()`/`from_list()` para o save (`"abilities"` em `_player_data`). Export `starting_abilities` vazio: o jogo começa **sem Dash** (`player_dash.gd` ignora a tecla até ganhar). A `test_level` libera o Dash no `_ready` (depois do `begin_level`).
- `scripts/player/player_stats.gd` — atributos, nível (`level`) e fórmulas; `to_dict()`/`from_dict()` para o save. O player usa uma **cópia** (`stats.duplicate()` no `_ready`) e `apply_stats()` recalcula vida, stamina e mana máximas.
- **Mana x Eco** (são recursos diferentes):
  - **Mana** (`current_mana`/`max_mana`, sinal `mana_changed`): só para magia. Enche ao descansar e ao renascer.
  - **Eco** (`eco`, sinal `eco_changed(amount)`, `add_eco()`): ganho ao matar inimigos (`EnemyBase.eco_reward`: Oco 40; o dummy de treino não dá). Sem limite. Ao morrer, todo o eco carregado vai para a sombra; recuperar a sombra devolve. Será usado para subir de nível.
- `scripts/player/player_jump.gd` (`class_name PlayerJump`, nó `Jump` com `CoyoteTimer` e `BufferTimer`) — pulo. O player chama `jump.update(pode_agir)` a cada quadro de física, antes do `move_and_slide`.
  - Aperto de `jump` liga o `BufferTimer` (`buffer_time` 0,12 s); pula se estiver no chão ou com o `CoyoteTimer` correndo (`coyote_time` 0,1 s, ligado ao sair do chão sem pular). Custa `jump_stamina_cost`, não pula durante o dash.
  - **Altura variável:** soltar `jump` enquanto sobe de um pulo multiplica `velocity.y` por `jump_cut_factor` (0,5): toque ~40 px, segurando ~110 px (altura de sempre, então os vãos das salas não mudam).
  - `end_jump()` impede o corte quando outra coisa manda no movimento vertical: pogo (`player_combat`), dash (`player_dash`) e empurrão de dano (`player_defense`).
- `scripts/player/player_hazard.gd` (`class_name PlayerHazard`, nó `Hazard` com `SafeTimer` e `ReturnTimer`) — perigos que não matam. `update()` depois do `move_and_slide`: no chão com chão firme sob os dois lados do corpo (raios para a Layer 16 a ±`edge_margin`) por `safe_delay` (0,15 s) e sem perigo a menos de `hazard_margin` (40 px; nós do grupo `hazard` com `danger_rect()`) → grava `safe_position`. `hit(dano)`: `take_damage` direto (sem i-frames), congela (`is_returning`, entra no `busy` do player) por `return_time` (0,35 s), leva para `safe_position` e chama `defense.start_invulnerability()`. Sinais `return_started`/`return_finished` (o visual some e volta). `reset(pos)` no `move_to_spawn`.
- `scripts/player/player_combat.gd` — ataque físico. Liga a `AttackArea` durante o golpe e causa dano só em `HurtBox`.
  - Direção do golpe (`attack_direction`, `Vector2i`) lida no início: `move_up` (W/↑) → cima; `move_down` (S/↓) **no ar** → baixo; senão lado (espelhado por `facing_direction`). A forma da hitbox é uma cópia própria (`duplicate()`) e muda de posição/tamanho: lado = a da cena (34, −8; 52×28), cima `UP_OFFSET`/`UP_SIZE`, baixo `DOWN_OFFSET`/`DOWN_SIZE`.
  - **Pogo:** golpe para baixo que acerta uma `HurtBox` põe `velocity.y = pogo_velocity` (−400, export; 0 desliga) e devolve o dash (`can_dash`). No máximo um quique por golpe.
  - **Stamina do pogo:** `hit_delay` = tempo do golpe até o acerto (pelo `AttackDurationTimer`); preciso se ≤ `pogo_precise_window` (0,08 s). `CombatCalculator.calculate_pogo_refund(custo, preciso, fração, repetido)` devolve `round(custo × fração)` (obstáculo `pogo_obstacle_refund` 0,85; inimigo `pogo_enemy_refund` 0,5), ou 0 se atrasado ou se for o mesmo inimigo do quique anterior (`_last_pogo_enemy`, zera ao tocar o chão). Obstáculo = pai `BreakableWall` ou área no grupo `pogo_obstacle` (para os espinhos).
  - Sinais `attack_started(direction)` (o visual cria o corte girado) e `pogo_bounced(point, precise)` (anel menor e apagado se não for preciso): o visual toca a animação `pogo`, cria `scenes/vfx/vfx_pogo_ressonancia.tscn` no ponto (no mundo) e dá um flash no corpo. O `player_visuals.gd` toca `attack_up`/`attack_down` no golpe (se não existirem, usa `attack`).
  - Folha `ecovagante_sheet.png`: 6 colunas × 12 linhas, célula 284×299, linha de base 287 (`offset` do Sprite2D = −137,5). Linhas 9–11: `attack_up` (quadros 54–57), `attack_down` (60–62), `pogo` (66–68).
- `scripts/player/player_magic.gd` — cast do Dardo de Eco
- `scripts/player/player_dash.gd` — dash horizontal com custo de stamina
- `scripts/player/player_rest.gd` (`class_name PlayerRest`, nó `Rest` com `StandTimer`) — o player na Âncora de Eco: `begin(face_x)` ajoelha virado para o altar, `stand_up()` levanta (0,35 s), `cancel()`. Sinais `rest_started`, `stand_started`, `rest_ended`. Enquanto `is_resting`: estado `REST`, sem input, parado e **sem levar dano**. O tempo da sequência é decidido pela Âncora.
- `scripts/player/player_memories.gd` (`class_name PlayerMemories`, nó `Memories`) — magias e relíquias (GDD 7.5): `known`, `equipped`, `extra_slots`; `capacity()`, `used_slots()`, `equip_block_reason(id)`, `equip/unequip`, `learn`, `add_slot`, `active_spell()`, `cycle_spell()` (ação `switch_spell`, **R**), `modifier(efeito)` (multiplicador das relíquias equipadas: `eco_gain` no `GameManager.on_enemy_killed`, `stamina_regen` no player, `amber_heal` no `PlayerAmber`). Sinais `memories_changed`, `active_spell_changed`. `to_dict()/from_dict()` para o save.
- `player_magic.gd` conjura `memories.active_spell()`: custos de mana/stamina da `MemoryData`, cena do projétil da `MemoryData`. (Saíram `spell_scene`, `spell_mana_cost` e `spell_stamina_cost` do player.)
- `scripts/player/player_residual.gd` (`class_name PlayerResidual`, nó `Residual` com `WindowTimer`) — **Eco Residual** (GDD 7.4):
  - `take_damage` (sem morrer) chama `on_damaged(dano)`: soma no residual e reinicia a janela (`window_time` 2 s).
  - `PlayerCombat` chama `on_hit_dealt(dano)` quando a **espada** acerta uma HurtBox: cura `recover_ratio` (25%) do dano causado (mínimo 1), até o residual acabar. A magia não conta.
  - `player.heal()` chama `fit_to_missing_hp()` (o residual nunca passa da vida que falta). Morte, descanso e renascimento zeram.
  - Sinais: `residual_changed(amount)` → `HudBar.set_residual()` da barra de vida (o rastro fica em vida + residual durante a janela); `recovered(amount)` → brilho na barra (`HudBar.flash()`) e brilho teal no sprite.
- `scripts/player/player_amber.gd` (`class_name PlayerAmber`, nó `Amber` com `UseTimer` e `RecoverTimer`) — cura com **Lascas de Âmbar** (GDD 7.4), ação `heal` (tecla **Q**):
  - Só usa no chão, fora de ataque/dash/magia/dano e com vida abaixo do máximo. Gasta a lasca na hora; o player fica no estado `HEAL` (animação `heal`, linha 7 da folha), sem outras ações, andando a `heal_move_factor` (25%) da velocidade.
  - Depois de `use_time` (0,45 s, quando a lasca se esfarela na arte) chama `player.heal(heal_amount)` (150 HP) e emite `heal_applied`; depois vem `recover_time` (0,3 s) ainda travado. Dano **antes** da cura interrompe (sem cura, lasca perdida); dano na recuperação só corta a animação.
  - `base_shards` = 3; cada Veio de Âmbar soma 1 (`upgrades`, vai no save como `amber_upgrades`). Recarrega em `player.rest()` e `player.respawn()`.
  - Sinais: `shards_changed(current, maximum)` (HUD troca o ícone cheio/gasto), `heal_started`, `heal_applied(healed)` (visual: `scenes/vfx/vfx_cura_ambar.tscn` na runa do peito), `heal_finished`, `heal_interrupted`.
  - Arte: `assets/ui/hud/icone_ambar.png` / `icone_ambar_gasto.png`, `assets/sprites/world/ambar_veio.png`, `assets/vfx/vfx_cura_ambar.png` e a linha `heal` da folha do player, geradas por `build_amber()`, `build_vfx()` e `build_player_sheet()` (tira com recorte de acento âmbar, `EMBER`).
- `scripts/player/player_defense.gd` (nó `Defense`) — escuta a `HurtBox` do player. Ignora golpes durante o dash e por `invulnerability_time` (0,6 s) após levar dano; aplica knockback (`knockback_velocity`, `knockback_time`, flag `player.is_knocked_back`) e chama `player.take_damage()`. Emite `invulnerability_changed(active)` (o visual pisca). `kill()` ignora i-frames.
- `scripts/player/player_visuals.gd` (nó `Visuals`) — escuta `state_changed` e `facing_changed` e toca as animações do `AnimationPlayer`; na morte cria `scenes/player/player_corpse.tscn` (animação de morte que some sozinha)

### Estados e animação do player
- `player.gd` tem `enum State { IDLE, RUN, JUMP, FALL, ATTACK, DASH, CAST, HURT, DEAD, HEAL, REST }`, calculado a cada frame em `_compute_state()` por prioridade: DEAD > REST (ajoelhado na Âncora) > HURT (`HurtTimer`, 0,25 s) > HEAL > DASH > ATTACK (enquanto `can_attack` é falso: golpe + recuperação) > CAST (enquanto `can_cast_spell` é falso) > JUMP/FALL > RUN > IDLE. Mudanças emitem `state_changed(previous, current)`.
- Visual: `Sprite2D` com `assets/sprites/player/ecovagante_sheet.png` (6 colunas × 9 linhas: idle, run, jump, attack, dash, cast, hurt/death, heal, rest). Célula 284×212, pés na linha 208. `offset = (0, -102)` coloca os pés na origem do Sprite, que fica em `(0, 28)` (base da colisão). Escala 1/3: 192 px na folha → **64 px no jogo**.
- Colisão do player: 20×56. Pulo: `jump_velocity = -460` (~110 px de altura).
- Animações no `AnimationPlayer` do `player.tscn` (track discreto em `Sprite2D:frame`). Descanso (linha 8 da folha, quadros 48–53): `rest` (ajoelhar, 48–51), `rest_loop` (respirando, 52–53, em loop; o `AnimationPlayer` fica `Always` enquanto descansa para respirar com o menu aberto) e `rest_stand` (51 → 48). Ataque: espada estendida de 0,04 a 0,27 s, cobrindo a hitbox ativa (0 a 0,15 s).

### UI
- `scenes/ui/hud.tscn`
- `scripts/ui/hud.gd` — recebe sinais do player e do `GameManager`. Canto superior esquerdo (a HUD desenha 1:1 na janela 1152×648):
  - `Root/Medallion` (80 px, `assets/ui/hud/medalhao.png`) com `CrystalGlow` (brilho teal aditivo pulsando). Com eco perdido na sombra (`GameManager.eco_lost`) o brilho some e o medalhão escurece; volta em `eco_recovered`.
  - `Root/Bars`: `HPBar`, `StaminaBar`, `ManaBar` (instâncias de `hud_bar.tscn`).
  - `Root/EcoRow`: ícone do eco + número que conta ao ganhar (Tween de 0,6 s) e muda na hora ao perder. Números com os recursos OpenType `lnum`/`tnum` da fonte (o 0 da Alegreya SC parecia um "o").
- `scenes/ui/hud_bar.tscn` + `scripts/ui/hud_bar.gd` (`class_name HudBar`): `set_values(current, maximum)`.
  - Camadas: `Back` (fundo escuro) → `Trail` (rastro claro) → `Fill` (`TextureProgressBar` com `nine_patch_stretch`) → `Frame` (`NinePatchRect`, margens 17/6/17/5).
  - Comprimento = máximo × `px_per_point` (vida 0,75, stamina 1,1, mana 0,9), entre `min_width` e `max_width`: subir atributo alonga a barra.
  - Rastro: ao perder, espera `TrailTimer` (0,4 s) e encolhe em `trail_shrink_time` até valor + residual; ao ganhar acompanha na hora. `set_residual(amount)` (só a barra de vida) segura o rastro enquanto há Eco Residual.
- Arte em `assets/ui/hud/` (gerada por `build_hud()` em `tools/art/process_art.py` a partir de `assets/source/hud_*.jpg`).
- `scenes/ui/title_screen.tscn` + `scripts/ui/title_screen.gd` (`class_name TitleScreen`) — **cena principal do jogo** (`run/main_scene`). Fundo das ruínas escurecido, logotipo, partículas teal subindo (`EchoMotes`, `CPUParticles2D`), botões "Continuar" (só aparece se `SaveManager.has_save()`; vem selecionado), "Novo jogo", "Créditos" e "Sair".
  - "Créditos": escurece e troca para `credits_scene` (`scenes/ui/credits_screen.tscn`).
- `scenes/ui/credits_screen.tscn` + `scripts/ui/credits_screen.gd` (`class_name CreditsScreen`, montada em código): Ruínas escurecidas, partículas teal e os nomes subindo (`scroll_speed` 42 px/s; segurar J/Espaço/Enter acelera ×5; Esc/Start/E volta ao título). No fim, "Obrigado por jogar." e volta sozinha ao título. Toca o ambiente `ruinas` (com "Ruinous Laments"). Inclui no fim a licença MIT da Godot (`Engine.get_license_text()`).
  - Texto em `scripts/ui/credits_data.gd` (`CreditsData.LINES`, linhas `[tipo, texto]`: secao/nome/linha/nota/espaco). Manter igual a `docs/creditos.md`.
  - `scenes/ui/credits_ending.tscn`: a mesma cena com `ending = true` — antes da rolagem, o letreiro "Fim da demonstração / Ruínas Cinzentas".
- **Golpe pesado** (`player_combat.gd`, `try_heavy_attack()`): só de lado (no chão ou no ar), nunca quica. Preparo `heavy_windup` 0,28 s (Timer `HeavyWindupTimer` criado em código; sinal `heavy_windup_started`) → hitbox `heavy_active` 0,16 s (`attack_started`) → recuperação `heavy_recovery` 0,42 s. Hitbox = a de lado × `heavy_reach` (1,5 × 1,4), com a borda perto do corpo no lugar. Dano `CombatCalculator.calculate_heavy_damage()` = físico × `HEAVY_MULTIPLIER` (1,35: proporcional ao leve, 4 leves ≈ 3 pesados). 20 de stamina. No chão anda a `heavy_move_factor` (0,15) e não vira durante o golpe. `interrupt_heavy()` (chamado em `Player.take_damage`) cancela no preparo (`heavy_interrupted`). Visual (`player_visuals.gd`): animação `attack_heavy` montada em código (`_build_heavy_animation`, segue os tempos do PlayerCombat) com os 6 quadros da tira do dev: linha 14 da folha (quadros 84–89, `build_player_extra_rows()` no `process_art.py`, lista `PLAYER_EXTRA_ROWS`: golpe pesado, as 3 cenas de misericórdia e o parry, linhas 14–18; a folha tem 19 linhas, `vframes = 19` no player e no `player_corpse`); o quadro de extensão entra junto com a hitbox, corpo acende em teal, corte 1,55× (`HEAVY_SLASH_*`). Sons `heavy_windup`, `heavy_swing`, `heavy_hit` (este junto do `hit`). Teste: `tests/heavy_attack_check.gd`.
- `scripts/world/demo_end.gd` (`class_name DemoEnd`, Area2D `Exits/FimDaDemo` na passagem à direita da sala 9, criada por `demo_end()` no gerador): ao entrar, salva (`GameManager.save_progress()`), o player sai andando, a tela escurece (1,6 s) e abre `credits_ending.tscn`. "Continuar" depois volta do último descanso.
  - Mouse e teclado: ações padrão `ui_up`/`ui_down`/`ui_accept` (setas, Enter, Espaço). Mouse por cima dá foco ao botão, então há um só "selecionado".
  - Botão selecionado: texto teal e placa clara (estilo `hover` aplicado como `normal` enquanto tem foco).
  - "Novo jogo": escurece (`Fade`, 0,5 s), chama `GameManager.new_game()` e troca para `first_scene` (export, hoje `test_level.tscn`).
  - "Continuar": escurece e chama `GameManager.continue_game()` (se o save sumiu nesse meio-tempo, vira "Novo jogo").
  - F6 no editor continua abrindo direto a cena aberta; F5 abre o título.
- `scenes/ui/pause_menu.tscn` + `scripts/ui/pause_menu.gd` (`class_name PauseMenu`, CanvasLayer layer 10, `process_mode = Always`): ação `pause` (**Esc** / **Start** no controle) abre/fecha e pausa a árvore (`get_tree().paused`). "Continuar", "Som", "Voltar ao título" e "Sair do jogo" (os dois últimos chamam `GameManager.save_progress()` antes). Ignora o Esc se o jogo já foi pausado por outro menu (`get_tree().paused` e o próprio menu escondido). Cada fase instancia o seu (na `test_level`, nó `PauseMenu`).
- `scenes/ui/rest_menu.tscn` + `scripts/ui/rest_menu.gd` (`class_name RestMenu`, CanvasLayer layer 11, `process_mode = Always`, grupo `rest_menu`): menu da Âncora de Eco. `open(player)` pausa o jogo e anima a entrada (tela escurece, título desce, botões sobem um a um, 0,45 s); `close()` some em 0,25 s e só então despausa e emite `closed`. Troca de tela com fade de 0,2 s. `show_banner(texto)`: letreiro no nó `Banner` (fora do `Root`), 1,6 s, sem pausar.
  - `Root/Main`: "Subir de nível", "Memórias (em breve)" (desativado), "Levantar".
  - `Root/LevelPanel`: cabeçalho (nível, eco, custo do próximo), linhas dos 6 atributos montadas em código (`_build_stat_rows`: botão da linha com foco + botões −/+ só de mouse), efeitos (`_build_effect_rows`: vida, stamina, mana, dano da espada, dano do Dardo), dica do atributo com foco, "Confirmar"/"Voltar".
  - Teclado: ↑↓ escolhe o atributo, ←→ tira/põe ponto (Enter também põe). Esc volta do painel; na tela principal, levanta.
  - Pontos ficam em `_pending` até "Confirmar": aí `Leveling.apply()` e `GameManager.save_progress()`.
- `scenes/ui/memory_panel.tscn` + `scripts/ui/memory_panel.gd` (`class_name MemoryPanel`), filho do `RestMenu/Root`: tela de Memórias. Losangos de espaço no topo, lista (Magias / Relíquias, linhas montadas em código), detalhes da selecionada (tipo, espaços, mana/stamina/dano, requisito, descrição, estado) e "Voltar" (sinal `back`). Enter/clique equipa ou tira na hora e salva; sem espaço ou sem requisito, aviso vermelho. Esc volta (tratado pelo `RestMenu`).
- `scripts/systems/memory_data.gd` (`class_name MemoryData`, Resource): `id`, `display_name`, `kind` (SPELL/RELIC), `slot_cost`, `description`; magia: `spell_scene`, `mana_cost`, `stamina_cost`, requisitos; relíquia: `effect` + `effect_value`. Arquivos em `data/memories/<id>.tres`; `MemoryCatalog.find(id)` carrega pelo id (é o id que vai no save).
  - `lore` (multiline): trecho poético sobre a origem da memória; a tela de Memórias mostra entre aspas, em teal apagado, abaixo da `description` (nó `Columns/Detail/Lore`). A descrição diz o que faz; a lore diz o que é.
- `scenes/world/memory_pickup.tscn` + `scripts/world/memory_pickup.gd` (`class_name MemoryPickup`, Area2D Layer 0 / Mask 1): memória perdida no mundo. `memory_id` vazio = Fragmento de Memória (+1 espaço). Ao tocar: aprende, `GameManager.register_collected`, cerimônia `ItemGetSequence` e depois o letreiro (`RestMenu.show_banner(título, subtítulo)`). Arte: `assets/vfx/vfx_memoria_perdida.png` em loop (6 quadros), levemente tingida (relíquia dourada, fragmento mais claro). Na `test_level`: nó `Memories`.
- `scenes/projectiles/lanca_cristalina.tscn`: `EcoProjectile` com `pierce = true` (acerta cada alvo uma vez, só some no cenário), 340 px/s, 70 + INT×0,9. Arte: `assets/vfx/vfx_lanca_cristalina.png` (4 quadros em loop, escala 0,26).
- HUD: `Root/SpellIcon` + `Root/SpellLabel` mostram a magia ativa ("[R]" se há mais de uma).
- Ícones das memórias: `assets/ui/memorias/icone_<id>.png` (64×64, `build_memories()` no `process_art.py`), no campo `icon` da `MemoryData`; usados na lista, nos detalhes e na HUD.
- `MenuButtons.compact_style(control, estado)`: placa do botão com margem menor, para linhas de lista.
- `scripts/systems/leveling.gd` (`class_name Leveling`, estática como o `CombatCalculator`): `cost(nível)` = 80 × 1,1^(nível−2), `total_cost(nível_atual, níveis)`, `apply(player, pendentes) -> bool` (gasta o eco, soma os atributos e o nível, chama `player.apply_stats()`). Nomes e dicas dos atributos (`STAT_NAMES`, `STAT_HINTS`).
- A HUD tem `process_mode = Always` para animar durante os menus.
- `scripts/ui/menu_buttons.gd` (`MenuButtons.setup(buttons)`): mouse dá foco e o botão com foco ganha a placa clara. Usado pelo título, pela pausa e pela Âncora.
- Estilo dos botões no `tema_padrao.tres` (placa de pedra como `StyleBoxTexture`; fonte 26).

### Inimigos
- **Postura e atordoamento** (combate_v2.md, seção 2):
  - `scripts/systems/posture_component.gd` (`class_name PostureComponent`, nó `Posture` no inimigo): `max_posture`, `stun_time`, `regen_delay`, `regen_rate`. `take(valor)` tira postura; depois de `regen_delay` s sem apanhar ela volta (`_physics_process` ligado só enquanto enche). Zerou: `broken`, `is_stunned` por `stun_time` s; `end_stun()` (tempo ou misericórdia) enche de novo e emite `recovered`. Sinal `posture_changed(current, max)`. Timers criados em código (`RegenDelayTimer`, `StunTimer`).
  - A `HurtBox` ganhou o sinal `hit(amount, source_position, posture_damage, heavy)` (sai antes do `hurt`); `take_damage()` aceita `posture_damage` e `heavy` (padrão 0 / false: magia e ataques inimigos não mexem na postura). O `EnemyBase` escuta `hit` (`_on_hit`): o dano passa por `CombatCalculator.calculate_stagger_damage()` (× 1,5 atordoado; pesado atordoado = **golpe de misericórdia**, × 2,5, acaba o atordoamento, sinal `mercy_struck`, som `mercy_strike`, hitstop 0,18 s, faísca dupla) e vai para `_on_hurt`; depois tira a postura. `_ignores_hits()` (filhas) bloqueia dano e postura.
  - Atordoado (`is_stunned`): a IA (`_ai_process`) não roda, o corpo fica dourado (`STUN_TINT`), som `posture_break`, sinais `stunned` / `stun_ended`. Filhas sobrescrevem `_on_stunned()` (cancelam o golpe: `StateTimer` parado, hitbox desligada) e `_on_stun_ended()`.
  - Valores: Oco 40 (1,5 s), Mariposa 24 (1,5 s, para no ar), Guardião 160 (1 s, `regen_delay` 2,5, estado novo `STAGGER` no fim do enum, animação de recuperação; a troca de fase cancela o atordoamento e ajoelhado não perde postura). Golpe leve 12, pesado 30 (`CombatCalculator.SWORD_POSTURE` × `HEAVY_POSTURE_MULTIPLIER`).
  - **Golpe de misericórdia encaixado:** `scripts/player/player_mercy.gd` (`PlayerMercy`, nó `Mercy` do player). O `player.gd` chama `mercy.try_start()` no golpe pesado; sem alvo, sai o golpe pesado comum. Alvo: inimigo do grupo `EnemyBase.STUNNED_GROUP` (entra ao quebrar a postura), na frente, até `reach` (64) + `mercy_distance` e `mercy_reach_y` de altura; player no chão. Cena: `PlayerTransition.hold()` (sem input e sem dano), `enemy.begin_mercy()` (fim do atordoamento, inimigo posto a `mercy_distance` na frente e `mercy_height` de altura, virado para o player, `in_mercy`: IA parada e golpes ignorados), `ImpactTimer` (`mercy_impact_time`) → `enemy.receive_mercy(CombatCalculator.calculate_mercy_damage())` (pesado × 2,5, sem knockback, feedback de misericórdia) → `EndTimer` (`mercy_length`) → `enemy.end_mercy()`: vivo fica `is_knocked_down` por `knockdown_time`, emite `getting_up`, levanta em `getup_time` e `got_up` (volta a agir via `_on_stun_ended`). Ganchos nas filhas: `_on_mercy_started/_hit`, `_on_getting_up`, `_on_mercy_survived()` (o chefe devolve false se o golpe o levou à troca de fase). Exports por inimigo no grupo "Golpe de misericórdia" (`mercy_kind`: oco/mariposa/guardiao). Sinais do `PlayerMercy`: `started(enemy)`, `impact(enemy)`, `finished` — o `PlayerVisuals` monta `mercy_<tipo>` no tempo do inimigo (`MERCY_FRAMES`: quadros e índice do impacto; linhas 15–17 da folha, quadros 90–107), o `PlayerAudio` toca o preparo e a `GameCamera` aproxima (`mercy_zoom` 1,18). Inimigos: `mercy_fall`/`mercy_getup` com as linhas próprias das folhas (`StunAnimation.add`): Oco linhas 7–8 (quadros 42–46 / 48–51, `vframes` 9), Mariposa linhas 5–6 (30–34 / 36–39, `vframes` 7; cai com `death_gravity` e volta a voar), Guardião linhas 21–22 da folha (`ROWS`/`ANIMS` `mercy_fall`/`mercy_getup`). Tiras em `assets/source/*_misericordia_*_tira.jpg`. Caído/ajoelhado, a arma no chão fica mais baixa que o corpo no desenho (perspectiva): o corte desce esses quadros para o corpo encostar no chão (Oco: 7º item de `OCO_ANIMS`; Guardião: `GUARD_DY_BY_ANIM`, por isso a célula tem 24 px a mais embaixo). Contra o Guardião, `PlayerVisuals.MERCY_LIFT` soma ao desenho um salto extra (trilha `Sprite2D:position`, para a frente e para cima, por quadro) para a lâmina entrar no peito dele; o fim da cena devolve o sprite ao lugar.
  - **Parry (U / LB):** `scripts/player/player_parry.gd` (`PlayerParry`, nó `Parry` do player). Só no chão e de frente (`behind_tolerance` 10 px). Apertar gasta `stamina_cost` (10) e abre a janela (`window` 0,12 s, `WindowTimer`), parado no lugar; durante o parry o `player.gd` não aceita outras ações (`busy`). Quem bate pergunta antes: `EnemyBase.strike(area, dano, parryable)` chama `HurtBox.try_parry(atacante)`, que chama o `parry_handler` que o `PlayerParry` pôs na HurtBox do player (inimigos não têm). Aparado: sem dano, metade da stamina de volta (`success_refund` 0,5), hitstop 0,11 s, sinal `succeeded(atacante)`, e `deflect_time` (0,2 s) ainda aparando (golpes de duas hitboxes); o atacante recebe `receive_parry()`: postura − `CombatCalculator.calculate_parry_posture(max, parry_posture_ratio)` (Oco 1 = atordoa na hora, golpe de misericórdia liberado; Mariposa 0,6 = falta um golpe, e `EnemyMoth._on_parried` acaba o mergulho e a empurra para trás (`parried_push_speed`); Guardião 0,34 = 3 parries) e, se a postura aguentou, `_on_parried()` (o Guardião para o golpe e recua no estado `PARRIED`, `parry_recoil_time` 0,55 s). Janela sem golpe: `whiffed`, `whiff_recovery` (0,5 s) preso e vulnerável. Apanhar durante o parry chama `interrupt()`. Aparáveis: corte do Oco, mergulho da Mariposa, golpe largo e revés do Guardião (`BossGuardiao.is_parryable()`); não aparáveis: investida, ascendente e onda (`UNPARRYABLE_WINDUPS`: no aviso o corpo pulsa em laranja, brilho laranja no elmo e som `unparryable`). Visual: `PlayerVisuals.PARRY_*_FRAMES` (linha 18 da folha, quadros 108–112: guarda 108, aparou 109–110, errou 111–112), animações `parry_guard`/`parry_deflect`/`parry_whiff` montadas em código com os tempos do `PlayerParry`; tira em `assets/source/ecovagante_parry_tira.jpg` (outra escala: 6º item de `PLAYER_EXTRA_ROWS`); faísca `scripts/vfx/parry_spark.gd` (`ParrySpark`, desenhada em código, também usada no brilho laranja); som `parry` (`PlayerAudio`). Sons gerados por `tools/audio/gen_sfx_pesado.py`.
  - Animação de atordoado: linha `stun` das folhas do Oco (quadros 36–39) e da Mariposa (24–27) — `scripts/enemy/stun_animation.gd` (`StunAnimation.add_to`) cria em código `stun` (quadros 1–2, uma vez) e `stun_loop` (3–4, em laço); os visuais tocam no sinal `stunned` e voltam à animação do estado no `stun_ended`; atordoado, apanhar não troca a pose. Guardião: linha `stagger` (20) da folha, animações `stagger` + `stagger_loop` (`CELL` 252×240). Tiras em `assets/source/*_atordoad*_tira.jpg`, cortadas pelo `process_art.py` (`OCO_ANIMS`, `MOTH_ANIMS`, `GUARD_ANIMS`; a do Guardião veio em outra escala: `GUARD_STAND_SRC_BY_ANIM`).
  - `scripts/ui/posture_bar.gd` (`PostureBar`, nó na cabeça do Oco e da Mariposa): barrinha 38×3 dourada que encolhe das pontas para o meio, só com a postura danificada; atordoado fica branco-dourada, pulsando, encolhe com o tempo do atordoamento e mostra três faíscas girando. O chefe mostra a postura numa faixa fina embaixo da barra de vida (`BossHealthBar.posture_ratio()`).
- `scenes/world/spikes.tscn` + `scripts/world/spikes.gd` (`@tool`, `class_name Spikes`) — espinhos. Origem no canto de baixo à esquerda, em cima do chão; `width_tiles`. Cria `DamageArea` (Mask 1 + 8; HurtBox de inimigo → `HazardKill.try_kill`, morte na hora; corpo do player → `player.hazard.hit(CombatCalculator.calculate_hazard_damage(damage))`, `damage` fixo 85 — decisão de 15/12: não é fração da vida, quem sobe Vigor aguenta mais) e `PogoBox` (`HurtBox` na Layer 8, grupo `pogo_obstacle`, um pouco mais alta que as pontas). Grupo `hazard` + `danger_rect()`. `spike_height` 26 px. Visual: `assets/sprites/world/ruinas/espinhos_tira.png` (744×76, 2× do jogo → 38 px de altura, afunda `SINK` 5 px no chão) repetida em `_draw`, alinhada ao mundo (`fposmod(global_position.x, largura)`); gerada por `build_spikes()` no `process_art.py` (tira contínua da IA com as pontas misturadas em 140 px para emendar consigo mesma).
- `scenes/enemy/enemy_moth.tscn` + `scripts/enemy/enemy_moth.gd` (`class_name EnemyMoth`, herda `EnemyBase`) — **Mariposa de Cinza**, voadora. Corpo `CharacterBody2D` (Layer 0 / Mask 16, `motion_mode` flutuante, `gravity` 0; ao morrer `death_gravity` e cai). HurtBox 34×24 (L8/M2), `DetectionArea` círculo 200 px (M1), `AttackHitbox` círculo 13 px (L32/M4, ligada só no mergulho), `SightRay` (M16, sem parede entre ela e o player), `StateTimer`, `CooldownTimer`.
  - Estados (`AiState`, sinal `ai_state_changed`; `CHASE` foi adicionado no fim do enum): `HOVER` (sem alvo: onda `hover_amplitude`/`hover_period` em volta de casa, passeio `hover_drift`) → `CHASE` (persegue com inércia — `chase_speed` 200, `chase_acceleration` — até o ponto `attack_offset` (80, −120) ao lado e acima do player, do lado em que já está; avisa ao chegar perto (`attack_point_radius`) ou após `max_chase_time`, se o cooldown acabou e há linha de visão) → `WINDUP` (`windup_time` 0,5 s: recua a `recoil_speed` e acompanha a corrida do player; a mira segue o player até faltar `aim_lock_time` 0,12 s e prevê a corrida dele com `aim_lead` (tempo de trava + voo, recalculado 2×); o mergulho sempre sai) → `DIVE` (linha reta, `dive_speed` 520 por até `dive_time` 0,5 s; termina ao colidir) → `RECOVER` (`recover_time`) → volta ao `CHASE` (com `attack_cooldown` 0,45 s). Só volta para casa (`RETURN`, `return_speed`) se o player ficar a mais de `lose_distance` (420 px) ou morrer.
  - Quem fica parado ou corre reto é acertado; desvia quem vira, pula ou dá dash na hora do mergulho. A área de detecção só inicia a perseguição (o player é revisto enquanto ela está em `HOVER`/`RETURN`).
  - Golpe no `WINDUP`/`DIVE` cancela (vai para `RECOVER`). Knockback nos dois eixos (`_apply_knockback` sobrescrito).
  - `scripts/enemy/enemy_moth_visuals.gd` (`EnemyMothVisuals`, nó `Visual` com `Sprite2D` + `AnimationPlayer`): animações `hover` (também no `RETURN`), `windup`, `dive` (sprite girado para `dive_direction`, desfazendo o espelho do `scale.x`), `recover`, `hurt` (não toca no aviso/mergulho) e `death` (desfaz em cinzas e some; `fade_on_death` desligado).
- `scenes/enemy/boss_guardiao.tscn` + `scripts/enemy/boss_guardiao.gd` (`class_name BossGuardiao`, herda `EnemyBase`) — **Guardião das Sombras**, chefe da sala 8. Origem nos pés; corpo 36×88 (Layer 0 / Mask 16), HurtBox 40×90 (L8/M2), `max_hp` 1000, `eco_reward` 400, dano: golpe largo 70, revés 60, onda 55, investida 65, corte ascendente 60 (2ª rodada de ajuste, 15/12: "fácil demais"), sem knockback (`_apply_knockback` vazio). `DetectionArea` 900×220 (M1) acorda o chefe (sinal `awakened`; levar golpe dormindo também acorda).
  - Estados (`State`): `DORMANT`, `WALK`, `TURN`, `SWEEP_WINDUP/SWEEP/SWEEP_RECOVER`, `BACKHAND/BACKHAND_RECOVER`, `CHARGE_WINDUP/CHARGE/CHARGE_STOP`, `RISE_WINDUP/RISE/RISE_RECOVER`, `SINK/HIDDEN/EMERGE`, `PHASE_DOWN/PHASE_UP`, `DEAD`, `ENERGY_WINDUP/ENERGY`. Sinais `state_changed`, `awakened`, `phase_changed`. Um `StateTimer` só; tempos em `@export` por golpe.
  - Escolha (em `WALK`, depois de `think_time`): `rise_pending` e `|dx| ≤ rise_range` → corte ascendente; `|dx| ≤ sweep_range` (170) → sorteio com `close_weights` (golpe largo / carregado / investida); `|dx| ≥ charge_min_distance` (200) → sorteio com `far_weights` (carregado / investida); fase 2: a cada `shadow_every` (3) decisões "longe", passo de sombra. `_pick` zera o peso do golpe que já saiu `max_repeat` (2) vezes seguidas. Player atrás → `TURN` antes.
  - Golpe largo: no aviso anda a `windup_creep_speed`; no golpe avança até `sweep_lunge_max` (140 px, o que falta para alcançar o player). `SweepHitbox` 190×56 à frente. Golpe carregado (`ENERGY_*`): parado no aviso; no golpe liga a `SweepHitbox` e instancia `GuardiaoWave`.
  - Passo de sombra: `SINK` → `HIDDEN` (poça persegue o player por `pool_track_time`, rápido o bastante para chegar, e trava a `shadow_offset` nas costas dele) → `EMERGE` → `SWEEP` direto (sem aviso extra: a poça travada é o aviso).
  - Investida dupla (fase 2): no fim do `CHARGE_STOP`, com `double_charge_chance`, vira e volta ao `CHARGE_WINDUP` com `charge_windup_again`.
  - Hitboxes `SweepHitbox` (frente, baixa), `BackhandHitbox` (atrás), `ChargeHitbox` (corpo), `RiseHitbox` (acima da cabeça), todas L32/M4, `monitoring` só no golpe; espelhadas no `_on_facing_changed`. `WallRay` (M16) freia a investida na parede.
  - Anti-pogo: escuta `PlayerCombat.pogo_bounced`; 2 quiques a até 50 px da cabeça em 2 s, ou 0,6 s com o player em cima dele → `rise_pending`.
  - Anti-esconderijo (dev, 15/12): `is_player_perched()` = player no chão de uma plataforma mais de `perch_height` (60 px) acima dos pés do chefe. Depois de `perch_limit` (1 s) lá em cima → `rise_pending`; enquanto o player continuar lá, o `_walk` não para na distância do golpe largo: vai até ficar embaixo dele (`perch_rise_range` 36 px) sem escolher outro golpe, e então faz o corte ascendente (a hitbox, ~85–195 px acima dos pés, alcança as lajes da arena, 96 px acima do chão).
  - Fases: na fase 1 o dano para em 50% (`_on_hurt` corta) e começa `PHASE_DOWN`; ajoelhado, dentro da poça (`HIDDEN`) e levantando, ignora dano e a HurtBox fica `monitorable` desligada.
  - `scripts/enemy/boss_guardiao_visuals.gd` (`BossGuardiaoVisuals`, nó `Visual`): monta um `SpriteFrames` da folha `guardiao_sheet.png` (célula 252×240, linha de base 212, constantes conferidas com o `.json` pelo teste) num `AnimatedSprite2D` em escala 0,5 (~96 px). Animações com tempo duram exatamente o tempo do estado (`play_timed`); avisos passam pelos quadros em 70% do tempo e seguram a última pose. Fase 2: `self_modulate` teal, laços 15% mais rápidos, `Smoke` (`CPUParticles2D`). Morte: `death_a` → `death_b` → some (`DeathTimer` 4,6 s).
  - `scenes/projectiles/guardiao_wave.tscn` + `scripts/projectiles/guardiao_wave.gd` (`class_name GuardiaoWave`, `Area2D` L32 / M4+16): onda do golpe carregado, 320 px/s até 700 px, colisão 26×48 rente ao chão; machuca o player uma vez (atravessa) e se desfaz na parede ou no fim do alcance. Espelha por `flip_h` e posição da forma (sem escala negativa).
  - Visual: `SlashArc` (arco `guardiao_corte.png` aberto em cada golpe; teal no carregado) e `EnergyGather` (partículas puxadas para a glaive no aviso do carregado, com o corpo pulsando em teal).
  - `scripts/ui/boss_health_bar.gd` (`BossHealthBar`, `CanvasLayer` filho `HealthBar`): nome + barra embaixo da tela, montada por código; escuta `awakened`, `health_changed`, `died`.
  - Folha `assets/sprites/enemy/mariposa_sheet.png` (6 colunas × 4 linhas, célula 214×244, escala 1/3 no jogo): `hover` 0–3, `windup` 6–8, `dive` 12–13, `hurt_death` 18–22 (18 tonta, 19 dano, 20–22 morte). Centro do corpo no centro da célula. Gerada por `build_moth_sheet()` (`MOTH_ANIMS`: escala por tira e deslocamento olho → corpo).
- `scenes/enemy/EnemyDummy.tscn` — boneco de treino (`assets/sprites/enemy/dummy_treino.png`, 64 px no jogo). Raiz `CharacterBody2D` (corpo, Layer 0 / Mask 0, sem gravidade por enquanto) + filho `HurtBox` (56×62, do tamanho do desenho) + `HitFlashTimer`
- `scripts/enemy/enemy_dummy.gd` — HP, flash de dano, sinal `died`. Escuta `HurtBox.hurt`. Export `infinite_hp` (padrão `true`): nunca morre, só soma `total_damage_taken`
- `scripts/systems/hurt_box.gd` — `class_name HurtBox` (Area2D), usada por player e inimigos. Quem ataca chama `take_damage(amount, source_position)`; ela só emite `hurt(amount, source_position)`. O dono decide o que fazer (HP, knockback)
- `scripts/enemy/enemy_base.gd` — `class_name EnemyBase` (`CharacterBody2D`, corpo Layer 0 / Mask 16). Base para inimigos: HP, gravidade, flash de dano, faísca de acerto, knockback, morte (sinal `died`, some após `DeathTimer`). Espera os filhos `Visual` (Node2D espelhado com `set_facing`), `HurtBox`, `HitFlashTimer`, `KnockbackTimer`, `DeathTimer`. `fade_on_death` (padrão true) deixa o corpo semitransparente ao morrer; inimigos com animação de morte desligam. `death_sound` (padrão `&"enemy_death"`) é o id do som da morte. Filhos sobrescrevem `_ai_process(delta)`, `_on_damaged()`, `_on_facing_changed(dir)` e `_on_died()`
- `scenes/enemy/enemy_basic.tscn` + `scripts/enemy/enemy_basic.gd` — `class_name EnemyBasic`, o **Oco Cinzento** (90 HP). IA em `enum AiState { PATROL, CHASE, WINDUP, ATTACK, RECOVER }`, avançada pelo nó `StateTimer`; cada troca emite `ai_state_changed(state)`:
  - PATROL: anda devagar e vira ao achar parede (`WallRay`) ou borda (`LedgeRay`)
  - CHASE: `DetectionArea` (Mask 1) viu o player; persegue sem cair de bordas (`chase_speed` 110 px/s desde o layout v2; antes 90)
  - WINDUP (0,45 s): para e faz a pose de preparo — é o aviso para o jogador esquivar (sem brilho de cor)
  - ATTACK (0,15 s): liga `AttackHitbox` (Layer 32 / Mask 4) e acerta `HurtBox` do player com `CombatCalculator.calculate_enemy_damage` (40)
  - RECOVER (0,6 s): parado, janela para o jogador revidar
  - Sem dano por contato (só o golpe machuca). Perde o alvo quando o player sai da detecção ou morre
- Medidas do Oco (tiradas da arte): corpo 26×56, `HurtBox` 30×58, 60 px de altura. A lâmina no quadro de impacto vai até 36 px à frente e 34–46 px acima dos pés, por isso `AttackHitbox` é 32×22 em (23, -14) e `attack_range` = 40.
- `scripts/enemy/enemy_basic_visuals.gd` — `class_name EnemyBasicVisuals`, script do nó `Visual` (filhos `Sprite2D` com `assets/sprites/enemy/oco_sheet.png` e `AnimationPlayer`). Só escuta sinais (`ai_state_changed`, `health_changed`, `died`):
  - PATROL/CHASE → `walk` (velocidade da animação acompanha a velocidade do corpo; parado na borda, congela)
  - WINDUP → `windup` (o aviso é só a pose); ATTACK → `attack`; RECOVER → `recover`
  - Dano → `hurt`, **exceto** durante WINDUP/ATTACK (o aviso nunca some da tela; ele só pisca)
  - Morte → `death` (5 quadros até virar pedra; some aos poucos de 1,6 a 2,2 s; `DeathTimer` 2,2 s)
- Folha `oco_sheet.png`: 6 colunas × 9 linhas (walk, windup, attack, recover, hurt, death, stun, mercy_fall, mercy_getup), célula 244×214, pés na linha 191 → `Sprite2D` com `offset (0, -84)`, `position (0, 26)` (pés do corpo), escala 1/3. Gerada por `tools/art/process_art.py` a partir de `assets/source/oco_*.jpg`; na morte o script apaga as espadas caídas (ficavam abaixo da linha do chão).

### VFX
- `scripts/vfx/sprite_vfx.gd` (`class_name SpriteVfx`, estende `Sprite2D`): avança os quadros de uma folha horizontal com o nó `FrameTimer` (`fps`, `first_frame`, `last_frame`, `loop`). Sem loop, se apaga no fim.
- Cenas em `scenes/vfx/`: `vfx_slash` (criado por `player_visuals.gd` ao entrar em ATTACK, filho do player; a arte é espelhada ao olhar para a direita), `vfx_dash` (ao entrar em DASH, fica no mundo), `vfx_hit` (criado pelo `enemy_dummy.gd` ao levar dano), `vfx_eco_impact` (criado pelo `EcoProjectile` ao acertar alvo ou cenário).
- `scripts/vfx/dust_puff.gd` (`class_name DustPuff`, `CPUParticles2D`, cena `vfx_dust`): poeira de uma vez só, com `strength` (escala quantidade e velocidade) e Timer que apaga o nó. Criada no mundo pelo `player_visuals.gd` nos sinais `landed` (pouso: poeira + squash; a partir de 640 px/s, tremor) e `jumped` (pulo do chão: poeira menor + stretch), e pelas lajes penduradas.
- O `Sprite2D` do `EcoProjectile` usa `SpriteVfx` em loop (quadros 0–3 de `vfx_eco_dart.png`).

### Cenário: tileset das Ruínas
- **Tile de 32 px.** `assets/tilesets/ruinas_tileset.tres`: um atlas com 2 tiles:
  - `(0,0)` **sólido**: colisão do tile inteiro;
  - `(1,0)` **plataforma**: colisão só nos 8 px de cima, **one-way** (pisa por cima, atravessa por baixo).
  - Camada de física 0 = **Layer 5 (16)**, Mask 0. A textura do atlas (`ruinas_tiles_editor.png`) é só para ver no editor.
- Cada sala tem um `TileMapLayer` **`Terrain`** com esse TileSet e, como filho, um `Node2D` **`Art`** com `scripts/world/ruin_terrain_art.gd` (`class_name RuinTerrainArt`, `@tool`):
  - Desenha a pedra por cima das células (redesenha no sinal `changed`, também no editor). No jogo o próprio `TileMapLayer` fica invisível (`self_modulate.a = 0`): só a arte aparece.
  - **Dual grid:** cada peça de arte fica **centrada no canto entre 4 tiles** e é escolhida pelos 4 (quais são pedra): 16 combinações, bits cima-esq 8, cima-dir 4, baixo-esq 2, baixo-dir 1 (`_mask`). Degraus, quinas de dentro e de fora, laje fina e diagonal já vêm pintados na peça.
  - Variação: cada canto escolhe uma das variações pela posição (`_hash`, sempre a mesma no mesmo lugar), **preferindo uma que tinha o mesmo vizinho de cima na pintura**, para as fiadas de pedra se alinharem embaixo do piso.
  - Peças: atlas `assets/tilesets/ruinas/ruinas_dual.png` (linha = combinação, coluna = variação, 64 px = 1 tile) e a lista `scripts/world/ruin_dual_pieces.gd` (`RuinDualPieces.PIECES`, **gerado**, não editar).
  - Plataforma (tile `(1,0)`): laje caída (`ruinas_laje_esq/meio1/meio2/dir.png`). Ponta lascada onde o lado está livre; encostada em parede ou em outra plataforma, o meio.
  - **Beiral de parede** (`_draw_run`): uma fileira de plataforma presa numa parede só de um lado vira viga que sai da pedra (`ruinas_beiral_viga.png`, entra `LEDGE_EMBED` px na parede, ponta livre do outro lado, o meio se repete se for comprida) com escora inclinada embaixo (`ruinas_beiral_escora.png`, até `LEDGE_BRACE_REACH` px; sem escora se logo abaixo da parede houver chão). Espelhado quando a parede é à direita. Ponte (pedra nas duas pontas) e laje solta continuam com o desenho comum. Arte recortada por `build_ledge()` (`process_art.py`) da referência do dev `assets/source/ruinas_beiral_ref.jpg`.
  - **Sombra:** filho `Shade` (criado em código, não vai para o `.tscn`) com `assets/shaders/terrain_shade.gdshader`. O script manda uma máscara de 1 pixel por tile (`_update_shade`); o shader mede, em cada pixel, a distância até o tile de ar mais perto (até 3 tiles de lado e embaixo, 4 em cima) e escurece só o fundo dos blocos grandes. Ajustes: `shade_start` (34 px sem sombra), `shade_ramp` (40 px até o escuro), `shade_max` (0,78), `floor_factor` (o chão fica claro por mais tempo).
- Arte gerada por `build_tileset_v2()` no `process_art.py` a partir das pinturas `assets/source/ruinas_terreno_01/02.jpg` e `ruinas_plataformas_01.jpg`, feitas pela IA sobre os moldes de `tools/art/terrain_templates.py` (`assets/source/moldes/`; prompts em `docs/05_ai_handoffs/prompts_arte_tileset_v2.md`). O script corta cada pintura em 12 × 8 peças, descobre a combinação de cada uma **pela própria pintura** (a IA às vezes estende um pouco a pedra) e descarta variações bem mais escuras (a IA escureceu o miolo do M2; a sombra é papel do shader).
- `deco_laje_correntes.png` (laje pendurada por correntes, `assets/sprites/world/ruinas/`): decoração para pôr por cima de 4 tiles de plataforma.
- **Para desenhar uma sala:** selecione `Terrain`, aba TileMap, escolha o tile sólido ou a plataforma e pinte. Para alinhar com o resto (chão em y 235), o `Terrain` fica em `position = (0, 11)` (na `test_level`, `(6, 11)`).
- Decoração: `assets/sprites/world/ruinas/` (`deco_*.png` e `estatua_colosso.png`, `build_decor()`), `Sprite2D` com escala 0,5 e `offset` para a base ficar na origem. Nós `DecorBack` (atrás, estátua com `modulate` de névoa, escala 0,4) e `Decor` (na frente do terreno, atrás do player).
- `scripts/world/support_pillar.gd` (`class_name SupportPillar`, `@tool`, Node2D sem colisão): coluna de sustentação no `DecorBack`, em pé no chão de baixo (origem = pé) até a face de baixo do piso de cima (`height`). Base e capitel (a base de cabeça para baixo) recortados de `deco_coluna_quebrada.png`, fuste repetido. No gerador: `pillar(x, y_do_chão, y_de_baixo_do_piso)`, com `modulate` mais escuro (fica "atrás").

### Cenário da cena de teste
- `Terrain` em `(6, 11)`: chão A de x -58 a 742 (topo y 235), buraco de 96 px com `KillZone`, chão B de x 838 a 1862, plataforma de x 1062 a 1254 (topo y 139), paredes de 1 tile nas pontas.
- `Background` (`CanvasLayer`, layer -10) com `FarRuins`: fundo distante fixo na tela (só na cena de teste; as salas das Ruínas usam o fundo com parallax abaixo).

### Ambientação das salas (parallax, névoa, partículas)
- `scenes/world/ruin_backdrop.tscn` (nó `Backdrop`, **primeiro filho** da sala, atrás de tudo) e `scenes/world/ruin_foreground.tscn` (nó `Foreground`, **logo depois do `Player`**, na frente dele). Uma cena só para as 9 salas: o gerador instancia as duas; mudar a arte ali muda todas as salas.
- Raiz das duas: `scripts/world/ruin_parallax.gd` (`class_name RuinParallax`). Cada camada é um `Parallax2D` (`scroll_scale` = quanto acompanha a câmera; `repeat_size.x` = repetição horizontal). O script calcula o `scroll_offset` de cada camada para que o conteúdo dela seja desenhado em "coordenadas da tela" ((0,0) a (768,432), zoom 1,5) quando a câmera está no centro dos limites da sala. Detalhe: o `Parallax2D` mede a câmera **sem o zoom** (centro − 576×324), daí `scroll_offset = s·centro + metade_da_tela·(1 − s) − metade_da_vista`.
  - `fog_amount` (0–1,5, padrão 1) multiplica a densidade de toda névoa da cena (o material é copiado: as outras salas não mudam). O gerador usa `fog_front`/`fog_back` por sala: a arena do chefe (sala 8) tem 0,4 na frente e 0,7 no fundo.
- `Backdrop`: `Sky/Clouds` (`CanvasLayer` −20, céu preso na tela) → `Far` (12%/5%, ruínas ao longe) → `Mid` (30%/12%, ruínas do meio, um pouco escurecidas) → `FogBack` (45%, névoa) → `Near` (60%/15%, ruínas de perto, bem escurecidas para não parecer chão). Cada camada tem um `Sprite2D` `Art` e repete na horizontal (`repeat_times = 3`). Arte: `assets/textures/parallax/` (gerada por `build_parallax()` no `process_art.py` a partir de `assets/source/fundo_c0..c4_*.jpg`: magenta vira transparente e as bordas são misturadas em 300 px para emendar). Prompts: `docs/05_ai_handoffs/prompts_arte_parallax.md`.
- `Foreground`: `Motes` (`scripts/world/ambient_motes.gd`, `class_name AmbientMotes`: segue o centro da câmera; `CPUParticles2D` `Ash` (cinza caindo) e `Eco` (fagulhas teal, blend aditivo) com `local_coords = false`, então as partículas ficam no mundo e passam pela tela quando a câmera anda) `Wisps` (rolos de névoa grandes e lentos, textura `assets/vfx/ambiente/nevoa_rolo.png`) `FogMid` (110%, faixa de névoa na altura do jogador que aparece em 2 manchas a cada 2560 px e anda devagar: às vezes passa pelo jogador, às vezes some) e `FogFront` (125%, névoa rasteira na base da tela). As silhuetas da frente (C4) saíram: presas à base da tela, pareciam flutuar quando o jogador estava num andar alto. Para usá-las, terão de ser postas no mundo, apoiadas no chão, sala a sala (`assets/textures/parallax/frente_*.png`).
- Névoa: `assets/shaders/fog.gdshader` sobre um `Sprite2D` com `texture_repeat` ligado e a textura `assets/vfx/ambiente/nevoa_densa.png` ("Thick Fog", CC0, emenda na horizontal; também aceita um `NoiseTexture2D`). Duas cópias escorrem em velocidades diferentes; a faixa fica mais densa embaixo. Ajustes no material: `tint`, `density`, `drift`, `fade_top`, `fade_full`, `cut_low`/`cut_high` (corte: 0,05/0,9 para névoa pintada, 0,35/0,75 para ruído), `fade_bottom` (some também embaixo), `patches`/`patch_speed` (manchas).
- Assets de terceiros: originais em `assets/source/terceiros/` (com `.gdignore`, o Godot não importa; origem e autor em `LEIAME.md`), créditos em `docs/creditos.md`.

### Câmera
- `scenes/world/game_camera.tscn` + `scripts/world/game_camera.gd` (`class_name GameCamera`, `Camera2D`). A fase instancia uma e chama `camera.follow(player)` no `_ready()`.
- Zoom 1,5 (área visível 768 × 432 numa janela 1152 × 648; o player ocupa ~15% da altura). Suavização nativa (`position_smoothing_speed` 6).
- Antecipação: adianta `look_ahead_distance` (56 px) na direção do olhar, trocando de lado aos poucos (`facing_changed`). Somada à posição, **não** ao `offset`: no Godot 4 o `offset` ignora os limites.
- Limites (`limit_*`) definidos na cena de cada fase, nas bordas da geometria.
- Morte: para de seguir (o jogador vê onde morreu). `respawned`: salta para o player sem suavizar (`reset_smoothing()`).
- **Olhar para baixo/cima:** parado no chão (estado IDLE) segurando S/↓ (ou W/↑) por `look_delay` 0,4 s, a câmera desce `look_down_distance` 130 px (sobe `look_up_distance` 90). Volta ao soltar.
- **Tremor:** escuta `GameFeel.shake_requested`; o tremor vai no `offset` (poucos px, fora da suavização) e diminui até zero.
- Tela (`project.godot`): viewport 1152 × 648, stretch `canvas_items`, aspect `keep` (barras pretas fora de 16:9; o enquadramento é sempre o mesmo). Cor de limpeza escura (`#121317`). Sem isso a janela maximizada mostrava uma faixa cinza abaixo do fundo e mais mundo do que as salas foram desenhadas para mostrar.

### Morte e renascimento
- `scenes/world/amber_vein.tscn` + `scripts/world/amber_vein.gd` (`class_name AmberVein`, Layer 0 / Mask 1): Veio de Âmbar (raro: **um por nível**). Ao tocar: **coleta comum, sem pausar** (o âmbar dá um pulinho, brilha e voa para o player; letreiro "Âmbar de Colosso"); vai para a bolsa (`PlayerAmber.raw`, sinal `raw_changed`, no save como `amber_raw`) e `GameManager.register_collected` salva. A HUD mostra "+N" laranja ao lado das lascas. **A lasca só vem ao queimar na Âncora**: botão "Queimar âmbar" no menu da Âncora (só aparece com âmbar na bolsa) → o menu some, `AmberOffering` (`scripts/vfx/amber_offering.gd`, pausado/Always: o âmbar voa em arco do player até a chama da Âncora, labareda laranja, brasas, anel, tremor) → `PlayerAmber.offer()` (+1 lasca máxima, lascas cheias), letreiro, save, o menu volta. O `Checkpoint` passa a posição da chama em `RestMenu.open(player, flame_point)`. Não volta depois de coletado. Na `test_level` fica sobre a plataforma (x 1180).
- `scripts/vfx/item_get_sequence.gd` (`class_name ItemGetSequence`, Node2D, `process_mode` Always): cerimônia de item especial (memórias e, antes da tela, habilidades). `ItemGetSequence.play(item, visual, player, cor, vfx)` leva o `Visual` do item, **pausa o jogo**, sobe até acima da cabeça do player girando (0,35 s), brilha (anel que se abre + raios curtos, 0,45 s), mergulha no player (0,18 s), toca o `vfx` e tremor, despausa e emite `finished`. Só Tweens.
- `scripts/autoload/game_manager.gd` (autoload `GameManager`):
  - `begin_level(level, player, default_spawn)` — **toda fase/sala chama no `_ready()`**, antes de `camera.follow` (passa o `Marker2D` `PlayerSpawn`). Registra fase e player, aplica o save pendente ou os dados trazidos da sala anterior, põe o player no lugar (RoomEntry, Âncora ou fica no spawn), arruma a sala (`_apply_room_state`: itens já pegos somem, altares acesos, sombra de eco se ela ficou nesta sala) e clareia a tela. O `default_spawn` só vira ponto de renascimento se ainda não houver um (primeira fase de um jogo novo).
  - `set_respawn_point(position)` — troca o ponto de renascimento para `position` **na sala atual** (`respawn_scene`).
  - `rest_at(player, spawn_position, checkpoint)` — chamado pelo checkpoint: troca o ponto de renascimento, marca o altar como aceso, chama `player.rest()`, emite `player_rested(player)` e salva.
  - `on_enemy_killed(enemy)` — chamado pelo `EnemyBase` ao morrer: dá `eco_reward` ao player.
  - `on_player_death(player)` — se o player tinha eco, guarda o valor, cria a sombra de eco no `last_grounded_position` e zera o eco. Se morrer com 0 de eco, a sombra anterior continua com o valor dela. Depois leva o player ao spawn (`move_to_spawn`) e inicia um `Timer` de 1,5 s.
  - Ao fim do timer chama `player.respawn()` e emite `player_respawned(player)`. Se a Âncora fica **em outra sala** (`respawn_scene`), em vez disso carrega aquela sala (ver "Salas e transição").
  - A sombra de eco é filha da fase (não da raiz), então some junto quando a fase troca.
- Player (`class_name Player`): sinais `died` e `respawned`; `kill()` para morte instantânea; ao morrer fica invisível, sem física e fora de todas as layers (não é apagado, então a HUD continua conectada). O player é movido ao spawn **na morte** e não no renascimento, porque a nova posição só chega ao servidor de física no passo seguinte.
- `scenes/world/colossus.tscn` + `scripts/world/colossus.gd` (`class_name Colossus`, `@tool`): colosso semienterrado, 10 × 12 tiles, origem no canto de cima à esquerda, de costas para a esquerda. Arte `assets/sprites/world/ruinas/colosso_enterrado.png` (640 × 768, 64 px por tile, desenhada em 320 × 384; gerada por `tools/art/process_art.py` `build_colossus()` a partir de `assets/source/colosso_enterrado.jpg`: escala medida pelos degraus da própria imagem; o pé da arte é esticado até o chão (sem fresta) e o último tile do entulho vira declive até o chão, suave no começo, para não ficar um corte reto). **Com arte, a colisão (`StaticBody2D` `Body`, Layer 5, um `CollisionPolygon2D`) é o contorno de cima da imagem** (primeiro pixel opaco a cada 4 px): o player pisa exatamente no capuz, ombro, pilar e entulho desenhados e escorrega nas costas e no declive (> 45°). Sem arte, silhueta provisória com `BACK_OUTLINE` + retângulos de `STEPS` (ombro 3, mão 6, entulho 9). No gerador: `colossus(c0, linha_do_topo)` (usa a arte se existir); as células do colosso ficam vazias no mapa ASCII. Para arte nova: molde `docs/05_ai_handoffs/colosso_molde.png` + `docs/05_ai_handoffs/arquivo/prompts_arte_colossos.md`.
- `scenes/world/hanging_slab.tscn` + `scripts/world/hanging_slab.gd` (`class_name HangingSlab`, `@tool`): laje de pedra pendurada por correntes (regra: plataforma solta no ar sempre tem corrente). Origem no meio do topo; `width_tiles`, `chain_count` (1 ou 2). Cria os filhos sozinha: `Pivot` (gira; desenha a laje com as texturas `ruinas_laje_*`) > `Body` (`AnimatableBody2D`, **Layer 5** / Mask 0, colisão atravessável por baixo, grupo `hanging_slab_body`) e `Sensor` (Area2D, Mask 1). Cada corrente sobe até o primeiro bloco do Mundo acima (raio na Layer 5 no 2º passo de física; pode se prender embaixo de uma laje fixa, nunca numa de uma corrente; sem teto, `max_chain_length`). Correntes desenhadas mais finas (`CHAIN_SCALE` 0,4) e apagadas (`CHAIN_TINT`) que a decoração: a laje é o que tem de saltar aos olhos. Reage só ao **pouso** (sinal `landed` do player, conferindo que a colisão do pouso é o `Body`): poeira sempre; **2 correntes** afunda `dip_depth` (×velocidade da queda) e volta como mola; **1 corrente** treme `tip_delay` (0,55 s), desliga a colisão, gira `tip_angle_degrees` (75°) para o lado do player em `tip_time`, espera `reset_time` (2,2 s), volta e liga a colisão.
- `scenes/world/kill_zone.tscn` + `scripts/world/kill_zone.gd` (`class_name KillZone`, Layer 0 / Mask 1 + 8): fundo de abismo. HurtBox de inimigo que entra → `HazardKill.try_kill` (`scripts/systems/hazard_kill.gd`): se o pai é `EnemyBase`, `die_by_hazard()` (morte na hora, com eco; `immune_to_hazards` liga no chefe). A Mask 8 também é ligada no `_ready` (salas salvas antes da regra). Ao player **não mata** (decisão de 14/12): `player.hazard.hit(calculate_hazard_damage(damage))`, 85 fixo como os espinhos — tira vida e devolve ao último chão seguro. Com `lethal` ligado chama `player.kill()`. Na `test_level` fica embaixo do chão. Com `show_haze` (padrão), cria um `AbyssHaze` (`scripts/world/abyss_haze.gd`) irmão: acha os buracos (colunas do `Terrain` vazias na última linha, dentro da largura da KillZone) e desenha névoa escura em degradê + brasas laranja subindo (`CPUParticles2D`) — a marca visual de "este buraco machuca"; buracos de passagem não têm. Nas salas 5 e 7 a KillZone fica logo abaixo da borda da câmera (topo em y≈395, câmera até 363), para o retorno ser rápido.
  - **Fogo do Abismo** (`AbyssHaze`, por buraco, de trás para a frente): névoa escura até onde o fogo nasce; `Brilho<n>` (degradê laranja somado, tremulando por Tween em laço); `Fogo<n>` (`ColorRect` com `assets/shaders/abyss_fire.gdshader`: línguas de chama por ruído `NoiseTexture2D` emendável, vermelho → laranja → amarelo, `blend_add`); `Chama<n>_<i>` (`AnimatedSprite2D`, folha `assets/vfx/abismo/chama_abismo.png`, 40 quadros de 81×123 do "Fire FX" de Mikodrak, CC0; tingidas de laranja, somadas, tamanho/quadro/velocidade sorteados, uma a cada `flame_spacing` 34 px) e `Brasas<n>`. O fogo nasce no topo da KillZone ou, se a câmera não desce até lá, 24 px abaixo da borda de baixo da câmera; sobe `fire_height` (165 px). O shader apaga as pontas perto do topo da faixa (`top_fade` 0,4) para não cortar reto.
- `eco_shadow.gd` só reage a `Player`.

### Interface: fonte, tema e ícones
- Fonte: **Alegreya SC** (`assets/fonts/`, licença SIL OFL em `AlegreyaSC_OFL.txt` — incluir nos créditos do jogo).
- Tema: `assets/ui/tema_padrao.tres` (fonte padrão, tamanho 16). Aplicado no nó raiz de cada interface (`HUD/Panel`, `Checkpoint/Prompt/Text`). **Não** é tema global do projeto: o tema global é carregado antes da importação da fonte num projeto recém-baixado e gera erros na primeira abertura.
- Teclas desenhadas: `assets/ui/teclas/tecla_{e,j,k,a,d,space,shift}.png` (96 px, para menus) e `assets/ui/teclas/pequenas/` (24 px, para avisos no mundo). Encolher a de 96 px no Godot apaga as linhas da letra (sem mipmaps).
- `assets/ui/placa_texto.png`: placa para textos curtos; use em `NinePatchRect` (margens 24 nas laterais, 18 em cima e embaixo).
- `assets/ui/logo_ecos_do_abismo.png`: logotipo (1121×157), para a futura tela de título.

### Checkpoint (Âncora de Eco)
- `scenes/world/checkpoint.tscn` + `scripts/world/checkpoint.gd` (`class_name Checkpoint`, `Area2D` Layer 0 / Mask 1). Origem no chão.
- `scenes/world/lore_stone.tscn` + `scripts/world/lore_stone.gd` (`class_name LoreStone`, `Area2D` Layer 0 / Mask 1, área 72×56): lápide de runa azul com lore. `lore_id` → `data/lore/<id>.tres`. Nós: `Sprite2D` (estela), `Rune` (só a runa, `deco_estela_runa_brilho.png`, somada, pulsa por Tween em laço), `Prompt` ("E  Ler", mesma montagem da Âncora). Com o player perto e `player.can_rest()`, `interact` abre `LorePanel` (sinal `read`). O gerador põe com `lore_stone(id, x, y)`, dentro de `Decor`, com o nome `Lapide_<id>`. Poucas por nível (decisão do dev, 15/12): nas Ruínas, salas 5 e 7 no caminho e sala 9 depois do chefe. A runa azul quer dizer "dá para ler": a estela não é mais decoração solta.
- `scripts/systems/lore_data.gd` (`class_name LoreData`, Resource): `id`, `title`, `text` (multiline, quebras mantidas), `signature` (linha pequena); `LoreData.find(id)`. Textos em `data/lore/*.tres` (rascunhos a partir do GDD — o desenvolvedor revisa): estela_abismo (sala 5, na entrada: aviso das chamas), estela_vagantes (7), estela_escolha (9). Textos tirados do jogo, guardados para outros níveis: `docs/01_game_design/lore_reserva.md`.
- `scripts/ui/lore_panel.gd` (`class_name LorePanel`, CanvasLayer 90, montada em código, roda pausada): `LorePanel.open(tree, dados)`. Pausa o jogo, `AudioManager.set_paused_mix(true)`, escurece a tela e mostra título, filete, texto centralizado e assinatura numa placa. Depois de `min_show_time` (0,6 s, Timer) E, J, Esc ou Espaço fecham (antes disso são engolidos: o Esc não abre o menu de pausa). Sinal `closed`.
- `scripts/systems/item_data.gd` (`class_name ItemData`, Resource): `id`, `display_name`, `icon`, `description` (o que faz), `lore` (o que é); `ItemData.find(id)`. Arquivos em `data/items/`: eco, lasca_de_ambar, ambar_de_colosso, fragmento_de_memoria, dash (habilidades: o id é o da `PlayerAbilities`).
- `scripts/ui/inventory_panel.gd` (`class_name InventoryPanel`, Control montado em código, nó `InventoryScreen/Inventory` da cena do menu de pausa): só leitura. Lista com rolagem (`ScrollContainer`, `follow_focus`) em seções — Itens (Eco com a quantidade, Lascas atual/máx., Âmbar de Colosso e Fragmentos de Memória só se tiver), Habilidades (`PlayerAbilities.to_list()`), Memórias (conhecidas, marca "equipada") — e, à direita, ícone, nome, tipo/quantidade, descrição e lore entre aspas. Monta a lista a cada `open(player)`. Esc/Voltar fecha (sinal `closed`).
- `scripts/ui/inventory_screen.gd` (`class_name InventoryScreen`, CanvasLayer 10, `process_mode` Always, filho de `pause_menu.tscn` — toda sala com menu de pausa tem o inventário): ação `inventory` (**Select** no controle, **Tab**/**I** no teclado) abre e fecha; pausa e abafa o som como o menu de pausa. Não abre com o jogo já pausado (outro menu) nem com o player morto. Lugar do mapa no futuro.
- **Controle (layout Xbox, estilo Souls — decisão do dev, 16/12; `tests/controls_check.gd` confere a tabela):**

  | Ação (`project.godot`) | Teclado | Controle |
  |---|---|---|
  | `move_*` | A/D (W/S e ↑/↓ para mirar) | analógico esquerdo (zona morta 0,4); **o direcional não move** |
  | `jump` | Espaço | A |
  | `attack` (com ↑/↓ = golpe para cima/baixo) | J | RB |
  | `heavy_attack` | L | RT |
  | `dash` | Shift | LT |
  | `parry` | U | LB |
  | `cast_spell` | K | B |
  | `heal` (âmbar) | Q | X |
  | `interact` (descansar, ler, pegar) | E | Y |
  | `switch_spell` / `switch_spell_prev` | R | direcional ↑ / ↓ (`PlayerMemories.cycle_spell(1 / -1)`) |
  | `switch_item` / `switch_item_prev` *(reservadas)* | F | direcional → / ← |
  | `pause` / `inventory` | Esc / Tab ou I | Start / Select |

  Reservada = a ação já existe no Mapa de entrada, a mecânica ainda não. Menus usam as ações `ui_*` padrão do Godot (direcional/analógico, A confirma, B volta).
  - Player dentro da área: mostra `Prompt` ("[E] Descansar"). A ação `interact` (tecla **E**) chama `rest()` (`GameManager.rest_at(player, SpawnPoint, self)`) e depois abre o menu da Âncora (`call_group("rest_menu", "open", player)`). Chamar `rest()` direto só descansa.
  - `light()`: acende a chama sem efeito (usado ao carregar o save).
  - `Visual/Altar`: `assets/sprites/world/altar_descanso.png` (40 px de altura no jogo, base na origem).
  - `Visual/Flame`: `SpriteVfx` em loop com `assets/vfx/vfx_chama_eco.png`; escondida até o primeiro descanso.
  - Sequência ao apertar E (`SequenceTimer`, um passo por vez; exports `kneel_time` 0,4, `awaken_time` 1,1, `banner_time` 1,9, `flare_time` 0,55):
    1. `KNEEL`: `player.rester.begin()` (ajoelha; animação `rest`).
    2. Primeira vez, `AWAKEN`: `scenes/vfx/vfx_ancora_despertar.tscn` quadros 0–2 (luz girando e se juntando, escala 0,45, durante todo o `awaken_time`) e o altar clareia. Depois `rest()` com `_play_ignite()` (quadros 3–5 do despertar na escala da chama; o quadro 5 é igual à `Flame`, que assume no fim; clarão forte, anel grande) e `RestMenu.show_banner("Âncora de Eco desperta")` (`BANNER`).
       Outras vezes, `FLARE`: `rest()` com `_play_flare()` (chama incha e volta, clarão leve, anel).
    3. Abre o `RestMenu`; no sinal `closed` o player levanta (animação `rest_stand`).
  - Efeitos visuais com Tween; o anel é `scenes/vfx/vfx_descanso.tscn`.
  - Inimigos que voltam ao descansar já andam durante o pulso/letreiro (o jogo só pausa quando o menu abre).
  - `Prompt` (Node2D com escala 0,25: montado 4× maior e reduzido, para o texto ficar nítido com o zoom da câmera): `Plate` (`NinePatchRect` com `assets/ui/placa_texto.png`), `Key` (`assets/ui/teclas/pequenas/tecla_e.png`) e `Text` (Label "Descansar").
- `player.rest()`: HP, stamina e mana cheios, sinal `rested`. **O eco carregado não muda** ao descansar.
- `scripts/world/enemy_respawner.gd` (`class_name EnemyRespawner`): script do nó `Enemies` da fase. Os inimigos ficam como filhos dele; no `_ready()` guarda cena + posição de cada um. Em `GameManager.player_rested` recria todos (mortos voltam, feridos voltam com vida cheia), com o mesmo nome de nó.
- Os inimigos voltam ao descansar (`player_rested`) **e** quando o player renasce depois de morrer (`player_respawned`).
- `test_level`: altar em x 960 (logo depois do buraco); renasce em x 982.

### Salas e transição
- A fase é dividida em **salas** (cenas separadas). Cada sala usa `scripts/world/room.gd` (`class_name Room`, igual ao `test_level.gd`): nós obrigatórios `Player`, `HUD`, `PlayerSpawn`, `GameCamera`; também `PauseMenu` e `RestMenu`.
- `scenes/world/room_exit.tscn` + `scripts/world/room_exit.gd` (`class_name RoomExit`, `Area2D` Layer 0 / Mask 1): porta ou borda. Exports `target_scene` (arquivo `.tscn`), `target_entry` e `walk_out` (padrão ligado). Player vivo encostou → `GameManager.change_room(target_scene, target_entry, direção)` (a direção é o lado em que a saída está; com `walk_out` desligado a direção é 0: numa **queda** o player só continua caindo). A entrada do outro lado de uma queda usa `walk_in_time` 0 (aparece no ar, com controle, e cai). Ignora quem está em transição (entrando andando). Forma padrão 24×128 (`resource_local_to_scene`, cada instância pode mudar a sua com "Filhos editáveis").
- `scripts/world/room_entry.gd` (`class_name RoomEntry`, `Marker2D`, grupo `room_entry`): ponto de chegada. Exports `entry_id` (único na sala), `facing` (−1/1) e `walk_in_time` (padrão 0,6 s; nas salas de teste 0,7).
- **Como montar uma porta lateral** (para a transição não ficar brusca):
  1. A parede tem uma abertura de 4 tiles (128 px) e o chão continua num **corredor de ~4 tiles além do limite da câmera**, com um tile de fundo no fim.
  2. A `RoomExit` fica com a borda **encostada no limite da câmera** (ex.: limite 864 → saída em x 876, de 864 a 888).
  3. A `RoomEntry` da mesma porta fica no corredor, **depois** da saída (ex.: x 910), virada para dentro da sala.
- `scripts/player/player_transition.gd` (`class_name PlayerTransition`, nó `Transition` do player com `WalkTimer`): andar automático. `exit(direção)` anda até a cena trocar; `enter(direção, tempo)` anda por `tempo` e devolve o controle (sinal `finished`). Enquanto `is_active`: input ignorado, sem levar dano, não descansa.
- `GameManager.change_room()`: `player.transition.exit(direção)`, guarda os dados do player (`_player_data(player, true)`: eco, atributos, memórias, veios **e** vida, stamina, mana, lascas, direção), espera `ROOM_EXIT_FADE_DELAY` (0,15 s, o player sai da vista), escurece (`ROOM_FADE_OUT_TIME` 0,3 s) e troca a cena. Na sala nova, `begin_level()` aplica esses dados no player novo, põe na `RoomEntry`, chama `transition.enter()` e clareia (0,4 s) enquanto ele entra andando.
- **Renascimento entre salas**: entrar numa sala não muda o ponto de renascimento. Morrendo numa sala sem a última Âncora, a sombra fica nesta sala (`eco_lost_scene`) e, ao fim do `RESPAWN_DELAY`, a sala da Âncora é carregada (`Arrival.RESPAWN`); o player de lá já nasce cheio e recebe só o que é permanente (`_player_data(player, false)`).
- `scenes/ui/screen_fade.tscn` + `scripts/ui/screen_fade.gd` (`class_name ScreenFade`, CanvasLayer layer 100, `process_mode = Always`): tela preta das transições, **filha do GameManager** (sobrevive à troca de cena). `fade_out(t)` → sinal `faded_out`; `fade_in(t)`; `clear()` (Novo jogo / Continuar).
- `GameManager.current_player()`: o player da sala atual (ou `null`), para quem não recebe o player por sinal (ex.: `BossGate`).
- Salas de teste: `scenes/world/test_rooms/test_room_a.tscn` (Âncora, saída à direita) e `test_room_b.tscn` (saída à esquerda, buraco com KillZone, Oco, Veio de Âmbar).

### Mecânicas de mundo (save como "coletado")
- O GameManager, ao montar a sala, tira os nós já "coletados"; se o nó tiver `apply_collected()`, chama antes (a parede rachada apaga os tiles dela).
- `scenes/world/ability_pickup.tscn` + `scripts/world/ability_pickup.gd` (`class_name AbilityPickup`, Area2D Mask 1): ao tocar, `player.abilities.unlock(ability_id)` e save; cerimônia `ItemGetSequence` e depois a **tela de nova habilidade** (`title`, `subtitle`, `art`, `keys`).
- `scripts/ui/ability_get_screen.gd` (`class_name AbilityGetScreen`, CanvasLayer 60, montada em código, `process_mode` Always): tela de habilidade essencial, estilo Hollow Knight. `AbilityGetScreen.open(tree, título, descrição, arte, teclas)`: pausa o jogo, escurece, raios teal girando, estouro de faíscas e o medalhão (arte única, `assets/ui/habilidades/habilidade_<id>.png`, gerada por `build_ability_art()` no `process_art.py` a partir da folha do player) cresce com TRANS_BACK; "NOVA HABILIDADE", o nome entre dois filetes dourados, a descrição e as teclas. Depois de `min_show_time` (1,6 s, Timer) aparece "J Continuar"; J, Espaço ou E fecham (fade), despausa e emite `closed`. O Dash fica em `ruinas_09_visao.tscn` (`Items/DashColossoVeloz`, no pedestal: recompensa do chefe — decisão do dev, 15/12: a luta é melhor sem dash).
  - `open(..., lore := "")`: linha de lore entre aspas, em teal apagado, embaixo das teclas (aparece por último). `AbilityPickup.lore_text()`: o export `lore` ou, vazio, a lore do item da habilidade no Inventário (`data/items/<ability_id>.tres`), para o texto ficar num lugar só.
- `scenes/world/breakable_wall.tscn` + `scripts/world/breakable_wall.gd` (`class_name BreakableWall`): parede rachada feita de tiles **sólidos do próprio Terrain** (exports `terrain`, `cells: Rect2i` em tiles, `hits_to_break` = 3). `HurtBox` na Layer 8 / Mask 2 (como inimigo: ataque e magia contam) com a forma criada em código; rachaduras desenhadas por cima (uma de pista, +2 a cada golpe), poeira a cada golpe. No último golpe apaga os tiles, pede o redesenho da arte (`RuinTerrainArt.refresh_for(terrain)`: o sinal `changed` do TileMapLayer não avisa de célula apagada no jogo) e salva. **Arte da quebra** (desenho do dev, `assets/source/parede_falsa_quebra.jpg` → `build_wall_break()` no `process_art.py` → `assets/sprites/world/ruinas/parede_falsa_quebra.png`, 6 quadros de 116×301, pilar de 64 px = 2× do jogo): no 1º e 2º golpe um `Sprite2D` "Dano" mostra os quadros 2 (impacto rachando) e 3 (partindo) recortados na altura da parede (`WallDebris.sheet_frame(i, altura)`, `sheet_scale(tamanho)`), clareados por `SHEET_TINT` para casar com a pedra do Terrain e espelhados para o lado do golpe. **Desmoronamento:** no mesmo quadro em que os tiles somem cria um `WallDebris` (`scripts/world/wall_debris.gd`, irmão da parede, só visual): `Colapso` (`AnimatedSprite2D`, quadros 3 → 4 → 5 → 6 da folha: partindo 0,07 s, explodindo 0,2 s, desabando 0,35 s, entulho que apaga depois de 1,4 s; os quadros de entulho afundam `RUBBLE_SINK` 6 px no chão); espelhado para longe do golpe; some sozinho (Timer). Só a arte do asset: os blocos cinza gerados em código saíram (decisão do dev, 15/12). Tremor de câmera leve a cada golpe e forte ao quebrar. Bater nela **não** ativa o Eco Residual (`player_combat.gd`).
  - **Como usar:** pinte a parede como sólido no `Terrain`, instancie `breakable_wall.tscn` na sala (posição não importa), aponte `terrain` e escreva o retângulo das células em `cells`.
- `scenes/world/one_way_door.tscn` + `scripts/world/one_way_door.gd` (`class_name OneWayDoor`, StaticBody2D Layer 5 / Mask 0, 32 × 128): atalho que só abre com E do lado `open_side` (-1 esquerda, 1 direita). `OpenZone`/`LockedZone` (72 px de cada lado) mostram "[E] Abrir" ou "Não abre deste lado". Ao abrir: salva, desliga a colisão e o pilar se desfaz (Tween). Visual: pilar de 4 tiles com `RuinTerrainArt`, como o `BossGate`.
- Exemplos para testar na `test_level`: `ParedeRachada` (coluna 45, linhas 4–6 do Terrain) e `PortaDeUmLado` (abre pela esquerda).

### Cutscenes (intro e visão) e despertar
Roteiro e texto: `docs/01_game_design/roteiro_cutscenes.md`; prompts das artes: `docs/05_ai_handoffs/prompts_arte_cutscenes.md` (intro e despertar) e `prompts_arte_visao.md` (visão).
- **Fluxo do nível 1:** título → "Novo jogo" (`first_scene` = `scenes/cutscenes/intro.tscn`) → intro → sala 0 (`ruinas_00_leito.tscn`, despertar) → salas 1–8 → sala 9: visão ao entrar → Dash → passagem da direita (`DemoEnd`) → "Fim da demonstração" e créditos → título.
- **Dados** (`scripts/cutscene/`, recursos editáveis no Inspector, arquivos em `data/cutscenes/<id>.tres`):
  - `CutsceneData`: `shots`, `fade_out`, `music` (vazio = não mexe).
  - `CutsceneShot`: `layers`, `duration` (mínimo: o quadro espera o texto ser escrito e lido), `text` / `text_centered` / `text_at`, câmera (`zoom_from/to`, `pan_from/to` em px da tela 1152 × 648, com início e fim suaves), `particles` (`motes_fall`, `motes_rise`, `converge`, `embers`, `ash`, `sparks`, `dust`), `transition` (`BLACK`, `CROSS`, `WHITE`) + `transition_time`, `tint_from/to`, clarão (`flash_at`, `flash_color`, `shake`), sons (`sound`, `flash_sound`).
  - `CutsceneLayer`: `image` = caminho **sem extensão** da arte final (procura `.png`, `.jpg`, `.jpeg`, `.webp`: o dev só solta o arquivo em `assets/cutscenes/intro/` ou `visao/`); enquanto não existe, usa `placeholder` (arte do jogo, com `placeholder_tint`, `placeholder_height` (0 = cobre a tela) e `placeholder_offset`). Camada com `image` vazio = só substituta (atrás de uma pintura opaca, some sozinha quando a arte final chega). `additive` (soma como luz), `depth` (quanto a câmera mexe nela: parallax), `scale_from/to`, `appear_at`/`fade_in`, `color`, `pulse` + `pulse_speed_from/to`. Brilho teal genérico: `assets/cutscenes/brilho_eco.tres` (GradientTexture2D radial).
- `scripts/cutscene/cutscene_player.gd` (`class_name CutscenePlayer`, CanvasLayer 95, `process_mode` Always, montado em código): pilha de quadros (o que sai e o que entra animam juntos), vinheta, sombra embaixo para a legenda, granulado leve (shader), clarão, tremor, legenda letra a letra (Alegreya SC, `TYPE_SPEED` 40 letras/s; leitura `READ_SPEED` 17 letras/s, mínimo 2,5 s). Na versão de teste, um aviso no canto diz qual arte falta. **Controles:** J / Espaço / E / Enter completam a frase ou passam de quadro (`advance()`); segurar Esc/Start 1 s pula tudo (`skip()`). `CutscenePlayer.open(pai, dados, volta_ao_jogo)`: sinal `finished` com a tela preta; com `volta_ao_jogo`, depois clareia e emite `closed` (e sai da árvore).
- `scripts/cutscene/cutscene_scene.gd` (`class_name CutsceneScene`): cena que só toca `cutscene` e troca para `next_scene` (`scenes/cutscenes/intro.tscn` → sala 0).
- **Sala 0 — Leito de Cinzas** (`ruinas_00_leito.tscn`, mapa `00_leito.txt`, 40 × 21): a fenda do Abismo à esquerda (KillZone atrás de uma borda de 3 tiles: só para ver), chão plano até a porta direita (→ `porta_esq` da sala 1; a sala 1 ganhou a porta esquerda de volta), facho de luz (`scripts/world/light_shaft.gd`, `class_name LightShaft`, só visual, somado como luz) e a dica "Andar" (saiu da sala 1).
- Artes da visão (`assets/cutscenes/visao/`): V1 (vale) e V4 (ruptura, fundo preto, somada como luz) entram como vieram; V2, V3 e V5 são geradas por `build_vision_layers()` no `process_art.py` a partir dos originais com magenta em `assets/source/visao/` (V3 recentralizado). Para trocar uma delas, substitua o original e rode o script.
- `scripts/world/awakening.gd` (`class_name Awakening`, nó `Despertar` no spawn da sala 0): tela preta e batidas de coração → clareia (3 s) → ecos teal convergem para a cinza → clarão e tremor (3,2 s) → corpo caído, de joelhos respirando, levanta (animação `wake` do player, 8 s, com a tira do dev `assets/source/ecovagante_despertar_tira.png`: 8 quadros cortados por `build_wake_rows()` no `process_art.py` e postos no FIM da folha, linhas 12 (`wake`, quadros 72–77) e 13 (`wake_end`, 78–79), mantendo o enquadramento da tira (escala e posição do quadro em pé); a folha passou a ter 14 linhas: `vframes = 14` no player e no `player_corpse`) → controle e HUD voltam e aparece o letreiro. Player preso com `PlayerTransition.hold()` / `release()`; animação por `PlayerVisuals.play_scripted()` / `end_scripted()` (as trocas de estado não a interrompem). J/Espaço/E depois de 1 s apressam. Só uma vez: `GameManager.mark_collected()` (como `register_collected`, mas **sem salvar**: o save antigo só é sobrescrito no 1º descanso/morte).
- `scripts/ui/area_title.gd` (`class_name AreaTitle`, CanvasLayer 40): letreiro de área estilo Souls (`AreaTitle.show_title(pai, "Ruínas Cinzentas", "Leito de Cinzas")`), aparece e some sozinho.
- `scripts/world/vision_trigger.gd` (`class_name VisionTrigger`, Area2D Mask 1, nó `Visao` da sala 9, colunas 6–9): na 1ª entrada registra-se como coletada (salva), prende o player ajoelhado (`rest` + `rest_loop`), clareia em branco (camada 96), pausa a árvore e abre a cutscene `data/cutscenes/visao_ruinas.tres` (modo volta ao jogo); na tela preta despausa, ao clarear ele levanta (`rest_stand`) e o controle volta (sinais `vision_started` / `vision_finished`).
- Sons: `tools/audio/gen_sfx_cinema.py` (separado do `gen_sfx.py` para não mudar a semente dos antigos): `cine_whoosh`, `cine_heartbeat`, `cine_flash`, `cine_rumble` (bus UI: não abafam com o jogo pausado), `wake_gather`, `wake_form`.

### Ruínas Cinzentas (rascunho jogável)
- `scenes/world/ruinas/ruinas_00_leito.tscn` … `ruinas_09_visao.tscn` (layout em `docs/01_game_design/layout_ruinas_cinzentas.md`). "Novo jogo" abre a intro, que leva à sala 0 (ver Cutscenes).
- **Áreas 1–9 no layout v2**, geradas por `tools/levels/build_ruinas_v2.gd` a partir dos mapas ASCII `tools/levels/ruinas_v2/0X_*.txt` (1 caractere = 1 tile; legenda no topo do gerador: `#` pedra, `-` viga atravessável, `B` parede rachada, `^` espinhos, `=` laje de 2 correntes, `~` laje de 1 corrente, `p` spawn, `o` Oco, `m` Mariposa, `a` Veio de Âmbar, `r` Fragmento de Memória, `k` Âncora, `D` porta de um lado só). Portas, entradas, placas, correntes e decoração ficam no código do gerador (`deco()` apoia o pé da peça no chão — e afunda os montes de pedra alguns px, `DECO_SINK`: entulho 6, coluna caída 4, cristais 2, senão as pedrinhas soltas de baixo parecem flutuar; `hang()` pendura o topo no teto — estandartes). **Regra:** nenhuma decoração flutua; o `ruinas_v2_route_check` confere. Rodar de novo **reescreve** as dez cenas (ajuste no mapa e gere de novo, ou ajuste à mão depois e não gere mais). Os nomes de arquivo das salas 5–9 ficaram os do rascunho 1 (`ruinas_05_corredor` = Ponte das Correntes, `ruinas_06_galeria` = Poço da Galeria) para não quebrar saves e portas. Helpers novos: `abyss()` (KillZone montada no código, com névoa automática), `memory()` (memória com id próprio), `side_door()` (porta extra com nomes próprios: o atalho 7 → 3 usa a entrada `atalho` nas duas salas) e `finish(..., limit_right)`.
  - 1 Despertar (67 × 19 tiles): rampa, degrau alto, fosso com espinhos; termina na saída `Queda` (`walk_out` desligado, forma 192 × 24 no fundo do buraco) → entrada `queda` da sala 2.
  - 2 Escadaria Partida (48 × 40): patamares em zigue-zague (os buracos levam ao andar de baixo), 2 Ocos, `ParedeRachada1` (coluna 48, linhas −7..−5) com um Fragmento de Memória atrás; porta direita no chão da linha 4. Os andares largos ficam em 5 colunas de sustentação (fundo); do fundo se volta ao andar do meio por 2 beirais de parede.
  - 3 Âncora do Limiar (48 × 27): santuário da Âncora (coluna 8) embaixo; logo depois, **fosso de espinhos de 7 tiles (colunas 13–19) que ensina o golpe para baixo** (placa "S J — No ar: golpe para baixo"; largo demais para pular, errar devolve ao chão perto da Âncora). Depois um Oco e a **colunata partida**: colunas em pé no chão (topos nas linhas 3 e 0), um beiral de parede na 2ª coluna (volta de quem cai) e a laje de uma corrente (linha −3) até a torre da saída (colunas 37–47, saída na linha −6). Teto baixo (abóbada, colunas 9–32) no meio; no alto à esquerda, a sacada com a `PortaTrancada1` (`OneWayDoor`, abre pela esquerda: atalho futuro da sala 7).
  - 4 Salão dos Colossos (96 × 33): **a rota de cima é o desafio, a de baixo é só caminho de volta.** Rota alta: 9 lajes penduradas (4 de uma corrente) e as cabeças de dois colossos (cena `Colossus`, colunas 28 e 55) até a saída alta (sacada na linha −4), ao lado da placa "Curar com âmbar". Colossos assimétricos: degraus à direita, costas lisas à esquerda — quem cai sobe no colosso que ficou para trás e retoma pela cabeça dele (ponto de retomada); antes do 1º, escadaria até a entrada. Torre da saída é parede lisa: o chão de baixo nunca é atalho para a frente. Embaixo: 6 Ocos, 1 Mariposa, fosso de espinhos (colunas 46–49). Desvio alto até o Fragmento de Memória (laje curta pendurada no beiral de parede, beiral, laje comprida). 2º colosso com a variação `colosso_enterrado_b.png` (capuz rachado, espada quebrada). **Regras:** no máximo ~4 correntes por tela; **cura rara: um único Veio de Âmbar no nível 1 inteiro**, na sala 7 (depois do 1º fosso de espinhos, ao pé da estátua, antes da arena do chefe); nada de pedra ou plataforma solta no ar (bloco encosta na borda da sala ou numa coluna de sustentação; plataforma presa numa parede em pelo menos uma ponta; o resto é laje pendurada).
- Todas seguem a mesma árvore: `Backdrop`, `DecorBack`, `Terrain` (+`Art`), `Decor`, `Hints`, `Items`, `Entries`, `Exits`, `Enemies` (`EnemyRespawner`), `PlayerSpawn`, `Player`, `Foreground`, `HUD`, `GameCamera`, `PauseMenu`, `RestMenu`.
- Portas: a da esquerda tem entrada `porta_esq`, a da direita `porta_dir` (receita da porta lateral acima). Corredores de 6 tiles fora da câmera.
- Âncoras nas salas 3 (Limiar) e 7 (Âncora do Colosso). Buracos com `KillZone` nas salas 2, 5 e 7. Sala 7 (decisão do dev, 15/12): sem Dash, os três vãos viraram **fossos de espinhos no nível do chão**, largos demais para pular, atravessados com pogo — 1 reto (colunas 14–20, revisão da sala 3), 2 subindo 2 tiles até o bloco alto (30–35), 3 saindo da laje que vira (45–54). Sala 6: a parede rachada no fim do andar 2 (coluna 44, linhas −14/−13) guarda o nicho secreto da **Lança Cristalina**; a estátua do topo é só decoração. Sala 9: o **Dash** no pedestal. O atalho 7→3 foi **fechado** (dev, 15/12: chegava a uma sacada vazia): o poço e a passagem embaixo do último patamar da sala 7 viraram pedra e saíram as saídas `ParaAtalho` das duas salas. A sacada da sala 3 com a `PortaTrancada1` (abre só do lado da sacada) fica reservada para o backtracking futuro (religar com `side_door()`). Inimigos a mais, com sutileza, onde estava vazio: um Oco no fundo da Escadaria (sala 2), um no andar 1 do Poço (sala 6) e um no bloco alto da sala 7.
- Chefe da sala 8: **Guardião das Sombras** (`scenes/enemy/boss_guardiao.tscn`, nó `Guardiao`), filho direto da sala (fora do `EnemyRespawner`, não renasce). Ver a seção do chefe em Inimigos.
- `scenes/world/tutorial_hint.tscn` + `scripts/world/tutorial_hint.gd` (`class_name TutorialHint`): placa de teclas. Exports `keys` (ícones), `key_labels`, `text`, `fade_time`. A área `Zone` (Mask 1) acende e apaga a placa (Tween de opacidade).
- `scenes/world/boss_gate.tscn` + `scripts/world/boss_gate.gd` (`class_name BossGate`, `StaticBody2D` Layer 5 / Mask 0): fecha a saída da arena. Visual: pilar de 4 tiles num `TileMapLayer` filho (`Pillar`, sem colisão) com `RuinTerrainArt`. Export `boss: EnemyBase`; no `died` do chefe registra chefe e porta como "coletados" (save) e some.

### Save em disco
- `scripts/autoload/save_manager.gd` (autoload `SaveManager`, registrado **antes** do `GameManager`): só lê e grava o arquivo.
  - `save_game(data)`, `load_game() -> Dictionary` (`{}` se não houver save, se estiver corrompido, de outra versão ou se a fase não existir mais), `has_save()`, `delete_save()`.
  - Arquivo: `user://saves/save_01.json` (no editor: **Projeto > Abrir pasta de dados do usuário**). Grava num `.tmp` e depois renomeia, para um fechamento no meio da escrita não estragar o save antigo.
  - `SAVE_VERSION` (hoje 2; a 1 guardava a mana no campo "eco" e é ignorada): aumente se o formato mudar de um jeito incompatível.
- O que vai no save é decidido pelo `GameManager` (`_build_save_data` / `_load_save_state`; os dados do player usam `_player_data` / `_apply_player_data`, os mesmos da troca de sala):
  ```json
  {"version": 1, "saved_at": 1765700000, "scene": "res://scenes/world/test_level.tscn",
   "respawn_position": [982, 207], "has_respawn_point": true,
   "player": {"eco": 20},
   "lost_eco": {"amount": 15, "position": [1400, 207]},
   "lit_checkpoints": ["Checkpoint"]}
  ```
  `scene` é a **sala da Âncora** (onde o player acorda ao continuar), não a sala onde ele estava. `lost_eco` é `null` quando não há sombra e tem `"scene"` (a sala da sombra). `lit_checkpoints` e `collected_items` são chaves `"res://…/sala.tscn::Caminho/Do/No"` (o mesmo nome de nó pode existir em várias salas); saves antigos, só com o caminho, são convertidos para a sala do save (`_saved_key`). `player` também guarda `amber_upgrades`, `memories` (`known`, `equipped`, `extra_slots`) e `stats` (`PlayerStats.to_dict()`: nível e os 6 atributos; ao carregar, `from_dict()` + `player.apply_stats()`).
- Quando salva: ao **descansar**, ao **morrer** (já com o eco perdido marcado: fechar o jogo não devolve o eco), ao **recuperar o eco** e ao **fechar a janela** (guarda o eco ganho desde o último descanso).
- Ao continuar: o player acorda no último altar (ou no `PlayerSpawn`, se nunca descansou), com HP, stamina e mana cheios, o eco salvo, os altares acesos (`Checkpoint.light()`, sem clarão) e a sombra de eco no lugar. Os inimigos começam todos vivos.
- "Novo jogo" zera o estado do `GameManager`, mas **não apaga** o save: ele só é sobrescrito no primeiro descanso/morte da nova partida.
- Ainda **não** vai no save: HP atual, inimigos mortos, posição exata fora do altar, sala atual (fechar o jogo noutra sala acorda na Âncora).

### Sistemas (autoloads futuros)
- `GameManager.gd` e `SaveManager.gd` (já existem, ver acima)
- `GameFeel` (`scripts/autoload/game_feel.gd`): `hitstop(seg)` (põe `Engine.time_scale` em 0,05 por um instante, com Timer em tempo real) e `shake(força, seg)` (sinal `shake_requested`, ouvido pela `GameCamera`). Usos: acerto do player numa criatura (`PlayerCombat.hit_stop_time` 0,045 s + tremor 2,5), golpe em pedra (só tremor 1,25), morte de inimigo (0,08 s + 4), player apanha (0,09 s + 6).
- `AudioManager` (`scripts/autoload/audio_manager.gd`, roda com o jogo pausado): `play(id, posição = INF, volume_extra = 0)` e `play_ambience(id)`.
  - Tabela `SOUNDS`: id → arquivos (sorteia um), volume em dB, variação de tom (±) e `gap` (intervalo mínimo entre repetições do mesmo id).
  - Com posição, toca num dos 24 `AudioStreamPlayer2D` (some a 1100 px da câmera); sem posição, num dos 8 `AudioStreamPlayer` (menus, cerimônias). Canais em rodízio: se todos estão ocupados, o mais antigo é cortado.
  - Ambiente: `Room.ambience` (padrão `&"ruinas"`) chama `play_ambience` no `_ready`; pedir o mesmo id que já toca não faz nada (o vento continua entre salas). O laço é ligado no código (`loop_mode` numa cópia do `AudioStreamWAV`), sem mexer no `.import`.
  - Buses em `default_bus_layout.tres`, em árvore: `Master` ← `Jogo` (tudo do mundo; efeito 0 = passa-baixa 900 Hz da pausa, desligado) ← `Efeitos` ← `SFX` (reverberação de ruína escura, wet 0,16, damping 0,85) e `SFXSeco` (wet 0,04: pouso numa laje pendurada, `PlayerAudio` vê se o chão está no grupo `hanging_slab_body`); `Jogo` ← `Ambience` (−4 dB) ← `Ecos` (sussurros: passa-baixa 3,2 kHz + reverb longo); `Jogo` ← `Music`; `Master` ← `UI` (sons de menu, chave `"bus"` na tabela: não abafam na pausa). `play()` aceita um bus só daquela vez.
  - **Volume do jogador**: `AudioSettings` (`scripts/systems/audio_settings.gd`, classe estática) — canais geral/música/efeitos/ambiente → buses `Master`/`Music`/`Efeitos`/`Ambience`, de 0 a 1 (0 = mudo), padrão 0,8/0,6/0,8/0,8; salvos em `user://configuracoes.cfg` (fora do save do jogo). O `AudioManager` chama `load_and_apply()` no `_ready`. Tela: `VolumePanel` (`scripts/ui/volume_panel.gd`, nó `Root/Volume` do menu de pausa, aberto pelo botão "Som"; monta 4 linhas de `HSlider` no código, Esc/Voltar fecha e salva).
  - **Pausa**: `AudioManager.set_paused_mix(pausado, tempo = 0,25)` liga o passa-baixa do `Jogo` e baixa o bus para −10 dB (`PAUSE_DUCK_DB`); ao despausar volta a 0 dB e desliga o filtro. Chamado por `PauseMenu.open()/close()`.
  - Sussurros: `AmbientWhispers` (`scripts/systems/ambient_whispers.gd`, filho do `AudioManager`, pausável) lê a pasta da área (`AMBIENCE[id]["whispers"]`, via `ResourceLoader.list_directory`) e toca uma fala a cada 9–22 s, de um lado da câmera. As falas são gravadas pelo dev: ver `docs/05_ai_handoffs/sussurros_latim.md`.
  - Sons em `assets/audio/sfx/*.wav`, gerados por `tools/audio/gen_sfx.py` (síntese com numpy/scipy; mesma semente = mesmos arquivos). Direção: densa e carregada (tudo abaixo de ~4 kHz, saturação leve, impactos graves, metal desafinado, "coro" por formantes). São placeholders: para trocar um som, substitua o `.wav` mantendo o nome.
  - Gravações CC0 (OpenGameArt) com prefixo `rec_*.wav` (mono, 44,1 kHz, pico em −1 dB; originais em `assets/source/terceiros/sons/`): passos na pedra (`step`), correntes (`chain`), entulho (`rubble`, toca junto com `wall_break`), estalo de pedra (`rock_tick`, junto com `hit_stone`), pedra arrastando quando a laje de uma corrente vira (`slab_tip`). Camadas: a chave `"with"` de um id toca outro id junto.
  - Sons de combate gravados (CC0), montados por `tools/audio/build_rec_combat.py` (corta o silêncio do começo, passa-baixa, mistura camadas, pico −1 dB): corte (`swing`: swish pesado), acerto (`hit`: soco + lâmina), dano no jogador (`player_hurt`: pancada surda + o som sintetizado por baixo), pogo (`pogo`: tinido de espadas + quique sintetizado; `pogo_soft`: pancada seca), Oco (`oco_windup` gemido, `oco_attack` grunhido + corte, `enemy_death` estertor + corpo caindo), Mariposa (`moth_windup`/`moth_dive` chiado de inseto, `moth_death`: sem voz, asas batendo cada vez mais fracas + cinza se desfazendo). Cada inimigo escolhe o som da morte em `EnemyBase.death_sound` (padrão `enemy_death`; Mariposa `moth_death`). Os `.wav` sintetizados antigos continuam em `assets/audio/sfx/` (`player_hurt`, `pogo`, `pogo_soft` são camadas dos gravados).
  - **Música** (bus `Music`): `AudioManager.MUSIC` (id → arquivo `.ogg`, volume, `loop_offset`), dois tocadores com fade cruzado (`play_music(id, fade)`, `resume_area_music()`, `fade_to_area_music(fade, silêncio)`, `music_id()`, `music_position()`). A área liga a música dela junto com o ambiente (`AMBIENCE[id]["music"]`): nas Ruínas, "Ruinous Laments" (sem percussão) a −19 dB, atrás do vento. Chefe: `scripts/enemy/boss_music.gd` (`BossMusic`, nó `Music` do Guardião) — acordou: `guardiao_1`; ajoelhou (troca de fase): `guardiao_2` no começo do próximo compasso (6 s); morreu: some em 4 s, 6 s de silêncio, volta a da área; se a cena sai no meio da luta, volta a da área. Cortes de "Laments of the War" (80 BPM, compassos de 6 s): fase 1 = 0–30 s + 102–120 s (zumbido e percussão, sem a orquestra; o laço volta a 11,98 s), fase 2 = 30–204 s (orquestral). Emendas com 30 ms de mistura, no ataque de cada compasso.
  - Ambiente em 2 camadas: `AmbienceLoop` (vento sintetizado, `.wav`) e `AmbienceBed` (`AMBIENCE[id]["bed"]`, `.ogg` em laço: `assets/audio/ambience/masmorra_loop.ogg`, vento grave e gotas, volume em `bed_volume`).
  - Quem toca: `PlayerAudio` (nó `Audio` do player, escuta sinais: passos por `StepTimer` só em RUN a cada 0,3 s, pulo, pouso leve/pesado, corte, pogo preciso/fraco, dash, magia, dano por queda de HP, morte, cura, volta dos espinhos); `PlayerCombat` (acerto em criatura/pedra); `EnemyBase` (morte); visuais do Oco e da Mariposa (aviso e ataque: o som também avisa); `EcoProjectile` (impacto); parede rachada, Âncora (acender/descansar), lajes (rangido antes de virar; o pouso é o do player, seco), porta de um lado só, sombra de eco, coletas, tela de habilidade, oferenda de âmbar, `MenuButtons` (foco/confirmar), pausa e menu da Âncora.
- `SceneFlow.gd` (por enquanto a troca de sala e a tela preta ficam no `GameManager` + `ScreenFade`)

### Combate
- `scripts/systems/combat_calculator.gd` — classe estática (`RefCounted` + `class_name CombatCalculator`), **não é autoload**. Centraliza `calculate_physical_damage(stats)`, `calculate_heavy_damage`, postura (`calculate_posture_damage(heavy)`, `calculate_stagger_damage(amount, stunned, heavy)`) e `calculate_spell_damage(stats, base_damage, int_scaling, fth_scaling)`. Usada por `player_combat.gd` (dano físico) e `eco_projectile.gd` (dano do Dardo de Eco, `base_damage = 35` conforme `gdd.md` 6.3).

### Projéteis
- `scenes/projectiles/eco_projectile.tscn` + `scripts/projectiles/eco_projectile.gd` — `class_name EcoProjectile` (Area2D, Layer 2, Mask 8 + 16). Dardo de Eco (GDD 6.3): só causa dano em `HurtBox`, some ao tocar o cenário (Layer 16) ou no fim do alcance, acerta no máximo um alvo.
- Alcance: export `max_range` (px); o `LifetimeTimer` dura `max_range / speed` e, no fim, o projétil se desfaz com a faísca de impacto. Dardo 280 px; Lança Cristalina (`lanca_cristalina.tscn`) 360 px.
- Custo do cast vem da `MemoryData` da magia (`data/memories/*.tres`: Dardo mana 24 / stamina 8, Lança 48 / 12). Intervalo entre magias: `spell_cooldown` do player (0,5 s). `player_magic.gd` espelha o `SpellSpawnPoint` conforme `facing_direction`.

### Cena de teste
- `scenes/world/test_level.tscn`
- `scripts/world/test_level.gd` — conecta HUD ao player via `hud.connect_to_player(player)`

### Testes automáticos
- `tests/room_transition_check.gd`: chão de tiles, plataforma one-way, troca de sala (valores do player), morte em outra sala, sombra, veio coletado, Âncora, continuar e save antigo. Rodar na raiz do projeto:
  `godot --headless --path . -s res://tests/room_transition_check.gd` (sai com o número de falhas). Faz backup do save e devolve no fim.
- `tests/game_feel_check.gd`: stretch da tela, abismo que devolve sem matar (e tem névoa), hitstop que volta ao normal, câmera olhando para baixo, pouso (sinal `landed` + poeira).
- `tests/hanging_slab_check.gd`: lajes penduradas no Salão — letras do gerador viram lajes, correntes presas no teto (ou na viga de cima), a fixa afunda e segura, a de uma corrente vira, derruba, volta e fica sólida de novo.
- `tests/ruinas_v2_route_check.gd`: Áreas 1–9 do layout v2 — pulos com teclas simuladas, guiando no ar como um jogador (degrau e fosso do Despertar, as lajes do Salão até a sacada (pegando o pouso antes de a laje de uma corrente virar), o fosso de espinhos, a retomada pelos colossos, a escadaria de volta à entrada, que costas dos colossos e torre não se escalam, o desvio alto até a memória, os beirais de volta da Escadaria, o fosso do Limiar que só passa com o golpe para baixo e a colunata até a torre, um único Veio de Âmbar no nível 1 (sala 7), decoração apoiada no chão (ou pendurada no teto), nada de pedra ou plataforma solta no ar) e a queda do Despertar para a Escadaria. Áreas 5–7: a Ponte inteira só com pulo (sem dash), nada fechando o patamar até a porta, a subida opcional da Ponte (lajes do 2º pilar até o alçapão) e o fosso da galeria que não passa sem pogo, os quatro andares do Poço até o topo, a parede rachada do andar 2 com a Lança Cristalina no nicho (câmera até a coluna 49), e que o antigo atalho da Âncora do Colosso está fechado. Nada solto e decoração apoiada nas 9 salas.
- `tests/ruinas_critical_path_check.gd`: **rota de porta a porta, sem teletransporte.** Um "bot" joga com teclas simuladas (andar, pular guiando no ar, dash no alto do pulo, pogo, golpe em parede, E) a partir do "Novo jogo": sala 0 (o despertar, apressado com J) → 9 passando pelas `RoomExit` de verdade, nenhuma sala com Dash (ele é o prêmio da sala 9; a sala 7 passa com pogo), a visão da sala 9 tocando inteira (J passa os quadros); depois cada caminho opcional, da porta de entrada até a recompensa (Fragmentos das salas 2 e 4, Fôlego do Colosso na sala 5, Lança Cristalina no nicho da sala 6). As rotas são listas de passos no topo do arquivo (colunas/linhas do mapa ASCII). Ao mudar um mapa, ajuste a rota da sala: um passo que não chega (ou "travou") indica beco sem saída. Inimigos são tirados; o chefe é derrotado direto. As cerimônias de item (jogo pausado) são fechadas com J.
- `tests/item_get_check.gd`: Veio de Âmbar (coleta sem pausar, vai para a bolsa e o save, lasca só depois de queimar no menu da Âncora, botão some sem âmbar) e tela de nova habilidade do Dash (abre pausada, J só fecha depois do tempo mínimo, jogo volta com o Dash).
- `tests/ruinas_layout_check.gd`: toda porta das Ruínas leva a uma entrada existente; pulos com teclas simuladas (1º vão da Ponte, os três fossos da sala 7 não passam só pulando (precisam do pogo), Fôlego só com dash da sacada); porta do chefe abre e continua aberta. Mesmo comando, trocando o arquivo.
- `tests/mechanics_check.gd`: Dash travado no começo, ganho na sala 9, levado para outra sala e de volta ao continuar; parede rachada quebra no 3º golpe e fica aberta; porta de um lado só (lado errado não abre, lado certo abre, fica aberta).
- `tests/directional_attack_check.gd`: W + ataque bate para cima (hitbox acima da cabeça), S + ataque no chão é de lado, S + ataque no ar acerta o dummy e quica uma vez, sem alvo não quica.
- `tests/spikes_check.gd`: conta do dano (25%, mínimo 30), encostar tira 85 e devolve antes dos espinhos com i-frames, pogo nos espinhos quica sem dano e devolve 10 de stamina, com 50 de vida morre.
- `tests/moth_check.gd`: Mariposa flutua sem cair, não ataca sem ver o player, recua no aviso, mergulha na direção dele e machuca, depois do mergulho persegue de novo (não volta para casa) e ataca outra vez perto do player, a mira acompanha o player no aviso, volta para casa só se o player fugir para longe, golpe no aviso cancela, pogo nela quica, morre no 3º golpe de espada e cai.
- `tests/boss_guardiao_check.gd`: folha × constantes do visual; dorme olhando para a entrada e acorda com o player perto (barra aparece); golpe largo com aviso sem hitbox, arco do corte, machuca e fica parado um instante; andar para trás no aviso NÃO escapa (ele chega e avança), pular na hora escapa; perto sorteia os três golpes sem repetir 3 vezes; investida passa do player e freia; vira antes de atacar quem está atrás; golpe carregado com aviso próprio, onda que corre, machuca, some, e que dá para pular; 2 quiques na cabeça → corte ascendente; com 50% ajoelha invulnerável e levanta na fase 2; passo de sombra persegue, trava perto e sai golpeando; investida dupla; morte abre a porta e tira o corpo.
- `tests/jump_feel_check.gd`: toque rápido = pulo curto, segurar = pulo inteiro (~110 px), meio-termo, buffer antes de tocar o chão, coiote logo depois de sair do chão (e vencido depois de 0,2 s), soltar o espaço não corta o pogo.
- `tests/pogo_stamina_check.gd`: conta de `calculate_pogo_refund` e, no jogo, pogo preciso no dummy (−12 +6), no mesmo dummy de novo (−12), atrasado (−12) e preciso num obstáculo do grupo `pogo_obstacle` (−12 +10).
- `tests/audio_check.gd`: todos os ids carregam arquivo, buses SFX (com reverb) e Ambience, o `gap` corta repetição no mesmo frame, o vento liga em laço e continua entre salas, passos só correndo, golpe toca o corte, sussurros carregados no bus `Ecos` vindo de um lado da câmera, pouso numa laje no bus `SFXSeco`; árvore de buses, sons de menu no bus `UI`, volumes do `AudioSettings` (mudo a 0, salvar e carregar), pausa abafando o bus `Jogo` e o botão "Som" abrindo o painel.
- `tests/lore_check.gd`: as 3 lápides têm texto (sem repetir), "Ler" aparece perto, E abre a leitura (pausa, som abafado, Esc não abre a pausa nem fecha antes do tempo), E fecha e tudo volta; toda memória tem lore e a tela de Memórias tem o campo; a tela de Nova habilidade mostra a lore do Dash; todo item tem ícone, descrição e lore; o Inventário abre pelo menu de pausa, lista Eco, Lascas e as memórias, mostra a lore da linha selecionada e Esc volta ao menu.
- `tests/atmosphere_check.gd`: nas 10 salas, fundo desenhado primeiro e frente logo depois do player; céu e três camadas com arte; com a câmera no alto e no fundo da sala, as camadas de ruínas e a névoa chegam à base da tela; a camada de longe anda bem menos que o mundo; as partículas seguem a câmera.
- `tests/cutscene_check.gd`: dados da intro e da visão (texto em todo quadro, sons existem, arte em `assets/cutscenes/` com substituta); o tocador passa sozinho e com J (J no meio da frase só completa), segurar Esc pula, modo "volta ao jogo" clareia e sai; título → intro → sala 0; o despertar prende o player e esconde a HUD, devolve tudo com o letreiro, não se repete ao voltar e J apressa; portas 0 ↔ 1; a visão da sala 9 começa ao entrar, pausa, devolve o controle e não se repete.
- `tests/parry_check.gd`: contas da postura do parry; aparar o Oco (sem dano, stamina de volta, atordoado); erro (preso, não ataca, não repete, cedo demais leva o golpe); golpe pelas costas não é aparado; mergulho da Mariposa aparado; Guardião (golpe largo aparado: ~1/3 da postura, recua e volta; 3 parries quebram; investida não aparável e com brilho laranja).
- `tests/posture_check.gd`: cena do golpe de misericórdia (preso, invulnerável, câmera, posição, dano no impacto, cai e levanta, pode matar, longe = golpe comum, Mariposa no ar, chefe na troca de fase); contas da postura e do atordoamento; Oco perde postura, barrinha aparece, volta depois de ~2 s, quebra cancela o aviso de ataque, +50% atordoado, misericórdia (× 2,5) acaba o atordoamento, acaba sozinho em 1,5 s; golpe pesado do player tira 30; Mariposa para no ar; chefe cambaleia e volta, faixa de postura, troca de fase cancela.
- `tests/magic_balance_check.gd`: mana máxima pela fórmula, custo do Dardo, número de disparos com a mana cheia e alcance do Dardo e da Lança.
- Sem plugin (GUT/GdUnit4): é um script `SceneTree` simples. Não usa os tipos do jogo, porque com `-s` ele compila antes dos autoloads.

---

## Collision Layers (configuração atual)

| Layer nº | Valor | Uso |
|---|---|---|
| Layer 1 | 1 | Player (CharacterBody2D) |
| Layer 2 | 2 | AttackArea do player |
| Layer 3 | 4 | HurtBox do player |
| Layer 4 | 8 | HurtBox dos inimigos |
| Layer 5 | 16 | Mundo (chão, paredes, plataformas) |
| Layer 6 | 32 | Ataques inimigos |

Os nomes das layers estão definidos em Project Settings → Layer Names → 2D Physics.

**Regras:**
- `Player` → Layer 1, Mask 16 (colide só com o Mundo)
- Chão/paredes (`StaticBody2D`) → Layer 16, Mask 0
- `AttackArea` → Layer 2, Mask 8
- `HurtBox` do inimigo → Layer 8, Mask 2 (é ela que recebe o dano)
- Corpo do inimigo (`CharacterBody2D`) → fora da Layer 8, para não receber o mesmo golpe duas vezes (hoje Layer 0 / Mask 0; o dummy não se move)
- `HurtBox` do player → Layer 4, Mask 32
- Ataques inimigos (Area2D) → Layer 32, Mask 4; chamam `HurtBox.take_damage(dano, global_position)`

---

## Sistema de sinais (HUD)

O player emite 4 sinais que a HUD escuta:
- `hp_changed(current: int, maximum: int)`
- `stamina_changed(current: float, maximum: float)`
- `mana_changed(current: int, maximum: int)`
- `eco_changed(amount: int)` (eco carregado, sem máximo)

Conexão feita em `test_level.gd` via `hud.connect_to_player(player)`.

---

## Fórmulas de atributos
- HP = 100 + VIG * 20
- STA_MAX = 50 + STA * 10
- MANA_MAX = 20 + (INT + FTH) * 4 (14/12/2026: era 30 + (INT + FTH) * 8; a magia ficava forte demais)

---

## Convenções
- Uma cena principal por entidade jogável/importante.
- Scripts com nomes iguais às cenas quando forem scripts principais.
- Lógica de cálculo separada de lógica visual quando possível.
- Evitar scripts monolíticos.
- Refatorar somente quando houver ganho real de clareza.
- Toda mudança estrutural importante deve ser registrada neste documento.

---

## Status técnico atual (13/05/2026)

### Concluído
- Player controller base (movimento, pulo, dash, ataque, magia)
- HUD via sinais (sem polling)
- Collision layers configuradas corretamente
- Cena de teste funcional
- PlayerCombat e PlayerMagic separados do player.gd
- GameManager autoload criado
- `await create_timer` substituído por nós Timer no player
- CombatCalculator centralizando dano físico e mágico (usado por PlayerCombat e EcoProjectile)
- EnemyDummy com HurtBox separado (corpo não recebe dano)
- Dardo de Eco revisado (Timer, colisão com cenário, custo de stamina, spawn espelhado)
- Renascer ao morrer + KillZone
- Máquina de estados do player + AnimationPlayer com a folha do Eco-Vagante

### Próximo foco
- Preparar integração com AnimationPlayer
