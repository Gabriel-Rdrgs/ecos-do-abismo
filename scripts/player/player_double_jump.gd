extends Node
class_name PlayerDoubleJump

## Pulo Duplo (habilidade `"pulo_duplo"`, ganha do Rei dos Esporos no Pântano; layout_pantano.md, seção 8).
## - Mesma força do 1º pulo (`jump_velocity`, ~3,4 tiles), altura variável igual (via `PlayerJump.began_rising()`),
##   mesmo custo de stamina (`jump_stamina_cost`).
## - Volta ao pousar no chão/viga, ao fazer pogo (`combat.pogo_bounced`) ou ao agarrar parede lisa (`claw.clung`).
## - Dash no ar não devolve e não gasta; levar dano no ar não devolve.

signal double_jumped

const ABILITY: StringName = &"pulo_duplo"
const RING_VFX: PackedScene = preload("res://scenes/vfx/vfx_pogo_ressonancia.tscn")

var player: Player
var has_air_jump: bool = true

func setup(p_player: Player) -> void:
	player = p_player
	if player.combat != null and player.combat.has_signal("pogo_bounced"):
		player.combat.pogo_bounced.connect(_on_pogo_bounced)
	if player.claw != null and player.claw.has_signal("clung"):
		player.claw.clung.connect(_on_clung)

func restore() -> void:
	has_air_jump = true

func _on_clung(_wall_dir: int) -> void:
	restore()

func _on_pogo_bounced(_point: Vector2, _precise: bool) -> void:
	restore()

## Chamado pelo player logo depois de `jump.update`, antes de `move_and_slide`.
## `can_act`: false se o player está ocupado, pulou da parede ou acabou de pular do chão/coiote neste quadro.
func update(can_act: bool) -> bool:
	if player.is_on_floor():
		has_air_jump = true
		return false
	if not can_act or not has_air_jump:
		return false
	if not player.abilities.has(ABILITY):
		return false
	if player.claw.is_clinging:
		return false
	if not Input.is_action_just_pressed("jump"):
		return false
	if player.current_stamina < player.jump_stamina_cost:
		return false

	# Estilo Hollow Knight: apertar pulo duplo no meio do dash cancela o dash na hora
	if player.is_dashing:
		player.dash.cancel(Input.get_axis("move_left", "move_right"))
	has_air_jump = false
	player.velocity.y = player.jump_velocity
	player._set_stamina(player.current_stamina - player.jump_stamina_cost)
	player.jump.began_rising()
	AudioManager.play(&"jump", player.global_position)
	_spawn_ring()
	double_jumped.emit()
	return true

func _spawn_ring() -> void:
	if player.get_parent() == null:
		return
	var fx := RING_VFX.instantiate() as Node2D
	if fx == null:
		return
	fx.global_position = player.global_position + Vector2(0.0, 22.0)
	player.get_parent().add_child(fx)
