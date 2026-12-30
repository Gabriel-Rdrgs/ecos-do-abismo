extends Node2D
class_name FallingCrystal

## Cristal que cai do teto (Cavernas; diretrizes HK, seção 8.2, sugestão do dev).
## A origem do nó é o ponto do TETO de onde o cristal pende (ponha logo abaixo da pedra do teto).
## - Pendurado: quando o jogador passa embaixo (faixa de `trigger_half_width` px até o chão), treme
##   `warn_time` s (poeira e som de rachadura) e cai.
## - Caindo: fere o jogador com um golpe comum da faixa da sala (sem voltar ao chão seguro: é um golpe, não um
##   chão perigoso) e mata o inimigo que pegar (HazardKill; chefes são imunes).
## - No chão quebra em lascas, que somem. Volta ao descansar (e ao entrar de novo na sala).
## - Um golpe do jogador (o golpe para cima, de propósito) derruba na hora: dá para jogar em inimigos embaixo.
## Filhos (criados aqui): Base e Crystal (Sprite2D), Trigger (Mask 1), DamageBox (Mask 4 + 8: HurtBox do player
## e dos inimigos), HitBox (HurtBox na Layer 8, recebe o golpe), WarnTimer, Dust e Shards (partículas).

signal fell
signal shattered

enum State { HANGING, WARNING, FALLING, BROKEN }

const BASE_ART: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_que_cai_base.png")
const CRYSTAL_ART: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_que_cai.png")
const ART_SCALE := 0.5
## Quanto o topo do cristal fica abaixo do teto (px): escondido atrás da pedra da base.
const CRYSTAL_TOP := 12.0
const CRYSTAL_CYAN := Color(0.42, 0.88, 0.96)
const CAMO_SHADER_CODE := """shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.30, 0.58, 0.12));
	// Remapeia completamente tons quentes/vermelhos/marrons para azul-ardósia e ciano cristalino das Cavernas.
	vec3 dark_slate = vec3(0.07, 0.13, 0.19);
	vec3 mid_cyan = vec3(0.20, 0.48, 0.58);
	vec3 bright_cyan = vec3(0.62, 0.94, 0.99);
	vec3 mapped = lum < 0.45
		? mix(dark_slate, mid_cyan, lum / 0.45)
		: mix(mid_cyan, bright_cyan, (lum - 0.45) / 0.55);
	COLOR = vec4(mapped, c.a) * COLOR;
}
"""

## Aviso antes de cair (rápido e reativo: 0,38 s com poeira e estalo).
@export var warn_time: float = 0.38
## Meia largura da faixa embaixo do cristal que o dispara (pega quem vem correndo).
@export var trigger_half_width: float = 42.0
@export var gravity: float = 2400.0
@export var max_fall_speed: float = 1200.0
## Dano à mão; 0 = um golpe comum da faixa da sala (o mesmo dos espinhos).
@export var hazard_damage: int = 0
## Distância máxima procurada até o chão.
@export var max_drop: float = 640.0

var state: State = State.HANGING
var floor_y: float = 0.0 # em coordenadas locais
var _fall_speed: float = 0.0
var _hit_player: bool = false

var _crystal: Sprite2D
var _trigger: Area2D
var _damage_box: Area2D
var _hit_box: HurtBox
var _warn_timer: Timer
var _dust: CPUParticles2D
var _shards: CPUParticles2D
var _crystal_height: float

func _ready() -> void:
	add_to_group(&"falling_crystal")
	_crystal_height = CRYSTAL_TOP + CRYSTAL_ART.get_height() * ART_SCALE
	_build()
	_find_floor.call_deferred()
	var gm := get_node_or_null("/root/GameManager")
	if gm != null:
		gm.player_rested.connect(_on_player_rested)

func _build() -> void:
	var sh := Shader.new()
	sh.code = CAMO_SHADER_CODE
	var camo_mat := ShaderMaterial.new()
	camo_mat.shader = sh

	var base := Sprite2D.new()
	base.name = "Base"
	base.texture = BASE_ART
	base.scale = Vector2.ONE * ART_SCALE
	base.centered = false
	base.position = Vector2(-BASE_ART.get_width() * ART_SCALE / 2.0, -2.0) # o topo plano encosta no teto
	base.z_index = 1 # na frente do topo do cristal
	base.material = camo_mat
	add_child(base)

	_crystal = Sprite2D.new()
	_crystal.name = "Crystal"
	_crystal.texture = CRYSTAL_ART
	_crystal.scale = Vector2.ONE * ART_SCALE
	_crystal.centered = false
	_crystal.offset = Vector2(-CRYSTAL_ART.get_width() / 2.0, CRYSTAL_TOP / ART_SCALE)
	_crystal.material = camo_mat
	add_child(_crystal)

	_trigger = _area("Trigger", 0, 1)
	_trigger.body_entered.connect(_on_trigger_body_entered)

	_damage_box = _area("DamageBox", 0, 4 | 8)
	_set_rect(_damage_box, Rect2(-12.0, _crystal_height * 0.35, 24.0, _crystal_height * 0.65))
	_damage_box.monitoring = false
	_damage_box.area_entered.connect(_on_damage_area_entered)

	_hit_box = HurtBox.new()
	_hit_box.name = "HitBox"
	_hit_box.collision_layer = 8
	_hit_box.collision_mask = 0
	_hit_box.monitoring = false
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	_hit_box.add_child(shape)
	add_child(_hit_box)
	_set_rect(_hit_box, Rect2(-14.0, 0.0, 28.0, _crystal_height))
	_hit_box.hurt.connect(_on_struck)

	_warn_timer = Timer.new()
	_warn_timer.name = "WarnTimer"
	_warn_timer.one_shot = true
	_warn_timer.wait_time = warn_time
	_warn_timer.timeout.connect(_start_fall)
	add_child(_warn_timer)

	_dust = _particles("Dust", Color(0.68, 0.90, 0.96, 0.85), 16, 0.75)
	_dust.position = Vector2(0, 2)
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(16, 2)
	_dust.gravity = Vector2(0, 220)
	_dust.initial_velocity_max = 26.0

	_shards = _particles("Shards", CRYSTAL_CYAN, 18, 0.7)
	_shards.direction = Vector2.UP
	_shards.spread = 70.0
	_shards.initial_velocity_min = 90.0
	_shards.initial_velocity_max = 200.0
	_shards.gravity = Vector2(0, 700)
	_shards.scale_amount_min = 2.0
	_shards.scale_amount_max = 4.0

func _area(area_name: String, layer: int, mask: int) -> Area2D:
	var area := Area2D.new()
	area.name = area_name
	area.collision_layer = layer
	area.collision_mask = mask
	area.monitorable = false
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	area.add_child(shape)
	add_child(area)
	return area

func _particles(node_name: String, color: Color, amount: int, life: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = node_name
	p.emitting = false
	p.one_shot = true
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 0.9
	p.color = color
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	add_child(p)
	return p

func _set_rect(area: Area2D, rect: Rect2) -> void:
	var shape := area.get_child(0) as CollisionShape2D
	(shape.shape as RectangleShape2D).size = rect.size
	shape.position = rect.get_center()

## Acha o chão embaixo (World, Layer 16) e estica o Trigger até ele.
## Ao abrir a sala, a física do TileMap só existe depois de um quadro: sem esperar, o raio não achava o chão.
func _find_floor() -> void:
	for i in 2:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(0, 4)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, max_drop), 16)
	var hit := space.intersect_ray(query)
	floor_y = (to_local(hit["position"]).y if not hit.is_empty() else max_drop)
	_set_rect(_trigger, Rect2(-trigger_half_width, 0.0, trigger_half_width * 2.0, floor_y))

func _on_trigger_body_entered(body: Node2D) -> void:
	if body is Player and state == State.HANGING:
		_warn()

func _on_struck(_amount: int, _source: Vector2) -> void:
	if state == State.HANGING or state == State.WARNING:
		_warn_timer.stop()
		_start_fall()

func _warn() -> void:
	state = State.WARNING
	_dust.restart()
	AudioManager.play(&"queda_cristal_warn", global_position)
	_warn_timer.start(warn_time)

func _start_fall() -> void:
	if state == State.FALLING or state == State.BROKEN:
		return
	state = State.FALLING
	_crystal.position = Vector2.ZERO
	_fall_speed = 0.0
	_hit_player = false
	_hit_box.set_deferred("monitorable", false)
	_damage_box.monitoring = true
	AudioManager.play(&"queda_cristal_fall", global_position)
	fell.emit()

func _physics_process(delta: float) -> void:
	match state:
		State.WARNING:
			_crystal.position = Vector2(randf_range(-1.5, 1.5), randf_range(0.0, 1.0))
		State.FALLING:
			_fall_speed = minf(_fall_speed + gravity * delta, max_fall_speed)
			var y := _crystal.position.y + _fall_speed * delta
			if y + _crystal_height >= floor_y:
				y = floor_y - _crystal_height
				_crystal.position.y = y
				_damage_box.position.y = y
				_shatter()
				return
			_crystal.position.y = y
			_damage_box.position.y = y

func _on_damage_area_entered(area: Area2D) -> void:
	if state != State.FALLING or not area is HurtBox:
		return
	if area.collision_layer & 4:
		if _hit_player:
			return
		_hit_player = true
		(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(hit_damage()), global_position + _crystal.position)
	else:
		HazardKill.try_kill(area)

func hit_damage() -> int:
	if hazard_damage > 0:
		return hazard_damage
	var scene := get_tree().current_scene
	return CombatCalculator.hazard_tier_damage(DifficultyTiers.tier_of_scene(scene.scene_file_path if scene != null else ""))

func _shatter() -> void:
	state = State.BROKEN
	_damage_box.set_deferred("monitoring", false)
	_crystal.visible = false
	_shards.position = Vector2(0, floor_y - 4.0)
	_shards.restart()
	AudioManager.play(&"queda_cristal_shatter", to_global(Vector2(0, floor_y)))
	shattered.emit()

## Descansou: o cristal volta ao teto.
func reset() -> void:
	_warn_timer.stop()
	state = State.HANGING
	_crystal.position = Vector2.ZERO
	_crystal.visible = true
	_damage_box.position = Vector2.ZERO
	_damage_box.set_deferred("monitoring", false)
	_hit_box.set_deferred("monitorable", true)

func _on_player_rested(_player: Player) -> void:
	reset()
