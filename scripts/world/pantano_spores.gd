extends CPUParticles2D
class_name PantanoSpores

## Esporos no ar do Pântano: flutuam devagar no calmo e, quando o brejo INSPIRA (PantanoBreath), correm todos para
## o oeste, para o Rei. É o aviso visual da névoa (o som de inspirar é o outro). Com o Rei morto, caem como neve.
## O gerador põe um por sala, cobrindo a sala inteira (`area`, em px do mundo).

const CALM_WIND := Vector2(-6.0, 2.0)
const INHALE_WIND := Vector2(-260.0, -8.0)
const SNOW_WIND := Vector2(0.0, 22.0)

@export var area: Rect2 = Rect2(0, 0, 1024, 512)

var _tween: Tween

func _ready() -> void:
	position = area.get_center()
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = area.size / 2.0
	amount = clampi(int(area.size.x * area.size.y / 9000.0), 24, 260)
	lifetime = 7.0
	preprocess = 7.0
	direction = Vector2.ZERO
	spread = 180.0
	initial_velocity_min = 2.0
	initial_velocity_max = 8.0
	scale_amount_min = 1.2
	scale_amount_max = 2.6
	color = Color(0.86, 0.85, 0.52, 0.55)
	gravity = CALM_WIND
	z_index = 2
	_connect_breath.call_deferred()

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	if breath.stopped:
		_fall_quiet()
		return
	breath.phase_changed.connect(_on_phase_changed)
	if breath.phase == PantanoBreath.Phase.INHALE:
		gravity = INHALE_WIND

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	var breath := PantanoBreath.of(self)
	var target := CALM_WIND
	if breath != null and breath.stopped:
		_fall_quiet()
		target = gravity
	elif phase == PantanoBreath.Phase.INHALE:
		target = INHALE_WIND
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "gravity", target, 0.4 if phase == PantanoBreath.Phase.INHALE else 1.2)

## Depois do Rei os esporos caem. Na Margem e no Charco caem mais devagar: o começo da área ficou quieto.
func _fall_quiet() -> void:
	var scene := get_tree().current_scene
	var file := scene.scene_file_path if scene != null else ""
	var slow := file.contains("margem") or file.contains("charco")
	gravity = Vector2(0.0, 10.0) if slow else SNOW_WIND
	amount = maxi(amount / (5 if slow else 3), 6)
	color = Color(0.78, 0.8, 0.74, 0.22 if slow else 0.28)
