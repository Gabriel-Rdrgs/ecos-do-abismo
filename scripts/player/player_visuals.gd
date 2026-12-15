extends Node
class_name PlayerVisuals

## Visual do player: escuta os sinais do Player e toca as animações.
## Não decide nada de jogabilidade — só mostra o estado que o player.gd calculou.

const CORPSE_SCENE: PackedScene = preload("res://scenes/player/player_corpse.tscn")
const SLASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_slash.tscn")
const DASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_dash.tscn")
const POGO_VFX: PackedScene = preload("res://scenes/vfx/vfx_pogo_ressonancia.tscn")
const HEAL_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura_ambar.tscn")
const DUST_VFX: PackedScene = preload("res://scenes/vfx/vfx_dust.tscn")
## Pouso: abaixo disto não faz nada (descer um degrau); acima de HARD é "pouso pesado" (treme).
const LAND_MIN_SPEED := 200.0
const LAND_HARD_SPEED := 640.0
## Onde a luz da cura aparece: na runa do peito (relativo ao centro do corpo).
const HEAL_VFX_OFFSET := Vector2(4, -12)

## Onde o corte aparece, relativo ao player olhando para a direita (mesma altura da hitbox).
const SLASH_OFFSET := Vector2(30, -8)
## Cortes para cima e para baixo (centro das hitboxes em player_combat.gd).
const SLASH_OFFSET_UP := Vector2(0, -46)
const SLASH_OFFSET_DOWN := Vector2(0, 42)
## Animações próprias dos golpes para cima/baixo. Enquanto a arte não existir,
## o corpo usa a animação "attack" normal (só o corte gira).
const ATTACK_UP_ANIMATION := &"attack_up"
const ATTACK_DOWN_ANIMATION := &"attack_down"
const POGO_ANIMATION := &"pogo"

## Estado do player -> nome da animação no AnimationPlayer.
const ANIMATION_BY_STATE: Dictionary = {
	Player.State.IDLE: &"idle",
	Player.State.RUN: &"run",
	Player.State.JUMP: &"jump",
	Player.State.FALL: &"fall",
	Player.State.ATTACK: &"attack",
	Player.State.DASH: &"dash",
	Player.State.CAST: &"cast",
	Player.State.HURT: &"hurt",
	Player.State.HEAL: &"heal",
	Player.State.REST: &"rest",
}

@onready var player: Player = get_parent() as Player
@onready var sprite: Sprite2D = player.get_node("Sprite2D")
@onready var animation_player: AnimationPlayer = player.get_node("AnimationPlayer")
@onready var blink_timer: Timer = $BlinkTimer

## Tocando uma animação de cena (despertar, visão): as trocas de estado não a interrompem.
var _scripted: bool = false
## Escala original do sprite (o "amassar/esticar" volta para ela).
var _base_scale: Vector2
var _squash_tween: Tween

func _ready() -> void:
	player.state_changed.connect(_on_state_changed)
	player.facing_changed.connect(_on_facing_changed)
	player.get_node("Defense").invulnerability_changed.connect(_on_invulnerability_changed)
	blink_timer.timeout.connect(_on_blink_timer_timeout)
	# get_node e não player.amber: este _ready roda antes do _ready (e dos @onready) do player
	var amber := player.get_node("Amber") as PlayerAmber
	amber.heal_applied.connect(_on_heal_applied)
	(player.get_node("Residual") as PlayerResidual).recovered.connect(_on_residual_recovered)
	var rester := player.get_node("Rest") as PlayerRest
	rester.stand_started.connect(_on_rest_stand_started)
	rester.rest_ended.connect(_on_rest_ended)
	var combat := player.get_node("Combat")
	combat.attack_started.connect(_on_attack_started)
	combat.pogo_bounced.connect(_on_pogo_bounced)
	var hazard := player.get_node("Hazard") as PlayerHazard
	hazard.return_started.connect(_on_hazard_return_started)
	hazard.return_finished.connect(_on_hazard_return_finished)
	player.landed.connect(_on_landed)
	player.jumped.connect(_on_jumped)
	_on_facing_changed(player.facing_direction)
	_base_scale = sprite.scale

func _on_state_changed(_previous: Player.State, current: Player.State) -> void:
	if current == Player.State.DEAD:
		_scripted = false
		_spawn_corpse()
		return
	if _scripted:
		return
	animation_player.play(_animation_for(current))
	if current == Player.State.REST:
		# ajoelha uma vez e fica respirando; respira até com o menu da Âncora aberto (jogo pausado)
		animation_player.queue(&"rest_loop")
		animation_player.process_mode = Node.PROCESS_MODE_ALWAYS

	if current == Player.State.DASH:
		_spawn_dash_trail()

## Toca uma animação de cena (ex.: "wake", "rest") até end_scripted(); o estado do player não a troca.
## `then` (opcional) entra na fila depois dela (ex.: "rest_loop" respirando).
func play_scripted(animation: StringName, then: StringName = &"") -> void:
	_scripted = true
	animation_player.play(animation)
	if then != &"":
		animation_player.queue(then)

## Volta às animações do estado atual. `animation` (opcional) toca antes (ex.: "rest_stand").
func end_scripted(animation: StringName = &"") -> void:
	_scripted = false
	if animation != &"":
		animation_player.play(animation)
		animation_player.queue(_animation_for(player.state))
	else:
		animation_player.play(_animation_for(player.state))

func is_scripted() -> bool:
	return _scripted

## Pula para o fim de uma animação de cena (o jogador apressou).
func finish_scripted_animation() -> void:
	if animation_player.current_animation != "":
		animation_player.seek(animation_player.current_animation_length, true)

## No golpe para cima/baixo usa a animação própria, se ela já existir.
func _animation_for(current: Player.State) -> StringName:
	if current == Player.State.ATTACK:
		var direction: Vector2i = player.get_node("Combat").attack_direction
		if direction == Vector2i.UP and animation_player.has_animation(ATTACK_UP_ANIMATION):
			return ATTACK_UP_ANIMATION
		if direction == Vector2i.DOWN and animation_player.has_animation(ATTACK_DOWN_ANIMATION):
			return ATTACK_DOWN_ANIMATION
	return ANIMATION_BY_STATE[current]

func _on_attack_started(direction: Vector2i) -> void:
	_spawn_slash(direction)

## Pogo: o corpo sobe encolhido (animação "pogo"), um anel de ressonância fica no ponto
## do acerto (no mundo, porque o player sobe e o anel não) e um flash rápido no corpo.
## O estado continua ATTACK até o fim do golpe; depois a troca de estado toca o "jump".
## Espinhos: o Vagante se desfaz (some) e reaparece no último chão seguro.
func _on_hazard_return_started() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate:a", 0.0, 0.2)

func _on_hazard_return_finished() -> void:
	sprite.self_modulate.a = 1.0

## Pogo preciso: anel inteiro. Fora do tempo: anel menor e apagado (sem stamina de volta).
func _on_pogo_bounced(point: Vector2, precise: bool) -> void:
	animation_player.play(POGO_ANIMATION)
	var ring := POGO_VFX.instantiate() as Node2D
	ring.global_position = point
	if not precise:
		ring.scale *= 0.7
		ring.modulate.a = 0.45
	player.get_tree().current_scene.add_child(ring)
	sprite.self_modulate = Color(1.5, 1.5, 1.5)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.15)

## Levantando da Âncora (o estado continua REST até o fim, então a troca é aqui).
func _on_rest_stand_started() -> void:
	animation_player.play(&"rest_stand")

func _on_rest_ended() -> void:
	animation_player.process_mode = Node.PROCESS_MODE_INHERIT

## Eco Residual: recuperou vida com um golpe; brilho teal rápido no corpo.
func _on_residual_recovered(_amount: int) -> void:
	sprite.self_modulate = Color(1.0, 1.7, 1.6)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.2)

## A lasca se esfarelou: veias de luz âmbar se abrem na runa do peito.
func _on_heal_applied(_healed: int) -> void:
	var vfx := HEAL_VFX.instantiate() as Node2D
	vfx.position = Vector2(HEAL_VFX_OFFSET.x * player.facing_direction, HEAL_VFX_OFFSET.y)
	player.add_child(vfx) # acompanha o player

## Pouso: poeira e o corpo "amassa" um instante (mais forte quanto maior a queda).
## Pouso pesado: poeira grande e tremor leve da câmera.
func _on_landed(fall_speed: float) -> void:
	if fall_speed < LAND_MIN_SPEED:
		return
	var k := clampf((fall_speed - LAND_MIN_SPEED) / (LAND_HARD_SPEED - LAND_MIN_SPEED), 0.0, 1.0)
	_spawn_dust(0.6 + k * 0.9)
	_squash(Vector2(1.0 + 0.18 * (0.4 + k), 1.0 - 0.16 * (0.4 + k)), 0.16)
	if fall_speed >= LAND_HARD_SPEED:
		GameFeel.shake(3.0, 0.15)

## Pulo: o corpo estica um pouco e levanta poeira fina.
func _on_jumped() -> void:
	_spawn_dust(0.45)
	_squash(Vector2(0.88, 1.12), 0.14)

func _squash(amount: Vector2, time: float) -> void:
	if _squash_tween != null:
		_squash_tween.kill()
	sprite.scale = _base_scale * amount
	_squash_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(sprite, "scale", _base_scale, time)

## Poeira nos pés, no mundo (fica no lugar).
func _spawn_dust(strength: float) -> void:
	var dust := DUST_VFX.instantiate() as DustPuff
	dust.strength = strength
	dust.global_position = player.global_position + Vector2(0, 26)
	player.get_tree().current_scene.add_child(dust)

func _on_facing_changed(direction: int) -> void:
	sprite.flip_h = direction < 0

## Pisca enquanto o player está invulnerável depois de levar dano.
func _on_invulnerability_changed(active: bool) -> void:
	if active:
		blink_timer.start()
	else:
		blink_timer.stop()
		sprite.modulate.a = 1.0

func _on_blink_timer_timeout() -> void:
	sprite.modulate.a = 0.35 if sprite.modulate.a > 0.5 else 1.0

## O corte acompanha o player (é filho dele) e dura só ~0,17 s.
## A arte foi desenhada com a curva para a esquerda, por isso espelha ao olhar para a direita.
## Para cima/baixo, o mesmo corte é girado 90°.
func _spawn_slash(direction: Vector2i) -> void:
	var slash := SLASH_VFX.instantiate() as Sprite2D
	if direction == Vector2i.UP:
		slash.position = SLASH_OFFSET_UP
		slash.rotation = PI / 2.0 # a "esquerda" da arte passa a apontar para cima
		slash.flip_v = player.facing_direction > 0
	elif direction == Vector2i.DOWN:
		slash.position = SLASH_OFFSET_DOWN
		slash.rotation = -PI / 2.0
		slash.flip_v = player.facing_direction < 0
	else:
		slash.position = Vector2(SLASH_OFFSET.x * player.facing_direction, SLASH_OFFSET.y)
		slash.flip_h = player.facing_direction > 0
	player.add_child(slash)

## O rastro fica no mundo, onde o dash começou (atrás do player).
func _spawn_dash_trail() -> void:
	var trail := DASH_VFX.instantiate() as Sprite2D
	trail.global_position = player.global_position
	trail.flip_h = player.facing_direction < 0
	player.get_tree().current_scene.add_child(trail)

## O player some e vai para o spawn na hora da morte (ver player.gd/move_to_spawn).
## A animação de morte roda num "corpo" separado que fica no lugar e some sozinho.
func _spawn_corpse() -> void:
	var corpse := CORPSE_SCENE.instantiate() as Node2D
	corpse.global_position = player.global_position
	corpse.get_node("Sprite2D").flip_h = sprite.flip_h
	player.get_tree().current_scene.add_child(corpse)
