extends CanvasLayer
class_name LoadingScreen

## Tela de carregamento (estilo Souls): exibida ao continuar um save, renascer em outra sala
## ou cruzar entre áreas diferentes. Mostra o emblema do Eco pulsando + uma frase curta do mundo.

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const ECO_ICON: Texture2D = preload("res://assets/ui/hud/icone_eco.png")
const GLOW_TEX: Texture2D = preload("res://assets/cutscenes/brilho_eco.tres")
const GOLD := Color(0.78, 0.66, 0.40)
const TEAL := Color(0.45, 0.95, 0.90)
const TEXT_COLOR := Color(0.88, 0.85, 0.76)

const LORE_TIPS: PackedStringArray = [
	"As Âncoras guardam o que o Abismo tenta apagar.",
	"Um golpe aparado no instante certo quebra a postura até do maior guardião.",
	"O Eco perdido permanece onde você caiu — volte para retomá-lo.",
	"Ataques que brilham em laranja não podem ser aparados: salte ou esquive.",
	"Descansar numa Âncora passa a limpo no mapa as salas que você percorreu.",
	"Nem toda parede rachada cede ao primeiro olhar — teste a pedra com a lâmina.",
	"Alguns caminhos fechados guardam segredos para quando você voltar mais forte.",
	"O Abismo não devolve tudo o que leva, mas ecoa o que se recusa a calar.",
]

var _root: Control
var _bg: ColorRect
var _area_label: Label
var _tip_label: Label
var _status_label: Label
var _icon: TextureRect
var _glow: TextureRect
var _tween: Tween
var _time: float = 0.0
var _last_tip: int = -1

func _ready() -> void:
	layer = 95
	_build()
	clear()

func _build() -> void:
	_root = Control.new()
	_root.theme = THEME
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_bg = ColorRect.new()
	_bg.color = Color(0.018, 0.022, 0.030, 1.0)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_bg)

	# Nome da área de destino (quando aplicável)
	_area_label = Label.new()
	_area_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_area_label.anchor_left = 0.0
	_area_label.anchor_right = 1.0
	_area_label.anchor_top = 0.5
	_area_label.anchor_bottom = 0.5
	_area_label.offset_top = -60.0
	_area_label.offset_bottom = -12.0
	_area_label.add_theme_font_override("font", BOLD_FONT)
	_area_label.add_theme_font_size_override("font_size", 34)
	_area_label.add_theme_color_override("font_color", TEXT_COLOR)
	_root.add_child(_area_label)

	# Filetes dourados e frase de lore na parte inferior central
	for y_off: float in [-112.0, -56.0]:
		var line := ColorRect.new()
		line.color = Color(GOLD, 0.45)
		line.anchor_left = 0.5
		line.anchor_right = 0.5
		line.anchor_top = 1.0
		line.anchor_bottom = 1.0
		line.offset_left = -280.0
		line.offset_right = 280.0
		line.offset_top = y_off
		line.offset_bottom = y_off + 1.0
		_root.add_child(line)

	_tip_label = Label.new()
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.anchor_left = 0.5
	_tip_label.anchor_right = 0.5
	_tip_label.anchor_top = 1.0
	_tip_label.anchor_bottom = 1.0
	_tip_label.offset_left = -360.0
	_tip_label.offset_right = 360.0
	_tip_label.offset_top = -108.0
	_tip_label.offset_bottom = -58.0
	_tip_label.add_theme_font_size_override("font_size", 18)
	_tip_label.add_theme_color_override("font_color", Color(0.82, 0.79, 0.70, 0.92))
	_root.add_child(_tip_label)

	# Canto inferior direito: emblema do Eco pulsando + "Carregando..."
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow = TextureRect.new()
	_glow.texture = GLOW_TEX
	_glow.material = add
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_glow.modulate = Color(TEAL, 0.55)
	_glow.anchor_left = 1.0
	_glow.anchor_right = 1.0
	_glow.anchor_top = 1.0
	_glow.anchor_bottom = 1.0
	_glow.offset_left = -68.0
	_glow.offset_right = -16.0
	_glow.offset_top = -68.0
	_glow.offset_bottom = -16.0
	_root.add_child(_glow)

	_icon = TextureRect.new()
	_icon.texture = ECO_ICON
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.anchor_left = 1.0
	_icon.anchor_right = 1.0
	_icon.anchor_top = 1.0
	_icon.anchor_bottom = 1.0
	_icon.offset_left = -56.0
	_icon.offset_right = -28.0
	_icon.offset_top = -56.0
	_icon.offset_bottom = -28.0
	_icon.pivot_offset = Vector2(14.0, 14.0)
	_root.add_child(_icon)

	_status_label = Label.new()
	_status_label.text = "Carregando..."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_label.anchor_left = 1.0
	_status_label.anchor_right = 1.0
	_status_label.anchor_top = 1.0
	_status_label.anchor_bottom = 1.0
	_status_label.offset_left = -220.0
	_status_label.offset_right = -68.0
	_status_label.offset_top = -56.0
	_status_label.offset_bottom = -28.0
	_status_label.add_theme_font_override("font", BOLD_FONT)
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.add_theme_color_override("font_color", Color(GOLD, 0.88))
	_root.add_child(_status_label)

func _process(delta: float) -> void:
	if not _root.visible:
		return
	_time += delta
	var pulse := 0.5 + 0.5 * sin(_time * 4.0)
	_glow.modulate.a = 0.32 + 0.42 * pulse
	_icon.scale = Vector2.ONE * (0.94 + 0.10 * pulse)

func show_loading(area_name: String = "", fade_time: float = 0.25) -> void:
	if _tween != null:
		_tween.kill()
	_area_label.text = Lang.t(area_name).to_upper()
	_area_label.visible = not area_name.is_empty()
	_tip_label.text = _pick_tip()
	_root.visible = true
	if fade_time <= 0.0:
		_root.modulate.a = 1.0
		return
	_root.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 1.0, fade_time).set_trans(Tween.TRANS_SINE)

func hide_loading(fade_time: float = 0.35) -> void:
	if not _root.visible:
		return
	if _tween != null:
		_tween.kill()
	if fade_time <= 0.0:
		clear()
		return
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void: _root.visible = false)

func clear() -> void:
	if _tween != null:
		_tween.kill()
	if _root != null:
		_root.modulate.a = 0.0
		_root.visible = false

func _pick_tip() -> String:
	var idx := randi() % LORE_TIPS.size()
	if idx == _last_tip and LORE_TIPS.size() > 1:
		idx = (idx + 1) % LORE_TIPS.size()
	_last_tip = idx
	return LORE_TIPS[idx]

static func area_label_for_scene(scene_path: String) -> String:
	if scene_path.contains("/ruinas/"):
		return "Ruínas Cinzentas"
	if scene_path.contains("/santuario/"):
		return "Santuário"
	if scene_path.contains("/vila/"):
		return "Vila Cerrada"
	if scene_path.contains("/cavernas/"):
		return "Cavernas de Cristal"
	if scene_path.contains("/pantano/"):
		return "Pântano da Podridão"
	if scene_path.contains("/vale/"):
		return "Vale dos Colossos"
	return ""
