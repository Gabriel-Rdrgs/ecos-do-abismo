extends Node2D
class_name AmbientMotes
## Partículas de ambiente (cinza caindo, fagulhas de eco subindo) em volta da câmera.
## As partículas filhas usam `local_coords = false`: nascem num retângulo do tamanho da tela
## em volta da câmera, mas depois ficam paradas no mundo. Assim, quando a câmera anda,
## elas passam pela tela como poeira de verdade (não grudam na tela).


func _ready() -> void:
	_start.call_deferred() # espera a câmera da sala existir


func _process(_delta: float) -> void:
	_follow()


func _start() -> void:
	_follow()
	# recomeça já com a tela cheia (o `preprocess` roda de novo onde a câmera está)
	for child: Node in get_children():
		if child is CPUParticles2D:
			(child as CPUParticles2D).restart()


func _follow() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		global_position = cam.get_screen_center_position()
