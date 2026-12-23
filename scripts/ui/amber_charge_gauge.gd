extends Control
class_name AmberChargeGauge

## Tubinho ao lado das Lascas de Âmbar na HUD: mostra a carga da próxima lasca gasta enchendo
## de baixo para cima conforme o jogador bate (recarga lutando, diretrizes HK seção 5).
## Some (transparente, sem mexer no layout) quando não há lasca gasta. Ao encher: brilho curto.
## Criado pela Hud em código.

const GLASS := Color(0.08, 0.07, 0.06, 0.75)
const RIM := Color(0.55, 0.48, 0.36, 0.9)
const AMBER := Color(1.0, 0.62, 0.22)
const AMBER_TOP := Color(1.0, 0.85, 0.5)

var ratio: float = 0.0
## 0..1: brilho do "encheu" (some sozinho).
var _flash: float = 0.0
var _flash_tween: Tween

func _init() -> void:
	custom_minimum_size = Vector2(6, 26)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## shown: há lasca gasta (o tubo aparece); value: 0..1 da carga.
func set_charge(value: float, shown: bool) -> void:
	ratio = clampf(value, 0.0, 1.0)
	modulate.a = 1.0 if shown else 0.0
	queue_redraw()

## Uma lasca voltou: o tubo cheio pisca claro e esvazia.
func flash() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_flash = 1.0
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash, 1.0, 0.0, 0.45)

func _set_flash(value: float) -> void:
	_flash = value
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, GLASS)
	var inner := r.grow(-1.0)
	var fill := maxf(ratio, _flash)
	if fill > 0.0:
		var h := inner.size.y * fill
		var body := Rect2(inner.position.x, inner.end.y - h, inner.size.x, h)
		draw_rect(body, AMBER.lerp(Color(1.6, 1.3, 0.8), _flash))
		draw_rect(Rect2(body.position, Vector2(body.size.x, minf(1.0, h))), AMBER_TOP)
	draw_rect(r, RIM, false, 1.0)
