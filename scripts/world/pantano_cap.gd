extends Node2D
class_name PantanoCap

## Chapéu de cogumelo (layout_pantano.md, 2.2 e 5 M6; letra `O` no mapa): aceita pogo com qualquer arma
## (grupo `pogo_obstacle`, sem colisão de chão) e incha/murcha no ritmo da respiração do Pântano.
## Origem: o pé do chapéu, na linha em que o pogo acontece. Se embaixo houver vão, o caule desce até o
## chão, a plataforma ou o lodo, para o cogumelo não ficar flutuando.

const TILE := 32.0
const ARTS := {
	"chapeu": preload("res://assets/sprites/world/pantano/pantano_chapeu.png"),
	"baixo": preload("res://assets/sprites/world/pantano/pantano_chapeu_sino.png"),
	"alto": preload("res://assets/sprites/world/pantano/pantano_chapeu_sino.png"),
	"sino": preload("res://assets/sprites/world/pantano/pantano_chapeu_sino.png"),
	"torto": preload("res://assets/sprites/world/pantano/pantano_chapeu_escuro.png"),
	"pintado": preload("res://assets/sprites/world/pantano/pantano_chapeu_pintado.png"),
	"prateleira": preload("res://assets/sprites/world/pantano/pantano_chapeu_escuro.png"),
}
const STEM := preload("res://assets/sprites/world/pantano/pantano_caule.png")
## Cor do caule, para o chapéu e o pé não parecerem de cogumelos diferentes.
const STEM_TINT := {
	"chapeu": Color(0.92, 0.9, 0.84),
	"baixo": Color(0.86, 0.74, 0.52),
	"alto": Color(0.86, 0.74, 0.52),
	"sino": Color(0.86, 0.74, 0.52),
	"torto": Color(0.62, 0.6, 0.58),
	"pintado": Color(0.9, 0.88, 0.82),
	"prateleira": Color(0.62, 0.6, 0.58),
}

@export_range(1, 6) var width_tiles: int = 2
## Qual desenho de chapéu usar. O gerador alterna para o pátio não repetir o mesmo cogumelo.
@export var art_id: String = "chapeu"

var _sprite: Sprite2D
var _stem: Sprite2D
var _stem_bits: Node2D
var _art: Texture2D
var _base_scale := Vector2(0.5, 0.5)
var _breath_scale := 1.0
var _bounce_tween: Tween
## Quanto o caule desce, em px. O gerador grava; 0 = medir na hora. O pé já no chão fica perto de 0.
@export var stem_drop: float = 0.0

func _ready() -> void:
	_art = ARTS.get(art_id, ARTS["chapeu"]) as Texture2D
	var target_w := float(width_tiles) * TILE + 22.0
	var s := clampf(target_w / float(_art.get_width()), 0.42, 0.7)
	_base_scale = Vector2(s, s)

	_stem = Sprite2D.new()
	_stem.name = "Caule"
	_stem.visible = false
	add_child(_stem)
	_stem_bits = Node2D.new()
	_stem_bits.name = "Pedacos"
	_stem.add_child(_stem_bits)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = _art
	_sprite.scale = _base_scale
	# pé do desenho na origem; o chapéu sobe a partir daqui
	_sprite.offset = Vector2(0.0, -_art.get_height() / 2.0)
	add_child(_sprite)

	var hurt := Area2D.new()
	hurt.name = "PogoBox"
	hurt.set_script(load("res://scripts/systems/hurt_box.gd"))
	hurt.collision_layer = 8
	hurt.collision_mask = 2
	hurt.add_to_group(&"pogo_obstacle")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	var cap_h := float(_art.get_height()) * _base_scale.y
	rect.size = Vector2(width_tiles * TILE - 4.0, maxf(26.0, cap_h * 0.42))
	shape.shape = rect
	# a caixa fica no chapéu, não no caule comprido
	shape.position = Vector2(0.0, -cap_h + rect.size.y * 0.5 + 2.0)
	hurt.add_child(shape)
	add_child(hurt)
	hurt.hurt.connect(_on_pogo_hit)
	_connect_breath.call_deferred()
	_plant_stem.call_deferred()

## Desce o caule até o primeiro chão, plataforma ou lodo embaixo. Sem isso o chapéu do pátio fica no ar.
func _plant_stem() -> void:
	var measured := _drop_below()
	# o gerador já mediu o apoio; se o raio passar da plataforma, fica a medida da sala
	if stem_drop >= 12.0 and measured >= 12.0:
		stem_drop = minf(stem_drop, measured)
	elif measured >= 12.0:
		stem_drop = measured
	if stem_drop < 12.0:
		_stem.visible = false
		return
	_stem.visible = true
	for child in _stem_bits.get_children():
		child.queue_free()
	# caule pintado, na proporção do desenho. Não estica: o miolo se repete até o apoio.
	var want_w := clampf(float(width_tiles) * 11.0, 16.0, 28.0)
	var stem_scale := want_w / float(STEM.get_width())
	var tint: Color = STEM_TINT.get(art_id, Color.WHITE)
	var src_h := float(STEM.get_height())
	var src_w := float(STEM.get_width())
	# o desenho tem tampo em cima e musgo no pé; o miolo é o que se repete
	var shaft := Rect2(0.0, src_h * 0.12, src_w, src_h * 0.62)
	var root := Rect2(0.0, src_h * 0.70, src_w, src_h * 0.30)
	var shaft_h := shaft.size.y * stem_scale
	var root_h := root.size.y * stem_scale
	var y := 2.0
	var bottom := stem_drop + 4.0
	var guard := 0
	while bottom - y > root_h + 8.0 and guard < 40:
		guard += 1
		_stem_piece(shaft, stem_scale, tint, y, shaft_h)
		y += shaft_h - 5.0
	var left := maxf(12.0, bottom - y)
	var use := root
	if left < root_h:
		var src_left := left / stem_scale
		use = Rect2(0.0, src_h - src_left, src_w, src_left)
	_stem_piece(use, stem_scale, tint, y, use.size.y * stem_scale)

func _stem_piece(region: Rect2, stem_scale: float, tint: Color, top: float, piece_h: float) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = STEM
	atlas.region = region
	var seg := Sprite2D.new()
	seg.texture = atlas
	seg.scale = Vector2(stem_scale, stem_scale)
	seg.modulate = tint
	seg.position = Vector2(0.0, top + piece_h * 0.5)
	_stem_bits.add_child(seg)

func stem_bottom_y() -> float:
	if _stem == null or not _stem.visible or _stem_bits == null or _stem_bits.get_child_count() == 0:
		return global_position.y
	var last := _stem_bits.get_child(_stem_bits.get_child_count() - 1) as Sprite2D
	var tex_h := float(last.texture.get_height())
	return global_position.y + last.position.y + tex_h * last.scale.y * 0.5

func _drop_below() -> float:
	var best := 100000.0
	var space := get_world_2d().direct_space_state
	if space != null:
		var query := PhysicsRayQueryParameters2D.create(
			global_position + Vector2(0.0, 6.0), global_position + Vector2(0.0, 720.0))
		query.collision_mask = 16
		query.collide_with_areas = false
		query.collide_with_bodies = true
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			best = minf(best, float(hit.position.y))
	for node: Node in get_tree().get_nodes_in_group(&"pantano_mud"):
		var mud := node as Node2D
		if mud == null or not mud.has_method("covers_x"):
			continue
		if bool(mud.call("covers_x", global_position.x, 6.0)) and mud.global_position.y >= global_position.y - 2.0:
			best = minf(best, mud.global_position.y)
	if best > 90000.0:
		return 0.0
	return maxf(0.0, best - global_position.y + 3.0)

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	breath.phase_changed.connect(_on_phase_changed)

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	var target := 1.08 if phase == PantanoBreath.Phase.INHALE else (1.04 if phase == PantanoBreath.Phase.EXHALE else 1.0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_set_breath_scale, _breath_scale, target, 0.5)

func _set_breath_scale(v: float) -> void:
	_breath_scale = v
	if _bounce_tween == null or not _bounce_tween.is_running():
		_sprite.scale = _base_scale * Vector2(v, v)

func _on_pogo_hit(_amount: int, _source: Vector2) -> void:
	AudioManager.play(&"pantano_cap", global_position)
	if _bounce_tween != null:
		_bounce_tween.kill()
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(1.22, 0.72), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(0.92, 1.12), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(_breath_scale, _breath_scale), 0.12).set_trans(Tween.TRANS_SINE)
