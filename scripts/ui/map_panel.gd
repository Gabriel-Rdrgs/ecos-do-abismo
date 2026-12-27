extends Control
class_name MapPanel

## Aba "Mapa" da tela do inventário (InventoryScreen). Desenha, a partir do mundo montado
## (data/world_map.tres, WorldMapData), só as salas por onde o player já passou
## (GameManager.visited_rooms): o RASCUNHO — o contorno das paredes e o vão por dentro, sem portas,
## travas nem segredos (decisão do dev de 16/12, docs/01_game_design/mapa_no_jogo.md).
## Arte pintada (assets/ui/mapa/, recortada por tools/art/process_art.py `mapa`; escala em MapArtLayout):
## embaixo, o papel de cada área (a pintura sem as salas); por cima, cada sala visitada mostra o pedaço dela:
## - visitada e ainda não "passada a limpo": o traço a tinta do mapa cru (rascunho);
## - passada a limpo (descansou numa Âncora, GameManager.mapped_rooms): o pedaço do mapa pintado;
## - só no mapa do Cálamo (comprado/ganho, ainda não visitada): o traço a tinta, mais apagado.
## Área sem arte: desenho simples (linhas), mais fraco enquanto não passada a limpo.
## Marcas do mapa do Cálamo (só na área cujo mapa o jogador tem): Âncoras ainda apagadas, travas fechadas (cadeado, alçapão,
## elevador) e, nas salas visitadas, as passagens por onde ele ainda não foi (porta). Abriu ou passou: a marca some.
## Paredes falsas e Âncoras escondidas nunca aparecem antes de achadas.
## Marcas: o player (alfinete teal), as Âncoras acesas (altar com chama) e o marco de destino deixado por
## uma visão (estrela dourada pulsando, na Âncora da sala ou no meio dela; GameManager.destinations()).
## Sem nenhum mapa do Cálamo (CartographerMaps.has_any()), a aba fica em branco, só com um aviso (dev, 17/12).
## Analógico esquerdo / teclas de andar arrastam o mapa; Esc ou "Voltar" fecha (sinal `closed`).
## O mapa limpo do Cartógrafo e o marco de destino da visão entram depois.

signal closed

## Pixels de mapa por tile no zoom mais perto.
const SCALE := 4.0
## Zoom (dev, 16/12: ver o mapa inteiro): 0 perto, 1 a área, 2 tudo o que já está no mapa.
## Troca com switch_spell / switch_spell_prev (R, direcional ↑ / ↓) ou a roda do mouse.
const ZOOM_NAMES: Array[String] = ["perto", "área", "mundo"]
const ZOOM_TIME := 0.25
const PAN_SPEED := 700.0
## Transparência da sala visitada que ainda não foi passada a limpo (descansando numa Âncora).
const SKETCH_ALPHA := 0.35
## Transparência da sala que só está no mapa do Cálamo (ainda não visitada).
const BOUGHT_ALPHA := 0.45
## Anotações do Cálamo: tinta, tamanho da letra no zoom de perto (e o menor que ainda se lê), inclinação.
const NOTE_INK := Color(0.16, 0.1, 0.06, 0.9)
const NOTE_FONT_SIZE := 14.0
const NOTE_MIN_SIZE := 8
const NOTE_ICON_MIN := 14.0
const NOTE_TILT := -0.035
## Altura (px) dos ícones das travas e passagens em cada zoom (no do mundo só ficam as passagens).
const MARK_SIZES: Array[float] = [28.0, 21.0, 15.0]
const LOCKED_BADGE := 0.62
## Mancha de papel atrás dos ícones, para lerem bem por cima da pintura.
const MARK_PAPER := Color(0.96, 0.92, 0.8, 0.85)
## A mesa por baixo dos papéis: o mesmo tom, mais escuro (antes, preto).
const TABLE_COLOR := Color(0.72, 0.64, 0.5)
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
	"vila": [Color(0.78, 0.66, 0.52), Color(0.3, 0.24, 0.2, 0.7)],
	"cavernas": [Color(0.55, 0.82, 0.84), Color(0.16, 0.28, 0.31, 0.7)],
	"vale": [Color(0.72, 0.77, 0.66), Color(0.24, 0.28, 0.22, 0.7)],
	"pantano": [Color(0.55, 0.68, 0.42), Color(0.16, 0.22, 0.14, 0.7)],
	"default": [Color(0.75, 0.75, 0.75), Color(0.25, 0.25, 0.25, 0.7)],
}
const EMPTY_TEXT := "Nada explorado ainda."
const NO_MAP_TEXT := "Você ainda não tem nenhum mapa."
const AREA_NAMES := {"ruinas": "Ruínas", "santuario": "Santuário das Almas", "vila": "Vila Cerrada",
		"cavernas": "Cavernas de Cristal", "vale": "Vale dos Colossos", "pantano": "Pântano da Podridão"}

var data: WorldMapData
## Centro da vista, em px do mundo.
var center := Vector2.ZERO
var _view: Control
var _area_label: Label
var _empty_label: Label
## Aba em branco (o jogador ainda não tem nenhum mapa do Cálamo).
var is_blank := false
var _back: Button
var _textures: Dictionary = {} # cena -> ImageTexture (cache: o desenho de uma sala não muda)
var _player_world := Vector2.INF
var _current_scene := ""
var _time := 0.0
## Pixels de mapa por tile agora (muda com o zoom).
var map_scale := SCALE
var zoom_level := 0
var _zoom_tween: Tween
var _zoom_label: Label
var _icons: Dictionary = {} # arquivo -> Texture2D
var _art: Dictionary = {} # área -> {papel, completo, tinta: Texture2D} (só as que têm arte)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# o nome da área numa cartela de pergaminho (o "Mapa" já está na aba de cima)
	var cartouche := _icon_rect("moldura_cartela.png", 92.0)
	cartouche.stretch_mode = TextureRect.STRETCH_SCALE
	cartouche.custom_minimum_size = Vector2(400, 92)
	cartouche.size = cartouche.custom_minimum_size
	cartouche.position = Vector2(576 - 200, 36)
	cartouche.z_index = 1 # por cima da borda da moldura
	add_child(cartouche)
	_area_label = _label("", 22, Color(0.22, 0.15, 0.1))
	_area_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_area_label.position = Vector2(0, 63)
	_area_label.size = Vector2(1152, 32)
	_area_label.z_index = 1
	add_child(_area_label)

	_view = Control.new()
	_view.position = VIEW_RECT.position
	_view.size = VIEW_RECT.size
	_view.clip_contents = true
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_map)
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_view)
	_load_art()
	_add_frame()
	_empty_label = _label(EMPTY_TEXT, 20, COLOR_SUB)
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
	legend.add_child(_label("mover o mapa    ", 16, COLOR_SUB))
	var zoom := ActionPrompt.new()
	zoom.actions = [&"switch_spell"]
	zoom.glyph_size = 26.0
	legend.add_child(zoom)
	_zoom_label = _label("zoom: perto    ", 16, COLOR_SUB)
	legend.add_child(_zoom_label)
	legend.add_child(_icon_rect("icone_voce.png", 26.0))
	legend.add_child(_label("você    ", 16, COLOR_SUB))
	legend.add_child(_icon_rect("icone_ancora_acesa.png", 26.0))
	legend.add_child(_label("Âncora acesa    ", 16, COLOR_SUB))
	legend.add_child(_icon_rect("icone_porta.png", 26.0))
	legend.add_child(_label("ainda não fui    ", 16, COLOR_SUB))
	legend.add_child(_icon_rect("icone_trancada.png", 26.0))
	legend.add_child(_label("trancado", 16, COLOR_SUB))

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
	zoom_level = 0
	map_scale = SCALE
	_update_zoom_label()
	_area_label.text = AREA_NAMES.get(here.get("area", ""), "")
	_show_blank(not CartographerMaps.has_any())
	visible = true
	_back.grab_focus()
	_view.queue_redraw()

func close() -> void:
	visible = false
	closed.emit()

## Sem mapa do Cálamo a aba fica em branco: só o aviso e o "Voltar" (dev, 17/12). As salas visitadas
## continuam sendo anotadas por baixo e aparecem quando chegar o primeiro mapa.
func _show_blank(blank: bool) -> void:
	is_blank = blank
	for child in get_children():
		if child != _back and child != _empty_label:
			(child as CanvasItem).visible = not blank
	_empty_label.text = NO_MAP_TEXT if blank else EMPTY_TEXT
	_empty_label.visible = blank or (visible_rooms().is_empty() and GameManager.destinations().is_empty())

## Salas que aparecem: as visitadas e as do mapa do Cálamo que o jogador tem (CartographerMaps).
func visible_rooms() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if data == null:
		return list
	for r: Dictionary in data.rooms:
		if GameManager.visited_rooms.has(r["scene"]) or CartographerMaps.shows(r):
			list.append(r)
	return list

func _unhandled_input(event: InputEvent) -> void:
	if visible:
		var step := 0
		if event.is_action_pressed("switch_spell"):
			step = 1
		elif event.is_action_pressed("switch_spell_prev"):
			step = -1
		elif event is InputEventMouseButton and event.pressed:
			var button := (event as InputEventMouseButton).button_index
			step = 1 if button == MOUSE_BUTTON_WHEEL_DOWN else (-1 if button == MOUSE_BUTTON_WHEEL_UP else 0)
		if step != 0:
			get_viewport().set_input_as_handled()
			# o R do teclado é uma tecla só: dá a volta (perto → área → mundo → perto)
			set_zoom(posmod(zoom_level + step, ZOOM_NAMES.size()))
			return
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	center += dir * PAN_SPEED * delta * (WorldMapData.TILE / map_scale)
	_view.queue_redraw() # o ponto do player pulsa

## Muda o zoom (0 perto, 1 área, 2 mundo), com uma transição curta. O centro vai para o player (perto),
## para a área dele (área) ou para tudo o que aparece no mapa (mundo).
func set_zoom(level: int, animate: bool = true) -> void:
	zoom_level = clampi(level, 0, ZOOM_NAMES.size() - 1)
	var target_scale := SCALE
	var target_center := _player_world if _player_world != Vector2.INF else center
	if zoom_level > 0:
		var bounds := _zoom_bounds(zoom_level == 1)
		if bounds.size != Vector2.ZERO:
			var tiles := bounds.size / WorldMapData.TILE
			target_scale = minf(SCALE, minf((VIEW_RECT.size.x - 60.0) / tiles.x, (VIEW_RECT.size.y - 60.0) / tiles.y))
			target_center = bounds.get_center()
	_update_zoom_label()
	AudioManager.play(&"ui_move")
	if _zoom_tween != null:
		_zoom_tween.kill()
	if not animate:
		map_scale = target_scale
		center = target_center
		return
	_zoom_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(self, "map_scale", target_scale, ZOOM_TIME)
	_zoom_tween.tween_property(self, "center", target_center, ZOOM_TIME)

## Retângulo (mundo) que o zoom mostra: só a área do player ou tudo o que está no mapa (e os destinos).
func _zoom_bounds(area_only: bool) -> Rect2:
	var here_area: String = data.room(_current_scene).get("area", "") if data != null else ""
	var rooms := visible_rooms()
	for scene: String in GameManager.destinations():
		var d := data.room(scene) if data != null else {}
		if not d.is_empty():
			rooms.append(d)
	var bounds := Rect2()
	for r: Dictionary in rooms:
		if area_only and r["area"] != here_area:
			continue
		var wr := WorldMapData.world_rect(r)
		bounds = wr if bounds.size == Vector2.ZERO else bounds.merge(wr)
	return bounds

func _update_zoom_label() -> void:
	if _zoom_label != null:
		_zoom_label.text = Lang.t("zoom: %s    ") % Lang.t(ZOOM_NAMES[zoom_level])

## Mundo (px) -> ponto na vista.
func to_view(world: Vector2) -> Vector2:
	return (world - center) * (map_scale / WorldMapData.TILE) + VIEW_RECT.size / 2.0

func _draw_map() -> void:
	_view.draw_rect(Rect2(Vector2.ZERO, VIEW_RECT.size), TABLE_COLOR)
	var rooms := visible_rooms()
	# papel das áreas com sala visível (a do player por último, por cima)
	var areas: Array[String] = []
	var marked: Array[Dictionary] = []
	for scene: String in GameManager.destinations():
		var d := data.room(scene)
		if not d.is_empty():
			marked.append(d)
	for r: Dictionary in rooms + marked:
		if _art.has(r["area"]) and not areas.has(r["area"]):
			areas.append(r["area"])
	var here_area: String = data.room(_current_scene).get("area", "") if data != null else ""
	if areas.has(here_area):
		areas.erase(here_area)
		areas.append(here_area)
	for area in areas:
		var layout: Dictionary = MapArtLayout.AREAS[area]
		var tex: Texture2D = _art[area]["papel"]
		var top_left := to_view(_art_to_world(layout, Vector2.ZERO))
		_view.draw_texture_rect(tex, Rect2(top_left, (layout["size"] as Vector2) * _art_scale(layout)), false)
	for r: Dictionary in rooms:
		var wr := WorldMapData.world_rect(r)
		var rect := Rect2(to_view(wr.position), wr.size * (map_scale / WorldMapData.TILE))
		var mapped := GameManager.mapped_rooms.has(r["scene"])
		var visited := GameManager.visited_rooms.has(r["scene"])
		var tint := Color(1, 1, 1, 1.0 if visited else BOUGHT_ALPHA) # do mapa comprado, ainda não visitada
		if _art.has(r["area"]):
			var layout: Dictionary = MapArtLayout.AREAS[r["area"]]
			var src := Rect2(_world_to_art(layout, wr.position), wr.size / WorldMapData.TILE * float(layout["ppt"]))
			# rascunho = só a tinta do mapa cru; passada a limpo = o pedaço pintado
			_view.draw_texture_rect_region(_art[r["area"]]["completo" if mapped else "tinta"], rect, src, tint)
		else:
			if not mapped:
				tint.a = SKETCH_ALPHA
			_view.draw_texture_rect(_room_texture(r), rect, false, tint)
	for r: Dictionary in rooms: # por cima de todas as salas
		_draw_marks(r)
	_draw_notes()
	for d: Dictionary in marked:
		_draw_destination(to_view(destination_point(d)))
	if _player_world != Vector2.INF:
		var p := to_view(_player_world)
		var pulse := 1.0 + 0.25 * sin(_time * 5.0)
		_view.draw_circle(p, 9.0 * pulse, Color(COLOR_PLAYER, 0.22))
		var pin: Texture2D = _icon("icone_voce.png")
		if pin != null:
			var h := 30.0
			var w := h * pin.get_width() / pin.get_height()
			_view.draw_texture_rect(pin, Rect2(p - Vector2(w / 2.0, h), Vector2(w, h)), false) # a ponta marca o lugar
		else:
			_view.draw_circle(p, 4.0, COLOR_PLAYER)

## Âncoras, travas e passagens da sala.
func _draw_marks(r: Dictionary) -> void:
	var origin: Vector2 = r["origin"]
	var has_map := CartographerMaps.has_map(r["area"])
	var alpha := 1.0 if GameManager.visited_rooms.has(r["scene"]) else BOUGHT_ALPHA + 0.15
	for a: Dictionary in r["anchors"]:
		var at := to_view(origin + (a["pos"] as Vector2))
		if GameManager.lit_checkpoints.has(_key(r, a["path"])):
			_draw_anchor(at)
		elif has_map and not a["secret"]:
			_draw_mark("icone_ancora_apagada.png", at, MARK_SIZES[mini(zoom_level, 1)] * 0.85, alpha, true)
	if not has_map:
		return
	for target: Dictionary in unexplored_exits(r):
		_draw_mark("icone_porta.png", _inside(r, to_view(origin + (target["pos"] as Vector2))), MARK_SIZES[zoom_level], 1.0)
	if zoom_level >= 2:
		return
	for m: Dictionary in shown_marks(r):
		var at := to_view(origin + (m["pos"] as Vector2))
		var h := MARK_SIZES[zoom_level]
		_draw_mark("icone_%s.png" % m["icon"], at, h, alpha)
		if m.get("stays", false) and not is_open(r, m): # elevador preso: o cadeado no canto
			_draw_mark("icone_trancada.png", at + Vector2(h, h) * 0.42, h * LOCKED_BADGE, alpha)

## Passagens da sala (visitada) que dão numa sala onde o player ainda não entrou.
func unexplored_exits(r: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not GameManager.visited_rooms.has(r["scene"]):
		return out
	for e: Dictionary in r["exits"]:
		if not GameManager.visited_rooms.has(e["target"]) and not data.room(e["target"]).is_empty():
			out.append(e)
	return out

## Travas da sala que ainda se veem (as abertas somem, menos o elevador).
func shown_marks(r: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in r["marks"]:
		if m.get("stays", false) or not is_open(r, m):
			out.append(m)
	return out

func is_open(r: Dictionary, mark: Dictionary) -> bool:
	if mark.has("flag"):
		return GameManager.has_flag(mark["flag"])
	if mark.has("ability"):
		var player := GameManager.current_player()
		return player != null and player.abilities.has(StringName(mark["ability"]))
	return str(mark["path"]).is_empty() or GameManager.collected_items.has(_key(r, mark["path"]))

func _key(r: Dictionary, path: String) -> String:
	return r["scene"] + GameManager.KEY_SEPARATOR + path

## A saída fica logo além da borda da sala: puxa o ícone para dentro do desenho dela.
func _inside(r: Dictionary, p: Vector2) -> Vector2:
	var wr := WorldMapData.world_rect(r)
	var rect := Rect2(to_view(wr.position), wr.size * (map_scale / WorldMapData.TILE))
	var half := MARK_SIZES[zoom_level] * 0.5
	return p.clamp(rect.position + Vector2(half, half), rect.end - Vector2(half, half))

## `on_floor`: `p` é o chão (a base do ícone); senão, o meio.
func _draw_mark(file: String, p: Vector2, h: float, alpha: float, on_floor: bool = false) -> void:
	var icon: Texture2D = _icon(file)
	if icon == null:
		return
	var size := Vector2(h * icon.get_width() / icon.get_height(), h)
	var middle := p - Vector2(0, size.y * 0.5 if on_floor else 0.0)
	_view.draw_circle(middle, h * 0.72, Color(MARK_PAPER, MARK_PAPER.a * 0.35 * alpha), true, -1.0, true)
	_view.draw_circle(middle, h * 0.6, Color(MARK_PAPER, MARK_PAPER.a * alpha), true, -1.0, true)
	_view.draw_texture_rect(icon, Rect2(p - Vector2(size.x * 0.5, size.y if on_floor else size.y * 0.5), size), false, Color(1, 1, 1, alpha))

## Anotações do Cálamo (CartographerMaps.notes): à mão, em tinta escura, um pouco tortas. Diminuem com o
## zoom e somem quando ficariam pequenas demais para ler (zoom do mundo).
func _draw_notes() -> void:
	if zoom_level >= 2:
		return
	var size := roundi(NOTE_FONT_SIZE * map_scale / SCALE)
	var text := size >= NOTE_MIN_SIZE # pequena demais: fica só o ícone (abra o zoom de perto para ler)
	var font := _view.get_theme_default_font()
	var icon: Texture2D = _icon("icone_nota.png")
	for n: Dictionary in CartographerMaps.notes():
		var r := data.room(n["scene"])
		if r.is_empty():
			continue
		var p := to_view(WorldMapData.world_rect(r).position + (n["at"] as Vector2) * WorldMapData.TILE)
		_view.draw_set_transform(p, NOTE_TILT)
		if icon != null:
			var h := maxf(size * 1.6, NOTE_ICON_MIN)
			_view.draw_texture_rect(icon, Rect2(Vector2(-h - 4.0, 0.0), Vector2(h * icon.get_width() / icon.get_height(), h)), false)
		if text: # uma tirinha de papel por baixo: a nota se lê mesmo em cima de um desenho
			var paper := font.get_multiline_string_size(Lang.t(n["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, size)
			_view.draw_rect(Rect2(Vector2(-3, -1), paper + Vector2(8, 3)), Color(MARK_PAPER, 0.72))
		if text: # `at` é o canto de cima do texto (a 1ª linha desce a altura da letra)
			_view.draw_multiline_string(font, Vector2(0, font.get_ascent(size)), Lang.t(n["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, size, -1, NOTE_INK)
	_view.draw_set_transform(Vector2.ZERO)

## Onde fica o marco de destino da sala: na Âncora (se tiver) ou no meio da sala.
func destination_point(r: Dictionary) -> Vector2:
	var anchors: Array = r["anchors"]
	if not anchors.is_empty():
		return (r["origin"] as Vector2) + (anchors[0]["pos"] as Vector2) + Vector2(0, -12)
	return WorldMapData.world_rect(r).get_center()

func _draw_destination(p: Vector2) -> void:
	var pulse := 1.0 + 0.12 * sin(_time * 3.0)
	_view.draw_circle(p, 24.0 * pulse, Color(1.0, 0.85, 0.45, 0.22))
	var icon: Texture2D = _icon("icone_destino.png")
	var s := 40.0 * pulse
	if icon != null:
		_view.draw_texture_rect(icon, Rect2(p - Vector2(s, s) / 2.0, Vector2(s, s)), false)
	else:
		_view.draw_circle(p, 6.0, COLOR_ANCHOR)

func _draw_anchor(p: Vector2) -> void:
	var icon: Texture2D = _icon("icone_ancora_acesa.png")
	if icon != null:
		var h := 22.0
		var w := h * icon.get_width() / icon.get_height()
		_view.draw_texture_rect(icon, Rect2(p - Vector2(w / 2.0, h), Vector2(w, h)), false) # base no chão
		return
	var d := 5.0
	_view.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -d), p + Vector2(d, 0), p + Vector2(0, d), p + Vector2(-d, 0)]), COLOR_ANCHOR)

## px da textura da área -> mundo, e o contrário (MapArtLayout: px = margem + (mundo - canto) / 32 * ppt).
func _art_to_world(layout: Dictionary, px: Vector2) -> Vector2:
	return (layout["world_top_left"] as Vector2) + (px - (layout["margin"] as Vector2)) / float(layout["ppt"]) * WorldMapData.TILE

func _world_to_art(layout: Dictionary, world: Vector2) -> Vector2:
	return (layout["margin"] as Vector2) + (world - (layout["world_top_left"] as Vector2)) / WorldMapData.TILE * float(layout["ppt"])

## Pixels da vista por pixel da textura.
func _art_scale(layout: Dictionary) -> float:
	return map_scale / float(layout["ppt"])

func _load_art() -> void:
	for area: String in MapArtLayout.AREAS:
		var pack := {}
		for kind: String in ["papel", "completo", "tinta"]:
			var ext := ".png" if kind == "tinta" else ".jpg"
			var path := MapArtLayout.DIR + "mapa_%s_%s%s" % [area, kind, ext]
			if not ResourceLoader.exists(path):
				break
			pack[kind] = load(path)
		if pack.size() == 3:
			_art[area] = pack

## Ícone guardado no cache: textura desenhada com draw_* precisa de alguém segurando a referência até o
## quadro ser desenhado (senão vira um quadrado branco).
func _icon(file: String) -> Texture2D:
	if not _icons.has(file):
		var path := MapArtLayout.DIR + file
		_icons[file] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _icons[file]

## TextureRect com a altura dada (largura pela proporção da imagem).
func _icon_rect(file: String, height: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex := _icon(file)
	rect.texture = tex
	var w := height * tex.get_width() / tex.get_height() if tex != null else height
	rect.custom_minimum_size = Vector2(w, height)
	rect.size = rect.custom_minimum_size
	return rect

## Moldura de ferro e ouro em volta da vista: os 4 cantos, as bordas de cima e de baixo e a rosa dos ventos.
func _add_frame() -> void:
	var v := VIEW_RECT
	for side: float in [v.position.y - 12.0, v.end.y - 11.0]:
		var bar := _icon_rect("moldura_borda.png", 23.0)
		bar.stretch_mode = TextureRect.STRETCH_SCALE
		bar.position = Vector2(v.position.x + 40.0, side)
		bar.size = Vector2(v.size.x - 80.0, 23.0)
		add_child(bar)
	var c := 92.0
	var corners := {"ce": v.position + Vector2(-14, -14), "cd": Vector2(v.end.x - c + 14, v.position.y - 14),
		"be": Vector2(v.position.x - 14, v.end.y - c + 14), "bd": v.end - Vector2(c - 14, c - 14)}
	for k: String in corners:
		var corner := _icon_rect("moldura_canto_%s.png" % k, c)
		corner.position = corners[k]
		add_child(corner)
	var rose := _icon_rect("moldura_rosa.png", 78.0)
	rose.position = v.end - Vector2(rose.size.x + 34.0, 78.0 + 30.0)
	rose.modulate = Color(1, 1, 1, 0.9)
	add_child(rose)

## Desenho de uma sala, 1 pixel por tile: parede que encosta no vão = linha clara; plataforma = linha
## mais fraca; vão = preenchimento escuro; pedra maciça = nada.
func _room_texture(r: Dictionary) -> Texture2D:
	var scene: String = r["scene"]
	var hide_gallery := scene.ends_with("pantano_03_academia.tscn") and not GameManager.has_flag("pantano_viu_primeira")
	var cache_key := scene + ("|sem_galeria" if hide_gallery else "")
	if _textures.has(cache_key):
		return _textures[cache_key]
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
			# A galeria da biblioteca só entra no desenho depois de vista de baixo.
			if hide_gallery and y < 20 and x < 28:
				img.set_pixel(x, y, c)
				continue
			if v == WorldMapData.AIR:
				c = fill
			elif v == WorldMapData.PLATFORM:
				c = Color(line, 0.55)
			elif _touches_air(cells, size, x, y):
				c = line
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_textures[cache_key] = tex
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
