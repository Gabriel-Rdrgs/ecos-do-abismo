extends StaticBody2D
class_name BossGate

## Bloqueio de pedra na saída da arena (Layer 5 / Mask 0, como o cenário).
## Visual: um pilar de pedra (nó Pillar, sem colisão própria, desenhado pelo RuinTerrainArt).
## Some quando o chefe (`boss`) morre. A porta aberta e o chefe derrotado vão para o
## save como itens "coletados": ao voltar à arena, nenhum dos dois aparece. Se o chefe tem DEFEATED_FLAG
## (ex.: BossGuardiao), a vitória também vira marca da história.

@export var boss: EnemyBase

## Altura do pilar em tiles (a colisão tem 32 x 128 px).
const PILLAR_TILES: int = 4

func _ready() -> void:
	# o pilar é desenhado pelo RuinTerrainArt, igual ao resto do cenário
	var pillar := $Pillar as TileMapLayer
	for y: int in PILLAR_TILES:
		pillar.set_cell(Vector2i(0, y), 0, RuinTerrainArt.SOLID)
	if boss != null:
		boss.died.connect(_on_boss_died)

func _on_boss_died() -> void:
	_save_victory()
	queue_free()

func _save_victory() -> void:
	var flag: Variant = boss.get_script().get_script_constant_map().get("DEFEATED_FLAG")
	if flag is String:
		GameManager.set_flag(flag) # antes do save do register_collected
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(boss, player)
		GameManager.register_collected(self, player)
