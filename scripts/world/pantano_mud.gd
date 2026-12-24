@tool
extends Spikes
class_name PantanoMud

## Lodo podre do Pântano (`W` no mapa; layout_pantano.md, 2.2): o perigo da área. Mesma regra dos Spikes (um golpe
## comum da faixa, 77 na F2, e volta ao último chão seguro; inimigo que cai morre), com duas diferenças:
## - NÃO aceita pogo (decisão do dev: a lâmina afunda). A PogoBox dos espinhos fica desligada e fora do grupo
##   `pogo_obstacle`; quem quica no brejo são os chapéus de cogumelo (`O`, PantanoCap).
## - É um poço: a origem é o canto de baixo à esquerda da SUPERFÍCIE (o topo da 1ª linha de `W`) e o desenho desce
##   `depth_tiles` até o fundo. Arte: a faixa de lodo da T4 (`pantano_lodo.png`, borda laranja = perigo), repetida
##   alinhada ao mundo; abaixo dela, a cor do fundo do lodo. As bolhas que estouram são desenhadas por cima.

const MUD_DARK := Color(0.11, 0.13, 0.07) # o pé da faixa de lodo da arte
const MUD := Color(0.27, 0.32, 0.15)
const BUBBLE := Color(0.82, 0.8, 0.38)
const RIM := Color(0.95, 0.45, 0.12)

const ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_lodo.png")
const TEXELS_PER_PX := 2.0
## Quanto a borda laranja da arte fica acima da superfície (px).
const ART_LIFT := 3.0

## Fundo do poço de lodo, em tiles abaixo da superfície (só desenho).
@export_range(1, 6) var depth_tiles: int = 2

var _time: float = 0.0

func _ready() -> void:
	spike_height = 22.0
	super._ready()
	if Engine.is_editor_hint():
		return
	add_to_group(&"pantano_mud") # o Sapo nunca pousa no lodo (covers_x)
	# a lâmina afunda: nada de pogo no lodo
	_pogo_box.remove_from_group(&"pogo_obstacle")
	_pogo_box.collision_layer = 0
	_pogo_box.monitorable = false
	_damage_area.body_entered.connect(_on_splash)

## O x global cai em cima do lodo (com `margin` px de folga dos dois lados)? Para quem procura onde pousar.
func covers_x(x: float, margin: float = 0.0) -> bool:
	return x >= global_position.x - margin and x <= global_position.x + width_tiles * TILE + margin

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
	var tw := ART.get_width() / TEXELS_PER_PX
	var th := ART.get_height() / TEXELS_PER_PX
	draw_rect(Rect2(0.0, th - ART_LIFT - 1.0, w, maxf(d - th + ART_LIFT + 1.0, 0.0)), MUD_DARK)
	var x := 0.0
	while x < w:
		var u := fposmod(x + global_position.x, tw)
		var seg := minf(tw - u, w - x)
		draw_texture_rect_region(ART, Rect2(x, -ART_LIFT, seg, minf(th, d + ART_LIFT)),
			Rect2(u * TEXELS_PER_PX, 0, seg * TEXELS_PER_PX, minf(th, d + ART_LIFT) * TEXELS_PER_PX))
		x += seg
	# bolhas que sobem e estouram
	for i in int(w / 24.0):
		var t := fmod(_time * 0.7 + i * 0.37, 1.0)
		var bx := 12.0 + i * 24.0 + 4.0 * sin(i * 3.1)
		draw_circle(Vector2(bx, 4.0 - 3.0 * t), 2.0 + 3.0 * t, Color(BUBBLE, 0.8 * (1.0 - t)))
