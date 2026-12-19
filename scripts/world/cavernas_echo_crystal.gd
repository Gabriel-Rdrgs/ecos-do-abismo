extends Area2D
class_name CavernasEchoCrystal

## Cristal que repete uma voz (layout_cavernas.md, seção 6): quando o player chega perto, o cristal brilha,
## toca um sussurro (bus "Ecos") e mostra UMA frase curta flutuando acima dele. Uma vez por visita à sala
## (sair e voltar à sala repete; ficar andando em volta não). Não vai no save: é ambiente, não item.
## A frase vem de um DialogData (data/dialog/cavernas_cristal_*.tres, 1ª linha).
## Origem no chão. Monta os filhos sozinho (cristal com a arte calado/falando, área, legenda). Layer 0 / Mask 1: só o player.

signal spoke(text: String)

@export var dialog: DialogData
@export var whisper: AudioStream
## Distância (px) em que o player "acorda" o cristal.
@export var radius: float = 110.0
@export var seed_value: int = 1
## Segundos que a frase fica inteira na tela (fora o aparecer e o sumir).
@export var hold_time: float = 3.5

const CAPTION_COLOR := Color(0.78, 0.95, 0.93)
const CAPTION_HEIGHT := 100.0 # px acima da origem
## Arte (processar_cenario.py): calado e falando, mesmo enquadramento; o "falando" acende enquanto a frase está na tela.
const SILENT_ART: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_que_fala_calado.png")
const TALK_ART: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_que_fala_falando.png")
const FADE_IN := 0.6
const FADE_OUT := 1.2

var has_spoken: bool = false
var caption: Label
var cluster: CavernasCrystalCluster
var _voice: AudioStreamPlayer2D
var _hold: Timer

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	shape.position = Vector2(0, -32)
	add_child(shape)
	cluster = CavernasCrystalCluster.new()
	cluster.width = 30.0
	cluster.height = 64.0
	cluster.seed_value = seed_value
	cluster.texture = SILENT_ART
	cluster.talk_texture = TALK_ART
	add_child(cluster)
	_build_caption()
	_voice = AudioStreamPlayer2D.new()
	_voice.bus = &"Ecos"
	_voice.max_distance = 1200.0
	_voice.stream = whisper
	add_child(_voice)
	_hold = Timer.new()
	_hold.one_shot = true
	_hold.timeout.connect(_on_hold_timeout)
	add_child(_hold)
	body_entered.connect(_on_body_entered)

## A frase que este cristal diz ("" sem dados).
func line() -> String:
	if dialog == null or dialog.lines.is_empty():
		return ""
	return dialog.lines[0]

func _build_caption() -> void:
	# Montada 4x maior e reduzida (como a WorldPrompt), para o texto ficar nítido com o zoom da câmera.
	caption = Label.new()
	caption.theme = load("res://assets/ui/tema_padrao.tres") as Theme
	caption.add_theme_font_size_override("font_size", 64)
	caption.add_theme_color_override("font_color", CAPTION_COLOR)
	caption.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.07, 0.9))
	caption.add_theme_constant_override("outline_size", 14)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.size = Vector2(1600, 200)
	caption.scale = Vector2(0.25, 0.25)
	caption.position = Vector2(-200, -CAPTION_HEIGHT - 50)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	caption.z_index = 6
	caption.modulate.a = 0.0
	caption.visible = false
	add_child(caption)

func _on_body_entered(body: Node2D) -> void:
	if has_spoken or not body is Player:
		return
	speak()

## Diz a frase (o teste chama direto).
func speak() -> void:
	has_spoken = true
	caption.text = line()
	caption.visible = true
	var t := caption.create_tween()
	t.tween_property(caption, "modulate:a", 1.0, FADE_IN)
	_hold.start(FADE_IN + hold_time)
	var glow := cluster.create_tween()
	glow.tween_property(cluster, "modulate", Color(1.8, 1.8, 1.8), 0.25)
	glow.tween_property(cluster, "modulate", Color.WHITE, 1.6)
	var lit := cluster.create_tween()
	lit.tween_property(cluster, "talk", 1.0, FADE_IN)
	if _voice.stream != null:
		_voice.play()
	spoke.emit(caption.text)

func _on_hold_timeout() -> void:
	var t := caption.create_tween()
	t.tween_property(caption, "modulate:a", 0.0, FADE_OUT)
	t.tween_callback(caption.hide)
	var lit := cluster.create_tween()
	lit.tween_property(cluster, "talk", 0.0, FADE_OUT)
