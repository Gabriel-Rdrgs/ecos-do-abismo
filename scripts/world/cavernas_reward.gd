extends Node2D
class_name CavernasReward

## Recompensa de chefe das Cavernas que só aparece depois da vitória (K7: Garra, Fragmento II, a dica
## da Garra e a luz nas paredes lisas da queda). Os nós da recompensa ficam na sala desde o começo,
## mas desligados (sem física, invisíveis) até `defeated_flag` existir; o chefe caiu: aparecem com um
## brilho teal depois de `reveal_delay` s. Assim, morrer depois da vitória não perde nada (a marca está
## no save e eles aparecem ao voltar).
## `after_ability`: os nós de `after_paths` (a visão) só ligam depois que o player ganha essa habilidade
## (a visão vem logo depois da cerimônia da Garra).

@export var defeated_flag: String = "cristal_vivo_vencido"
@export var boss_path: NodePath
@export var reward_paths: Array[NodePath] = []
@export var after_ability: StringName = &"garra"
@export var after_paths: Array[NodePath] = []
@export var reveal_delay: float = 2.2
## Cena da morte (CristalFarewell): com ela, a recompensa aparece no `finished_dying`.
@export var farewell: Node

var revealed: bool = false
var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_reveal)
	add_child(_timer)
	for path in reward_paths + after_paths:
		_set_on(get_node_or_null(path), false)
	if GameManager.has_flag(defeated_flag):
		_reveal.call_deferred()
		return
	if farewell != null:
		farewell.connect(&"finished_dying", _reveal, CONNECT_ONE_SHOT)
		return
	var boss := get_node_or_null(boss_path) as EnemyBase
	if boss != null:
		boss.died.connect(func() -> void: _timer.start(reveal_delay))

func _reveal() -> void:
	revealed = true
	for path in reward_paths:
		_set_on(get_node_or_null(path), true)
	queue_redraw()
	var player := GameManager.current_player()
	if player == null:
		return
	if player.abilities.has(after_ability):
		_after()
	else:
		player.abilities.ability_unlocked.connect(func(id: StringName) -> void: if id == after_ability: _after())

func _after() -> void:
	for path in after_paths:
		_set_on(get_node_or_null(path), true)

func _set_on(node: Node, on: bool) -> void:
	if node == null:
		return
	node.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	if node is CanvasItem:
		(node as CanvasItem).visible = on
	if on and node is Node2D:
		var n := node as Node2D
		n.modulate = Color(0.6, 1.4, 1.35, 0.0)
		create_tween().tween_property(n, "modulate", Color(1, 1, 1, 1), 0.8)
