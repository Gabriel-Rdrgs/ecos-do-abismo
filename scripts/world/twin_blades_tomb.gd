extends Node2D
class_name TwinBladesTomb

## Túmulo da aprendiz do Lapidário, na Mina (K2): guarda as Lâminas Gêmeas (Tarefa 3; lore aprovada pelo
## dev em 18/12: opção A, a aprendiz). Três estados, tirados da história (não de variáveis):
##   coberto  — Lapidário vivo: um bloco de cristal bruto cobre a laje; nada a fazer;
##   aberto   — `defeated_flag`: o cristal se partiu, a lápide ("Ler", LoreStone) e as lâminas deitadas na
##              laje ("Tomar", WorldPrompt + ActionPrompt);
##   vazio    — `taken_flag`: a tampa fica afastada e a laje vazia.
## Se o Lapidário cai com o player na sala (`boss_path`, sinal `died`), o cristal se parte depois de
## `reveal_delay` s. "Tomar": marca `taken_flag` na história, salva (o nó Laminas vai para os coletados e
## some ao voltar), cerimônia (ItemGetSequence: as lâminas sobem e entram no player, luz teal) e a
## tela de "Nova arma". O eco aprende a arma (PlayerWeapons.learn; data/weapons/laminas_gemeas.tres) e o
## item aparece no Inventário (data/items/laminas_gemeas.tres, owned_flag = taken_flag); a troca é na Âncora.
## Origem no chão, na borda esquerda do caixão (que vai de x = -8 a 96). Arte (processar_cenario.py): coberto,
## aberto (tampa fechada, as lâminas por cima) e vazio (tampa afastada); enquanto o cristal se parte, o coberto
## treme e some por cima do aberto. Sem arte, o desenho antigo em código.
## Nós (na cena): Lapide (LoreStone), Laminas (Area2D, Mask 1) com Visual e Prompt (WorldPrompt).

signal opened
signal taken

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const TEAL := Color(0.45, 0.95, 0.9)
const SLAB := Rect2(-8, -26, 104, 26) # a laje (x de -8 a 96 a partir da origem)

## Arte dos três estados: mesmo enquadramento, o caixão a ART_LEFT px da esquerda do PNG (metade do tamanho).
@export var covered_art: Texture2D = preload("res://assets/sprites/world/cavernas/tumulo_coberto.png")
@export var open_art: Texture2D = preload("res://assets/sprites/world/cavernas/tumulo_aberto.png")
@export var empty_art: Texture2D = preload("res://assets/sprites/world/cavernas/tumulo_vazio.png")
const ART_LEFT := 64.0
@export var defeated_flag: String = "lapidario_vencido"
@export var taken_flag: String = "laminas_gemeas"
@export var boss_path: NodePath
@export var reveal_delay: float = 1.6
## A arma que o eco aprende ao tomar (data/weapons/<id>.tres) e o texto da tela de "Nova arma".
@export var weapon_id: StringName = &"laminas_gemeas"
@export_multiline var screen_text: String = "Rápidas e leves: até cinco cortes seguidos, e o dash corta a recuperação. Equipe na Âncora, em Arma."

@onready var stone: Area2D = $Lapide
## Laminas some ao voltar para a sala depois de tomadas (fica nos coletados): por isso get_node_or_null.
@onready var blades: Area2D = get_node_or_null("Laminas")
@onready var blades_visual: Node2D = get_node_or_null("Laminas/Visual")
@onready var prompt: WorldPrompt = get_node_or_null("Laminas/Prompt")

var covered: bool = true
var _player: Player = null
var _crack: float = 0.0 # 0..1 enquanto o cristal se parte
var _glow: float = 0.0  # luz teal da cerimônia
var _reveal: Timer

func _ready() -> void:
	z_index = -1
	_reveal = Timer.new()
	_reveal.one_shot = true
	_reveal.timeout.connect(_break_cover)
	add_child(_reveal)
	if blades != null:
		blades.body_entered.connect(_on_body_entered)
		blades.body_exited.connect(_on_body_exited)
		prompt.hide()
	_heal()
	covered = not GameManager.has_flag(defeated_flag)
	_apply_state()
	if covered and not boss_path.is_empty():
		var boss := get_node_or_null(boss_path)
		if boss != null and boss.has_signal(&"died"):
			boss.connect(&"died", _on_boss_died)
	queue_redraw()

func is_taken() -> bool:
	return GameManager.has_flag(taken_flag)

## Lápide e lâminas só existem com o cristal partido (e as lâminas, se ainda estão aqui).
func _apply_state() -> void:
	_set_active(stone, not covered)
	_set_active(blades, not covered and not is_taken())

func _set_active(node: Node2D, on: bool) -> void:
	if not is_instance_valid(node):
		return
	node.visible = on
	node.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED

func _on_boss_died() -> void:
	_reveal.start(reveal_delay)

## O cristal sobre o túmulo se parte (o Lapidário caiu).
func _break_cover() -> void:
	if not covered:
		return
	covered = false
	AudioManager.play(&"wall_break", global_position + Vector2(44, -24))
	var t := create_tween()
	t.tween_method(_set_crack, 0.0, 1.0, 0.5)
	t.tween_callback(_apply_state)
	opened.emit()

func _set_crack(v: float) -> void:
	_crack = v
	queue_redraw()

func _set_glow(v: float) -> void:
	_glow = v
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not covered and not is_taken():
		_player = body as Player
		prompt.show_text("Tomar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not event.is_action_pressed(&"interact") or not _player.can_rest():
		return
	get_viewport().set_input_as_handled()
	take(_player)

## Toma as lâminas (o teste chama direto).
func take(player: Player) -> void:
	if covered or is_taken() or blades == null:
		return
	_player = null
	prompt.hide()
	player.weapons.learn(weapon_id) # o eco aprende a forma (não equipa: a troca é na Âncora)
	GameManager.set_flag(taken_flag)
	GameManager.register_collected(blades, player) # salva já com a marca e a arma
	blades.set_deferred("monitoring", false)
	var light := create_tween()
	light.tween_method(_set_glow, 0.0, 1.0, 0.3)
	light.tween_method(_set_glow, 1.0, 0.0, 1.4)
	var seq := ItemGetSequence.play(blades, blades_visual, player, TEAL, PICKUP_VFX)
	seq.finished.connect(_on_absorbed)
	blades.hide()
	queue_redraw()
	taken.emit()

## As lâminas entraram no eco: a tela de "Nova arma" (a mesma do machado).
func _on_absorbed() -> void:
	var weapon := WeaponData.find(weapon_id)
	if weapon == null:
		return
	var screen := AbilityGetScreen.open(get_tree(), weapon.display_name, screen_text,
		weapon.emblem if weapon.emblem != null else weapon.icon, [], weapon.lore)
	screen._kicker.text = "NOVA ARMA"

## Save com a marca mas sem a arma (ou o contrário): acerta os dois.
func _heal() -> void:
	var player := GameManager.current_player()
	if player == null:
		return
	if is_taken() and not player.weapons.knows(weapon_id):
		player.weapons.learn(weapon_id)
	elif not is_taken() and player.weapons.knows(weapon_id):
		GameManager.set_flag(taken_flag)

func _draw() -> void:
	if open_art != null:
		_draw_art()
		return
	# a base e a laje (a tampa fica afastada para a direita depois de tomar as lâminas)
	draw_rect(Rect2(-12, -10, 112, 10), Color(0.2, 0.19, 0.2))
	draw_rect(SLAB, Color(0.42, 0.41, 0.44))
	if is_taken():
		# aberto: a boca escura da caixa e a tampa escorregada, apoiada na borda e no chão
		draw_rect(Rect2(SLAB.position + Vector2(5, 0), Vector2(SLAB.size.x - 10, 7)), Color(0.05, 0.05, 0.07))
		var lid := PackedVector2Array([Vector2(30, -26), Vector2(132, 0), Vector2(134, -8), Vector2(32, -34)])
		draw_colored_polygon(lid, Color(0.42, 0.41, 0.44))
		draw_line(lid[3], lid[2], Color(0.55, 0.54, 0.57), 3.0)
	else:
		draw_rect(Rect2(SLAB.position, Vector2(SLAB.size.x, 4)), Color(0.55, 0.54, 0.57))
		draw_line(SLAB.position + Vector2(10, 14), SLAB.position + Vector2(SLAB.size.x - 10, 14), Color(0.3, 0.29, 0.32), 2.0)
	if _glow > 0.0:
		draw_circle(Vector2(44, -40), 70.0 * _glow + 20.0, Color(TEAL, 0.25 * _glow))
		draw_circle(Vector2(44, -40), 30.0 * _glow + 10.0, Color(TEAL, 0.35 * _glow))
	if covered or _crack > 0.0 and _crack < 1.0:
		_draw_cover(_crack)

func _draw_art() -> void:
	var base := empty_art if is_taken() else open_art
	_draw_state(base, Vector2.ZERO, 1.0)
	if _glow > 0.0:
		draw_circle(Vector2(44, -56), 70.0 * _glow + 20.0, Color(TEAL, 0.25 * _glow))
		draw_circle(Vector2(44, -56), 30.0 * _glow + 10.0, Color(TEAL, 0.35 * _glow))
	if covered and _crack <= 0.0:
		_draw_state(covered_art, Vector2.ZERO, 1.0)
	elif _crack > 0.0 and _crack < 1.0:
		var shake := Vector2(sin(_crack * 90.0) * 3.0 * (1.0 - _crack), 0)
		_draw_state(covered_art, shake, 1.0 - _crack)

func _draw_state(art: Texture2D, offset: Vector2, alpha: float) -> void:
	var size := art.get_size() * 0.5
	draw_texture_rect(art, Rect2(Vector2(SLAB.position.x - ART_LEFT, -size.y) + offset, size), false, Color(1, 1, 1, alpha))

## Cristal bruto cobrindo a laje (e a lápide); `crack` > 0: rachando e se desfazendo.
func _draw_cover(crack: float) -> void:
	var a := 1.0 - crack
	var c := Color(0.25, 0.7, 0.68, 0.85 * a)
	var pts := PackedVector2Array([Vector2(-104, 0), Vector2(-96, -58), Vector2(-60, -84), Vector2(-20, -66),
		Vector2(12, -92), Vector2(56, -70), Vector2(88, -86), Vector2(108, -40), Vector2(104, 0)])
	for i in pts.size():
		pts[i] += Vector2(0, -pts[i].y * crack * 0.3)
	draw_colored_polygon(pts, c)
	var light := Color(0.75, 1.0, 0.97, 0.6 * a)
	draw_line(Vector2(-60, -84), Vector2(-40, 0), light, 2.0)
	draw_line(Vector2(12, -92), Vector2(20, 0), light, 2.0)
	draw_line(Vector2(88, -86), Vector2(70, 0), light, 2.0)
	if crack > 0.0:
		var dark := Color(0.04, 0.12, 0.12, a)
		draw_line(Vector2(-90, -40), Vector2(100, -30), dark, 3.0)
		draw_line(Vector2(-30, -80), Vector2(10, -10), dark, 3.0)
