extends Area2D
class_name PantanoPagina

## Página arrancada e arremessada pela Primeira da Turma: voa em linha reta, na altura do peito, e some no que tocar
## (no player, dano `damage`; numa parede, se desfaz). A borda pega fogo em LARANJA: não dá para aparar
## (HurtBox.take_damage direto). Resposta: pular por cima ou dash.
## Monta a própria forma em _ready (crie com `PantanoPagina.new()` e chame `launch`).
## Layer 32 (ataque inimigo) / Mask 4 (HurtBox do player); o cenário por raio (Mask 16).

const TEXTURE: Texture2D = preload("res://assets/sprites/enemy/pantano_projetil_pagina.png")
const SIZE := Vector2(26, 10)

## Dano do acerto. Quem lança define.
var damage: int = 74
var speed: float = 260.0
var max_lifetime: float = 3.0

var direction: int = 1
var _age: float = 0.0
var _done: bool = false

func _ready() -> void:
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	cs.shape = rect
	add_child(cs)
	z_index = 3
	area_entered.connect(_on_area_entered)

## Lança de `from` para o lado `dir` (1 direita, -1 esquerda). `parent` recebe o nó (a sala).
func launch(parent: Node, from: Vector2, dir: int) -> void:
	direction = 1 if dir >= 0 else -1
	parent.add_child(self)
	global_position = from

func _physics_process(delta: float) -> void:
	if _done:
		return
	var from := global_position
	global_position += Vector2(speed * direction * delta, sin(_age * 9.0) * 12.0 * delta)
	var query := PhysicsRayQueryParameters2D.create(from, global_position + Vector2(SIZE.x * 0.5 * direction, 0), 16)
	if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		_finish()
		return
	_age += delta
	queue_redraw()
	if _age >= max_lifetime:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if _done or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
	_finish()

func _finish() -> void:
	_done = true
	set_deferred("monitoring", false)
	AudioManager.play(&"pantano_primeira_pagina_some", global_position)
	queue_free()

func _draw() -> void:
	var flip := Vector2(direction, 1)
	draw_set_transform(Vector2.ZERO, sin(_age * 14.0) * 0.12, flip * 0.5)
	draw_texture(TEXTURE, -TEXTURE.get_size() * 0.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# fagulhas laranja atrás da página (não se apara)
	for i in 3:
		var p := Vector2(-direction * (12.0 + i * 6.0), sin(_age * 20.0 + i * 2.0) * 3.0)
		draw_circle(p, 1.8 - i * 0.4, Color(1.0, 0.56, 0.2, 0.7 - i * 0.2))
