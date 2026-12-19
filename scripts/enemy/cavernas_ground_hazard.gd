extends Area2D
class_name CavernasGroundHazard

## Perigo marcado no chão (zona): primeiro um brilho LARANJA no ponto por `warn_time` s (não aparável:
## a resposta é sair dali), depois o golpe por `active_time` s e some.
## - `from_above` true: lascas de cristal caem do teto (Lapidário, "lapidar a sala").
## - `from_above` false: espinhos de cristal sobem do chão (Cristal Vivo).
## Ataque inimigo: Layer 32 / Mask 4. A posição é o ponto no chão (pés).
## Criado por código: CavernasGroundHazard.spawn(pai, posição, dano, aviso, de_cima).

signal struck

const ORANGE := Color(1.0, 0.56, 0.2)
const CRYSTAL := Color(0.62, 0.9, 0.92)

var damage: int = 30
var warn_time: float = 1.2
var active_time: float = 0.15
var from_above: bool = true
var width: float = 48.0
var height: float = 72.0

var _t: float = 0.0
var _hit: bool = false

static func spawn(parent: Node, pos: Vector2, amount: int, warn: float, above: bool) -> CavernasGroundHazard:
	var h := CavernasGroundHazard.new()
	h.damage = amount
	h.warn_time = warn
	h.from_above = above
	h.position = pos
	parent.add_child(h)
	return h

func _ready() -> void:
	name = "PerigoNoChao"
	z_index = 4
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(width, height)
	cs.shape = r
	cs.position = Vector2(0, -height / 2.0)
	add_child(cs)
	area_entered.connect(_on_area_entered)
	var warn := Timer.new()
	warn.one_shot = true
	warn.timeout.connect(_strike)
	add_child(warn)
	warn.start(warn_time)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _strike() -> void:
	monitoring = true
	struck.emit()
	AudioManager.play(&"hit_stone", global_position)
	var done := Timer.new()
	done.one_shot = true
	done.timeout.connect(_finish)
	add_child(done)
	done.start(active_time)

func _finish() -> void:
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)

func _on_area_entered(area: Area2D) -> void:
	if _hit or not area is HurtBox:
		return
	_hit = true
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position + Vector2(0, -height))

func _draw() -> void:
	if not monitoring and _t < warn_time:
		# aviso: mancha laranja no chão que pulsa mais rápido perto do golpe
		var k := clampf(_t / warn_time, 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(_t * (8.0 + 20.0 * k))
		draw_rect(Rect2(-width / 2.0, -4, width, 4), Color(ORANGE, 0.35 + 0.5 * pulse))
		if from_above:
			draw_line(Vector2(0, -4), Vector2(0, -height * 2.0), Color(ORANGE, 0.12 + 0.2 * k), 2.0)
		return
	# o golpe: cristais pontudos ocupando a área
	for i in 3:
		var x := -width / 2.0 + width * (i + 0.5) / 3.0
		var tip := Vector2(x, -height) if not from_above else Vector2(x, 0)
		var base_y := 0.0 if not from_above else -height
		var pts := PackedVector2Array([Vector2(x - 7, base_y), tip, Vector2(x + 7, base_y)])
		draw_colored_polygon(pts, CRYSTAL)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2]]), ORANGE, 1.5)
