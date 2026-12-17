extends Node
class_name BellRing

## Faz o PAI (um sino de decoração) tocar quando é acertado pela espada ou por magia (ideia do dev, 17/12).
## Cria no pai uma HurtBox (Layer 8, como a parede rachada) do tamanho do desenho; no grupo
## `pogo_obstacle`, o golpe para baixo quica nele (e não conta como inimigo: não cura nem dá Eco).
## - "pendurado": o pai gira em volta da própria origem (o ponto preso no teto) e vai parando, como um pêndulo.
## - "chao": o pai treme de leve, sem sair do lugar.
## O som (AudioManager) sai do lugar do sino. Só visual e som: não dá nada ao jogador.

signal rang

const GROUP: StringName = &"bell"

## "pendurado" ou "chao".
@export var kind: String = "pendurado"
## Som do AudioManager.
@export var sound: StringName = &"sineta"
## Pendurado: quanto gira no 1º balanço (radianos). Chão: quanto treme (px).
@export var strength: float = 0.35
## Tempo do 1º balanço (s); os outros vão ficando menores e iguais em tempo.
@export var swing_time: float = 0.45
## Retângulo da HurtBox no espaço do pai. Vazio = o retângulo do sprite (Sprite2D.get_rect()).
@export var hit_rect: Rect2 = Rect2()

var _parent: Node2D
var _tween: Tween
var _rest_position := Vector2.ZERO
var _hurt_box: HurtBox

func _ready() -> void:
	_parent = get_parent() as Node2D
	_rest_position = _parent.position
	var rect := hit_rect
	if rect.size == Vector2.ZERO and _parent is Sprite2D:
		rect = (_parent as Sprite2D).get_rect()
	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.monitoring = false
	_hurt_box.add_to_group(&"pogo_obstacle")
	_hurt_box.add_to_group(GROUP)
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	_hurt_box.add_child(shape)
	_parent.add_child.call_deferred(_hurt_box)
	_hurt_box.hurt.connect(_on_hurt)

## Toca o sino como se tivesse levado um golpe vindo de `from` (posição global; INF = de lado nenhum).
func ring(from: Vector2 = Vector2.INF) -> void:
	_on_hurt(0, from)

func is_moving() -> bool:
	return _tween != null and _tween.is_running()

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	var dir := 1.0
	if source_position != Vector2.INF:
		dir = 1.0 if source_position.x < _parent.global_position.x else -1.0 # golpe da esquerda empurra para a direita
	AudioManager.play(sound, _parent.global_position)
	if _tween != null:
		_tween.kill()
	_tween = _parent.create_tween()
	if kind == "pendurado":
		# o golpe empurra a parte de baixo: girar para "dir" leva o sino para o lado oposto ao golpe
		var amp := strength
		var t := swing_time
		for i in 6:
			var side := dir if i % 2 == 0 else -dir
			_tween.tween_property(_parent, "rotation", -side * amp, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			amp *= 0.6
			t = swing_time * 0.9
		_tween.tween_property(_parent, "rotation", 0.0, swing_time * 0.6).set_trans(Tween.TRANS_SINE)
	else:
		var amp := strength
		for i in 8:
			var side := dir if i % 2 == 0 else -dir
			_tween.tween_property(_parent, "position", _rest_position + Vector2(side * amp, 0), 0.035)
			amp *= 0.75
		_tween.tween_property(_parent, "position", _rest_position, 0.04)
	rang.emit()
