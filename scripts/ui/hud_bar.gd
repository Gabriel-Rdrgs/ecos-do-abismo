extends Control
class_name HudBar

## Uma barra da HUD (vida, stamina ou mana): moldura de pedra + preenchimento colorido
## + "rastro" claro que mostra quanto você acabou de perder e some devagar.
## Na barra de vida, o rastro também mostra o Eco Residual (set_residual): fica enquanto der
## para recuperar acertando inimigos.
## O comprimento cresce com o máximo (mais Vigor = barra de vida mais longa), como em Dark Souls.
## Nós: Trail e Fill (TextureProgressBar), Frame (NinePatchRect), TrailTimer.

@export var fill_texture: Texture2D
## Pixels de barra por ponto do máximo.
@export var px_per_point: float = 0.6
@export var min_width: float = 90.0
@export var max_width: float = 420.0
## Tempo que o rastro espera antes de começar a encolher, e quanto leva para encolher.
@export var trail_shrink_time: float = 0.35

@onready var trail: TextureProgressBar = $Trail
@onready var fill: TextureProgressBar = $Fill
@onready var trail_timer: Timer = $TrailTimer

var _trail_tween: Tween
## Eco Residual (só a barra de vida recebe): parte do rastro que ainda pode ser recuperada.
var _residual: float = 0.0
var _flash_tween: Tween

func _ready() -> void:
	fill.texture_progress = fill_texture
	trail.texture_progress = fill_texture
	trail_timer.timeout.connect(_shrink_trail)

func set_values(current: float, maximum: float) -> void:
	custom_minimum_size.x = clampf(maximum * px_per_point, min_width, max_width)
	size.x = custom_minimum_size.x
	var previous := fill.value
	fill.max_value = maximum
	trail.max_value = maximum
	fill.value = current
	if current >= trail.value:
		# alcançou o rastro (cura, regeneração, começo): o rastro acompanha na hora
		if _trail_tween:
			_trail_tween.kill()
		trail_timer.stop()
		trail.value = current
	elif current < previous:
		# perdeu: espera um instante e o rastro encolhe até o valor novo (+ residual).
		# Outra perda nesse meio-tempo reinicia a espera (golpes seguidos somam no rastro).
		trail_timer.start()

## Eco Residual: o rastro fica do tamanho de vida atual + residual enquanto ele existir.
func set_residual(amount: float) -> void:
	_residual = amount
	var target := fill.value + _residual
	if target > trail.value:
		if _trail_tween:
			_trail_tween.kill()
		trail.value = target
	elif target < trail.value:
		_shrink_trail()

## Brilho rápido no preenchimento (ex.: recuperou vida com o Eco Residual).
func flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	fill.modulate = Color(1.8, 1.8, 1.8)
	_flash_tween = create_tween()
	_flash_tween.tween_property(fill, "modulate", Color(1, 1, 1), 0.25)

func _shrink_trail() -> void:
	var target := fill.value + _residual
	if target >= trail.value:
		return
	if _trail_tween:
		_trail_tween.kill()
	_trail_tween = create_tween()
	_trail_tween.tween_property(trail, "value", target, trail_shrink_time)
