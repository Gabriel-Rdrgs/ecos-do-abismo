extends Area2D
class_name PantanoCuspe

## Bola de esporos do Fungo Cuspidor (e, no futuro, a chuva do Rei). Voa em arco (com gravidade) e estoura no que
## tocar: no player (dano `damage`) ou no cenário. Onde estoura, deixa uma poça de esporos no chão logo abaixo
## (PantanoNuvem). Esporo amarelo-esverdeado com borda LARANJA: não dá para aparar (HurtBox.take_damage direto).
## Monta a própria forma em _ready (crie com `PantanoCuspe.new()` e chame `launch`).
## Layer 32 (ataque inimigo) / Mask 4 + 16 (HurtBox do player e cenário). Desenho: `pantano_cuspe.png`; sem o arquivo, círculos em código.

const RADIUS := 6.0
const ART := "res://assets/sprites/enemy/pantano_cuspe.png"
static var _art: Texture2D
static var _art_tried := false
## Até onde procura chão embaixo do estouro (px), e de quanto acima o raio sai (o estouro já entrou no chão).
const FLOOR_SEARCH := 160.0
const FLOOR_LIFT := 24.0
const SPORE := Color(0.78, 0.82, 0.36)
const RIM := Color(1.0, 0.56, 0.2)

## Dano do acerto direto e da poça (por tique). Quem lança define.
var damage: int = 61
var pool_damage: int = 22
var pool_time: float = 2.0
var pool_width: float = 64.0
var fall_gravity: float = 700.0
var max_lifetime: float = 4.0

var velocity: Vector2 = Vector2.ZERO
var _burst: bool = false
var _age: float = 0.0

func _ready() -> void:
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	cs.shape = circle
	add_child(cs)
	z_index = 3
	area_entered.connect(_on_area_entered)

## Velocidade inicial para cair em `target` em `flight_time` s (arco balístico).
static func launch_velocity(from: Vector2, target: Vector2, flight_time: float, g: float) -> Vector2:
	var t := maxf(flight_time, 0.1)
	return Vector2((target.x - from.x) / t, (target.y - from.y - 0.5 * g * t * t) / t)

## Lança de `from` para cair em `target` em `flight_time` s. `parent` recebe o nó (a sala).
func launch(parent: Node, from: Vector2, target: Vector2, flight_time: float) -> void:
	velocity = launch_velocity(from, target, flight_time, fall_gravity)
	parent.add_child(self)
	global_position = from

func _physics_process(delta: float) -> void:
	if _burst:
		return
	velocity.y += fall_gravity * delta
	var from := global_position
	global_position += velocity * delta
	# o cenário: raio do ponto anterior ao novo (rápido demais, a Area2D sozinha atravessa o chão)
	var query := PhysicsRayQueryParameters2D.create(from, global_position, 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		global_position = hit["position"]
		_pop()
		return
	_age += delta
	queue_redraw()
	if _age >= max_lifetime:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if _burst or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
	_pop()

## Estoura: poça no chão logo abaixo (se houver) e some.
func _pop() -> void:
	if _burst:
		return
	_burst = true
	set_deferred("monitoring", false)
	AudioManager.play(&"pantano_fungo_poca", global_position)
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -FLOOR_LIFT),
		global_position + Vector2(0, FLOOR_SEARCH), 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var pool := PantanoNuvem.new()
		pool.damage = pool_damage
		pool.duration = pool_time
		pool.width = pool_width
		pool.position = hit["position"]
		get_parent().add_child.call_deferred(pool)
	queue_free()

func _draw() -> void:
	if not _art_tried:
		_art_tried = true
		if ResourceLoader.exists(ART):
			_art = load(ART) as Texture2D
	if _art != null:
		var ang := velocity.angle() if velocity.length() > 1.0 else 0.0
		draw_set_transform(Vector2.ZERO, ang, Vector2.ONE)
		draw_texture_rect(_art, Rect2(Vector2(-10, -8), Vector2(20, 16)), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var wob := sin(_age * 30.0) * 0.6
	draw_circle(Vector2.ZERO, RADIUS + 2.5, Color(RIM, 0.35))
	draw_circle(Vector2.ZERO, RADIUS + 1.0 + wob, RIM)
	draw_circle(Vector2.ZERO, RADIUS - 0.5 - wob, SPORE)
	draw_circle(Vector2(-1.8, -1.8), 1.6, Color(1, 1, 0.8, 0.8))
	# rastro de esporos
	var back := -velocity.normalized() * 6.0
	for i in 3:
		draw_circle(back * (i + 1) + Vector2(sin(_age * 17.0 + i) * 2.0, 0), 1.8 - i * 0.4, Color(SPORE, 0.5 - i * 0.12))
