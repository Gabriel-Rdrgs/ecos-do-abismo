extends Node2D
class_name DoorDepth

## Profundidade lateral 2,5D para portas, portões e passagens (sem mudar mecânica).
## A origem fica na base central do vão (sobre o chão).
## Ideia 3D lateral (`near_side` = +1 direita na frente / -1 esquerda na frente):
## - Atrás do player (z_index = -2): vão escuro interno com espessura lateral em perspectiva 3/4
##   (parede interna mais visível do lado distante `-near_side`), sombra na soleira e o batente
##   DISTANTE (`back_texture`), por onde o personagem passa PELA FRENTE.
## - Na frente do player (z_index = 2, z_as_relative = false): somente o batente PRÓXIMO
##   (`front_texture` / `front_region`), por onde o personagem passa POR TRÁS.
## - Na passagem (`PassageArea`, layer 0 / mask 1): escurece suavemente `player.modulate` (sem mexer em
##   `sprite.self_modulate`, preservando piscadas de dano/parry) enquanto cruza o vão sombreado.
## Reutilizável em qualquer área (Vila, Santuário, Ruínas).

@export var opening_size: Vector2 = Vector2(92.0, 118.0)
## Altura nominal (px) usada pelo verificador estrutural quando o nó se chama "Sustentacao...".
@export var height: float = 128.0
## Qual lado da moldura fica na frente do player: +1 = batente direito na frente (esquerdo atrás);
## -1 = batente esquerdo na frente (direito atrás).
@export_enum("Esquerda na frente:-1", "Direita na frente:1") var near_side: int = 1
@export var arch_top: bool = false
@export var recess_color: Color = Color(0.04, 0.04, 0.05, 0.90)
@export var bevel_color: Color = Color(0.16, 0.15, 0.16, 0.92)
@export var bevel_width: float = 20.0
## Textura completa ou parte distante (atrás do player, z_index = -2).
@export var back_texture: Texture2D
@export var back_height: float = 128.0
@export var back_tint: Color = Color(0.84, 0.84, 0.88, 1.0)
@export var back_offset: Vector2 = Vector2.ZERO
## Batente próximo (na frente do player, z_index = 2). Use `front_region` para recortar só o pilar da frente.
@export var front_texture: Texture2D
@export var front_height: float = 128.0
@export var front_region: Rect2 = Rect2()
@export var front_tint: Color = Color.WHITE
@export var front_offset: Vector2 = Vector2.ZERO
## Quando não há `front_texture` própria (ex.: poterna ou arco de saída), desenha um batente de pedra
## em código na frente do player (z_index = 2) no lado `near_side`.
@export var procedural_front_jamb: bool = false
@export var jamb_width: float = 20.0
@export var jamb_color: Color = Color(0.24, 0.23, 0.23, 1.0)
@export var shadow_tint: Color = Color(0.42, 0.41, 0.46, 1.0)
@export var shadow_width: float = 128.0
@export var active: bool = true

var _back_sprite: Sprite2D = null
var _front_sprite: Sprite2D = null
var _front_jamb: Node2D = null
var _area: Area2D = null
var _tracked_player: Player = null


func _ready() -> void:
	_build_back()
	_build_front()
	_build_area()
	queue_redraw()


func _build_back() -> void:
	if back_texture == null:
		return
	_back_sprite = Sprite2D.new()
	_back_sprite.name = "MolduraAtras"
	_back_sprite.texture = back_texture
	_back_sprite.modulate = back_tint
	var src_h := float(back_texture.get_height())
	var s := back_height / maxf(src_h, 1.0)
	_back_sprite.scale = Vector2(s, s)
	_back_sprite.offset = Vector2(0.0, -src_h * 0.5)
	_back_sprite.position = back_offset
	add_child(_back_sprite)


func _build_front() -> void:
	if front_texture != null:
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
	elif procedural_front_jamb:
		_front_jamb = Node2D.new()
		_front_jamb.name = "BatenteFrentePedra"
		_front_jamb.z_index = 2
		_front_jamb.z_as_relative = false
		_front_jamb.draw.connect(_draw_front_jamb)
		add_child(_front_jamb)
		_front_jamb.queue_redraw()


func _draw_front_jamb() -> void:
	var hw := opening_size.x * 0.5
	var h := opening_size.y
	var x0 := hw if near_side > 0 else -hw - jamb_width
	var outline := Color(jamb_color.r * 0.42, jamb_color.g * 0.42, jamb_color.b * 0.44, jamb_color.a)
	var hi := Color(minf(jamb_color.r * 1.28, 1.0), minf(jamb_color.g * 1.26, 1.0), minf(jamb_color.b * 1.22, 1.0), jamb_color.a)
	_front_jamb.draw_rect(Rect2(x0, -h, jamb_width, h), jamb_color)
	# Fio de luz na borda interna do batente (lado que olha para o vão)
	var inner_x := x0 if near_side > 0 else x0 + jamb_width - 2.0
	_front_jamb.draw_rect(Rect2(inner_x, -h, 2.0, h), hi)
	# Juntas horizontais de blocos de pedra
	var y := -24.0
	while y > -h + 8.0:
		_front_jamb.draw_line(Vector2(x0 + 1.0, y), Vector2(x0 + jamb_width - 1.0, y), outline, 1.5)
		y -= 24.0
	_front_jamb.draw_rect(Rect2(x0, -h, jamb_width, h), outline, false, 2.0)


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
	# Pico de sombra ligeiramente deslocado para o lado do batente próximo (onde o player entra na sombra).
	var focus_x := global_position.x + float(near_side) * 10.0
	var half := maxf(shadow_width * 0.5, 1.0)
	var u := clampf(1.0 - absf(_tracked_player.global_position.x - focus_x) / half, 0.0, 1.0)
	var t := u * u * (3.0 - 2.0 * u)
	_tracked_player.modulate = Color.WHITE.lerp(shadow_tint, t)


func _draw() -> void:
	var hw := opening_size.x * 0.5
	var h := opening_size.y
	# Perspectiva lateral 3/4: a espessura interna da parede aparece larga no batente distante (-near_side)
	# e recolhida atrás do batente próximo (+near_side).
	var far_bw := minf(bevel_width, hw * 0.55)
	var near_bw := minf(bevel_width * 0.25, hw * 0.15)
	var left_bw := far_bw if near_side > 0 else near_bw
	var right_bw := near_bw if near_side > 0 else far_bw
	# Vão escuro interno (atrás do personagem) — polígono único sem sobreposição de alfa
	var arch_r := hw
	var rect_h := maxf(h - arch_r, 8.0) if arch_top else h
	if arch_top:
		var poly := PackedVector2Array()
		poly.append(Vector2(-hw, 0.0))
		poly.append(Vector2(-hw, -rect_h))
		var segs := 16
		for i in range(1, segs):
			var ang := PI + PI * float(i) / float(segs)
			poly.append(Vector2(cos(ang) * arch_r, -rect_h + sin(ang) * arch_r))
		poly.append(Vector2(hw, -rect_h))
		poly.append(Vector2(hw, 0.0))
		draw_colored_polygon(poly, recess_color)
	else:
		draw_rect(Rect2(-hw, -h, opening_size.x, h), recess_color)
	# Chanfro lateral da parede interna (dá a espessura 3D da passagem)
	var bevel_top := -rect_h if arch_top else -h
	var bevel_inner_top := bevel_top + (0.0 if arch_top else 10.0)
	var left_bevel := PackedVector2Array([
		Vector2(-hw, 0.0),
		Vector2(-hw + left_bw, -7.0),
		Vector2(-hw + left_bw, bevel_inner_top),
		Vector2(-hw, bevel_top),
	])
	var right_bevel := PackedVector2Array([
		Vector2(hw, 0.0),
		Vector2(hw - right_bw, -7.0),
		Vector2(hw - right_bw, bevel_inner_top),
		Vector2(hw, bevel_top),
	])
	var far_col := bevel_color
	var near_col := Color(bevel_color.r * 0.6, bevel_color.g * 0.6, bevel_color.b * 0.6, bevel_color.a)
	draw_colored_polygon(left_bevel, far_col if near_side > 0 else near_col)
	draw_colored_polygon(right_bevel, near_col if near_side > 0 else far_col)
	if not arch_top:
		var top_soffit := PackedVector2Array([
			Vector2(-hw, -h),
			Vector2(hw, -h),
			Vector2(hw - right_bw, -h + 10.0),
			Vector2(-hw + left_bw, -h + 10.0),
		])
		draw_colored_polygon(top_soffit, Color(bevel_color.r * 0.55, bevel_color.g * 0.55, bevel_color.b * 0.55, bevel_color.a))
	# Sombra suave projetada na soleira do chão
	draw_rect(Rect2(-hw - 6.0, -4.0, opening_size.x + 12.0, 7.0), Color(0.03, 0.03, 0.04, 0.55))
