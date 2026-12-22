extends Area2D
class_name EcoProjectile

## Dardo de Eco — GDD 6.3: "Dano base: 35 + INT * 0.7. Projétil rápido, alcance curto."
## O alcance é limitado (`max_range`): no fim, o projétil se desfaz (faísca), para a magia não
## servir para acertar de longe, sem risco, o que nem está na tela.
## Acerta HurtBoxes (Layer 8) e some ao tocar o cenário (Layer 16).
## Sem `pierce` acerta no máximo um alvo. Com `pierce` (Lança Cristalina) atravessa:
## acerta cada alvo uma vez e só some no cenário ou no fim do alcance.
## Os números de cada magia ficam nos exports da cena (eco_projectile.tscn, lanca_cristalina.tscn).
## Leque de Eco: o caster põe `angle` (graus, para cima negativo) e o dardo voa inclinado.
## Dardo Errante: `homing` > 0 vira na direção do inimigo vivo mais perto à frente (até `seek_radius`).

const IMPACT_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var speed: float = 500.0
## Distância máxima, em px (280 = ~9 tiles; a tela tem 768 px de largura).
@export var max_range: float = 280.0
@export var base_damage: int = 35
@export var intelligence_scaling: float = 0.7
@export var faith_scaling: float = 0.0
@export var pierce: bool = false
## Tipo do dano (Damage.Type). Magias de INT: mágico; um projétil de rito (FÉ) usaria sagrado.
@export var damage_type: Damage.Type = Damage.Type.MAGIC
## Quanto vira por segundo atrás do alvo (graus/s). 0 = voa reto.
@export var homing: float = 0.0
## Até que distância procura alvo (px).
@export var seek_radius: float = 260.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var lifetime_timer: Timer = $LifetimeTimer

var direction: int = 1
## Inclinação ao sair, em graus (o leque usa -12, 0, 12). Negativo = para cima.
var angle: float = 0.0
var caster_stats: PlayerStats
## Relíquias do conjurador (Coração de Eco): multiplica o dano.
var damage_multiplier: float = 1.0
## Saiu dano numa HurtBox (o PlayerMagic escuta: magia enche a lasca de âmbar pela metade).
signal damage_dealt(amount: int, target: Area2D)
## Direção do voo (calculada no _ready a partir de direction e angle; o homing gira ela).
var heading: Vector2 = Vector2.RIGHT

var _has_hit: bool = false
## Alvos já acertados (só importa com pierce).
var _hit_targets: Array[Area2D] = []

## Dano deste projétil com os atributos e as relíquias de quem conjurou.
func spell_damage() -> int:
	var damage := CombatCalculator.calculate_spell_damage(caster_stats, base_damage, intelligence_scaling, faith_scaling)
	return maxi(roundi(damage * damage_multiplier), 1)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	lifetime_timer.timeout.connect(_impact) # fim do alcance: se desfaz

	if caster_stats == null:
		push_warning("[EcoProjectile] caster_stats não foi atribuído — dano usará apenas base_damage, sem scaling de INT/FTH.")

	heading = Vector2(direction, 0).rotated(deg_to_rad(angle) * direction)
	sprite.flip_h = direction < 0
	_aim_sprite()

	lifetime_timer.start(max_range / speed)

func _physics_process(delta: float) -> void:
	if homing > 0.0:
		var target := _find_target()
		if target != null:
			var want := (target.global_position - global_position).normalized()
			var turn := clampf(heading.angle_to(want), -deg_to_rad(homing) * delta, deg_to_rad(homing) * delta)
			heading = heading.rotated(turn)
			_aim_sprite()
	position += heading * speed * delta

## Inclina o desenho junto com o voo (o desenho aponta para a direita; virado, o flip_h cuida).
func _aim_sprite() -> void:
	sprite.rotation = heading.angle() if direction > 0 else heading.angle() - PI

## O inimigo vivo mais perto, à frente do dardo e dentro do raio (a HurtBox dele).
func _find_target() -> Area2D:
	var best: Area2D = null
	var best_dist := seek_radius
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		if enemy == null or enemy.is_dead or _hit_targets.has(enemy.hurt_box):
			continue
		var to := enemy.hurt_box.global_position - global_position
		var dist := to.length()
		if dist < best_dist and heading.dot(to) > 0.0:
			best = enemy.hurt_box
			best_dist = dist
	return best

## Só o cenário chega aqui (a mask não inclui o player nem corpos de inimigos).
func _on_body_entered(_body: Node2D) -> void:
	_impact()

func _on_area_entered(area: Area2D) -> void:
	if _has_hit or not area is HurtBox or _hit_targets.has(area):
		return
	_hit_targets.append(area)

	var final_damage := spell_damage()
	(area as HurtBox).take_damage(final_damage, global_position, 0.0, false, damage_type)
	damage_dealt.emit(final_damage, area)
	if pierce:
		_spawn_impact_vfx() # atravessa: só a faísca
	else:
		_impact()

## Some com a explosão de eco (acertou um alvo, o cenário ou chegou ao fim do alcance).
func _impact() -> void:
	if _has_hit:
		return
	_has_hit = true
	_spawn_impact_vfx()
	queue_free()

func _spawn_impact_vfx() -> void:
	AudioManager.play(&"spell_impact", global_position)
	var vfx := IMPACT_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
