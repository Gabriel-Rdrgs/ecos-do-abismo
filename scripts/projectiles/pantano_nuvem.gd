extends Area2D
class_name PantanoNuvem

## Poça de esporos no chão (o estouro do cuspe do Fungo; no futuro, da chuva do Rei). `width` px de largura,
## 20 px de altura, dura `duration` s e dói `damage` por tique, a cada `tick_time` s, enquanto o jogador está
## dentro (não existe "envenenado": saiu, parou). A origem é o ponto do chão. Esporo amarelo-esverdeado com borda
## laranja: zona, não se apara. Monta a própria forma em _ready. Layer 32 / Mask 4 (HurtBox do player).
## Desenho: `pantano_poca.png`; sem o arquivo, a mancha em código. Os esporos que sobem continuam em código.

const HEIGHT := 20.0
const SPORE := Color(0.72, 0.78, 0.32)
const RIM := Color(1.0, 0.56, 0.2)
const FADE_TIME := 0.4
const ART := "res://assets/sprites/world/pantano/pantano_poca.png"
static var _art: Texture2D
static var _art_tried := false

var damage: int = 22
var duration: float = 2.0
var tick_time: float = 0.5
var width: float = 64.0

var _time: float = 0.0
var _fading: bool = false
var _tick: Timer
var _life: Timer
var _puffs: Array[Vector3] = [] # x, fase, tamanho

func _ready() -> void:
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	z_index = 2
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width - 8.0, HEIGHT)
	cs.shape = rect
	cs.position = Vector2(0, -HEIGHT / 2.0)
	add_child(cs)
	_life = Timer.new()
	_life.one_shot = true
	add_child(_life)
	_life.timeout.connect(_on_life_timeout)
	_life.start(duration)
	_tick = Timer.new()
	add_child(_tick)
	_tick.timeout.connect(_on_tick)
	_tick.start(tick_time)
	area_entered.connect(_burn)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(position.x * 13.0 + position.y)
	for i in 9:
		_puffs.append(Vector3(rng.randf_range(-width * 0.45, width * 0.45), rng.randf() * TAU, rng.randf_range(4.0, 8.0)))

func _on_tick() -> void:
	for area in get_overlapping_areas():
		_burn(area)

func _burn(area: Area2D) -> void:
	if _fading or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)

func _on_life_timeout() -> void:
	_fading = true
	set_deferred("monitoring", false)
	_tick.stop()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)

## Está doendo (para os testes).
func is_active() -> bool:
	return not _fading

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var grow := clampf(_time / 0.15, 0.0, 1.0)
	var half := width * 0.5 * grow
	if not _art_tried:
		_art_tried = true
		if ResourceLoader.exists(ART):
			_art = load(ART) as Texture2D
	if _art != null:
		draw_texture_rect(_art, Rect2(Vector2(-half, -16.0 * grow), Vector2(half * 2.0, 22.0 * grow)), false)
	else:
		# mancha no chão, borda laranja
		draw_colored_polygon(PackedVector2Array([Vector2(-half, 0), Vector2(-half * 0.8, -3), Vector2(half * 0.8, -3),
			Vector2(half, 0), Vector2(half * 0.8, 2), Vector2(-half * 0.8, 2)]), Color(SPORE.darkened(0.3), 0.85))
		draw_line(Vector2(-half, 0), Vector2(half, 0), Color(RIM, 0.7), 1.5)
	# nuvem baixa que borbulha
	for p in _puffs:
		var rise := fmod(_time * 0.8 + p.y, 1.0)
		var c := Vector2(p.x * grow, -4.0 - rise * (HEIGHT - 6.0))
		draw_circle(c, p.z * (1.0 - rise * 0.5), Color(SPORE, 0.42 * (1.0 - rise)))
		draw_circle(c, p.z * 0.45, Color(RIM, 0.12 * (1.0 - rise)))
