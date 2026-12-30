extends Node2D
class_name EnemyMothVisuals

## Visual da Mariposa de Cinza: toca a animação de cada estado da IA.
## Só escuta sinais da EnemyMoth; não decide nada de jogo.
## Nós filhos: Sprite2D (folha mariposa_sheet.png, centro do corpo no centro do quadro) e AnimationPlayer.
## A arte olha para a direita; o espelho para a esquerda vem do scale.x do Visual (EnemyBase.set_facing).

const ANIMATION_BY_STATE: Dictionary = {
	EnemyMoth.AiState.HOVER: &"hover",
	EnemyMoth.AiState.WINDUP: &"windup",
	EnemyMoth.AiState.DIVE: &"dive",
	EnemyMoth.AiState.RECOVER: &"recover",
	EnemyMoth.AiState.RETURN: &"hover",
	EnemyMoth.AiState.CHASE: &"hover",
}

## Primeiro quadro da linha "stun" (linha 4 da folha × 6 colunas).
const STUN_FIRST_FRAME := 24
## Golpe de misericórdia: linha 5 = leva o golpe e cai no chão; linha 6 = levanta voo.
const MERCY_FALL_FRAMES: Array[int] = [30, 31, 32, 33, 34]
const MERCY_GETUP_FRAMES: Array[int] = [36, 37, 38, 39]

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _enemy: EnemyMoth
var _fluid_time: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var _base_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0
var _ghost_cd: float = 0.0

func setup(enemy: EnemyMoth) -> void:
	_enemy = enemy
	_base_pos = sprite.position
	_base_scale = sprite.scale
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.died.connect(_on_died)
	animation_player.animation_finished.connect(_on_animation_finished)
	StunAnimation.add_to(animation_player, STUN_FIRST_FRAME)
	enemy.stunned.connect(_on_stunned)
	enemy.parried.connect(_on_parried)
	enemy.stun_ended.connect(_on_stun_ended)
	StunAnimation.add(animation_player, &"mercy_fall", MERCY_FALL_FRAMES, 0.5)
	StunAnimation.add(animation_player, &"mercy_getup", MERCY_GETUP_FRAMES, enemy.getup_time)
	enemy.mercy_started.connect(_on_mercy_started)
	enemy.mercy_hit.connect(_on_mercy_hit)
	enemy.getting_up.connect(_on_getting_up)
	enemy.got_up.connect(_on_stun_ended)
	_on_ai_state_changed(enemy.ai_state)

func _process(delta: float) -> void:
	if _enemy == null or _enemy.is_dead:
		sprite.position = sprite.position.lerp(_base_pos, minf(delta * 10.0, 1.0))
		sprite.scale = sprite.scale.lerp(_base_scale, minf(delta * 10.0, 1.0))
		return
	_fluid_time += delta
	_sx = lerpf(_sx, 1.0, minf(delta * 10.0, 1.0))
	_sy = lerpf(_sy, 1.0, minf(delta * 10.0, 1.0))
	sprite.scale = Vector2(_base_scale.x * _sx, _base_scale.y * _sy)

	if _enemy.ai_state == EnemyMoth.AiState.DIVE and not _enemy.is_stunned:
		sprite.position = _base_pos
		_ghost_cd -= delta
		if _ghost_cd <= 0.0:
			_ghost_cd = 0.045
			_spawn_dive_ghost()
	elif not _enemy.is_stunned and not _enemy.in_mercy:
		_ghost_cd = 0.0
		var bob := sin(_fluid_time * 5.2) * 3.5
		sprite.position = _base_pos + Vector2(0.0, bob)
		if _enemy.ai_state != EnemyMoth.AiState.WINDUP:
			var lean := clampf(_enemy.velocity.x * float(_enemy.facing_direction) * 0.0007, -0.14, 0.14)
			sprite.rotation = lerpf(sprite.rotation, lean, minf(delta * 10.0, 1.0))

func _spawn_dive_ghost() -> void:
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
	g.modulate = Color(0.86, 0.9, 0.95, 0.34)
	scene.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(g.queue_free)

## No mergulho o sprite aponta para a direção do mergulho (a arte do mergulho voa para a direita).
func _on_ai_state_changed(state: EnemyMoth.AiState) -> void:
	animation_player.play(ANIMATION_BY_STATE[state])
	if state == EnemyMoth.AiState.WINDUP:
		_sx = 0.86
		_sy = 1.16
		AudioManager.play(&"moth_windup", _enemy.global_position) # o guincho avisa o mergulho
	if state == EnemyMoth.AiState.DIVE:
		_sx = 1.2
		_sy = 0.84
		AudioManager.play(&"moth_dive", _enemy.global_position)
		var dir := _enemy.dive_direction
		# o Visual já está espelhado por scale.x (facing): desfaz o espelho no ângulo
		sprite.rotation = Vector2(dir.x * _enemy.facing_direction, dir.y).angle()
	else:
		sprite.rotation = 0.0

## No aviso e no mergulho ela não troca de pose ao apanhar (só pisca), para o aviso não sumir.
func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0 or _enemy.is_stunned or _enemy.in_mercy or _enemy.is_knocked_down:
		return # atordoada: continua tonta (o corpo só pisca)
	match _enemy.ai_state:
		EnemyMoth.AiState.WINDUP, EnemyMoth.AiState.DIVE:
			pass
		_:
			animation_player.play(&"hurt")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"hurt" and not _enemy.is_dead:
		_on_ai_state_changed(_enemy.ai_state)

## Mergulho aparado (sem atordoar): o tranco de quem apanhou, já endireitada.
func _on_parried() -> void:
	if _enemy.is_stunned:
		return # o parry quebrou a postura: _on_stunned cuida
	sprite.rotation = 0.0
	animation_player.play(&"hurt")

## Postura quebrada: o tranco uma vez e depois tonta, batendo as asas fraco.
func _on_stunned() -> void:
	sprite.rotation = 0.0
	animation_player.play(StunAnimation.STUN)
	animation_player.queue(StunAnimation.STUN_LOOP)

## Cena do golpe de misericórdia: tonta no ar, leva o golpe e cai; depois levanta voo.
func _on_mercy_started() -> void:
	sprite.rotation = 0.0
	animation_player.play(StunAnimation.STUN_LOOP)

func _on_mercy_hit() -> void:
	if not _enemy.is_dead:
		animation_player.play(&"mercy_fall")

func _on_getting_up() -> void:
	animation_player.play(&"mercy_getup")

func _on_stun_ended() -> void:
	_on_ai_state_changed(_enemy.ai_state)

## Desfaz em cinzas enquanto cai (o EnemyBase liga a gravidade e apaga o nó no DeathTimer).
func _on_died() -> void:
	sprite.rotation = 0.0
	animation_player.play(&"death")
