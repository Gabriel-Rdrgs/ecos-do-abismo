extends StaticBody2D
class_name BossGate

## Bloqueio de pedra na saída da arena (Layer 5 / Mask 0, como o cenário).
## Some quando o chefe (`boss`) morre. A porta aberta e o chefe derrotado vão para o
## save como itens "coletados": ao voltar à arena, nenhum dos dois aparece.

@export var boss: EnemyBase

func _ready() -> void:
	if boss != null:
		boss.died.connect(_on_boss_died)

func _on_boss_died() -> void:
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(boss, player)
		GameManager.register_collected(self, player)
	queue_free()
