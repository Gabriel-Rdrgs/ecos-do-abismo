extends Control
class_name MapPanel

## Aba "Mapa" da tela do inventário (InventoryScreen). Desenha, a partir do mundo montado
## (data/world_map.tres, WorldMapData), só as salas por onde o player já passou
## (GameManager.visited_rooms): o RASCUNHO — o contorno das paredes e o vão por dentro, sem portas,
## travas nem segredos (decisão do dev de 16/12, docs/01_game_design/mapa_no_jogo.md).
## Sala visitada e ainda não "passada a limpo" aparece fraca; ao descansar numa Âncora ela fica firme
## (GameManager.mapped_rooms). Marcas: o player (ponto teal pulsando) e as Âncoras acesas (losango dourado).
## Analógico esquerdo / teclas de andar arrastam o mapa; Esc ou "Voltar" fecha (sinal `closed`).
## O mapa limpo do Cartógrafo e o marco de destino da visão entram depois.

signal closed

## Pixels de mapa por tile.
const SCALE := 4.0
const PAN_SPEED := 700.0
## Transparência da sala visitada que ainda não foi passada a limpo (descansando numa Âncora).
const SKETCH_ALPHA := 0.35
const VIEW_RECT := Rect2(96, 124, 960, 404)
const COLOR_TEXT := Color(0.86, 0.82, 0.7)
const COLOR_SUB := Color(0.7, 0.66, 0.56)
const COLOR_FRAME := Color(0.55, 0.5, 0.4, 0.6)
const COLOR_PLAYER := Color(0.45, 1.0, 0.92)
const COLOR_ANCHOR := Color(1.0, 0.8, 0.4)
## Cor das paredes e do vão de cada área (o resto usa "default").
const AREA_COLORS := {
	"ruinas": [Color(0.62, 0.7, 0.8), Color(0.22, 0.26, 0.32, 0.7)],
	"santuario": [Color(0.92, 0.84, 0.62), Color(0.32, 0.29, 0.22, 0.7)],
	"default": [Color(0.75, 0.75, 0.75), Color(0.25, 0.25, 0.25, 0.7)],
}
const AREA_NAMES := {"ruinas": "Ruínas", "santuario": "Santuário das Almas"}

var data: WorldMapData
## Centro da vista, em px do mundo.
var center := Vector2.ZERO
var _view: Control
var _area_label: Label
var _empty_label: Label
var _back: Button
var _textures: Dictionary = {} # cena -> ImageTexture (cache: o desenho de uma sala não muda)
var _player_world := Vector2.INF
var _current_scene := ""
var _time := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := _label("Mapa", 40, COLOR_TEXT)
	title.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06))
	title.add_theme_constant_override("outline_size", 6)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 52)
	title.size = Vector2(1152, 56)
	add_child(title)
	_area_label = _label("", 18, COLOR_SUB)
	_area_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_area_label.position = Vector2(0, 96)
	_area_label.size = Vector2(1152, 24)
	add_child(_area_label)

	_view = Control.new()
	_view.position = VIEW_RECT.position
	_view.size = VIEW_RECT.size
	_view.clip_contents = true
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_map)
	add_child(_view)
	_empty_label = _label("Nada explorado ainda.", 20, COLOR_SUB)
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.position = Vector2(VIEW_RECT.position.x, VIEW_RECT.get_center().y - 14)
	_empty_label.size = Vector2(VIEW_RECT.size.x, 28)
	add_child(_empty_label)

	var legend := HBoxContainer.new()
	legend.position = Vector2(VIEW_RECT.position.x, VIEW_RECT.end.y + 8)
	legend.size = Vector2(VIEW_RECT.size.x, 30)
	legend.alignment = BoxContainer.ALIGNMENT_CENTER
	legend.add_theme_constant_override("separation", 10)
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(legend)
	var pan := ActionPrompt.new()
	pan.actions = [&"move_left", &"move_right", &"move_up", &"move_down"]
	pan.glyph_size = 26.0
	legend.add_child(pan)
	legend.add_child(_label("mover o mapa      ●  você      ◆  Âncora acesa", 16, COLOR_SUB))

	_back = Button.new()
	_back.text = "Voltar"
	_back.custom_minimum_size = Vector2(300, 58)
	_back.position = Vector2(426, 572)
	add_child(_back)
	MenuButtons.setup([_back])
	_back.pressed.connect(close)
	visible = false

## Mostra o mapa centrado no player.
func open(player: Player) -> void:
	if data == null:
		data = WorldMapData.load_default()
	_current_scene = get_tree().current_scene.scene_file_path if get_tree().current_scene != null else ""
	_player_world = Vector2.INF
	var here := data.room(_current_scene) if data != null else {}
	if not here.is_empty() and player != null:
		_player_world = (here["origin"] as Vector2) + player.global_position
		center = _player_world
	_area_label.text = AREA_NAMES.get(here.get("area", ""), "")
	_empty_label.visible = visible_rooms().is_empty()
	visible = true
	_back.grab_focus()
	_view.queue_redraw()

func close() -> void:
	visible = false
	closed.emit()

## Salas que aparecem: as visitadas que existem no mapa.
func visible_rooms() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if data == null:
		return list
	for r: Dictionary in data.rooms:
		if GameManager.visited_rooms.has(r["scene"]):
			list.append(r)
	return list

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	center += dir * PAN_SPEED * delta * (WorldMapData.TILE / SCALE)
	_view.queue_redraw() # o ponto do player pulsa

## Mundo (px) -> ponto na vista.
func to_view(world: Vector2) -> Vector2:
	return (world - center) * (SCALE / WorldMapData.TILE) + VIEW_RECT.size / 2.0

func _draw_map() -> void:
	_view.draw_rect(Rect2(Vector2.ZERO, VIEW_RECT.size), Color(0.02, 0.025, 0.035, 0.88))
	for r: Dictionary in visible_rooms():
		var wr := WorldMapData.world_rect(r)
		var rect := Rect2(to_view(wr.position), wr.size * (SCALE / WorldMapData.TILE))
		var tint := Color.WHITE if r["scene"] == _current_scene else Color(0.85, 0.85, 0.85)
		if not GameManager.mapped_rooms.has(r["scene"]):
			tint.a = SKETCH_ALPHA # rascunho: ainda não descansou desde que passou por ela
		_view.draw_texture_rect(_room_texture(r), rect, false, tint)
		for a: Dictionary in r["anchors"]:
			if GameManager.lit_checkpoints.has(r["scene"] + GameManager.KEY_SEPARATOR + str(a["path"])):
				_draw_anchor(to_view((r["origin"] as Vector2) + (a["pos"] as Vector2)))
	if _player_world != Vector2.INF:
		var p := to_view(_player_world)
		var pulse := 1.0 + 0.25 * sin(_time * 5.0)
		_view.draw_circle(p, 7.0 * pulse, Color(COLOR_PLAYER, 0.25))
		_view.draw_circle(p, 4.0, COLOR_PLAYER)
	_view.draw_rect(Rect2(Vector2.ZERO, VIEW_RECT.size), COLOR_FRAME, false, 2.0)

func _draw_anchor(p: Vector2) -> void:
	var d := 5.0
	_view.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -d), p + Vector2(d, 0), p + Vector2(0, d), p + Vector2(-d, 0)]), COLOR_ANCHOR)

## Desenho de uma sala, 1 pixel por tile: parede que encosta no vão = linha clara; plataforma = linha
## mais fraca; vão = preenchimento escuro; pedra maciça = nada.
func _room_texture(r: Dictionary) -> Texture2D:
	var scene: String = r["scene"]
	if _textures.has(scene):
		return _textures[scene]
	var size: Vector2i = r["size"]
	var cells: PackedByteArray = r["cells"]
	var colors: Array = AREA_COLORS.get(r["area"], AREA_COLORS["default"])
	var line: Color = colors[0]
	var fill: Color = colors[1]
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var v := cells[y * size.x + x]
			var c := Color(0, 0, 0, 0)
			if v == WorldMapData.AIR:
				c = fill
			elif v == WorldMapData.PLATFORM:
				c = Color(line, 0.55)
			elif _touches_air(cells, size, x, y):
				c = line
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_textures[scene] = tex
	return tex

func _touches_air(cells: PackedByteArray, size: Vector2i, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
		var n := Vector2i(x, y) + d
		if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and cells[n.y * size.x + n.x] != WorldMapData.SOLID:
			return true
	return false

func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
