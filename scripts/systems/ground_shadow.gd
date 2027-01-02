extends Node2D
class_name GroundShadow

## Sombra suave projetada no chão (estilo 2.5D / Ori):
## - Usa RayCast2D (Layer 5 / mask 16 = Terrain) para ficar SEMPRE colada na superfície do piso abaixo.
## - Quando o personagem pula, a sombra permanece no chão, encolhe e suaviza com a altura.
## - Usa textura pintada suave (`vfx_nevoa_rastro.png`) e `LIGHT_MODE_UNSHADED` (zero cintilação).

const TEX_SHADOW: Texture2D = preload("res://assets/vfx/vfx_nevoa_rastro.png")

@export var shadow_width: float = 46.0
@export var shadow_height: float = 11.0
@export var base_alpha: float = 0.48
@export var max_height: float = 170.0
@export var foot_offset_y: float = 0.0
## Leve inclinação lateral simulando luz vinda de cima à esquerda (padrão da art_bible).
@export var light_skew_x: float = 5.0

var _sprite: Sprite2D
var _ray: RayCast2D

static func attach(host: Node2D, width: float = 46.0, height: float = 11.0, foot_y: float = 0.0, alpha: float = 0.48) -> GroundShadow:
	if host == null or host.get_node_or_null("GroundShadow") != null:
		return null
	var gs := GroundShadow.new()
	gs.name = "GroundShadow"
	gs.shadow_width = width
	gs.shadow_height = height
	gs.foot_offset_y = foot_y
	gs.base_alpha = alpha
	host.add_child.call_deferred(gs)
	return gs

func _ready() -> void:
	z_index = 0
	light_mask = 0
	var p := get_parent()
	if p != null:
		p.move_child.call_deferred(self, 0)

	_ray = RayCast2D.new()
	_ray.position = Vector2(0.0, foot_offset_y - 10.0)
	_ray.target_position = Vector2(0.0, max_height + 24.0)
	_ray.collision_mask = 16 # Layer 5 ("World") — chão sólido e plataformas
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.enabled = true
	add_child(_ray)

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_SHADOW
	_sprite.light_mask = 0
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_sprite.material = unshaded
	_sprite.modulate = Color(0.02, 0.03, 0.05, base_alpha)
	add_child(_sprite)
	_update_shadow()

func _physics_process(_delta: float) -> void:
	_update_shadow()

func _update_shadow() -> void:
	if _sprite == null or _ray == null:
		return
	var host := get_parent() as Node2D
	if host == null or not host.visible:
		_sprite.visible = false
		return
	# Mantém a sombra sem espelhar/girar junto com flip/rotação do host
	global_rotation = 0.0
	if _ray.is_colliding():
		var hit := _ray.get_collision_point()
		var dist := maxf(hit.y - (host.global_position.y + foot_offset_y), 0.0)
		if host is CharacterBody2D and (host as CharacterBody2D).is_on_floor():
			dist = 0.0
		var t := clampf(1.0 - dist / max_height, 0.0, 1.0)
		if t <= 0.02:
			_sprite.visible = false
			return
		_sprite.visible = true
		_sprite.global_position = Vector2(host.global_position.x + light_skew_x * (0.5 + 0.5 * (1.0 - t)), hit.y + 1.5)
		var tex_sz := TEX_SHADOW.get_size()
		var scale_factor := 0.55 + 0.45 * t
		_sprite.scale = Vector2(
			(shadow_width * scale_factor) / maxf(tex_sz.x, 1.0),
			(shadow_height * scale_factor) / maxf(tex_sz.y, 1.0)
		)
		_sprite.modulate.a = clampf(base_alpha * 1.35, 0.0, 0.82) * t * t
	else:
		_sprite.visible = false
