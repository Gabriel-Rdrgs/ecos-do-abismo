extends Node2D
class_name ColossoAltar

## Altar do Colosso Veloz (Ruínas, sala 9): onde o Eco-Vagante ganha o Dash.
## - Runas entalhadas na face do altar e do degrau (só desenho). Apagadas; acendem em teal quando o player
##   chega perto e ficam acesas depois que o Dash foi pego.
## - Ordem da cerimônia: pega o Dash (AbilityPickup) -> tela de "Nova habilidade" -> fecha -> a visão toca
##   (VisionTrigger com starts_on_touch falso) -> no fim da visão os olhos da estátua acendem e um eco do
##   Colosso faz o pulo + dash do altar até o beiral da direita: mostra o caminho de saída.
## - Save antigo ou saiu no meio (Dash pego, visão não vista): a visão toca quando o player chega perto.
## A origem deste nó é o canto de cima, à esquerda, do topo do altar. Coordenadas dos exports: deste nó.

@export var pickup_path: NodePath
@export var vision_path: NodePath
## Largura do altar e altura até o chão (px); o degrau fica à esquerda, metade da altura.
@export var altar_size: Vector2 = Vector2(96, 128)
@export var step_width: float = 64.0
## Olhos da estátua do Colosso.
@export var eye_position: Vector2 = Vector2.ZERO
## Arte do eco (a estátua, encolhida e em teal) e o caminho dele: [início, topo do pulo, fim do dash, pouso].
@export var ghost_texture: Texture2D
@export var ghost_path: PackedVector2Array = PackedVector2Array()
@export var ghost_height: float = 84.0

const CARVE := Color(0.07, 0.08, 0.1, 0.45)
const CARVE_LIGHT := Color(0.85, 0.85, 0.8, 0.14)
const RUNE_LIT := Color(0.45, 1.0, 0.95)
const GHOST_TINT := Color(0.5, 1.0, 0.95, 0.7)
const NEAR_GLOW := 0.55
const TAKEN_GLOW := 0.8

var _glow: float = 0.0:
	set(value):
		_glow = value
		queue_redraw()
var _pickup: AbilityPickup
var _vision: VisionTrigger
var _player: Player
var _eye: Sprite2D
var _taken: bool = false
var _glow_tween: Tween

func _ready() -> void:
	_pickup = get_node_or_null(pickup_path) as AbilityPickup
	_vision = get_node_or_null(vision_path) as VisionTrigger
	_build_eye()
	_build_near_zone()
	if _pickup != null:
		_pickup.ceremony_finished.connect(_on_dash_taken)
	else:
		_taken = true
		_glow = TAKEN_GLOW
		_eye.modulate.a = 0.85

## Área em volta do altar: as runas acendem com o player perto.
func _build_near_zone() -> void:
	var zone := Area2D.new()
	zone.name = "Perto"
	zone.collision_layer = 0
	zone.collision_mask = 1
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(altar_size.x + step_width + 160.0, altar_size.y + 120.0)
	shape.shape = rect
	shape.position = Vector2((altar_size.x - step_width) / 2.0, altar_size.y / 2.0 - 60.0)
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(_on_near_entered)
	zone.body_exited.connect(_on_near_exited)

func _on_near_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_player = player
	if _taken and _vision_pending():
		_vision.vision_finished.connect(_awaken_statue, CONNECT_ONE_SHOT)
		_vision.play(player)
	if not _taken:
		_tween_glow(NEAR_GLOW, 0.6)

func _on_near_exited(body: Node2D) -> void:
	if body is Player and not _taken:
		_tween_glow(0.0, 0.8)

func _vision_pending() -> bool:
	return is_instance_valid(_vision) and not _vision.is_queued_for_deletion() and not _vision.has_started()

func _tween_glow(to: float, time: float) -> void:
	if _glow_tween != null:
		_glow_tween.kill()
	_glow_tween = create_tween()
	_glow_tween.tween_property(self, "_glow", to, time)

## A tela de "Nova habilidade" fechou: as runas acendem de vez e a visão toca.
func _on_dash_taken() -> void:
	_taken = true
	_tween_glow(1.0, 0.4)
	if _player != null and _vision_pending():
		_vision.vision_finished.connect(_awaken_statue, CONNECT_ONE_SHOT)
		_vision.play(_player)
	else:
		_awaken_statue()

## Fim da visão: os olhos acendem e o eco do Colosso mostra o pulo + dash.
func _awaken_statue() -> void:
	_tween_glow(TAKEN_GLOW, 1.5)
	var t := _eye.create_tween()
	t.tween_property(_eye, "modulate:a", 1.0, 0.5)
	t.tween_property(_eye, "modulate:a", 0.85, 0.8)
	_play_ghost()

## A cabeça da estátua virou (ColossusWatch): o brilho dos olhos acompanha.
func move_eye(offset: Vector2) -> void:
	_eye.position = eye_position + offset

func _build_eye() -> void:
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 24
	tex.height = 24
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(0.9, 1.0, 1.0, 1.0), Color(0.45, 1.0, 0.95, 0.7), Color(0.45, 1.0, 0.95, 0.0)])
	tex.gradient = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_eye = Sprite2D.new()
	_eye.name = "OlhosDoColosso"
	_eye.texture = tex
	_eye.material = mat
	_eye.position = eye_position
	_eye.modulate = Color(1, 1, 1, 0)
	_eye.scale = Vector2(0.7, 0.7)
	add_child(_eye)

## O eco: a estátua pequena e teal sobe do altar, dá o dash no alto do pulo (deixando rastros) e pousa
## no beiral da direita, onde some.
func _play_ghost() -> void:
	if ghost_texture == null or ghost_path.size() < 4:
		return
	var ghost := _make_ghost_sprite()
	ghost.position = ghost_path[0]
	add_child(ghost)
	var t := create_tween()
	t.tween_property(ghost, "modulate:a", GHOST_TINT.a, 0.35)
	t.tween_property(ghost, "position", ghost_path[1], 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(AudioManager.play.bind(&"dash"))
	t.tween_method(_ghost_dash.bind(ghost), 0.0, 1.0, 0.22)
	t.tween_property(ghost, "position", ghost_path[3], 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.5)
	t.tween_property(ghost, "modulate:a", 0.0, 0.6)
	t.tween_callback(ghost.queue_free)

func _make_ghost_sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = ghost_texture
	var k := ghost_height / float(ghost_texture.get_height())
	s.scale = Vector2(k, k)
	s.offset = Vector2(0, -ghost_texture.get_height() / 2.0)
	s.modulate = Color(GHOST_TINT.r, GHOST_TINT.g, GHOST_TINT.b, 0.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	return s

## Trecho do dash: anda em linha reta e larga um rastro a cada passo.
var _last_trail: float = -1.0
func _ghost_dash(f: float, ghost: Sprite2D) -> void:
	ghost.position = ghost_path[1].lerp(ghost_path[2], f)
	if f - _last_trail < 0.2 and _last_trail >= 0.0:
		return
	_last_trail = f
	var trail := _make_ghost_sprite()
	trail.position = ghost.position
	trail.modulate.a = 0.4
	add_child(trail)
	var t := trail.create_tween()
	t.tween_property(trail, "modulate:a", 0.0, 0.4)
	t.tween_callback(trail.queue_free)

func _draw() -> void:
	var w := altar_size.x
	var lit := Color(RUNE_LIT.r, RUNE_LIT.g, RUNE_LIT.b, 0.75 * _glow)
	# moldura entalhada na face do altar
	var frame := Rect2(8, 10, w - 16, 58)
	_carve_rect(frame, lit)
	# a runa do Colosso Veloz: um anel com duas setas para a frente (o avanço)
	var c := frame.get_center()
	_carve_arc(c, 18.0, lit)
	for k: int in 2:
		var x := c.x - 8.0 + 10.0 * k
		_carve_line(Vector2(x, c.y - 9.0), Vector2(x + 8.0, c.y), lit)
		_carve_line(Vector2(x + 8.0, c.y), Vector2(x, c.y + 9.0), lit)
	# degraus: três riscos em cada face (subir é o começo do rito)
	for i: int in 3:
		var x := -step_width + 14.0 + 18.0 * i
		_carve_line(Vector2(x, 76), Vector2(x + 6.0, 70), lit)
		_carve_line(Vector2(x + 6.0, 70), Vector2(x + 12.0, 76), lit)
	if _glow > 0.01:
		var halo := Color(RUNE_LIT.r, RUNE_LIT.g, RUNE_LIT.b, 0.08 * _glow)
		draw_circle(c, 26.0, halo)

func _carve_line(a: Vector2, b: Vector2, lit: Color) -> void:
	draw_line(a + Vector2(0, 1), b + Vector2(0, 1), CARVE_LIGHT, 1.0)
	draw_line(a, b, CARVE, 2.0)
	if lit.a > 0.01:
		draw_line(a, b, lit, 1.5)

func _carve_rect(r: Rect2, lit: Color) -> void:
	var p := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i: int in 4:
		_carve_line(p[i], p[(i + 1) % 4], lit)

func _carve_arc(c: Vector2, radius: float, lit: Color) -> void:
	draw_arc(c + Vector2(0, 1), radius, 0.0, TAU, 32, CARVE_LIGHT, 1.0)
	draw_arc(c, radius, 0.0, TAU, 32, CARVE, 2.0)
	if lit.a > 0.01:
		draw_arc(c, radius, 0.0, TAU, 32, lit, 1.5)
