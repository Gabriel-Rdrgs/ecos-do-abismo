extends Area2D
class_name RoomExit

## Saída de uma sala (porta, borda da tela). Quando o player entra na área, ele
## continua andando sozinho para o lado da saída enquanto o GameManager escurece a
## tela, carrega target_scene e põe o player na RoomEntry de nome target_entry.
## Coloque a área logo ALÉM do limite da câmera (a borda dela encostada no limite), com um
## corredor de chão por trás: o player encosta na borda da tela, sai andando sozinho e só
## então a tela escurece. Quem está entrando andando por ela (chegando na sala) é ignorado.
## Layer 0 / Mask 1 (só enxerga o player).
## Mude o tamanho pela forma (CollisionShape2D); ela é local a cada instância.

@export_file("*.tscn") var target_scene: String = ""
@export var target_entry: StringName = &""
## Porta: o player sai andando para o lado da saída. Desligue numa QUEDA (saída no fundo de um
## buraco): ele só continua caindo enquanto a tela escurece.
@export var walk_out: bool = true
## Subida (saída no alto de um poço): ao passar, o player ganha este impulso para cima (px/s) e some
## pelo poço enquanto a tela escurece. Use com walk_out desligado. 0 = nada.
@export var push_up: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null or player.is_dead or player.transition.is_active:
		return
	if target_scene.is_empty():
		push_warning("[RoomExit] %s sem target_scene." % name)
		return
	# anda para o lado em que a saída está (porta à direita: continua para a direita)
	var direction := 1 if global_position.x >= player.global_position.x else -1
	if not walk_out:
		direction = 0
	if push_up > 0.0:
		player.velocity.y = minf(player.velocity.y, -push_up)
	GameManager.change_room(target_scene, target_entry, direction)
