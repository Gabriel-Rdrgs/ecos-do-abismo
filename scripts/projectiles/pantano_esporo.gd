extends Area2D
class_name PantanoEsporo

## Esporo teal do Rei dos Esporos (inimigos_pantano.md §6).
## Viaja em linha reta até o jogador (`Layer 32 / Mask 4`). É APARÁVEL:
## quando o jogador apara (`HurtBox.try_parry(self)`), o esporo inverte o rumo e volta no Rei,
## tirando 1/3 da postura dele (`posture_ratio`) ao acertar.

signal reflected
signal hit_owner

const RADIUS := 10.0
const TEX := preload("res://assets/sprites/enemy/pantano_projetil_esporo_teal.png")
const TEAL := Color(0.28, 0.92, 0.86)

var damage: int = 74
var speed: float = 220.0
var reflect_speed: float = 420.0
var max_lifetime: float = 5.0
var posture_ratio: float = 1.0 / 3.0

var velocity: Vector2 = Vector2.ZERO
var source: Node2D = null
var is_reflected: bool = false
var _age: float = 0.0
var _done: bool = false

func _ready() -> void:
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	cs.shape = circle
	add_child(cs)
	var sp := Sprite2D.new()
	sp.name = "Sprite2D"
	sp.texture = TEX
	sp.scale = Vector2(0.5, 0.5)
	add_child(sp)
	z_index = 4
	area_entered.connect(_on_area_entered)

func launch(parent: Node, from: Vector2, target_pos: Vector2, p_source: Node2D) -> void:
	source = p_source
	var dir := (target_pos - from).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	velocity = dir * speed
	parent.add_child(self)
	global_position = from

func _physics_process(delta: float) -> void:
	if _done:
		return
	var from := global_position
	global_position += velocity * delta
	# Se foi devolvido, mira no corpo do Rei para garantir o retorno limpo
	if is_reflected and is_instance_valid(source):
		var goal := source.global_position + Vector2(0.0, -48.0)
		if global_position.distance_to(goal) <= 36.0:
			_hit_source()
			return
		var to_owner := (goal - global_position).normalized()
		velocity = to_owner * reflect_speed
	# Colisão com parede (só enquanto não devolvido, ou após sair)
	var query := PhysicsRayQueryParameters2D.create(from, global_position, 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and not is_reflected:
		_pop()
		return
	_age += delta
	if _age >= max_lifetime:
		_pop()

func _on_area_entered(area: Area2D) -> void:
	if _done or not area is HurtBox:
		return
	var hb := area as HurtBox
	if not is_reflected:
		if hb.try_parry(self):
			reflect()
			return
		hb.take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
		_pop()
	elif is_instance_valid(source) and area.get_parent() == source:
		_hit_source()

## Chamado no parry do jogador (ou diretamente em testes).
func reflect() -> void:
	if is_reflected or _done:
		return
	is_reflected = true
	_age = 0.0
	collision_mask = 8 # HurtBox do chefe
	if is_instance_valid(source):
		var goal := source.global_position + Vector2(0.0, -48.0)
		velocity = (goal - global_position).normalized() * reflect_speed
	else:
		velocity = -velocity.normalized() * reflect_speed
	AudioManager.play(&"parry", global_position)
	reflected.emit()

func _hit_source() -> void:
	if _done:
		return
	_done = true
	if is_instance_valid(source) and source.has_method("on_teal_orb_reflected"):
		source.call("on_teal_orb_reflected", posture_ratio)
	hit_owner.emit()
	queue_free()

func _pop() -> void:
	if _done:
		return
	_done = true
	queue_free()
