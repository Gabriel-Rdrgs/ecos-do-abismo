extends Node2D
class_name VilaAmbientWhisper

## Sussurro curto e sutil que aparece acima de uma janela/porta fechada quando o jogador passa por perto.
## Não trava o jogador nem abre caixa de diálogo: apenas dá voz cotidiana às casas habitadas da Vila.

@export var lines_before: PackedStringArray = PackedStringArray([
	"Psiu… apaga o lampião.",
	"Tira as crianças da janela.",
])
@export var lines_after: PackedStringArray = PackedStringArray([
	"O porão calou…",
	"Será que acabou?",
])
@export var after_flag: String = "carrasco_vencido"
@export var trigger_distance: float = 128.0
@export var cooldown: float = 18.0

var _label: Label
var _cooldown_left: float = 0.0
var _idx: int = 0
var _active_tween: Tween = null

func _ready() -> void:
	_label = Label.new()
	_label.name = "Sussurro"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.position = Vector2(-130.0, -24.0)
	_label.size = Vector2(260.0, 28.0)
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.95, 0.89, 0.76, 0.95))
	_label.add_theme_color_override("font_shadow_color", Color(0.05, 0.04, 0.04, 0.9))
	_label.add_theme_constant_override("shadow_offset_x", 1)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_label.modulate.a = 0.0
	_label.visible = false
	z_index = 12
	add_child(_label)

func _process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(0.0, _cooldown_left - delta)
		return
	var player := GameManager.current_player()
	if player == null:
		return
	if global_position.distance_to(player.global_position) <= trigger_distance:
		_show_whisper()

func _show_whisper() -> void:
	var pool := lines_after if (not after_flag.is_empty() and GameManager.has_flag(after_flag) and lines_after.size() > 0) else lines_before
	if pool.is_empty():
		return
	_label.text = "“" + Lang.t(pool[posmod(_idx, pool.size())]) + "”"
	_idx += 1
	_cooldown_left = cooldown
	_label.visible = true
	_label.modulate.a = 0.0
	_label.position.y = -18.0
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_active_tween = create_tween()
	_active_tween.set_parallel(true)
	_active_tween.tween_property(_label, "modulate:a", 0.92, 0.45)
	_active_tween.tween_property(_label, "position:y", -28.0, 3.2).set_trans(Tween.TRANS_SINE)
	_active_tween.chain().tween_interval(2.1)
	_active_tween.chain().tween_property(_label, "modulate:a", 0.0, 0.65)
	_active_tween.chain().tween_callback(func() -> void: _label.visible = false)
