extends Area2D
class_name HazardRespawn

## Ponto de volta fixo dos perigos (diretrizes HK, seção 8.1). Ponha a zona (CollisionShape2D) sobre o trecho
## perigoso e o Marker2D "Point" num chão bom ANTES do desafio: enquanto o player estiver na zona, um perigo
## o devolve ao Point (e não ao último chão seguro, que poderia ser um lugar ruim no meio do desafio).
## Saindo da zona, o ponto vale até ele firmar o pé em chão seguro de novo.
## Layer 0 / Mask 1 (só o corpo do player).

@onready var point: Marker2D = $Point

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).hazard.enter_fixed_zone(self, point.global_position)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		(body as Player).hazard.exit_fixed_zone(self)
