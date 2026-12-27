extends Area2D
class_name PantanoAlunoFaisca

## Faísca de memória que o Aluno Enlouquecido solta do livro quando o jogador está longe.
## Voa em linha reta até onde o jogador estava. É APARÁVEL (teal): o parry apaga a faísca e tira postura dele.
## Sem parry, acerta a HurtBox do player. Some na parede.
## Layer 32 (ataque inimigo) / Mask 4 (HurtBox do player).

const TEXTURE: Texture2D = preload("res://assets/sprites/enemy/pantano_projetil_esporo_teal.png")
const TEAL := Color(0.42, 0.95, 0.88)

var damage: int = 61
var speed: float = 210.0
var max_lifetime: float = 2.4

var velocity: Vector2 = Vector2.RIGHT
var source: Node = null
var _age: float = 0.0
var _done: bool = false

func _ready() -> void:
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	cs.shape = circle
	add_child(cs)
	z_index = 3
	area_entered.connect(_on_area_entered)

func launch(parent: Node, from: Vector2, target_pos: Vector2, p_source: Node) -> void:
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
	var query := PhysicsRayQueryParameters2D.create(from, global_position, 16)
	if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		_pop()
		return
	_age += delta
	queue_redraw()
	if _age >= max_lifetime:
		_pop()

func _on_area_entered(area: Area2D) -> void:
	if _done or not area is HurtBox:
		return
	var hb := area as HurtBox
	if hb.try_parry(self):
		if source != null and source.has_method("receive_spell_parry"):
			source.call("receive_spell_parry")
		_pop()
		return
	hb.take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
	_pop()

func _pop() -> void:
	if _done:
		return
	_done = true
	set_deferred("monitoring", false)
	AudioManager.play(&"pantano_aluno_magia_some", global_position)
	queue_free()

func _draw() -> void:
	var pulse := 0.85 + 0.15 * sin(_age * 18.0)
	var back := -velocity.normalized()
	for i in range(1, 4):
		var fade := 0.28 - float(i) * 0.07
		draw_circle(back * float(i) * 5.0, 4.2 - float(i) * 0.6, Color(TEAL, fade))
	draw_texture_rect(TEXTURE, Rect2(Vector2(-8, -8) * pulse, Vector2(16, 16) * pulse), false, Color(TEAL, 0.95))
	draw_circle(Vector2.ZERO, 3.2, Color(0.85, 1.0, 0.96, 0.9))
