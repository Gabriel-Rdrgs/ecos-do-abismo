extends Node2D
class_name VilaWindGust

## Ventania da Vila Cerrada (só visual e som): de tempos em tempos uma rajada levanta pó e areia do chão e
## carrega tudo na direção do vento. Fica na cena de frente das salas abertas (vila_foreground.tscn) e anda
## com a câmera, como as AmbientMotes: as partículas nascem em volta da tela e depois seguem soltas no mundo.

signal gust_started
signal gust_ended

## Para onde o vento sopra: -1 = para a esquerda (desce do planalto), 1 = para a direita.
@export_enum("Esquerda:-1", "Direita:1") var blow: int = -1
## Intervalo entre rajadas (sorteado) e quanto cada uma dura, em segundos.
@export var gap_min: float = 9.0
@export var gap_max: float = 18.0
@export var duration: float = 2.6
## Quanto da primeira rajada esperar ao entrar na sala.
@export var first_delay: float = 4.0

const DUST_COLOR := Color(0.86, 0.81, 0.72, 0.65)
const SAND_COLOR := Color(0.9, 0.85, 0.75, 0.5)
const CLOUD_COLOR := Color(0.70, 0.65, 0.58, 0.22)
const HALF_SCREEN := Vector2(400, 230) # metade do que a câmera mostra (zoom 1.5), com folga

var _next: Timer
var _end: Timer
var _layers: Array[CPUParticles2D] = []
var _gusting: bool = false
var _calm: bool = false


func _ready() -> void:
	_layers = [_make_dust(), _make_sand(), _make_cloud()]
	_next = Timer.new()
	_next.one_shot = true
	_next.timeout.connect(start_gust)
	add_child(_next)
	_end = Timer.new()
	_end.one_shot = true
	_end.wait_time = duration
	_end.timeout.connect(_stop_gust)
	add_child(_end)
	_next.start(first_delay)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		global_position = cam.get_screen_center_position()


func is_gusting() -> bool:
	return _gusting


## Começa uma rajada agora (o Timer chama; os testes também podem chamar).
func start_gust() -> void:
	if _gusting:
		return
	_gusting = true
	for p in _layers:
		p.emitting = true
	AudioManager.play(&"vila_rajada")
	_end.start(duration)
	gust_started.emit()


## Sem rajadas enquanto `on` (luta de chefe: a nuvem de pó passa na frente de tudo e escondia os avisos).
func set_calm(on: bool) -> void:
	_calm = on
	if on:
		_next.stop()
		if _gusting:
			_end.stop()
			_stop_gust()
	elif not _gusting:
		_next.start(first_delay)


func _stop_gust() -> void:
	_gusting = false
	for p in _layers:
		p.emitting = false
	if not _calm:
		_next.start(randf_range(gap_min, gap_max))
	gust_ended.emit()


# ------------------------------------------------------------------ partículas

func _base(name_: String, amount: int, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = name_
	p.light_mask = 0
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = unshaded
	p.emitting = false
	p.amount = amount
	p.lifetime = lifetime
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.direction = Vector2(blow, -0.3).normalized()
	p.spread = 12.0
	add_child(p)
	return p


func _fade() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
	return g


## Mancha macia (gradiente radial). Com largura maior que a altura vira um fio oval de pontas apagadas.
func _soft(w: int, h: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = w
	t.height = h
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


## Encolhe no fim da vida (o grão some em vez de apagar de uma vez).
func _shrink() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0.0, 0.6))
	c.add_point(Vector2(0.3, 1.0))
	c.add_point(Vector2(1.0, 0.3))
	return c


## Pó fino: pontinhos macios que sobem do chão, rodopiam um pouco e correm com o vento.
func _make_dust() -> CPUParticles2D:
	var p := _base("Po", 180, 2.4)
	p.texture = _soft(8, 8)
	p.position = Vector2(-blow * HALF_SCREEN.x * 0.4, HALF_SCREEN.y * 0.35)
	p.emission_rect_extents = Vector2(HALF_SCREEN.x * 1.2, HALF_SCREEN.y * 0.6)
	p.spread = 20.0
	p.initial_velocity_min = 180.0
	p.initial_velocity_max = 340.0
	p.gravity = Vector2(blow * 30.0, -40.0)
	p.tangential_accel_min = -60.0
	p.tangential_accel_max = 60.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.scale_amount_curve = _shrink()
	p.hue_variation_min = -0.03
	p.hue_variation_max = 0.03
	p.color = DUST_COLOR
	p.color_ramp = _fade()
	return p


## Areia: fios finos, ovais e quase transparentes, alinhados com o movimento (a curva deles desenha o vento).
func _make_sand() -> CPUParticles2D:
	var p := _base("Areia", 70, 1.6)
	p.texture = _soft(72, 4)
	p.particle_flag_align_y = false
	p.position = Vector2(-blow * HALF_SCREEN.x * 0.4, HALF_SCREEN.y * 0.6)
	p.emission_rect_extents = Vector2(HALF_SCREEN.x * 1.2, HALF_SCREEN.y * 0.35)
	p.spread = 6.0
	p.initial_velocity_min = 380.0
	p.initial_velocity_max = 520.0
	p.gravity = Vector2(0.0, -50.0)
	p.angle_min = 0.0
	p.angle_max = 0.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	p.scale_amount_curve = _shrink()
	p.color = SAND_COLOR
	p.color_ramp = _fade()
	return p


## Nuvem de poeira: rolos grandes e transparentes rente ao chão, formando um véu que passa.
func _make_cloud() -> CPUParticles2D:
	var p := _base("Nuvem", 14, 3.2)
	p.texture = load("res://assets/vfx/ambiente/nevoa_rolo.png")
	p.position = Vector2(-blow * HALF_SCREEN.x * 0.6, HALF_SCREEN.y * 0.75)
	p.emission_rect_extents = Vector2(HALF_SCREEN.x * 1.1, HALF_SCREEN.y * 0.2)
	p.spread = 8.0
	p.initial_velocity_min = 150.0
	p.initial_velocity_max = 240.0
	p.gravity = Vector2(0.0, -18.0)
	p.angular_velocity_min = -6.0
	p.angular_velocity_max = 6.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.5
	p.color = CLOUD_COLOR
	p.color_ramp = _fade()
	return p
