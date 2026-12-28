extends Area2D
class_name SealedFloor

## Piso selado com runas (estilo do SealedHatch): tampa de pedra sobre um poço antigo, guardada para o
## backtracking. Os tiles do chão continuam SÓLIDOS (o teste da sala 7 exige o atalho fechado); aqui fica
## só o desenho da laje rúnica (na origem, o topo do chão), a zona em cima dela (Mask 1, o player)
## e uma HurtBox (Layer 8, grupo `pogo_obstacle`) para o golpe para baixo quicar nela.
## Ao pisar ou dar pogo: aparece o aviso e a pedra "responde" (hit_stone), mas nada quebra.
## Futuro: com a habilidade `required_ability` (Queda do Colosso) a laje vai abrir. Por enquanto, nunca abre.

signal shattered

const IMPACT_GROUP: StringName = &"piso_impacto"

## Habilidade que abre a laje (PlayerAbilities). "impacto" já quebra com a Técnica do Gorm; "queda_colosso" espera o futuro.
@export var required_ability: StringName = &"queda_colosso"
@export var width_tiles: int = 4
## Células do Terrain (em tiles) que formam a laje e somem quando ela quebra.
@export var cells: Array[Vector2i] = []
## Texto da placa ao pisar ou bater na laje.
@export var message: String = "Runas firmes: o golpe não basta"
## Quanto tempo (s) a placa fica depois de um pogo, se o player não estiver em cima.
@export var prompt_time: float = 1.6

const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
## Cores da art_bible: pedra cinza fria e runas em dourado gasto (entalhe, nada de brilho).
const STONE := Color(0.27, 0.28, 0.31, 1.0)
const STONE_EDGE := Color(0.16, 0.16, 0.18, 1.0)
const STONE_LIGHT := Color(0.46, 0.46, 0.47, 0.55)
const RUNE := Color(0.58, 0.5, 0.33, 0.6)
const RUNE_FLASH := Color(0.86, 0.76, 0.5, 0.9)
## Profundidade do desenho da laje para dentro do chão (px).
const DEPTH := 14.0

const ART_PATH := "res://assets/sprites/world/ruinas/ruinas_piso_selado.png"

var prompt: WorldPrompt
var _player_on := false
var _broken := false
var _rune_color := RUNE
var _hide_timer: Timer
var _hurt_box: HurtBox
var _sprite: Sprite2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	if required_ability == &"impacto":
		add_to_group(IMPACT_GROUP)
	var w := width_tiles * 32.0
	if ResourceLoader.exists(ART_PATH):
		var tex := load(ART_PATH) as Texture2D
		if tex != null:
			_sprite = Sprite2D.new()
			_sprite.name = "Sprite"
			_sprite.texture = tex
			var sx := (w + 12.0) / float(tex.get_width())
			_sprite.scale = Vector2(sx, sx)
			# Alinha o topo da laje rente à linha do chão (y = 0) com leve relevo de 4 px
			_sprite.position = Vector2(0.0, (tex.get_height() * sx) * 0.5 - 4.0)
			add_child(_sprite)
	_add_rect(self, Rect2(-w / 2.0, -40.0, w, 40.0))
	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.monitoring = false
	_hurt_box.add_to_group(&"pogo_obstacle") # quica e não conta como inimigo (PlayerCombat)
	_add_rect(_hurt_box, Rect2(-w / 2.0, -8.0, w, 14.0))
	add_child(_hurt_box)
	_hurt_box.hurt.connect(_on_hurt)
	prompt = PROMPT_SCENE.instantiate()
	prompt.position = Vector2(0, -84.0)
	add_child(prompt)
	_hide_timer = Timer.new()
	_hide_timer.one_shot = true
	add_child(_hide_timer)
	_hide_timer.timeout.connect(_on_hide_timeout)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

## Só abre quando a habilidade existe no jogo (hoje: "impacto").
func can_open() -> bool:
	return required_ability == &"impacto"

func is_broken() -> bool:
	return _broken

func covers_x(world_x: float) -> bool:
	var half := width_tiles * 16.0 + 28.0
	return absf(world_x - global_position.x) <= half

## Quebra o piso rachado com a Técnica Impacto (salva no GameManager).
func shatter(player: Player) -> void:
	if _broken or not can_open():
		return
	if player != null:
		GameManager.register_collected(self, player)
	_spawn_rubble()
	apply_collected()
	AudioManager.play(&"wall_break", global_position)
	GameFeel.hitstop(0.06)
	GameFeel.shake(7.0, 0.28)
	shattered.emit()

## Apaga os tiles do piso e desativa a laje (também ao carregar o save).
func apply_collected() -> void:
	if _broken:
		return
	_broken = true
	remove_from_group(IMPACT_GROUP)
	set_deferred("monitoring", false)
	if _hurt_box != null:
		_hurt_box.set_deferred("monitorable", false)
	if prompt != null:
		prompt.visible = false
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	if terrain != null and not cells.is_empty():
		for c: Vector2i in cells:
			terrain.erase_cell(c)
		RuinTerrainArt.refresh_for(terrain)
	visible = false
	queue_redraw()

func _spawn_rubble() -> void:
	var p := CPUParticles2D.new()
	p.name = "FloorRubble"
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 28
	p.lifetime = 0.65
	p.position = global_position
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(width_tiles * 16.0, 8.0)
	p.direction = Vector2.UP
	p.spread = 70.0
	p.gravity = Vector2(0, 680)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 240.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = Color(0.55, 0.56, 0.52, 0.95)
	get_parent().add_child(p)
	p.emitting = true
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = p.lifetime + 0.2
	timer.timeout.connect(p.queue_free)
	p.add_child(timer)
	timer.start()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_on = true
		_answer(false)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player_on = false
		if _hide_timer.is_stopped():
			prompt.visible = false

## Golpe (pogo ou espada): o PlayerCombat já toca hit_stone e faz o quique.
func _on_hurt(_amount: int, _source_position: Vector2) -> void:
	_answer(true)

## A laje responde: placa, runas acendendo um instante e o som da pedra (se o golpe já não tocou).
func _answer(from_hit: bool) -> void:
	prompt.show_text(message, false)
	_hide_timer.start(prompt_time)
	if not from_hit:
		AudioManager.play(&"hit_stone", global_position, -6.0)
	if _sprite != null:
		_sprite.modulate = Color(1.38, 1.32, 1.15, 1.0)
		create_tween().tween_property(_sprite, "modulate", Color.WHITE, 0.5)
	else:
		_rune_color = RUNE_FLASH
		queue_redraw()
		var tw := create_tween()
		tw.tween_method(_set_rune_color, RUNE_FLASH, RUNE, 0.5)

func _on_hide_timeout() -> void:
	if not _player_on:
		prompt.visible = false

func _set_rune_color(c: Color) -> void:
	_rune_color = c
	queue_redraw()

func _add_rect(area: Area2D, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.get_center()
	area.add_child(shape)

## Laje de pedra mais escura que o chão, com a borda chanfrada e um círculo de runas entalhadas.
func _draw() -> void:
	if _sprite != null:
		return
	var w := width_tiles * 32.0
	var slab := Rect2(-w / 2.0, -2.0, w, DEPTH + 2.0)
	draw_rect(slab, STONE)
	draw_rect(slab, STONE_EDGE, false, 2.0)
	draw_line(Vector2(-w / 2.0 + 2.0, -1.0), Vector2(w / 2.0 - 2.0, -1.0), STONE_LIGHT, 1.0)
	# junta do meio: duas metades da tampa
	draw_line(Vector2(0, -1.0), Vector2(0, DEPTH), STONE_EDGE, 1.5)
	# runas: traços curtos entalhados ao longo da laje (sempre os mesmos, sem sorteio)
	var glyphs := [
		[Vector2(-4, 2), Vector2(-4, 10), Vector2(-4, 6), Vector2(2, 3)],
		[Vector2(-3, 10), Vector2(0, 2), Vector2(0, 2), Vector2(3, 10)],
		[Vector2(-3, 3), Vector2(3, 3), Vector2(0, 3), Vector2(0, 10)],
		[Vector2(-3, 2), Vector2(3, 10), Vector2(3, 2), Vector2(-3, 10)],
	]
	var step := w / 9.0
	for i in 8:
		var x := -w / 2.0 + step * (i + 1)
		if absf(x) < 4.0:
			continue
		var g: Array = glyphs[i % glyphs.size()]
		for j in range(0, g.size(), 2):
			draw_line(Vector2(x, 0) + g[j], Vector2(x, 0) + g[j + 1], _rune_color, 1.5)
