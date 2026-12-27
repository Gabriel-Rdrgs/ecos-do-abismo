extends Node2D
class_name PantanoFolhas

## As Folhas Soltas, o grupo de 3 (Pântano da Podridão; inimigos_pantano.md, 4). Este nó é o que o mapa põe (`t`);
## as três folhas (PantanoFolha) são filhas dele, dormindo no chão lado a lado. Ele decide:
## - Acordar: o jogador entra na WakeArea (filha; ~5 tiles para cada lado das folhas) e todas sobem juntas (som
##   pantano_folhas_farfalhar). Uma folha golpeada acorda o grupo também.
## - A fila: mergulham uma de cada vez, `dive_gap` s uma depois da outra; depois de todas, `round_pause` s de
##   respiro e de novo.
## - A respiração da área (PantanoBreath): enquanto o brejo EXPIRA, o papel pesa: não acordam, e quem está no ar
##   desce e dorme.
## O EnemyRespawner da sala recria o grupo inteiro (este nó é a cena instanciada).

@export var memory_id: String = "pantano_folhas"
@export var dive_gap: float = 0.3
@export var round_pause: float = 1.4
## Se preenchido, a última folha deixa uma página legível (lore) no chão. Só o dormitório usa.
@export var page_lore: String = ""
@export var page_flag: String = ""

var _leaves: Array[PantanoFolha] = []
var _player: Player = null
var _awake: bool = false
var _queue: Array[PantanoFolha] = []
var _gap_timer: Timer
var _round_timer: Timer
var _heavy: bool = false
var _in_area: bool = false

func _ready() -> void:
	for c in get_children():
		if c is PantanoFolha:
			var leaf := c as PantanoFolha
			_leaves.append(leaf)
			leaf.slot = _leaves.size() - 2
			leaf.health_changed.connect(func(_hp: int, _max: int) -> void: _wake_all())
			leaf.died.connect(_on_leaf_died)
	if page_flag != "" and GameManager.has_flag(page_flag):
		_drop_page.call_deferred()
	var area := get_node_or_null("WakeArea") as Area2D
	if area != null:
		area.body_entered.connect(_on_wake_area_body_entered)
		area.body_exited.connect(func(b: Node2D) -> void: if b == _player: _in_area = false)
	_gap_timer = _timer(_next_dive)
	_round_timer = _timer(_start_round)
	_connect_breath.call_deferred()

func _timer(callback: Callable) -> Timer:
	var t := Timer.new()
	t.one_shot = true
	add_child(t)
	t.timeout.connect(callback)
	return t

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	breath.phase_changed.connect(_on_phase_changed)
	_on_phase_changed(breath.phase)

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	_heavy = phase == PantanoBreath.Phase.EXHALE
	if not _heavy:
		if _in_area:
			_wake_all() # o jogador ficou esperando perto: o papel secou
		return
	_awake = false
	_queue.clear()
	_gap_timer.stop()
	_round_timer.stop()
	for leaf in _alive():
		leaf.settle()

func _alive() -> Array[PantanoFolha]:
	var out: Array[PantanoFolha] = []
	for leaf in _leaves:
		if is_instance_valid(leaf) and not leaf.is_dead:
			out.append(leaf)
	return out

func _on_wake_area_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_in_area = true
		_wake_all()

func _wake_all() -> void:
	if _awake or _heavy or _player == null:
		return
	_awake = true
	AudioManager.play(&"pantano_folhas_farfalhar", global_position)
	for leaf in _alive():
		leaf.wake(_player)
	_round_timer.start(_leaves[0].wake_time + 0.5 if not _leaves.is_empty() and is_instance_valid(_leaves[0]) else 1.0)

## Uma rodada: a fila, da folha mais perto do jogador para a mais longe.
func _start_round() -> void:
	if not _awake:
		return
	_queue = _alive()
	if _queue.is_empty():
		return
	_queue.sort_custom(func(a: PantanoFolha, b: PantanoFolha) -> bool:
		return absf(a.global_position.x - _player.global_position.x) < absf(b.global_position.x - _player.global_position.x))
	_next_dive()

func _on_leaf_died() -> void:
	if page_lore == "" or not _alive().is_empty():
		return
	if page_flag != "":
		GameManager.set_flag(page_flag)
	_drop_page()

## A página fica no chão, legível. Não é item: é uma linha de aula.
func _drop_page() -> void:
	if page_lore == "" or get_parent() == null:
		return
	var room := get_parent().get_parent()
	if room != null and room.get_node_or_null("Decor/Lapide_" + page_lore) != null:
		return
	var stone: Node = (load("res://scenes/world/lore_stone.tscn") as PackedScene).instantiate()
	stone.name = "Lapide_" + page_lore
	stone.set("lore_id", page_lore)
	if page_lore == "pantano_pagina_dormitorio":
		stone.set("after_flag", "pantano_respiracao_parada")
		stone.set("after_lore_id", "pantano_pagina_dormitorio_verso")
	var decor := room.get_node_or_null("Decor") if room != null else null
	if decor == null:
		stone.queue_free()
		return
	decor.add_child(stone)
	stone.global_position = global_position

func _next_dive() -> void:
	while not _queue.is_empty():
		var leaf: PantanoFolha = _queue.pop_front()
		if is_instance_valid(leaf) and not leaf.is_dead and leaf.is_idle_in_air():
			leaf.dive()
			_gap_timer.start(dive_gap)
			return
	_round_timer.start(round_pause + 1.0)
