extends Node2D
class_name CarrascoFarewell

## Vila Cerrada, V4: a morte do Carrasco (cena de sala, `proposta_cutscenes.md`, parte 3). O player continua solto.
## Silêncio; o porão escurece; ele fica de joelhos e solta a corrente. Ela se arrasta sozinha pelo chão, aos puxões,
## na direção da grade que ele guardava, até parar. Só então ele vira cinza, e `finished` manda a grade subir
## (VilaArenaGate) e a chave aparecer (VilaBossDrop). A vitória é salva na hora da morte: sair no meio não perde nada.
## O capuz, o machado e a corrente ficam no chão para sempre (marca no save).

signal finished

## "carrasco_resto:<x>:<lado>:<ponta da corrente>:<fim da corrente>"
const REMAINS_FLAG_PREFIX := "carrasco_resto:"
const DARK_ALPHA := 0.62
const FRONT_DARK := Color(0.3, 0.3, 0.34, 0.6)
const CAMERA_CLOSER := 1.15
const KNEEL_TIME := 2.4
## Puxões da corrente: [px, tempo, parada depois].
const PULLS: Array[Vector3] = [Vector3(84, 0.55, 0.45), Vector3(76, 0.6, 0.5), Vector3(62, 0.75, 0.65), Vector3(38, 1.3, 0.0)]
## Silêncio com a corrente parada, antes das cinzas.
const STILL_TIME := 0.8
const ASH_TIME := 1.9
const CHAIN_LENGTH := 176.0

@export var boss: VilaCarrasco
## O chão da arena e as bordas dela (x), no espaço da sala.
@export var floor_y: float = 651.0
@export var arena_x: Vector2 = Vector2(320, 1600)

var _chain: FloorChain
var _dark: ColorRect
var _quiet_id: StringName = &""

func _ready() -> void:
	if GameManager.has_flag(VilaCarrasco.DEFEATED_FLAG):
		_show_remains()
		return
	if boss == null:
		return
	(boss.visual as VilaCarrascoVisuals).waits_farewell = true
	boss.died.connect(_on_boss_died)

func _on_boss_died() -> void:
	boss.death_timer.timeout.disconnect(boss.queue_free) # o que sobra dele fica
	var hand := boss.global_position.x + 14.0 * boss.facing_direction
	var pull := _pull_direction(hand)
	var total := 0.0
	for p: Vector3 in PULLS:
		total += p.x
	GameManager.set_flag("%s%d:%d:%d:%d" % [REMAINS_FLAG_PREFIX, roundi(boss.global_position.x),
		boss.facing_direction, roundi(hand + pull * total), roundi(hand + pull * (total - CHAIN_LENGTH))])
	_quiet_id = AudioManager.ambience_id()
	AudioManager.play_ambience(&"", 0.5)
	_darken()
	_chain = FloorChain.new()
	_chain.position = Vector2(hand, floor_y)
	_chain.pull = pull
	_chain.length = CHAIN_LENGTH
	_add_to_room(_chain, boss.get_index() + 1)
	var t := create_tween()
	t.tween_interval(KNEEL_TIME)
	var at := 0.0
	for p: Vector3 in PULLS:
		t.tween_callback(_pull_sound.bind(p.x))
		t.tween_property(_chain, "head", at + p.x, p.y).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		at += p.x
		if p.z > 0.0:
			t.tween_interval(p.z)
	t.tween_interval(STILL_TIME)
	t.tween_callback((boss.visual as VilaCarrascoVisuals).crumble)
	t.tween_interval(ASH_TIME)
	t.tween_callback(_finish)

func _finish() -> void:
	finished.emit()
	_camera_zoom(1.0)
	_tween_front(Color.WHITE, 2.8)
	var out := _dark.create_tween()
	out.tween_property(_dark, "color:a", 0.0, 2.8).set_trans(Tween.TRANS_SINE)
	out.tween_callback(_dark.queue_free)
	_restore_ambience(3.0)

## Saiu da sala no meio da cena: o ambiente volta com a próxima.
func _exit_tree() -> void:
	_restore_ambience(1.0)

func _restore_ambience(fade: float) -> void:
	if _quiet_id != &"" and AudioManager.ambience_id() == &"":
		AudioManager.play_ambience(_quiet_id, fade)
	_quiet_id = &""

# ---------------------------------------------------------------- peças
## Para a grade da pedra (à esquerda); morreu perto dela, a corrente vai para o outro lado.
func _pull_direction(from_x: float) -> float:
	return -1.0 if from_x - arena_x.x > 300.0 else 1.0

func _pull_sound(strength: float) -> void:
	AudioManager.play(&"carrasco_chain", _chain.global_position + Vector2(_chain.head * _chain.pull, 0), (strength - 84.0) * 0.18)

func _darken() -> void:
	_dark = ColorRect.new()
	_dark.name = "Escuro"
	_dark.color = Color(0.012, 0.01, 0.014, 0.0)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.position = Vector2(arena_x.x - 1200.0, floor_y - 1200.0)
	_dark.size = Vector2(arena_x.y - arena_x.x + 2400.0, 2000.0)
	_add_to_room(_dark, boss.get_index())
	_dark.create_tween().tween_property(_dark, "color:a", DARK_ALPHA, 1.8)
	_tween_front(FRONT_DARK, 1.8)
	_camera_zoom(CAMERA_CLOSER)

func _add_to_room(node: Node, index: int) -> void:
	get_parent().add_child(node)
	get_parent().move_child(node, index)

func _tween_front(color: Color, seconds: float) -> void:
	var front := get_node_or_null(^"../Foreground") as CanvasItem
	if front != null:
		front.create_tween().tween_property(front, "modulate", color, seconds)

func _camera_zoom(factor: float) -> void:
	var camera := get_viewport().get_camera_2d() as GameCamera
	if camera != null:
		camera.scene_zoom(factor)

func _show_remains() -> void:
	for flag: String in GameManager.story_flags:
		if not flag.begins_with(REMAINS_FLAG_PREFIX):
			continue
		var parts := flag.trim_prefix(REMAINS_FLAG_PREFIX).split(":")
		var body := VilaCarrascoVisuals.remains()
		body.name = "RestosDoCarrasco"
		body.position = Vector2(float(parts[0]), floor_y)
		body.scale.x *= float(parts[1])
		add_child(body)
		_chain = FloorChain.new()
		_chain.pull = signf(float(parts[2]) - float(parts[3]))
		_chain.length = CHAIN_LENGTH
		_chain.position = Vector2(float(parts[3]), floor_y)
		_chain.head = CHAIN_LENGTH
		add_child(_chain)
		return

## Corrente deitada no chão: sai de um monte na origem e se estica para o lado `pull`; `head` = distância da ponta.
class FloorChain extends Node2D:
	const LINK := 8.0
	const OUTLINE := Color(0.09, 0.08, 0.09)
	const BODY := Color(0.33, 0.31, 0.31)
	const SHINE := Color(0.56, 0.52, 0.49)

	var pull: float = 1.0
	var length: float = 176.0
	var head: float = 0.0:
		set(value):
			head = value
			queue_redraw()

	func _draw() -> void:
		if head <= 1.0:
			return
		for i: int in int(length / LINK):
			var x := head - i * LINK
			if x < 0.0:
				return # o resto ainda está debaixo dele
			var at := Vector2(x * pull, -2.0 + 0.9 * sin(x * 0.11) + 0.5 * sin(i * 2.1))
			if i % 2 == 0:
				draw_set_transform(at, 0.12 * sin(i * 1.7), Vector2(1.0, 0.5))
				draw_arc(Vector2.ZERO, 4.6, 0.0, TAU, 12, OUTLINE, 3.6)
				draw_arc(Vector2.ZERO, 4.4, 0.0, TAU, 12, BODY, 1.8)
				draw_arc(Vector2.ZERO, 4.4, PI * 1.15, PI * 1.85, 6, SHINE, 1.2)
			else:
				draw_set_transform(at, 0.1 * sin(i * 1.3))
				draw_line(Vector2(-4.4, 0), Vector2(4.4, 0), OUTLINE, 3.6)
				draw_line(Vector2(-3.8, 0), Vector2(3.8, 0), BODY, 2.0)
				draw_line(Vector2(-3.0, -0.6), Vector2(3.0, -0.6), SHINE, 0.8)
		draw_set_transform(Vector2.ZERO)
