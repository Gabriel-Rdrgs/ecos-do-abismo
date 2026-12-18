extends Node2D
class_name DoorDepth

## Profundidade de porta/portal em 2,5D (camada de trás + sombra no vão + batente na frente do player).
## Coloque a origem na base central do vão (sobre o chão).
## - Atrás do player (z_index = -2): vão escuro com chanfros internos de pedra (espessura da parede) e
##   sombra na soleira.
## - Na frente do player (z_index = 2, z_as_relative = false): `front_texture` (moldura/batente/arco
##   frontal), para o personagem passar POR DENTRO do portal em vez de andar por cima dele.
## - Na passagem (`PassageArea`, layer 0 / mask 1): escurece suavemente `player.modulate` (sem mexer em
##   `sprite.self_modulate`, preservando piscadas de dano/parry) conforme o centro do vão.
## Reutilizável em qualquer área (Vila, Santuário, Ruínas).

@export var opening_size: Vector2 = Vector2(96.0, 128.0)
@export var arch_top: bool = false
@export var recess_color: Color = Color(0.04, 0.04, 0.05, 0.90)
@export var bevel_color: Color = Color(0.14, 0.13, 0.14, 0.88)
@export var bevel_width: float = 12.0
@export var front_texture: Texture2D
@export var front_height: float = 128.0
@export var front_region: Rect2 = Rect2()
@export var front_tint: Color = Color.WHITE
@export var front_offset: Vector2 = Vector2.ZERO
@export var shadow_tint: Color = Color(0.42, 0.41, 0.46, 1.0)
@export var shadow_width: float = 124.0
@export var active: bool = true

var _front_sprite: Sprite2D = null
var _area: Area2D = null
var _tracked_player: Player = null


func _ready() -> void:
	z_index = -2
	z_as_relative = false
	_build_front()
	_build_area()
	queue_redraw()


func _build_front() -> void:
	if front_texture == null:
		return
	_front_sprite = Sprite2D.new()
	_front_sprite.name = "BatenteFrente"
	_front_sprite.texture = front_texture
	_front_sprite.z_index = 2
	_front_sprite.z_as_relative = false
	_front_sprite.modulate = front_tint
	var src_h := float(front_texture.get_height())
	if front_region.size.x > 0.0 and front_region.size.y > 0.0:
		_front_sprite.region_enabled = true
		_front_sprite.region_rect = front_region
		src_h = front_region.size.y
	var s := front_height / maxf(src_h, 1.0)
	_front_sprite.scale = Vector2(s, s)
	_front_sprite.offset = Vector2(0.0, -src_h * 0.5)
	_front_sprite.position = front_offset
	add_child(_front_sprite)


func _build_area() -> void:
	_area = Area2D.new()
	_area.name = "PassageArea"
	_area.collision_layer = 0
	_area.collision_mask = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(shadow_width, opening_size.y)
	cs.shape = rect
	cs.position = Vector2(0.0, -opening_size.y * 0.5)
	_area.add_child(cs)
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(_on_body_exited)
	add_child(_area)


func set_front_visible(vis: bool) -> void:
	if _front_sprite != null:
		_front_sprite.visible = vis


func _on_body_entered(body: Node2D) -> void:
	var p := body as Player
	if p != null:
		_tracked_player = p


func _on_body_exited(body: Node2D) -> void:
	if body == _tracked_player:
		if is_instance_valid(_tracked_player):
			_tracked_player.modulate = Color.WHITE
		_tracked_player = null


func _exit_tree() -> void:
	if _tracked_player != null and is_instance_valid(_tracked_player):
		_tracked_player.modulate = Color.WHITE
	_tracked_player = null


func _process(_delta: float) -> void:
	if _tracked_player == null:
		return
	if not is_instance_valid(_tracked_player):
		_tracked_player = null
		return
	if not active or not visible:
		_tracked_player.modulate = Color.WHITE
		return
	var half := maxf(shadow_width * 0.5, 1.0)
	var u := clampf(1.0 - absf(_tracked_player.global_position.x - global_position.x) / half, 0.0, 1.0)
	var t := u * u * (3.0 - 2.0 * u)
	_tracked_player.modulate = Color.WHITE.lerp(shadow_tint, t)


func _draw() -> void:
	var hw := opening_size.x * 0.5
	var h := opening_size.y
	var bw := minf(bevel_width, hw * 0.4)
	# Vão escuro interno (atrás do personagem)
	if arch_top:
		var arch_r := hw
		var rect_h := maxf(h - arch_r, 8.0)
		draw_rect(Rect2(-hw, -rect_h, opening_size.x, rect_h), recess_color)
		draw_circle(Vector2(0.0, -rect_h), arch_r, recess_color)
	else:
		draw_rect(Rect2(-hw, -h, opening_size.x, h), recess_color)
	# Chanfros internos (espessura da pedra nas laterais e teto do vão)
	var left_bevel := PackedVector2Array([
		Vector2(-hw, 0.0),
		Vector2(-hw + bw, -6.0),
		Vector2(-hw + bw, -h + bw),
		Vector2(-hw, -h),
	])
	var right_bevel := PackedVector2Array([
		Vector2(hw, 0.0),
		Vector2(hw - bw, -6.0),
		Vector2(hw - bw, -h + bw),
		Vector2(hw, -h),
	])
	var top_soffit := PackedVector2Array([
		Vector2(-hw, -h),
		Vector2(hw, -h),
		Vector2(hw - bw, -h + bw),
		Vector2(-hw + bw, -h + bw),
	])
	draw_colored_polygon(left_bevel, bevel_color)
	draw_colored_polygon(right_bevel, bevel_color)
	draw_colored_polygon(top_soffit, Color(bevel_color.r * 0.65, bevel_color.g * 0.65, bevel_color.b * 0.65, bevel_color.a))
	# Sombra suave projetada na soleira do chão
	draw_rect(Rect2(-hw - 6.0, -4.0, opening_size.x + 12.0, 7.0), Color(0.03, 0.03, 0.04, 0.55))
