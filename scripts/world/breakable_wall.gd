extends Node2D
class_name BreakableWall

## Parede rachada: um retângulo de tiles SÓLIDOS do Terrain (export `cells`) que quebra com golpes
## (ataque ou magia, pela HurtBox na Layer 8, como um inimigo). Ao quebrar, os tiles são apagados
## do Terrain (e a arte do RuinTerrainArt é mandada redesenhar) e a parede vai para o save como
## "coletada": ao voltar, o GameManager chama apply_collected() e ela já está aberta.
## A rachadura desenhada por cima é a pista para o jogador. Ao levar golpes, a parede mostra os
## quadros 2 e 3 da folha do dev (parede_falsa_quebra.png, recortados na altura da parede): o
## impacto rachando e a parede partindo.
## Ao quebrar, a parede desmorona: vira blocos de pedra que voam para longe de quem bateu (WallDebris),
## com poeira e um tremor de câmera. Cada golpe antes disso solta poeira e treme um pouco.
## Nós: HurtBox (forma criada em código), Dust (partículas), FreeTimer.

@export var terrain: TileMapLayer
## Células do Terrain (em tiles) que formam a parede.
@export var cells: Rect2i = Rect2i(0, 0, 1, 3)
@export var hits_to_break: int = 3
@export var crack_color: Color = Color(0.08, 0.08, 0.1, 0.85)

@onready var hurt_box: HurtBox = $HurtBox
@onready var dust: CPUParticles2D = $Dust
@onready var free_timer: Timer = $FreeTimer

var _hits: int = 0
## De onde veio o último golpe (global): os blocos voam para o outro lado.
var _last_hit_from: Vector2 = Vector2.INF
var _broken: bool = false
## Retângulo da parede nas coordenadas deste nó.
var _rect: Rect2

func _ready() -> void:
	if terrain == null:
		push_warning("[BreakableWall] %s sem Terrain." % name)
		return
	var tile := float(RuinTerrainArt.TILE)
	var top_left := to_local(terrain.to_global(Vector2(cells.position) * tile))
	_rect = Rect2(top_left, Vector2(cells.size) * tile)
	var shape := RectangleShape2D.new()
	shape.size = _rect.size
	(hurt_box.get_node("CollisionShape2D") as CollisionShape2D).shape = shape
	hurt_box.position = _rect.get_center()
	dust.position = _rect.get_center()
	dust.emission_rect_extents = _rect.size / 2.0
	hurt_box.hurt.connect(_on_hurt)
	free_timer.timeout.connect(queue_free)
	queue_redraw()

## Mostra o quadro de dano da folha (1 = rachada, 2 = partindo) por cima dos tiles da parede.
func _show_damage_frame(index: int) -> void:
	var sprite := get_node_or_null("Dano") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Dano"
		sprite.modulate = WallDebris.SHEET_TINT
		add_child(sprite)
	var s := WallDebris.sheet_scale(_rect.size)
	sprite.texture = WallDebris.sheet_frame(index, _rect.size.y / s)
	var push := 1 if _last_hit_from == Vector2.INF or _last_hit_from.x <= to_global(_rect.get_center()).x else -1
	sprite.scale = Vector2(s * push, s) # o lado do impacto acompanha o golpe
	sprite.position = Vector2(_rect.get_center().x, _rect.end.y - sprite.texture.get_height() * s / 2.0)

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	if _broken:
		return
	_last_hit_from = source_position
	_hits += 1
	dust.amount = 8
	dust.restart() # poeira a cada golpe
	if _hits >= hits_to_break:
		_break()
	else:
		GameFeel.shake(1.5, 0.08)
		_show_damage_frame(mini(_hits, 2))
		queue_redraw()

func _break() -> void:
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	# os blocos aparecem no mesmo quadro em que os tiles somem: a parede "vira" os pedaços
	WallDebris.spawn(get_parent(), Rect2(to_global(_rect.position), _rect.size), _push_direction(player))
	apply_collected()
	AudioManager.play(&"wall_break", global_position)
	GameFeel.shake(5.0, 0.25)
	dust.amount = 40
	dust.restart()
	free_timer.start(dust.lifetime + 0.2)

## 1 = os blocos voam para a direita. Longe de quem bateu (golpe ou, sem posição, o player).
func _push_direction(player: Node2D) -> int:
	var from := _last_hit_from
	if from == Vector2.INF and player != null:
		from = player.global_position
	if from == Vector2.INF:
		return 1
	return 1 if to_global(_rect.get_center()).x >= from.x else -1

## Abre a parede: apaga os tiles e para de receber golpes (também ao carregar o save).
func apply_collected() -> void:
	_broken = true
	hurt_box.set_deferred("monitorable", false)
	var damage := get_node_or_null("Dano")
	if damage != null:
		damage.queue_free()
	if terrain != null:
		for y: int in range(cells.position.y, cells.end.y):
			for x: int in range(cells.position.x, cells.end.x):
				terrain.erase_cell(Vector2i(x, y))
		RuinTerrainArt.refresh_for(terrain) # sem isto a colisão some, mas o desenho da parede fica
	queue_redraw()

## Rachaduras: linhas em zigue-zague, sempre as mesmas para a mesma parede (semente fixa).
## Uma desde o começo (a pista); mais duas a cada golpe.
func _draw() -> void:
	if _broken or not _rect.has_area():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(cells)
	var count := 1 + _hits * 2
	for i: int in count:
		var point := _rect.position + Vector2(rng.randf_range(0.2, 0.8), rng.randf_range(0.15, 0.85)) * _rect.size
		var line := PackedVector2Array([point])
		var heading := rng.randf_range(0.0, TAU)
		for step: int in 5:
			heading += rng.randf_range(-0.9, 0.9)
			point += Vector2.from_angle(heading) * rng.randf_range(5.0, 10.0)
			point = point.clamp(_rect.position + Vector2(3, 3), _rect.end - Vector2(3, 3))
			line.append(point)
		draw_polyline(line, crack_color, 1.5)
