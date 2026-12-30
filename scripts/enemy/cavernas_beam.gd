extends Node2D
class_name CavernasBeam

## Feixe de luz dos cristais (Prisma Vigia; o Cristal Vivo usa o mesmo). Laranja = não aparável.
## - show_aim(origem, direção): só a linha fina da mira (até a parede).
## - fire(origem, direção, dano): o feixe grosso; acerta a HurtBox do player (Layer 4) se ela estiver
##   no caminho antes da parede/pilar (Layer 16) e some em `fade_time` s.
## `bounces` > 0: o caminho quica nas paredes (fase 2 do Cristal Vivo).
## Desenha em coordenadas globais (top_level), então pode ficar filho de quem atira.

const AIM_COLOR := Color(1.0, 0.62, 0.25, 0.55)
const BEAM_COLOR := Color(1.0, 0.58, 0.18)
const CORE_COLOR := Color(1.0, 0.93, 0.78)
## Até onde a luz vai sem parede (px).
@export var max_length: float = 1600.0
@export var bounces: int = 0
@export var fade_time: float = 0.3
@export var width: float = 10.0

## O feixe acertou o player (testes e som).
signal hit_player

var path: PackedVector2Array = PackedVector2Array()
var _hit_pillars: Array[Node] = []
var _aiming: bool = false
var _alpha: float = 0.0
var _tween: Tween

func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO
	z_index = 5

## Calcula o caminho da luz: de `origin` na direção `dir`, parando (ou quicando) em parede/pilar.
func trace(origin: Vector2, dir: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array([origin])
	_hit_pillars.clear()
	var space := get_world_2d().direct_space_state
	var from := origin
	var d := dir.normalized()
	for i in bounces + 1:
		var query := PhysicsRayQueryParameters2D.create(from, from + d * max_length, 16)
		var res := space.intersect_ray(query)
		if res.is_empty():
			pts.append(from + d * max_length)
			break
		var col: Object = res.get("collider")
		if col is Node and col.has_method("hit_by_beam") and not _hit_pillars.has(col):
			_hit_pillars.append(col)
		var p: Vector2 = res.position
		pts.append(p)
		var n: Vector2 = res.normal
		d = d.bounce(n).normalized()
		from = p + n * 2.0
	return pts

func show_aim(origin: Vector2, dir: Vector2) -> void:
	_kill_tween()
	_aiming = true
	_alpha = 1.0
	path = trace(origin, dir)
	queue_redraw()

func hide_aim() -> void:
	_aiming = false
	_alpha = 0.0
	queue_redraw()

## Dispara: o player no caminho leva `damage` (passa pelos i-frames dele, mas não pelo parry).
func fire(origin: Vector2, dir: Vector2, damage: int) -> bool:
	_kill_tween()
	_aiming = false
	path = trace(origin, dir)
	var hit := _hurt_player_on_path(damage)
	for pillar: Node in _hit_pillars:
		if is_instance_valid(pillar):
			pillar.call("hit_by_beam")
	_alpha = 1.0
	queue_redraw()
	_tween = create_tween()
	_tween.tween_method(_set_alpha, 1.0, 0.0, fade_time)
	return hit

func _hurt_player_on_path(damage: int) -> bool:
	var space := get_world_2d().direct_space_state
	for i in path.size() - 1:
		var query := PhysicsRayQueryParameters2D.create(path[i], path[i + 1], 4)
		query.collide_with_areas = true
		query.collide_with_bodies = false
		var res := space.intersect_ray(query)
		if res.is_empty():
			# o raio fino pode passar raspando: confere a largura do feixe com um retângulo
			res = _wide_check(space, path[i], path[i + 1])
		var box := res.get("collider") as HurtBox if not res.is_empty() else null
		if box != null:
			box.take_damage(CombatCalculator.calculate_enemy_damage(damage), path[i])
			hit_player.emit()
			return true
	return false

func _wide_check(space: PhysicsDirectSpaceState2D, a: Vector2, b: Vector2) -> Dictionary:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(a.distance_to(b), width)
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = shape
	q.transform = Transform2D((b - a).angle(), (a + b) / 2.0)
	q.collision_mask = 4
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var hits := space.intersect_shape(q, 1)
	return {} if hits.is_empty() else hits[0]

func _set_alpha(a: float) -> void:
	_alpha = a
	queue_redraw()

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()

func _draw() -> void:
	if _alpha <= 0.0 or path.size() < 2:
		return
	if _aiming:
		draw_polyline(path, AIM_COLOR, 1.5)
		return
	draw_polyline(path, Color(BEAM_COLOR, 0.45 * _alpha), width * 2.0)
	draw_polyline(path, Color(BEAM_COLOR, _alpha), width)
	draw_polyline(path, Color(CORE_COLOR, _alpha), width * 0.35)
