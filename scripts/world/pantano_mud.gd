@tool
extends Spikes
class_name PantanoMud

## Lodo podre do Pântano (`W` no mapa; layout_pantano.md, 2.2): o perigo da área. Mesma regra dos Spikes (um golpe
## comum da faixa, 77 na F2, e volta ao último chão seguro; inimigo que cai morre), com duas diferenças:
## - NÃO aceita pogo (decisão do dev: a lâmina afunda). A PogoBox dos espinhos fica desligada e fora do grupo
##   `pogo_obstacle`; quem quica no brejo são os chapéus de cogumelo (`O`, PantanoCap).
## - É um poço: a origem é o canto de baixo à esquerda da SUPERFÍCIE (o topo da 1ª linha de `W`) e o desenho desce
##   `depth_tiles` até o fundo. Arte provisória (verde-escuro, bolhas amarelas, borda laranja = perigo).

const MUD_DARK := Color(0.16, 0.2, 0.1)
const MUD := Color(0.27, 0.32, 0.15)
const BUBBLE := Color(0.82, 0.8, 0.38)
const RIM := Color(0.95, 0.45, 0.12)

## Fundo do poço de lodo, em tiles abaixo da superfície (só desenho).
@export_range(1, 6) var depth_tiles: int = 2

var _time: float = 0.0

func _ready() -> void:
	spike_height = 22.0
	super._ready()
	if Engine.is_editor_hint():
		return
	# a lâmina afunda: nada de pogo no lodo
	_pogo_box.remove_from_group(&"pogo_obstacle")
	_pogo_box.collision_layer = 0
	_pogo_box.monitorable = false
	_damage_area.body_entered.connect(_on_splash)

## A área de dano fica ABAIXO da superfície (os Spikes a põem acima do chão).
func _rebuild() -> void:
	super._rebuild()
	if _damage_area != null:
		_set_rect(_damage_area, Rect2(4.0, 6.0, width_tiles * TILE - 8.0, depth_tiles * TILE - 6.0))

func danger_rect() -> Rect2:
	return Rect2(global_position, Vector2(width_tiles * TILE, depth_tiles * TILE))

func _on_splash(body: Node2D) -> void:
	if body is Player:
		AudioManager.play(&"pantano_mud", body.global_position)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var w := width_tiles * TILE
	var d := depth_tiles * TILE
	draw_rect(Rect2(0.0, 4.0, w, d - 4.0), MUD_DARK)
	draw_rect(Rect2(0.0, 4.0, w, 10.0), MUD)
	# superfície que ondula, com a borda laranja (cor de perigo)
	var pts := PackedVector2Array()
	var x := 0.0
	while x <= w:
		pts.append(Vector2(x, 4.0 + 1.5 * sin(_time * 2.0 + x * 0.15)))
		x += 4.0
	draw_polyline(pts, RIM, 2.0)
	# bolhas que sobem e estouram
	for i in int(w / 24.0):
		var t := fmod(_time * 0.7 + i * 0.37, 1.0)
		var bx := 12.0 + i * 24.0 + 4.0 * sin(i * 3.1)
		draw_circle(Vector2(bx, 4.0 - 3.0 * t), 2.0 + 3.0 * t, Color(BUBBLE, 0.8 * (1.0 - t)))
