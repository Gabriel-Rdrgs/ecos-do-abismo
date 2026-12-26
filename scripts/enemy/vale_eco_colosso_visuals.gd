extends Node2D
class_name ValeEcoColossoVisuals

## Visual do Eco de Colosso (vale_eco_colosso_sheet.png, 5 colunas). Só escuta os sinais dele.

const DANGER := Color(1.0, 0.5, 0.18)
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _enemy: ValeEcoColosso
var _glint: Sprite2D
var _time: float = 0.0

func setup(enemy: ValeEcoColosso) -> void:
	_enemy = enemy
	StunAnimation.replace_all(animation_player, {
		&"walk": [[0, 1, 2, 3], 4.0, true], # o gesto (o nome é o da cena do Oco)
		&"warn": [[5, 6], 0.45],
		&"fall": [[7, 8], 0.2],
		&"rest": [[8], 0.5],
		&"stun": [[10, 11], 0.35],
		&"stun_loop": [[12, 13], 1.0, true],
		&"mercy_fall": [[10, 11, 12], 0.6],
		&"mercy_getup": [[13, 2, 1], 0.6],
		&"death": [[15, 15, 16, 17, 18, 19], 2.4],
	})
	_glint = Sprite2D.new()
	_glint.texture = GLINT_TEX
	_glint.visible = false
	_glint.position = Vector2(-10.0, -84.0) # o punho erguido
	add_child(_glint)
	enemy.state_changed.connect(_on_state_changed)
	enemy.stunned.connect(func() -> void:
		animation_player.play(StunAnimation.STUN)
		animation_player.queue(StunAnimation.STUN_LOOP))
	enemy.stun_ended.connect(_refresh)
	enemy.mercy_started.connect(func() -> void: animation_player.play(StunAnimation.STUN_LOOP))
	enemy.mercy_hit.connect(func() -> void:
		if not _enemy.is_dead:
			animation_player.play(&"mercy_fall"))
	enemy.getting_up.connect(func() -> void: animation_player.play(&"mercy_getup"))
	enemy.got_up.connect(_refresh)
	enemy.died.connect(func() -> void: animation_player.play(&"death"))
	_refresh()

func _process(delta: float) -> void:
	_time += delta
	var warning := _enemy != null and _enemy.state == ValeEcoColosso.State.WARN and not _enemy.is_dead
	_glint.visible = warning
	if warning:
		var k := absf(sin(_time * 9.0))
		_glint.scale = Vector2.ONE * (0.2 + 0.14 * k)
		_glint.modulate = Color(DANGER, 0.45 + 0.5 * k)
	if _enemy != null and not _enemy.is_dead: # luz gasta: oscila de leve
		sprite.self_modulate.a = 0.86 + 0.06 * sin(_time * 1.7)

func _refresh() -> void:
	_on_state_changed(_enemy.state)

func _on_state_changed(state: ValeEcoColosso.State) -> void:
	match state:
		ValeEcoColosso.State.GESTURE, ValeEcoColosso.State.PAUSE:
			if animation_player.current_animation != "walk":
				animation_player.play(&"walk", 0.0)
		ValeEcoColosso.State.WARN:
			_time = 0.0
			animation_player.play(&"warn")
			AudioManager.play(&"eco_colosso_warn", _enemy.global_position)
		ValeEcoColosso.State.FALL:
			animation_player.play(&"fall")
		ValeEcoColosso.State.REST:
			animation_player.play(&"rest")
