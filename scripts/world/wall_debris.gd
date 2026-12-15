extends Node2D
class_name WallDebris

## Desmoronamento da parede falsa (só visual, sem colisão): a folha desenhada pelo dev
## (assets/sprites/world/ruinas/parede_falsa_quebra.png, 6 quadros) em cima da parede, com o pé no
## chão: partindo → explodindo → desabando → monte de entulho, que fica um pouco e apaga devagar.
## Criado por BreakableWall._break() com WallDebris.spawn(); some sozinho (FreeTimer).
## (Os blocos cinza gerados em código saíram: o dev preferiu só a arte do asset.)

const COLLAPSE_SHEET: Texture2D = preload("res://assets/sprites/world/ruinas/parede_falsa_quebra.png")
const COLLAPSE_FRAMES := 6
## Largura do pilar dentro de cada quadro da folha (px da textura): vira a largura da parede.
const COLLAPSE_PILLAR := 64.0
## Quadros usados e quanto tempo cada um fica (s). O último (entulho) fica até apagar.
## O 1º (2 = partindo) é recortado na altura da parede; os outros aparecem inteiros.
const COLLAPSE_SEQUENCE: Array[int] = [2, 3, 4, 5]
const COLLAPSE_TIMES: Array[float] = [0.07, 0.2, 0.35, 0.0]
## A folha é mais escura que a pedra das salas: clareia para casar com o Terrain.
const SHEET_TINT := Color(1.4, 1.4, 1.36)
## Os quadros de entulho (desabando e monte) afundam isto no chão (px do jogo): as pedrinhas
## de baixo são soltas e, com o pé exatamente na linha do chão, o monte parecia flutuar.
const RUBBLE_SINK := 6.0
## O entulho começa a apagar aqui e some em RUBBLE_FADE.
const RUBBLE_HOLD := 1.4
const RUBBLE_FADE := 0.8

var _sheet_scale: float = 1.0

## rect: retângulo da parede em coordenadas globais; push: 1 = voa para a direita, -1 = esquerda.
static func spawn(parent: Node, rect: Rect2, push: int) -> WallDebris:
	var debris := WallDebris.new()
	debris.name = "WallDebris"
	debris.z_index = 2
	parent.add_child(debris)
	debris.global_position = rect.position
	debris._build_collapse(rect.size, push)
	return debris

## Escala da folha para uma parede deste tamanho: pilar da largura da parede; se a parede for
## mais alta que o desenho, cresce até cobrir a altura.
static func sheet_scale(size: Vector2) -> float:
	return maxf(size.x / COLLAPSE_PILLAR, size.y / float(COLLAPSE_SHEET.get_height()))

## Um quadro da folha. crop_height > 0: só a parte de baixo, com essa altura (px da textura) —
## para os quadros de parede inteira não passarem do topo da parede.
static func sheet_frame(index: int, crop_height: float = -1.0) -> AtlasTexture:
	var frame_w := float(COLLAPSE_SHEET.get_width()) / COLLAPSE_FRAMES
	var frame_h := float(COLLAPSE_SHEET.get_height())
	var h := frame_h if crop_height <= 0.0 else minf(crop_height, frame_h)
	var atlas := AtlasTexture.new()
	atlas.atlas = COLLAPSE_SHEET
	atlas.region = Rect2(index * frame_w, frame_h - h, frame_w, h)
	return atlas

## A folha do dev: pé no chão, centrada na parede (WallDebris.sheet_scale).
func _build_collapse(size: Vector2, push: int) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"ruir")
	frames.set_animation_loop(&"ruir", false)
	frames.set_animation_speed(&"ruir", 1.0)
	var s := sheet_scale(size)
	for i: int in COLLAPSE_SEQUENCE.size():
		var crop := size.y / s if i == 0 else -1.0
		frames.add_frame(&"ruir", sheet_frame(COLLAPSE_SEQUENCE[i], crop), maxf(COLLAPSE_TIMES[i], 0.01))
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Colapso"
	sprite.sprite_frames = frames
	sprite.scale = Vector2(s * push, s) # espelha: a explosão vai para longe do golpe
	_sheet_scale = s
	sprite.modulate = SHEET_TINT
	# centered: cada quadro (de alturas diferentes) é centrado; o offset põe o pé no chão
	sprite.centered = true
	sprite.position = Vector2(size.x / 2.0, size.y)
	add_child(sprite)
	sprite.frame_changed.connect(func() -> void: _foot_on_floor(sprite))
	_foot_on_floor(sprite)
	sprite.play(&"ruir")
	var timer := Timer.new()
	timer.name = "FreeTimer"
	timer.one_shot = true
	timer.wait_time = RUBBLE_HOLD + RUBBLE_FADE + 0.1
	timer.timeout.connect(queue_free)
	add_child(timer)
	timer.start()
	var fade := sprite.create_tween()
	fade.tween_interval(RUBBLE_HOLD)
	fade.tween_property(sprite, "modulate:a", 0.0, RUBBLE_FADE)

func _foot_on_floor(sprite: AnimatedSprite2D) -> void:
	var tex := sprite.sprite_frames.get_frame_texture(&"ruir", sprite.frame)
	var sink := RUBBLE_SINK / _sheet_scale if sprite.frame >= 2 else 0.0
	sprite.offset = Vector2(0.0, -tex.get_height() / 2.0 + sink)

## Quadro atual do colapso (para o teste): 0 partindo, 1 explodindo, 2 desabando, 3 entulho.
func collapse_frame() -> int:
	var sprite := get_node_or_null("Colapso") as AnimatedSprite2D
	return sprite.frame if sprite != null else -1
