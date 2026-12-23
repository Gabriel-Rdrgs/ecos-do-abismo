extends CharacterBody2D
class_name ValeRollingStone

## Pedra que rola: o perigo do Vale (diretrizes HK, seção 8). A Passada a derruba; ela cai, rola para um lado e se
## quebra na primeira parede. Encostou: dano de um golpe comum da faixa e volta ao último chão seguro (PlayerHazard).
## Aceita pogo; golpe PESADO quebra. Mata inimigo que estiver na frente (HazardKill): dá para usar de propósito.
## PROVISÓRIO: desenhada em código até chegar a VP2.

const RADIUS := 26.0
const SPEED := 235.0
const GRAVITY := 980.0
const LIFE := 9.0
const FALL_LIMIT := 640.0 # caiu isto abaixo de onde nasceu: foi embora no vale

var direction: int = -1
var _spin: float = 0.0
var _broken := false
var _start_y: float = 0.0

static func spawn(parent: Node, at: Vector2, run_direction: int) -> ValeRollingStone:
	var stone := ValeRollingStone.new()
	stone.name = "PedraQueRola"
	stone.direction = run_direction
	stone.position = at
	parent.add_child(stone)
	return stone

func _ready() -> void:
	collision_layer = 0
	collision_mask = 16
	z_index = 2
	_start_y = position.y
	add_to_group(&"hazard") # perto dela o chão não conta como seguro
	add_child(_circle(RADIUS))
	var touch := Area2D.new()
	touch.name = "DamageArea"
	touch.collision_layer = 0
	touch.collision_mask = 1 | 8
	touch.monitorable = false
	touch.add_child(_circle(RADIUS - 5.0)) # perdoa raspar
	touch.body_entered.connect(_on_body_entered)
	touch.area_entered.connect(HazardKill.try_kill)
	add_child(touch)
	var box := HurtBox.new()
	box.name = "PogoBox"
	box.collision_layer = 8
	box.collision_mask = 0
	box.monitoring = false
	box.add_to_group(&"pogo_obstacle")
	box.add_child(_circle(RADIUS + 6.0))
	box.hit.connect(_on_hit)
	add_child(box)
	var life := Timer.new()
	life.one_shot = true
	life.wait_time = LIFE
	life.autostart = true
	life.timeout.connect(queue_free)
	add_child(life)
	AudioManager.play(&"vale_pedra_cai", global_position)

func _circle(radius: float) -> CollisionShape2D:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	return shape

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	var falling := velocity.y
	velocity.x = direction * (SPEED if is_on_floor() else SPEED * 0.6)
	move_and_slide()
	_spin += velocity.x * delta / RADIUS
	queue_redraw()
	if is_on_floor() and falling > 260.0:
		GameFeel.shake(2.5, 0.2)
		dust(get_parent(), position + Vector2(0, RADIUS), 14, 0.0)
		AudioManager.play(&"vale_pedra_cai", global_position, -4.0)
	if is_on_wall():
		shatter()
	elif position.y > _start_y + FALL_LIMIT:
		queue_free()

## Retângulo perigoso em coordenadas globais (PlayerHazard).
func danger_rect() -> Rect2:
	return Rect2(global_position - Vector2(RADIUS, RADIUS), Vector2(RADIUS, RADIUS) * 2.0)

func hit_damage() -> int:
	var scene := get_tree().current_scene
	return CombatCalculator.hazard_tier_damage(DifficultyTiers.tier_of_scene(scene.scene_file_path if scene != null else ""))

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not _broken:
		(body as Player).hazard.hit(CombatCalculator.calculate_hazard_damage(hit_damage()))

func _on_hit(_parts: Dictionary, _source: Vector2, _posture: float, heavy: bool) -> void:
	if heavy:
		shatter()

func shatter() -> void:
	if _broken:
		return
	_broken = true
	AudioManager.play(&"vale_pedra_quebra", global_position)
	GameFeel.shake(3.0, 0.2)
	dust(get_parent(), position, 34, 0.0)
	queue_free()

func _draw() -> void:
	var edge := PackedVector2Array()
	for i in 14:
		var wobble: float = [0.0, 2.5, -1.5, 1.0, -2.5, 1.5, -0.5][i % 7]
		edge.append(Vector2.from_angle(_spin + TAU * i / 14.0) * (RADIUS + wobble))
	draw_colored_polygon(edge, Color(0.55, 0.59, 0.54))
	edge.append(edge[0])
	draw_polyline(edge, Color(0.66, 0.4, 0.24), 3.0) # o contorno de perigo
	for i in 3: # rachaduras, para se ver que ela gira
		var a := _spin + TAU * i / 3.0
		draw_line(Vector2.from_angle(a) * 5.0, Vector2.from_angle(a + 0.35) * (RADIUS - 5.0), Color(0.27, 0.3, 0.28), 2.0)

## Poeira e lascas de pedra. `seconds` > 0: cai aos poucos durante esse tempo (o aviso); 0: de uma vez.
static func dust(parent: Node, at: Vector2, amount: int, seconds: float) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 3
	p.one_shot = true
	p.amount = amount
	p.lifetime = maxf(seconds, 0.7)
	p.explosiveness = 0.0 if seconds > 0.0 else 0.95
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 18.0
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2(0, 420)
	p.initial_velocity_min = 10.0 if seconds > 0.0 else 50.0
	p.initial_velocity_max = 40.0 if seconds > 0.0 else 170.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 4.0
	p.color = Color(0.72, 0.74, 0.68, 0.9)
	p.finished.connect(p.queue_free)
	parent.add_child(p)
	p.emitting = true
