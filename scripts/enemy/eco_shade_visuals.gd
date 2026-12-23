extends Node2D
class_name EcoShadeVisuals

## Visual da Sombra do Eco (nó Visual): monta um SpriteFrames da folha sombra_sheet.png
## (tools/art/processar_sombra.py) e toca a animação de cada estado da EcoShade.
## Avisos passam pelos quadros e SEGURAM a pose de aviso até o golpe sair. Dormindo, ela fica translúcida e
## com os olhos apagados (a arte da parada já é assim); acordada, fica opaca.

const SHEET: Texture2D = preload("res://assets/sprites/enemy/sombra_sheet.png")
## Medidas da folha (iguais ao sombra_sheet.json; o teste eco_shade_check confere).
const CELL := Vector2i(346, 243)
const BASELINE_Y: int = 226
const ROWS: Dictionary = {
	&"idle": [0, 6], &"wake": [1, 5], &"float": [2, 4], &"slash": [3, 6], &"lunge": [4, 5], &"hurt": [5, 2],
	&"dissolve": [6, 8],
}
## Animações: [linha, quadros usados, em laço, quadros por segundo].
const ANIMS: Dictionary = {
	&"idle": [&"idle", [0, 1, 2, 3, 4, 5], true, 5.0],
	&"wake": [&"wake", [0, 1, 2, 3, 4], false, 6.0],
	&"float": [&"float", [0, 1, 2, 3], true, 7.0],
	&"slash_windup": [&"slash", [0, 1, 2], false, 5.0],
	&"slash": [&"slash", [3, 4], false, 10.0],
	&"slash_recover": [&"slash", [5], false, 4.0],
	&"lunge_windup": [&"lunge", [0, 1], false, 5.0],
	&"lunge": [&"lunge", [2, 3], true, 10.0],
	&"lunge_recover": [&"lunge", [4], false, 4.0],
	&"hurt": [&"hurt", [0, 1], false, 10.0],
	&"dissolve": [&"dissolve", [0, 1, 2, 3, 4, 5, 6, 7], false, 8.0],
}
## Escala da folha no jogo: 192 px na folha = 64 px no jogo (como o Vagante).
const SCALE: float = 1.0 / 3.0
const DORMANT_ALPHA: float = 0.55

@onready var sprite: AnimatedSprite2D = $Sprite

var _shade: EcoShade
var _last_attack: StringName = &"slash"

func _ready() -> void:
	sprite.sprite_frames = build_frames()
	sprite.centered = true
	sprite.offset = Vector2(0.0, CELL.y / 2.0 - BASELINE_Y)
	sprite.scale = Vector2(SCALE, SCALE)
	_shade = get_parent() as EcoShade
	_shade.state_changed.connect(_on_state_changed)
	_shade.health_changed.connect(_on_health_changed)
	sprite.play(&"idle")
	modulate.a = DORMANT_ALPHA

static func build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name: StringName in ANIMS:
		var spec: Array = ANIMS[anim_name]
		var row: int = ROWS[spec[0]][0]
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, spec[2])
		frames.set_animation_speed(anim_name, spec[3])
		for col: int in spec[1]:
			var atlas := AtlasTexture.new()
			atlas.atlas = SHEET
			atlas.region = Rect2(col * CELL.x, row * CELL.y, CELL.x, CELL.y)
			frames.add_frame(anim_name, atlas)
	return frames

func _on_state_changed(state: EcoShade.State) -> void:
	match state:
		EcoShade.State.WAKE:
			var t := create_tween()
			t.tween_property(self, "modulate:a", 1.0, 0.5)
			sprite.play(&"wake")
		EcoShade.State.FLOAT, EcoShade.State.PARRIED:
			sprite.play(&"hurt" if state == EcoShade.State.PARRIED else &"float")
		EcoShade.State.SLASH_WINDUP:
			_last_attack = &"slash"
			_play_timed(&"slash_windup", _shade.slash_windup * 0.7)
		EcoShade.State.SLASH:
			_play_timed(&"slash", _shade.slash_time)
		EcoShade.State.LUNGE_WINDUP:
			_last_attack = &"lunge"
			_play_timed(&"lunge_windup", _shade.lunge_windup * 0.7)
		EcoShade.State.LUNGE:
			sprite.play(&"lunge")
		EcoShade.State.RECOVER:
			sprite.play(StringName(String(_last_attack) + "_recover"))
		EcoShade.State.DEAD:
			sprite.play(&"dissolve")

## Passa pelos quadros em `time` s e segura o último.
func _play_timed(anim: StringName, time: float) -> void:
	var n := sprite.sprite_frames.get_frame_count(anim)
	sprite.play(anim, n / maxf(time, 0.05) / sprite.sprite_frames.get_animation_speed(anim))

## Levou golpe flutuando: o tranco (os ataques seguem sem trocar de pose).
func _on_health_changed(_current: int, _maximum: int) -> void:
	if _shade.state == EcoShade.State.FLOAT and not _shade.is_dead:
		sprite.play(&"hurt")
		if not sprite.animation_finished.is_connected(_back_to_float):
			sprite.animation_finished.connect(_back_to_float, CONNECT_ONE_SHOT)

func _back_to_float() -> void:
	if _shade.state == EcoShade.State.FLOAT:
		sprite.play(&"float")
