extends Node2D
class_name EnemyRespawner

## Coloque os inimigos da fase como filhos deste nó. Ele guarda a cena e a posição
## inicial de cada um e, quando o player descansa num checkpoint (GameManager.player_rested)
## ou renasce depois de morrer (GameManager.player_respawned), recria todos do zero: os mortos voltam e os feridos voltam com vida cheia.

var _records: Array[Dictionary] = []

func _ready() -> void:
	for child in get_children():
		if child.scene_file_path.is_empty():
			push_warning("[EnemyRespawner] %s não é uma cena instanciada; não vai renascer." % child.name)
			continue
		_records.append({
			"scene": load(child.scene_file_path) as PackedScene,
			"name": child.name,
			"position": (child as Node2D).position,
			"node": child,
		})
	GameManager.player_rested.connect(_on_player_event)
	GameManager.player_respawned.connect(_on_player_event)

func respawn_all() -> void:
	for record in _records:
		# Inimigo morto já é apagado pelo DeathTimer. Checamos ANTES de guardar numa variável
		# tipada: no Godot 4, atribuir um objeto já apagado a "var x: Node" dá erro.
		if is_instance_valid(record["node"]):
			var old: Node = record["node"]
			old.name = "%s_removido" % old.name # libera o nome para o novo
			old.queue_free()
		var enemy := (record["scene"] as PackedScene).instantiate() as Node2D
		enemy.name = record["name"]
		enemy.position = record["position"]
		add_child(enemy)
		record["node"] = enemy

func _on_player_event(_player: Player) -> void:
	respawn_all()
