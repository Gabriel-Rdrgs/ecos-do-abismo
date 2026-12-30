extends Node2D
class_name CavernasCrystalHand

## A mão de cristal do Cristal Vivo ("lento que bate rápido"). Filha do chefe (nó Mao).
## slam_sequence([seguir, seguir, ...]): para cada número, sobe, SEGUE o jogador por cima esse tempo,
## avisa `warn_time` s (brilho LARANJA: não aparável) e desce rápido; afunda no chão. Entre um golpe e
## outro da sequência fica presa `chain_stuck` s; depois do último, `stuck_time` s (golpes nela tiram
## postura do chefe: a HurtBox da mão avisa o chefe). Se descer sobre um pilar, quebra o pilar.
## Nós: Hitbox (Layer 32 / Mask 4), HurtBox (Layer 8 / Mask 2).

signal slammed(x: float)
signal finished

enum HandState { REST, FOLLOW, WARN, SLAM, STUCK, RETURN }

const WARN_TEX: Texture2D = preload("res://assets/sprites/enemy/cavernas_aviso_chao.png")
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

@export var hover_height: float = 230.0
@export var follow_speed: float = 230.0
@export var warn_time: float = 0.15
@export var slam_speed: float = 1500.0
@export var stuck_time: float = 1.2
@export var chain_stuck: float = 0.25
@export var return_speed: float = 420.0
@export var damage: int = 92
@export var width: float = 72.0

@onready var hitbox: Area2D = $Hitbox
@onready var hurt_box: HurtBox = $HurtBox

var boss: EnemyBase
var state: HandState = HandState.REST
var state_time: float = 0.0
var rest_position: Vector2
var floor_y: float
var _queue: Array[float] = []
var _timer: Timer
var _sheet: Texture2D

# Parâmetros de fluidez visual (não alteram hitboxes nem timings de combate)
var _time: float = 0.0
var _tilt: float = 0.0
var _scale_x: float = 1.0
var _scale_y: float = 1.0
var _hit_flash: float = 0.0
var _hit_shake: float = 0.0
var _impact_ring: float = 0.0
var _afterimages: Array[Dictionary] = []
var _debris: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()

func setup(owner_boss: EnemyBase) -> void:
	boss = owner_boss
	_rng.randomize()
	floor_y = boss.global_position.y
	rest_position = global_position
	hitbox.monitoring = false
	hitbox.area_entered.connect(func(a: Area2D) -> void: boss.strike(a, damage, false))
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)

func is_busy() -> bool:
	return state != HandState.REST

func slam_sequence(follow_times: Array[float]) -> void:
	_queue = follow_times.duplicate()
	_next()

func _next() -> void:
	if _queue.is_empty():
		_go(HandState.RETURN)
		return
	_go(HandState.FOLLOW)
	_timer.start(_queue.pop_front())

func stop() -> void:
	_queue.clear()
	_timer.stop()
	hitbox.set_deferred("monitoring", false)
	_go(HandState.RETURN)

func on_hit_feedback() -> void:
	_hit_flash = 1.0
	_hit_shake = 6.5
	_scale_x = 1.12
	_scale_y = 0.9
	_spawn_debris(Vector2(0.0, -32.0), 6, Color(0.55, 0.94, 0.92), 65.0, 165.0)

func _go(s: HandState) -> void:
	state = s
	state_time = 0.0
	if s == HandState.WARN:
		_scale_x = 1.14
		_scale_y = 0.88
	elif s == HandState.SLAM:
		_scale_x = 0.86
		_scale_y = 1.22
	queue_redraw()

func _on_timer() -> void:
	match state:
		HandState.FOLLOW:
			_go(HandState.WARN)
			_timer.start(warn_time)
			AudioManager.play(&"mao_warn", global_position)
		HandState.WARN:
			hitbox.monitoring = true
			_go(HandState.SLAM)
		HandState.STUCK:
			_next()

func _physics_process(delta: float) -> void:
	_time += delta
	state_time += delta
	var prev_x := global_position.x
	match state:
		HandState.FOLLOW:
			var target := GameManager.current_player()
			var goal_x := target.global_position.x if target != null else global_position.x
			global_position.x = move_toward(global_position.x, goal_x, follow_speed * delta)
			global_position.y = move_toward(global_position.y, floor_y - hover_height, return_speed * delta)
		HandState.SLAM:
			_afterimages.append({"pos": global_position, "t": 0.0, "dur": 0.14})
			global_position.y = minf(global_position.y + slam_speed * delta, floor_y)
			if global_position.y >= floor_y:
				_land()
		HandState.RETURN:
			var dist := global_position.distance_to(rest_position)
			var step := maxf(return_speed, dist * 4.5) * delta
			global_position = global_position.move_toward(rest_position, step)
			if global_position.distance_to(rest_position) < 1.0:
				global_position = rest_position
				_go(HandState.REST)
				finished.emit()

	var vx := (global_position.x - prev_x) / maxf(delta, 0.001)
	var target_tilt := clampf(vx * 0.00065, -0.18, 0.18) if state == HandState.FOLLOW or state == HandState.RETURN else 0.0
	_tilt = lerpf(_tilt, target_tilt, minf(delta * 10.0, 1.0))

	var target_sx := 0.88 if state == HandState.SLAM else 1.0
	var target_sy := 1.18 if state == HandState.SLAM else 1.0
	_scale_x = lerpf(_scale_x, target_sx, minf(delta * 11.0, 1.0))
	_scale_y = lerpf(_scale_y, target_sy, minf(delta * 11.0, 1.0))
	_hit_flash = maxf(_hit_flash - delta * 6.5, 0.0)
	_hit_shake = maxf(_hit_shake - delta * 36.0, 0.0)
	_impact_ring = maxf(_impact_ring - delta * 3.4, 0.0)

	for i in range(_afterimages.size() - 1, -1, -1):
		_afterimages[i]["t"] = float(_afterimages[i]["t"]) + delta
		if float(_afterimages[i]["t"]) >= float(_afterimages[i]["dur"]):
			_afterimages.remove_at(i)
	for i in range(_debris.size() - 1, -1, -1):
		var d := _debris[i]
		d["t"] = float(d["t"]) + delta
		if float(d["t"]) >= float(d["dur"]):
			_debris.remove_at(i)
			continue
		var vel: Vector2 = d["vel"]
		vel.y += 520.0 * delta
		d["vel"] = vel
		d["pos"] = (d["pos"] as Vector2) + vel * delta
		d["rot"] = float(d["rot"]) + delta * 8.0

	queue_redraw()

func _land() -> void:
	hitbox.set_deferred("monitoring", false)
	GameFeel.shake(6.0, 0.25)
	AudioManager.play(&"mao_slam", global_position)
	_scale_x = 1.24
	_scale_y = 0.76
	_impact_ring = 1.0
	_spawn_debris(Vector2(0.0, -4.0), 12, Color(0.65, 0.9, 0.92), 90.0, 240.0)
	for pillar: Node in get_tree().get_nodes_in_group(CavernasCrystalPillar.GROUP):
		var p := pillar as CavernasCrystalPillar
		if p != null and absf(p.global_position.x - global_position.x) < (p.size.x + width) / 2.0:
			p.shatter()
	slammed.emit(global_position.x)
	_go(HandState.STUCK)
	_timer.start(stuck_time if _queue.is_empty() else chain_stuck)

func _spawn_debris(origin: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(-PI * 0.92, -PI * 0.08)
		var spd := _rng.randf_range(spd_min, spd_max)
		_debris.append({
			"pos": origin + Vector2(_rng.randf_range(-22.0, 22.0), 0.0),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"rot": _rng.randf_range(0.0, TAU),
			"size": _rng.randf_range(3.5, 7.5),
			"t": 0.0,
			"dur": _rng.randf_range(0.28, 0.48),
			"color": col,
		})

## Arte do dev (folha cavernas_cristal_vivo_mao_sheet.png, encaixe em CavernasCristalVivoArt): a ponta dos
## dedos fica na origem do nó. Seguindo: tira "hover" em laço. Aviso: "warn" (pontas LARANJA). Descendo:
## "slam" quadro 1; ao bater, "slam" quadro 2 (lascas) e depois "stuck" em laço.
func _draw() -> void:
	if _sheet == null:
		_sheet = load(CavernasCristalVivoArt.DIR + "mao_sheet.png")
	var row := "hover"
	var frame := int(_time * 3.2) % 2
	match state:
		HandState.WARN:
			row = "warn"
			frame = mini(int(state_time / maxf(warn_time, 0.01) * 2.0), 1)
		HandState.SLAM:
			row = "slam"
			frame = 0
		HandState.STUCK:
			if state_time < 0.12:
				row = "slam"
				frame = 1
			else:
				row = "stuck"
				frame = int(state_time * 4.2) % 2

	var cell := CavernasCristalVivoArt.HAND_CELL
	var src := Rect2(Vector2(cell.x * frame, cell.y * CavernasCristalVivoArt.HAND_ROWS[row]), cell)
	var dest := Rect2(-CavernasCristalVivoArt.HAND_TIP * 0.5, cell * 0.5)

	# Aviso pintado no chão (atrás da mão)
	if state == HandState.FOLLOW or state == HandState.WARN:
		var wy := floor_y - global_position.y
		var pulse := 0.85 + 0.15 * sin(_time * (22.0 if state == HandState.WARN else 7.0))
		var ww := width * (1.22 if state == HandState.WARN else 1.12) * pulse
		var wh := (90.0 if state == HandState.WARN else 54.0) * pulse
		var alpha := 0.84 if state == HandState.WARN else 0.42
		draw_texture_rect(WARN_TEX, Rect2(-ww * 0.5, wy - wh + 6.0, ww, wh), false, Color(1.0, 1.0, 1.0, alpha))

	# Onda pintada achatada no chão ao cravar
	if _impact_ring > 0.01:
		const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
		var u := 1.0 - _impact_ring
		var d := lerpf(24.0, 118.0, u) * 2.35
		draw_set_transform(Vector2(0.0, -4.0), u * 0.4, Vector2(1.0, 0.28))
		draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(0.75, 0.96, 0.98, _impact_ring * 0.84))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Rastros fantasmas durante o SLAM
	if not _afterimages.is_empty():
		var slam_src := Rect2(Vector2(0.0, cell.y * CavernasCristalVivoArt.HAND_ROWS["slam"]), cell)
		for g in _afterimages:
			var u := clampf(float(g["t"]) / maxf(float(g["dur"]), 0.01), 0.0, 1.0)
			var off := (g["pos"] as Vector2) - global_position
			draw_set_transform(off, 0.0, Vector2(0.88, 1.15))
			draw_texture_rect_region(_sheet, dest, slam_src, Color(0.62, 0.95, 1.0, (1.0 - u) * 0.34))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Offset visual (levitação, antecipação de WARN e tremor de dano)
	var visual_off := Vector2.ZERO
	if state == HandState.REST or state == HandState.FOLLOW:
		visual_off.y = sin(_time * 2.8) * 6.0
	elif state == HandState.WARN:
		var wu := clampf(state_time / maxf(warn_time, 0.01), 0.0, 1.0)
		visual_off.y = -18.0 * sin(wu * PI * 0.5)
		visual_off.x = sin(_time * 85.0) * 3.0
	if _hit_shake > 0.1:
		visual_off.x += sin(_time * 95.0) * _hit_shake

	var tint := Color.WHITE.lerp(Color(1.45, 1.5, 1.5, 1.0), _hit_flash)
	draw_set_transform(visual_off, _tilt, Vector2(_scale_x, _scale_y))
	draw_texture_rect_region(_sheet, dest, src, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Brilho de aviso nas pontas dos dedos no WARN
	if state == HandState.WARN:
		var wu := clampf(state_time / maxf(warn_time, 0.01), 0.0, 1.0)
		var gsz := lerpf(32.0, 62.0, wu)
		draw_texture_rect(GLINT_TEX, Rect2(visual_off - Vector2(gsz, gsz) * 0.5, Vector2(gsz, gsz)), false, Color(1.0, 0.62, 0.22, 0.85))

	# Estilhaços de impacto / golpe
	for d in _debris:
		var u := clampf(float(d["t"]) / maxf(float(d["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = d["pos"]
		var rot := float(d["rot"])
		var sz := float(d["size"]) * (1.0 - 0.5 * u)
		var col: Color = d["color"]
		var fwd := Vector2(cos(rot), sin(rot)) * sz
		var side := Vector2(-sin(rot), cos(rot)) * (sz * 0.45)
		draw_colored_polygon(PackedVector2Array([pos + fwd, pos + side, pos - fwd * 0.8, pos - side]), Color(col, (1.0 - u) * 0.9))
