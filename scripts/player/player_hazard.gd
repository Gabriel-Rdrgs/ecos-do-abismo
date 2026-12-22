extends Node
class_name PlayerHazard

## Perigos que não matam (espinhos): tiram vida e devolvem o player ao último chão seguro.
## Nó "Hazard" do player, com SafeTimer e ReturnTimer.
## - Chão seguro: o player ficou `safe_delay` segundos seguidos no chão, com chão firme embaixo
##   dos DOIS lados do corpo (não grava a beirada nem o chão ao lado dos espinhos).
## - hit(dano): tira a vida (sem i-frames: espinho sempre pega), congela o player um instante
##   (`return_time`, ele some), leva para o chão seguro e liga os i-frames normais.

signal return_started
signal return_finished

## Tempo seguido no chão firme para gravar a posição como segura.
@export var safe_delay: float = 0.15
## Tempo congelado (e invisível) antes de reaparecer no chão seguro.
@export var return_time: float = 0.35
## Distância do centro até onde se procura chão dos dois lados (o corpo tem 20 px de largura).
@export var edge_margin: float = 10.0
## Folga mínima (px) entre o corpo e qualquer perigo para a posição contar como segura.
@export var hazard_margin: float = 40.0

var player: Player
var safe_position: Vector2
var is_returning: bool = false
## Zona HazardRespawn onde o player está: enquanto existir, ela manda no ponto de volta.
var _fixed_zone: Node = null

@onready var safe_timer: Timer = $SafeTimer
@onready var return_timer: Timer = $ReturnTimer

func setup(p_player: Player) -> void:
	player = p_player
	safe_position = player.global_position
	safe_timer.wait_time = safe_delay
	return_timer.wait_time = return_time
	safe_timer.timeout.connect(_on_safe_timer_timeout)
	return_timer.timeout.connect(_on_return_timer_timeout)

## Chamado pelo player a cada quadro de física, depois do move_and_slide.
func update() -> void:
	if is_returning:
		return
	if player.is_on_floor() and _floor_under_both_edges():
		if safe_timer.is_stopped():
			safe_timer.start()
	else:
		safe_timer.stop()

## Novo ponto seguro conhecido (renascer, chegar numa sala).
func reset(position: Vector2) -> void:
	safe_position = position
	_fixed_zone = null
	safe_timer.stop()
	return_timer.stop()
	is_returning = false

## Encostou num perigo. Devolve false se não contou (já voltando, morto, passando por porta).
func hit(damage: int) -> bool:
	if is_returning or player.is_dead or player.transition.is_active or player.rester.is_resting:
		return false
	safe_timer.stop() # o chão perto do perigo nunca vira "seguro"
	player.take_damage(damage)
	if player.is_dead:
		return true
	is_returning = true
	player.velocity = Vector2.ZERO
	return_timer.start()
	return_started.emit()
	return true

## Laje pendurada nunca vira chão seguro: a de uma corrente vira e some de baixo do player, e
## voltar para ela depois de cair no abismo seria cair de novo.
func _on_safe_timer_timeout() -> void:
	if is_instance_valid(_fixed_zone):
		return
	if player.is_on_floor() and not is_returning and not _near_hazard() and not _on_hanging_slab():
		safe_position = player.global_position

## HazardRespawn: o player entrou na zona; volta para `point` enquanto não achar chão seguro fora dela.
func enter_fixed_zone(zone: Node, point: Vector2) -> void:
	_fixed_zone = zone
	if not is_returning:
		safe_position = point

func exit_fixed_zone(zone: Node) -> void:
	if _fixed_zone == zone:
		_fixed_zone = null

func _on_hanging_slab() -> bool:
	var hit := player.get_last_slide_collision()
	return hit != null and hit.get_collider() is Node and (hit.get_collider() as Node).is_in_group(&"hanging_slab_body")

## Algum perigo (grupo "hazard", com danger_rect()) a menos de hazard_margin do corpo?
func _near_hazard() -> bool:
	var body := Rect2(player.global_position - Vector2(10, 28), Vector2(20, 56)).grow(hazard_margin)
	for node in get_tree().get_nodes_in_group(&"hazard"):
		if node.has_method(&"danger_rect") and body.intersects(node.danger_rect()):
			return true
	return false

func _on_return_timer_timeout() -> void:
	player.global_position = safe_position
	player.last_grounded_position = safe_position
	player.velocity = Vector2.ZERO
	is_returning = false
	player.defense.start_invulnerability()
	return_finished.emit()

func _floor_under_both_edges() -> bool:
	var space := player.get_world_2d().direct_space_state
	for side in [-1.0, 1.0]:
		var from := player.global_position + Vector2(side * edge_margin, 20.0)
		var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 16.0), 16)
		if space.intersect_ray(query).is_empty():
			return false
	return true
