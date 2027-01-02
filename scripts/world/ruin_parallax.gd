extends Node2D
class_name RuinParallax
## Raiz das cenas de ambientação das salas (`ruin_backdrop.tscn` atrás do mundo e
## `ruin_foreground.tscn` na frente). Cada camada é um `Parallax2D`:
## - `scroll_scale` diz quanto ela acompanha a câmera (0 = presa na tela, 1 = anda com o mundo,
##   maior que 1 = passa mais rápido, parece estar perto da tela);
## - `repeat_size.x` repete a camada na horizontal (a imagem precisa emendar sem costura).
##
## O conteúdo de cada camada é desenhado em "coordenadas da tela da câmera": (0, 0) é o canto
## de cima à esquerda do que se vê e (768, 432) o de baixo à direita (tela 1152×648 com zoom 1.5),
## quando a câmera está no centro da sala. Este script calcula o `scroll_offset` de cada camada
## para isso valer em qualquer sala, alta ou baixa, larga ou estreita.

## Câmera da sala. Vazio: usa o irmão "GameCamera".
@export var camera_path: NodePath
## Quanto de névoa nesta sala (multiplica a densidade de cada camada de névoa; 1 = o padrão).
## Ex.: a arena do chefe usa menos, para a luta ficar legível.
@export_range(0.0, 1.5, 0.05) var fog_amount: float = 1.0


func _ready() -> void:
	if not is_equal_approx(fog_amount, 1.0):
		_scale_fog(fog_amount)
	_unshade_fog()
	_align.call_deferred() # a câmera é adicionada depois desta cena na sala


## Névoas e partículas de ambiente não devem receber PointLight2D (evita cintilação sobre player e inimigos).
func _unshade_fog() -> void:
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for node: Node in find_children("*", "CanvasItem", true, false):
		var item := node as CanvasItem
		if item is CPUParticles2D or item.name.begins_with("Fog") or (item.get_parent() != null and item.get_parent().name.begins_with("Fog")):
			item.light_mask = 0
			if item.material == null:
				item.material = unshaded
			elif item.material is CanvasItemMaterial:
				var cm := (item.material as CanvasItemMaterial).duplicate() as CanvasItemMaterial
				cm.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
				item.material = cm


func _align() -> void:
	var cam := _find_camera()
	if cam == null:
		return
	align_to(room_center(cam), cam.zoom)


## Centro da área que a câmera pode mostrar (meio dos limites).
static func room_center(cam: Camera2D) -> Vector2:
	if cam.limit_right - cam.limit_left > 100000 or cam.limit_bottom - cam.limit_top > 100000:
		return cam.global_position # câmera sem limites: usa onde ela está
	return Vector2((cam.limit_left + cam.limit_right) * 0.5, (cam.limit_top + cam.limit_bottom) * 0.5)


## Faz o ponto (0, 0) de cada camada cair no canto da tela quando a câmera está em `reference`.
## O Parallax2D mede a câmera sem o zoom (centro − metade da tela de 1152×648), daí a conta.
func align_to(reference: Vector2, zoom: Vector2) -> void:
	var half_screen := get_viewport_rect().size * 0.5
	var half_view := half_screen / zoom
	for node: Node in find_children("*", "Parallax2D", true, false):
		var layer := node as Parallax2D
		var s := layer.scroll_scale
		layer.scroll_offset = s * reference + half_screen * (Vector2.ONE - s) - half_view


## Multiplica a densidade das névoas (shader fog.gdshader). O material é copiado antes: ele é
## compartilhado pelas outras salas que usam a mesma cena.
func _scale_fog(amount: float) -> void:
	for node: Node in find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		var mat := sprite.material as ShaderMaterial
		if mat == null or mat.get_shader_parameter("density") == null:
			continue
		mat = mat.duplicate() as ShaderMaterial
		mat.set_shader_parameter("density", float(mat.get_shader_parameter("density")) * amount)
		sprite.material = mat


func _find_camera() -> Camera2D:
	if not camera_path.is_empty():
		return get_node_or_null(camera_path) as Camera2D
	if get_parent() != null:
		return get_parent().get_node_or_null("GameCamera") as Camera2D
	return null
