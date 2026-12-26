class_name PantanoFront
extends CanvasLayer

## A frente do Pântano (C5): juncos, uma raiz e um cogumelo quase pretos, passando mais rápido que a câmera.
## Ficam presos à borda de baixo da TELA e nunca passam de `max_height` (fração da altura da tela): numa sala
## o chão fica abaixo do meio da tela, então eles só aparecem por baixo do chão e não tapam o jogador nem os
## inimigos (dev, 24/12: "pode pôr alguns na frente, desde que não afete a visibilidade"). Onde a câmera bate no
## fundo da sala o chão desce até a borda da tela: aí a silhueta que passar pelo player some quase toda.

const TEXTURES: Array[Texture2D] = [
	preload("res://assets/sprites/world/pantano/parallax/pantano_frente_1.png"),
	preload("res://assets/sprites/world/pantano/parallax/pantano_frente_2.png"),
	preload("res://assets/sprites/world/pantano/parallax/pantano_frente_3.png"),
]
## Quanto anda a mais que a câmera (1 = junto com o mundo).
@export var speed: float = 1.35
## Distância entre uma silhueta e a próxima, em px da tela.
@export var spacing: float = 900.0
## Altura máxima de cada silhueta, em fração da altura da tela.
@export var max_height: float = 0.13
@export var tint: Color = Color(0.06, 0.07, 0.05, 0.92)
## Transparência da silhueta que está por cima do player.
@export var faded_alpha: float = 0.12

var _sprites: Array[Sprite2D] = []

func _ready() -> void:
	layer = 5
	for i in 4:
		var s := Sprite2D.new()
		s.texture = TEXTURES[i % TEXTURES.size()]
		s.centered = false
		s.modulate = tint
		add_child(s)
		_sprites.append(s)

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var view := get_viewport().get_visible_rect().size
	var guard := _player_rect()
	var shift := fposmod(-cam.get_screen_center_position().x * speed, spacing * _sprites.size())
	for i in _sprites.size():
		var s := _sprites[i]
		var k := view.y * max_height / float(s.texture.get_height())
		s.scale = Vector2(k, k)
		var x := fposmod(shift + i * spacing, spacing * _sprites.size()) - spacing
		# a raiz (a do meio) é larga: desce um pouco mais, para só o arco aparecer
		var sink := 0.25 if s.texture == TEXTURES[1] else 0.0
		s.position = Vector2(x, view.y - s.texture.get_height() * k * (1.0 - sink))
		var rect := Rect2(s.position, s.texture.get_size() * k)
		var alpha := faded_alpha if guard.has_area() and rect.intersects(guard) else tint.a
		s.modulate.a = move_toward(s.modulate.a, alpha, delta * 4.0)

## Onde o player está na tela, com uma folga em volta (vazio se não há player).
func _player_rect() -> Rect2:
	var player := GameManager.current_player()
	if player == null:
		return Rect2()
	var at := get_viewport().get_canvas_transform() * player.global_position
	return Rect2(at + Vector2(-70, -110), Vector2(140, 150))
