extends Node2D
class_name EnemyBasicVisuals

## Visual do inimigo básico (Oco Cinzento): toca a animação de cada estado da IA.
## Só escuta sinais do EnemyBasic; não decide nada de jogo.
## Nós filhos: Sprite2D (folha oco_sheet.png) e AnimationPlayer.

## Andar a 40 px/s toca a animação em velocidade 1; mais rápido acelera os passos.
@export var walk_reference_speed: float = 40.0
## Primeiro quadro da linha "stun" (linha 6 da folha × 6 colunas).
const STUN_FIRST_FRAME := 36
## Golpe de misericórdia: linha 7 = leva o golpe e cai de costas; linha 8 = levanta.
const MERCY_FALL_FRAMES: Array[int] = [42, 43, 44, 45, 46]
const MERCY_GETUP_FRAMES: Array[int] = [48, 49, 50, 51]
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _enemy: EnemyBasic
var _glint: Sprite2D
var _windup_t: float = 0.0
var _fluid_time: float = 0.0
var _base_sprite_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0
## Sons do aviso e do golpe (o Vagante Partido troca pelos dele).
var windup_sound: StringName = &"oco_windup"
var attack_sound: StringName = &"oco_attack"

func setup(enemy: EnemyBasic) -> void:
	_enemy = enemy
	_base_sprite_scale = sprite.scale
	_glint = Sprite2D.new()
	_glint.name = "ParryGlint"
	_glint.texture = GLINT_TEX
	_glint.visible = false
	_glint.z_index = 4
	add_child(_glint)
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.died.connect(_on_died)
	animation_player.animation_finished.connect(_on_animation_finished)
	StunAnimation.add_to(animation_player, STUN_FIRST_FRAME)
	enemy.stunned.connect(_on_stunned)
	enemy.stun_ended.connect(_on_stun_ended)
	StunAnimation.add(animation_player, &"mercy_fall", MERCY_FALL_FRAMES, 0.6)
	StunAnimation.add(animation_player, &"mercy_getup", MERCY_GETUP_FRAMES, enemy.getup_time)
	enemy.mercy_started.connect(_on_mercy_started)
	enemy.mercy_hit.connect(_on_mercy_hit)
	enemy.getting_up.connect(_on_getting_up)
	enemy.got_up.connect(_on_stun_ended)
	_on_ai_state_changed(enemy.ai_state)

func _process(delta: float) -> void:
	if _enemy == null or _enemy.is_dead:
		if _glint != null:
			_glint.visible = false
		sprite.rotation = lerpf(sprite.rotation, 0.0, minf(delta * 10.0, 1.0))
		sprite.scale = sprite.scale.lerp(_base_sprite_scale, minf(delta * 10.0, 1.0))
		return
	_fluid_time += delta
	if _enemy.ai_state == EnemyBasic.AiState.WINDUP and not _enemy.is_stunned:
		_windup_t += delta
		var remain := _enemy.windup_time - _windup_t
		if remain <= 0.16 and remain >= 0.0:
			var k := 1.0 - (remain / 0.16)
			_glint.visible = true
			_glint.position = Vector2(12.0 * _enemy.facing_direction, -36.0)
			_glint.scale = Vector2.ONE * (0.12 + 0.14 * sin(k * PI))
			_glint.modulate = Color(0.76, 0.98, 1.0, 0.85 * sin(k * PI))
		else:
			_glint.visible = false
	elif _glint != null:
		_glint.visible = false
	if animation_player.current_animation == "walk":
		# parado na borda: congela no quadro atual em vez de "andar no lugar"
		animation_player.speed_scale = clampf(absf(_enemy.velocity.x) / walk_reference_speed, 0.0, 2.2)
	else:
		animation_player.speed_scale = 1.0

	# Inclinação dinâmica e respiração orgânica
	var target_rot := 0.0
	if not _enemy.is_stunned and not _enemy.in_mercy and not _enemy.is_knocked_down:
		match _enemy.ai_state:
			EnemyBasic.AiState.PATROL, EnemyBasic.AiState.CHASE:
				target_rot = clampf(_enemy.velocity.x * float(_enemy.facing_direction) * 0.00055, -0.08, 0.10)
			EnemyBasic.AiState.WINDUP:
				target_rot = -0.09
			EnemyBasic.AiState.ATTACK:
				target_rot = 0.11
	sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 12.0, 1.0))
	_sx = lerpf(_sx, 1.0, minf(delta * 11.0, 1.0))
	_sy = lerpf(_sy, 1.0, minf(delta * 11.0, 1.0))
	var b := sin(_fluid_time * 2.4) * 0.015 if not _enemy.in_mercy else 0.0
	sprite.scale = Vector2(_base_sprite_scale.x * _sx * (1.0 - b * 0.55), _base_sprite_scale.y * _sy * (1.0 + b))

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	if state == EnemyBasic.AiState.WINDUP:
		_windup_t = 0.0
	match state:
		EnemyBasic.AiState.PATROL, EnemyBasic.AiState.CHASE:
			animation_player.play("walk")
		EnemyBasic.AiState.WINDUP:
			_sx = 0.92
			_sy = 1.08
			animation_player.play("windup")
			AudioManager.play(windup_sound, _enemy.global_position) # o gemido também avisa
		EnemyBasic.AiState.ATTACK:
			_sx = 1.16
			_sy = 0.88
			_spawn_attack_ghost()
			animation_player.play("attack")
			AudioManager.play(attack_sound, _enemy.global_position)
		EnemyBasic.AiState.RECOVER:
			animation_player.play("recover")

func _spawn_attack_ghost() -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null or sprite.texture == null:
		return
	var g := Sprite2D.new()
	g.texture = sprite.texture
	g.hframes = sprite.hframes
	g.vframes = sprite.vframes
	g.frame = sprite.frame
	g.centered = sprite.centered
	g.offset = sprite.offset
	g.global_position = sprite.global_position
	g.global_rotation = sprite.global_rotation
	g.scale = sprite.global_scale
	g.z_index = z_index - 1
	g.modulate = Color(0.85, 0.92, 0.98, 0.34)
	scene.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(g.queue_free)

## Durante o aviso e o golpe ele não reage ao dano (só pisca), para o aviso nunca sumir da tela.
func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0 or _enemy.is_stunned or _enemy.in_mercy or _enemy.is_knocked_down:
		return # atordoado: continua cambaleando (o corpo só pisca)
	match _enemy.ai_state:
		EnemyBasic.AiState.WINDUP, EnemyBasic.AiState.ATTACK:
			pass
		_:
			animation_player.play("hurt")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"hurt" and not _enemy.is_dead:
		_on_ai_state_changed(_enemy.ai_state)

## Postura quebrada: o tranco uma vez e depois cambaleando até o fim do atordoamento.
func _on_stunned() -> void:
	animation_player.play(StunAnimation.STUN)
	animation_player.queue(StunAnimation.STUN_LOOP)

## Cena do golpe de misericórdia: parado cambaleando, leva o golpe e cai; depois levanta.
func _on_mercy_started() -> void:
	animation_player.play(StunAnimation.STUN_LOOP)

func _on_mercy_hit() -> void:
	if not _enemy.is_dead: # morrendo, a animação da morte já está tocando
		animation_player.play(&"mercy_fall")

func _on_getting_up() -> void:
	animation_player.play(&"mercy_getup")

func _on_stun_ended() -> void:
	_on_ai_state_changed(_enemy.ai_state)

func _on_died() -> void:
	modulate = Color(1, 1, 1, 1)
	animation_player.speed_scale = 1.0
	animation_player.play("death")
