extends Node2D
class_name BuffAura

## Brilho dos efeitos temporários (PlayerBuffs), filho do player. Só visual: escuta os sinais.
## - cura (Luz Reconfortante): faíscas âmbar subindo do corpo;
## - lâmina encantada: faíscas da cor do tipo (sagrado branco-dourado, mágico teal) na mão da espada.
## Provisório em partículas; arte própria depois, se precisar.

const REGEN_COLOR := Color(1.0, 0.78, 0.42)
const ENCHANT_COLORS := {
	Damage.Type.SACRED: Color(1.0, 0.93, 0.68),
	Damage.Type.MAGIC: Color(0.45, 0.95, 0.88),
	Damage.Type.PHYSICAL: Color(0.9, 0.9, 0.9),
}
## Onde fica a mão da espada (olhando para a direita).
const HAND := Vector2(12, -2)

var regen_fx: CPUParticles2D
var enchant_fx: CPUParticles2D
var _player: Player

func setup(buffs: PlayerBuffs) -> void:
	_player = buffs.player
	z_index = 1
	regen_fx = _particles(18, Vector2(10, 24), REGEN_COLOR, Vector2(0, -40))
	enchant_fx = _particles(14, Vector2(6, 10), ENCHANT_COLORS[Damage.Type.SACRED], Vector2(0, -18))
	buffs.regen_changed.connect(func(active: bool) -> void: regen_fx.emitting = active)
	buffs.enchant_changed.connect(_on_enchant_changed)
	_player.facing_changed.connect(_on_facing)
	_on_facing(_player.facing_direction)
	regen_fx.emitting = buffs.is_regenerating()
	_on_enchant_changed(buffs.enchant_type())

func _particles(amount: int, box: Vector2, color: Color, gravity: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = 0.9
	p.emitting = false
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = box
	p.direction = Vector2.UP
	p.spread = 25.0
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 22.0
	p.gravity = gravity
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.95))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = fade
	p.color = color
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = glow
	add_child(p)
	return p

func _on_enchant_changed(damage_type: int) -> void:
	enchant_fx.emitting = damage_type >= 0
	if damage_type >= 0:
		enchant_fx.color = ENCHANT_COLORS.get(damage_type, Color.WHITE)

func _on_facing(direction: int) -> void:
	enchant_fx.position = Vector2(HAND.x * direction, HAND.y)
