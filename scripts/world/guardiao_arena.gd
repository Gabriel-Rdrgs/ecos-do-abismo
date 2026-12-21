extends Node2D
class_name GuardiaoArena

## A arena do Guardião (Ruínas, sala 8) reage à luta. Só visual e som: não muda a luta.
## - Investida contra a parede: as lajes das correntes tremem e cai poeira do teto daquele lado.
## - Fase 2: o céu (Backdrop) escurece, começa a cair cinza e os olhos das duas estátuas acendem teal.
## - Vitória: a cinza para, o céu clareia, o estandarte do meio cai, um facho de luz entra pela fresta do teto e a
##   glaive do Guardião desce e se crava no centro da arena (LoreStone: "Ler").
## - Voltando com a marca `guardiao_vencido`: a arena já aparece assim, quieta.
## O builder (build_ruinas_v2.gd) cria os nós e liga os caminhos.

@export var boss_path: NodePath
@export var slab_paths: Array[NodePath] = []
@export var backdrop_path: NodePath
@export var banner_path: NodePath
@export var shaft_path: NodePath
@export var glaive_path: NodePath
## Onde os olhos das estátuas ficam (no espaço deste nó).
@export var eye_positions: Array[Vector2] = []
## Retângulo da arena (espaço deste nó): a cinza cai na largura dele, a poeira sai do topo.
@export var arena_rect: Rect2 = Rect2(0, -320, 1280, 460)
## Onde a glaive fica cravada e o chão da arena (espaço deste nó).
@export var glaive_spot: Vector2 = Vector2(640, 139)

const DEFEATED_FLAG := "guardiao_vencido"
const SKY_PHASE2 := Color(0.6, 0.62, 0.74)
const EYE_COLOR := Color(0.45, 1.0, 0.95, 0.0)
## A morte do Guardião leva ~4,2 s (duas animações e o fade): a arena muda depois disso.
const AFTER_DEATH_DELAY := 4.4

var _boss: Node
var _ash: CPUParticles2D
var _eyes: Array[Sprite2D] = []
var _sky_tween: Tween

func _ready() -> void:
	_build_ash()
	_build_eyes()
	var glaive := get_node_or_null(glaive_path) as Node2D
	if GameManager.has_flag(DEFEATED_FLAG):
		_show_quiet_arena()
		return
	_set_glaive_active(false)
	var shaft := get_node_or_null(shaft_path) as CanvasItem
	if shaft != null:
		shaft.visible = false
	_boss = get_node_or_null(boss_path)
	if _boss == null:
		return
	_boss.connect(&"state_changed", _on_boss_state)
	_boss.connect(&"phase_changed", _on_phase_changed)
	_boss.connect(&"died", _on_boss_died)
	if glaive != null:
		glaive.visible = false

# ---------------------------------------------------------------- reações
func _on_boss_state(state: int) -> void:
	if state != BossGuardiao.State.CHARGE_STOP:
		return
	var b := _boss as BossGuardiao
	if b == null or not b.wall_ray.is_colliding():
		return # só quando a investida acaba na parede
	var side := signf(b.facing_direction)
	AudioManager.play(&"chain", b.global_position)
	AudioManager.play(&"rubble", b.global_position + Vector2(60.0 * side, -200.0))
	GameFeel.shake(2.5, 0.2)
	for path: NodePath in slab_paths:
		_rattle(get_node_or_null(path) as Node2D)
	_ceiling_dust(to_local(b.global_position).x + 70.0 * side)

func _on_phase_changed(phase: int) -> void:
	if phase != 2:
		return
	_tween_sky(SKY_PHASE2, 1.6)
	_ash.emitting = true
	for eye: Sprite2D in _eyes:
		var t := eye.create_tween()
		t.tween_property(eye, "modulate:a", 0.9, 1.2)
		var pulse := eye.create_tween().set_loops()
		pulse.tween_interval(1.2)
		pulse.tween_property(eye, "scale", Vector2(1.15, 1.15), 0.9).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(eye, "scale", Vector2(1.0, 1.0), 0.9).set_trans(Tween.TRANS_SINE)

func _on_boss_died() -> void:
	var t := create_tween()
	t.tween_interval(AFTER_DEATH_DELAY)
	t.tween_callback(_after_victory)

## A arena depois da luta: a cinza para, o céu volta, os olhos apagam; o estandarte cai, o facho entra,
## a glaive desce e crava.
func _after_victory() -> void:
	_ash.emitting = false
	_tween_sky(Color(1, 1, 1), 3.0)
	for eye: Sprite2D in _eyes:
		eye.create_tween().tween_property(eye, "modulate:a", 0.0, 2.0)
	_drop_banner(true)
	var shaft := get_node_or_null(shaft_path) as CanvasItem
	if shaft != null:
		shaft.visible = true
		shaft.modulate.a = 0.0
		shaft.create_tween().tween_property(shaft, "modulate:a", 1.0, 2.5)
	var glaive := get_node_or_null(glaive_path) as Node2D
	if glaive == null:
		return
	glaive.visible = true
	glaive.position = glaive_spot + Vector2(0, -420)
	var fall := glaive.create_tween()
	fall.tween_property(glaive, "position", glaive_spot, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_callback(_on_glaive_landed)

func _on_glaive_landed() -> void:
	var glaive := get_node_or_null(glaive_path) as Node2D
	AudioManager.play(&"wall_break", glaive.global_position)
	GameFeel.hitstop(0.05)
	GameFeel.shake(4.0, 0.3)
	_floor_dust(glaive_spot)
	_set_glaive_active(true)

## Voltando depois da vitória: tudo já no lugar, sem animação.
func _show_quiet_arena() -> void:
	_drop_banner(false)
	var shaft := get_node_or_null(shaft_path) as CanvasItem
	if shaft != null:
		shaft.visible = true
	var glaive := get_node_or_null(glaive_path) as Node2D
	if glaive != null:
		glaive.visible = true
		glaive.position = glaive_spot
	_set_glaive_active(true)

# ---------------------------------------------------------------- peças
## A glaive é uma LoreStone ("Ler"): sem colisão enquanto não aparece.
func _set_glaive_active(active: bool) -> void:
	var glaive := get_node_or_null(glaive_path) as Area2D
	if glaive == null:
		return
	glaive.set_deferred("monitoring", active)

## O estandarte do meio cai e fica deitado no chão (animado na vitória; direto ao voltar).
func _drop_banner(animated: bool) -> void:
	var banner := get_node_or_null(banner_path) as Sprite2D
	if banner == null or banner.texture == null:
		return
	var react := banner.get_node_or_null("Reativo")
	if react != null:
		react.queue_free() # deitado, não balança mais
	var floor_y := glaive_spot.y
	var lying_pos := Vector2(banner.position.x + 30.0, floor_y - banner.texture.get_width() * banner.scale.x * 0.5 + 6.0)
	var lying_rot := deg_to_rad(-90.0)
	# deitado, a parte de cima do pano (o offset) vai para a direita
	if not animated:
		banner.position = to_local_from(banner, lying_pos)
		banner.rotation = lying_rot
		banner.modulate = Color(0.78, 0.78, 0.8)
		return
	AudioManager.play(&"swing", banner.global_position)
	var t := banner.create_tween().set_parallel()
	t.tween_property(banner, "position", to_local_from(banner, lying_pos), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(banner, "rotation", lying_rot, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_property(banner, "modulate", Color(0.78, 0.78, 0.8), 0.9)

## Converte uma posição deste nó para o espaço do pai do estandarte.
func to_local_from(node: Node2D, pos: Vector2) -> Vector2:
	return (node.get_parent() as Node2D).to_local(to_global(pos))

## Treme a arte da laje (o Pivot, que leva a colisão junto: só ±2 px, por 0,45 s).
func _rattle(slab: Node2D) -> void:
	if slab == null:
		return
	var pivot := slab.get_node_or_null("Pivot") as Node2D
	if pivot == null:
		return
	var t := pivot.create_tween()
	for i: int in 6:
		t.tween_property(pivot, "position:x", 2.0 if i % 2 == 0 else -2.0, 0.07)
	t.tween_property(pivot, "position:x", 0.0, 0.05)

func _tween_sky(color: Color, seconds: float) -> void:
	var sky := get_node_or_null(backdrop_path) as CanvasItem
	if sky == null:
		return
	if _sky_tween != null:
		_sky_tween.kill()
	_sky_tween = sky.create_tween()
	_sky_tween.tween_property(sky, "modulate", color, seconds)

## Cinza caindo devagar na arena (fase 2).
func _build_ash() -> void:
	_ash = CPUParticles2D.new()
	_ash.name = "Cinza"
	_ash.position = Vector2(arena_rect.get_center().x, arena_rect.position.y)
	_ash.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ash.emission_rect_extents = Vector2(arena_rect.size.x * 0.5, 4.0)
	_ash.amount = 40
	_ash.lifetime = 7.0
	_ash.preprocess = 0.0
	_ash.direction = Vector2(0.2, 1)
	_ash.spread = 20.0
	_ash.gravity = Vector2(6, 22)
	_ash.initial_velocity_min = 10.0
	_ash.initial_velocity_max = 25.0
	_ash.angular_velocity_min = -60.0
	_ash.angular_velocity_max = 60.0
	_ash.scale_amount_min = 1.5
	_ash.scale_amount_max = 3.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.15, 0.85, 1.0])
	grad.colors = PackedColorArray([Color(0.75, 0.74, 0.72, 0.0), Color(0.75, 0.74, 0.72, 0.55),
		Color(0.6, 0.6, 0.6, 0.4), Color(0.6, 0.6, 0.6, 0.0)])
	_ash.color_ramp = grad
	_ash.emitting = false
	add_child(_ash)

## Olhos das estátuas: um brilho teal pequeno (textura radial), apagado até a fase 2.
func _build_eyes() -> void:
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 24
	tex.height = 24
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(0.9, 1.0, 1.0, 1.0), Color(0.45, 1.0, 0.95, 0.7), Color(0.45, 1.0, 0.95, 0.0)])
	tex.gradient = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for i: int in eye_positions.size():
		var eye := Sprite2D.new()
		eye.name = "OlhosDaEstatua%d" % (i + 1)
		eye.texture = tex
		eye.material = mat
		eye.position = eye_positions[i]
		eye.modulate = EYE_COLOR
		add_child(eye)
		_eyes.append(eye)

## Poeira caindo do teto num ponto (x no espaço deste nó).
func _ceiling_dust(x: float) -> void:
	var d := _one_shot_dust(Vector2(x, arena_rect.position.y + 8.0), Vector2(70, 4), Vector2(0, 1), 70.0)
	d.gravity = Vector2(0, 160)

## Poeira subindo do chão (a glaive cravando).
func _floor_dust(at: Vector2) -> void:
	var d := _one_shot_dust(at + Vector2(0, -4), Vector2(18, 2), Vector2(0, -1), 75.0)
	d.gravity = Vector2(0, 90)

func _one_shot_dust(at: Vector2, extents: Vector2, dir: Vector2, spread: float) -> CPUParticles2D:
	var d := CPUParticles2D.new()
	d.position = at
	d.one_shot = true
	d.explosiveness = 0.85
	d.amount = 22
	d.lifetime = 1.4
	d.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	d.emission_rect_extents = extents
	d.direction = dir
	d.spread = spread
	d.initial_velocity_min = 30.0
	d.initial_velocity_max = 90.0
	d.scale_amount_min = 2.0
	d.scale_amount_max = 4.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(0.7, 0.68, 0.64, 0.6), Color(0.6, 0.58, 0.55, 0.0)])
	d.color_ramp = grad
	add_child(d)
	d.emitting = true
	d.finished.connect(d.queue_free)
	return d
