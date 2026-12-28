extends Node

## No Pátio, o veio do alto aparece da porta. Quem entra por baixo guarda a nota do mapa.

const FLAG := "pantano_viu_veio_patio"

func _ready() -> void:
	_glow()
	_watch.call_deferred()

func _glow() -> void:
	var vein := get_parent().get_node_or_null("Items/VeioDeAmbar1") as Node2D
	if vein == null:
		return
	var glow := PointLight2D.new()
	glow.name = "BrilhoDoVeio"
	glow.color = Color(0.92, 0.74, 0.38)
	glow.energy = 0.55
	glow.texture_scale = 1.6
	var img := GradientTexture2D.new()
	img.width = 64
	img.height = 64
	img.fill = GradientTexture2D.FILL_RADIAL
	img.fill_from = Vector2(0.5, 0.5)
	img.fill_to = Vector2(0.5, 0.0)
	glow.texture = img
	vein.add_child(glow)

func _watch() -> void:
	var player := GameManager.current_player()
	var vein := get_parent().get_node_or_null("Items/VeioDeAmbar1") as Node2D
	if player == null or vein == null:
		return
	# quem entra pela porta de baixo vê o veio no alto
	if player.global_position.y > vein.global_position.y + 160.0:
		GameManager.set_flag(FLAG)
