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
## Opcional: retângulo (em tiles do Terrain) da câmara secreta atrás da parede.
## Fica coberto por um véu escuro até a parede quebrar, quando desvanece revelando o segredo.
@export var secret_rect: Rect2i = Rect2i()
@export var hits_to_break: int = 3
@export var crack_color: Color = Color(0.08, 0.08, 0.1, 0.85)

@onready var hurt_box: HurtBox = $HurtBox
@onready var dust: CPUParticles2D = $Dust
@onready var free_timer: Timer = $FreeTimer

const VEIL_FADE_TIME := 0.55
const SUBTLE_SEAM_TINT := Color(1.05, 1.0, 0.92, 0.42) ## × a cor da pedra da sala (dev, 22/12: a faixa cinza entregava)

class _BrickVeil extends Node2D:
	var dual_tex: Texture2D
	var tex_size: int = 32
	var mask15_cols: Array = [0]
	var rect_cells: Rect2i
	var tile_origin: Vector2

	func _draw() -> void:
		if dual_tex == null or not rect_cells.has_area():
			return
		var tile := float(RuinTerrainArt.TILE)
		var half := tile * 0.5
		# Cobre todas as células e cantos do nicho secreto com tijolos sólidos (mask 15)
		# idênticos aos da parede ao redor — sem corte preto revelando que há uma sala atrás.
		for cy: int in range(rect_cells.position.y, rect_cells.end.y + 1):
			for cx: int in range(rect_cells.position.x, rect_cells.end.x + 1):
				var h := absi((cx * 73856093) ^ (cy * 19349663))
				var col: int = mask15_cols[h % mask15_cols.size()]
				var pos := tile_origin + Vector2(cx * tile - half, cy * tile - half)
				draw_texture_rect_region(dual_tex,
					Rect2(pos, Vector2(tile, tile)),
					Rect2(col * tex_size, 15 * tex_size, tex_size, tex_size))

var _hits: int = 0
## De onde veio o último golpe (global): os blocos voam para o outro lado.
var _last_hit_from: Vector2 = Vector2.INF
var _broken: bool = false
var _revealing_secret: bool = false
## Retângulo da parede nas coordenadas deste nó.
var _rect: Rect2
var _veil: Node2D
var _ambient_dust: CPUParticles2D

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
	_setup_subtle_seam()
	_setup_ambient_dust()
	_setup_secret_veil()
	if secret_rect.has_area():
		var corner := (get_parent() as Node2D).to_local(terrain.to_global(Vector2(secret_rect.position) * tile))
		SecretHush.add_to(get_parent(), Rect2(corner, Vector2(secret_rect.size) * tile), "Hush" + name) # i18n-ok

## Pista arquitetônica sutil (estilo Hollow Knight): junta pintada discreta da própria folha
## parede_falsa_quebra.png, sem rabiscos procedurais em código.
func _setup_subtle_seam() -> void:
	if _broken or not _rect.has_area():
		return
	_show_damage_frame(0, SUBTLE_SEAM_TINT * _stone_tint())

func _terrain_art() -> RuinTerrainArt:
	for child: Node in terrain.get_children():
		if child is RuinTerrainArt:
			return child as RuinTerrainArt
	return null

## A cor da pedra desta sala (nas salas fechadas ela é mais escura).
func _stone_tint() -> Color:
	var art := _terrain_art()
	return terrain.modulate * (art.modulate if art != null else Color.WHITE)

## Filete mínimo e esporádico de poeira caindo da fresta da parede.
func _setup_ambient_dust() -> void:
	if _broken or not _rect.has_area():
		return
	_ambient_dust = CPUParticles2D.new()
	_ambient_dust.name = "PoeiraFresta"
	_ambient_dust.position = _rect.get_center()
	_ambient_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ambient_dust.emission_rect_extents = Vector2(maxf(_rect.size.x * 0.25, 4.0), _rect.size.y * 0.42)
	_ambient_dust.amount = 2
	_ambient_dust.lifetime = 2.6
	_ambient_dust.preprocess = 1.2
	_ambient_dust.explosiveness = 0.0
	_ambient_dust.direction = Vector2(0, 1)
	_ambient_dust.spread = 22.0
	_ambient_dust.gravity = Vector2(0, 26.0)
	_ambient_dust.initial_velocity_min = 4.0
	_ambient_dust.initial_velocity_max = 12.0
	_ambient_dust.scale_amount_min = 1.5
	_ambient_dust.scale_amount_max = 2.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	grad.colors = PackedColorArray([
		Color(0.62, 0.6, 0.56, 0.0),
		Color(0.62, 0.6, 0.56, 0.34),
		Color(0.5, 0.48, 0.45, 0.0),
	])
	_ambient_dust.color_ramp = grad
	add_child(_ambient_dust)

## Véu de pedra falsa (estilo Hollow Knight) sobre o nicho secreto atrás da parede:
## usa exatamente os tijolos sólidos do RuinTerrainArt para parecer parede maciça até quebrar.
func _setup_secret_veil() -> void:
	if _broken or not secret_rect.has_area():
		return
	var art := _terrain_art()
	if art == null or art.get("_dual_tex") == null:
		return
	var veil := _BrickVeil.new()
	veil.name = "SecretVeil"
	veil.dual_tex = art.get("_dual_tex") as Texture2D
	veil.tex_size = int(art.get("_tex_size"))
	var by_mask: Dictionary = art.get("_by_mask")
	if by_mask.has(15) and not (by_mask[15] as Array).is_empty():
		veil.mask15_cols = by_mask[15]
	veil.rect_cells = secret_rect
	veil.tile_origin = to_local(terrain.to_global(Vector2.ZERO))
	veil.z_as_relative = false
	veil.z_index = 10
	veil.material = art.material # nas Cavernas é o material que dá a cor da rocha
	veil.modulate = _stone_tint() # a mesma cor da pedra da sala: mais claro, o segredo aparecia (dev, 22/12)
	add_child(veil)
	veil.queue_redraw()
	_veil = veil
	# a sombra do miolo da pedra passa também por cima do véu, e o desenho em volta não mostra a borda do vão
	art.hidden_rects.append(secret_rect)
	art.queue_redraw()
	var shade := Node2D.new()
	shade.name = "Shade"
	shade.position = veil.tile_origin
	shade.material = art.shade_material()
	var tile := float(RuinTerrainArt.TILE)
	var area := Rect2(Vector2(secret_rect.position) * tile, Vector2(secret_rect.size) * tile).grow(tile * 0.5)
	shade.draw.connect(func() -> void: shade.draw_rect(area, Color.WHITE))
	veil.add_child(shade)
	_set_secret_lights.call_deferred(false)

## As luzes dentro do vão ficam apagadas até a parede abrir (senão clareiam a pedra em volta).
func _set_secret_lights(on: bool) -> void:
	if not is_inside_tree() or (not on and _broken):
		return
	var tile := float(RuinTerrainArt.TILE)
	var area := Rect2(Vector2(secret_rect.position) * tile, Vector2(secret_rect.size) * tile)
	for light: Node in get_parent().find_children("*", "PointLight2D", true, false):
		if area.has_point(terrain.to_local((light as Node2D).global_position)):
			(light as PointLight2D).enabled = on

## Mostra um quadro da folha (0 = fissura sutil, 1 = rachada, 2 = partindo) por cima dos tiles da parede.
func _show_damage_frame(index: int, tint: Color = WallDebris.SHEET_TINT, flash: bool = false) -> void:
	var sprite := get_node_or_null("Dano") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Dano"
		add_child(sprite)
	var s := WallDebris.sheet_scale(_rect.size)
	sprite.texture = WallDebris.sheet_frame(index, _rect.size.y / s)
	var push := 1 if _last_hit_from == Vector2.INF or _last_hit_from.x <= to_global(_rect.get_center()).x else -1
	sprite.scale = Vector2(s * push, s) # o lado do impacto acompanha o golpe
	sprite.position = Vector2(_rect.get_center().x, _rect.end.y - sprite.texture.get_height() * s / 2.0)
	if flash:
		sprite.modulate = Color(1.9, 1.85, 1.75, 1.0)
		var tw := sprite.create_tween()
		tw.tween_property(sprite, "modulate", tint, 0.11)
	else:
		sprite.modulate = tint

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	if _broken:
		return
	_last_hit_from = source_position
	_hits += 1
	dust.amount = 10
	dust.restart() # poeira e lascas a cada golpe
	if _hits >= hits_to_break:
		_break()
	else:
		AudioManager.play(&"hit_stone", to_global(_rect.get_center()))
		GameFeel.hitstop(0.03)
		GameFeel.shake(1.8, 0.09)
		_show_damage_frame(mini(_hits, 2), WallDebris.SHEET_TINT, true)

## Onde a parede está (global).
func global_rect() -> Rect2:
	return Rect2(to_global(_rect.position), _rect.size)

## Os golpes não quebram esta parede: só open_from() (as Três Batidas, KnockingWall).
func lock_hits() -> void:
	hurt_box.set_deferred("monitorable", false)

## Quebra por dentro: `source` (global) é o lado de onde vem a força; os blocos voam para o outro.
func open_from(source: Vector2) -> void:
	if _broken:
		return
	_last_hit_from = source
	_break()

func _break() -> void:
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	var had_secret := _veil != null and is_instance_valid(_veil)
	_revealing_secret = had_secret
	# os blocos aparecem no mesmo quadro em que os tiles somem: a parede "vira" os pedaços
	WallDebris.spawn(get_parent(), Rect2(to_global(_rect.position), _rect.size), _push_direction(player))
	apply_collected()
	_revealing_secret = false
	AudioManager.play(&"wall_break", to_global(_rect.get_center()))
	GameFeel.hitstop(0.05)
	GameFeel.shake(5.0, 0.25)
	dust.amount = 40
	dust.restart()
	if had_secret and is_instance_valid(_veil):
		AudioManager.play(&"pickup", to_global(_rect.get_center()))
		var tw := _veil.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_veil, "modulate:a", 0.0, VEIL_FADE_TIME)
		tw.tween_callback(_veil.queue_free)
	free_timer.start(maxf(dust.lifetime + 0.2, VEIL_FADE_TIME + 0.15))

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
	if _ambient_dust != null and is_instance_valid(_ambient_dust):
		_ambient_dust.emitting = false
	if not _revealing_secret and _veil != null and is_instance_valid(_veil):
		_veil.queue_free()
		_veil = null
	if terrain != null:
		for y: int in range(cells.position.y, cells.end.y):
			for x: int in range(cells.position.x, cells.end.x):
				terrain.erase_cell(Vector2i(x, y))
		var art := _terrain_art()
		if art != null and art.hidden_rects.has(secret_rect):
			art.hidden_rects.erase(secret_rect)
			_set_secret_lights(true)
		RuinTerrainArt.refresh_for(terrain) # sem isto a colisão some, mas o desenho da parede fica

