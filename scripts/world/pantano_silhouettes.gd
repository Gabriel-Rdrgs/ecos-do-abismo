@tool
extends Node2D
class_name PantanoSilhouettes

## Silhuetas do pântano no fundo (provisório, até a arte "Fundo de fora" do Gemini chegar): árvores mortas com
## musgo pendurado, tufos de junco e o barranco do brejo, numa cor só (a névoa faz a profundidade).
## Desenhadas em coordenadas da tela da câmera (ver RuinParallax), de x = 0 a `width`, com o chão em `ground_y`.
## O Parallax2D repete a camada a cada `width` px; o sorteio usa `seed`, então a mesma camada sai sempre igual.

@export var width: float = 900.0
@export var ground_y: float = 330.0
@export var color: Color = Color(0.12, 0.15, 0.13, 1.0)
@export var seed: int = 1
@export var trees: int = 4
@export var tree_height: Vector2 = Vector2(150, 230)
@export var reed_clumps: int = 10
@export var reed_height: Vector2 = Vector2(24, 48)
## Desenha o barranco do brejo. Na camada mais perto fica desligado: um chão escuro ali parece pisável.
@export var bank: bool = true
## Altura (px) em que o pé das árvores some na névoa (só sem barranco).
@export var base_fade: float = 60.0

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	_rng.seed = seed
	if bank:
		_bank()
	for i in trees:
		var x := (float(i) + _rng.randf_range(0.15, 0.85)) * width / float(trees)
		_tree(Vector2(x, ground_y + _rng.randf_range(-4, 6)), _rng.randf_range(tree_height.x, tree_height.y))
	for i in (reed_clumps if bank else 0):
		_reeds(Vector2(_rng.randf() * width, ground_y + _rng.randf_range(0, 10)))

## O barranco: uma faixa com o topo ondulado, do chão até o pé da tela (emenda nas pontas: começa e termina na
## mesma altura).
func _bank() -> void:
	var pts := PackedVector2Array()
	var steps := 36
	var phase := _rng.randf() * TAU
	for i in steps + 1:
		var x := width * float(i) / float(steps)
		var t := TAU * float(i) / float(steps)
		var y := ground_y + 6.0 * sin(t * 2.0 + phase) + 3.0 * sin(t * 5.0 + phase * 2.0)
		pts.append(Vector2(x, y))
	pts.append(Vector2(width, 1000))
	pts.append(Vector2(0, 1000))
	draw_colored_polygon(pts, color)

## Árvore morta: tronco que afina e se inclina, galhos que se dividem e fios de musgo pendurados.
func _tree(base: Vector2, height: float) -> void:
	var lean := _rng.randf_range(-0.25, 0.25)
	var top := base + Vector2(lean * height, -height)
	var w0 := height * 0.075
	var mid := base.lerp(top, 0.5) + Vector2(_rng.randf_range(-8, 8), 0)
	# raízes abertas no pé (só com o barranco: sem ele o pé some na névoa)
	for s in ([-1.0, 1.0] if bank else []):
		draw_colored_polygon(PackedVector2Array([base + Vector2(-w0 * 0.6, -w0 * 1.5), base + Vector2(s * w0 * 2.6, 4),
			base + Vector2(w0 * 0.6, -w0 * 1.5)]), color)
	_limb(base, mid, w0, w0 * 0.7, not bank)
	_limb(mid, top, w0 * 0.7, w0 * 0.25)
	var n := _rng.randi_range(3, 5)
	for i in n:
		var t := _rng.randf_range(0.45, 0.95)
		var from := base.lerp(top, t)
		var dir := Vector2(1.0 if i % 2 == 0 else -1.0, -_rng.randf_range(0.3, 1.1)).normalized()
		_branch(from, dir, height * _rng.randf_range(0.22, 0.38), w0 * (1.0 - t) * 0.8 + 1.2, 2)

func _branch(from: Vector2, dir: Vector2, length: float, w: float, depth: int) -> void:
	var to := from + dir * length
	_limb(from, to, w, maxf(w * 0.45, 0.8))
	if _rng.randf() < 0.6:
		_moss(from.lerp(to, _rng.randf_range(0.4, 0.9)), length * _rng.randf_range(0.25, 0.55))
	if depth > 0:
		for s in [-1.0, 1.0]:
			if _rng.randf() < 0.75:
				_branch(to, dir.rotated(s * _rng.randf_range(0.3, 0.7)), length * 0.6, maxf(w * 0.5, 0.8), depth - 1)

## `fade_foot`: o pé (a ponta `a`) some na névoa, sem chão desenhado embaixo.
func _limb(a: Vector2, b: Vector2, wa: float, wb: float, fade_foot := false) -> void:
	var n := (b - a).normalized().orthogonal()
	var pts := PackedVector2Array([a + n * wa * 0.5, b + n * wb * 0.5, b - n * wb * 0.5, a - n * wa * 0.5])
	if not fade_foot:
		draw_colored_polygon(pts, color)
		return
	var up := a.lerp(b, clampf(base_fade / maxf(a.distance_to(b), 1.0), 0.0, 1.0))
	var clear := Color(color, 0.0)
	draw_polygon(PackedVector2Array([a + n * wa * 0.5, up + n * wa * 0.45, up - n * wa * 0.45, a - n * wa * 0.5]),
		PackedColorArray([clear, color, color, clear]))
	draw_colored_polygon(PackedVector2Array([up + n * wa * 0.45, b + n * wb * 0.5, b - n * wb * 0.5, up - n * wa * 0.45]), color)

## Musgo pendurado: alguns fios finos que caem do galho.
func _moss(at: Vector2, length: float) -> void:
	var c := Color(color, color.a * 0.85)
	for i in _rng.randi_range(2, 4):
		var x := at.x + _rng.randf_range(-6, 6)
		var l := length * _rng.randf_range(0.5, 1.0)
		var sway := _rng.randf_range(-3, 3)
		draw_polyline(PackedVector2Array([Vector2(x, at.y), Vector2(x + sway * 0.5, at.y + l * 0.5),
			Vector2(x + sway, at.y + l)]), c, 1.2)

## Tufo de junco: hastes finas curvas, algumas com a espiga (taboa) no alto.
func _reeds(base: Vector2) -> void:
	for i in _rng.randi_range(4, 8):
		var h := _rng.randf_range(reed_height.x, reed_height.y)
		var bend := _rng.randf_range(-0.35, 0.35)
		var b := base + Vector2(_rng.randf_range(-7, 7), 0)
		var m := b + Vector2(bend * h * 0.3, -h * 0.55)
		var t := b + Vector2(bend * h, -h)
		draw_polyline(PackedVector2Array([b, m, t]), color, 1.4)
		if _rng.randf() < 0.35:
			var d := (t - m).normalized()
			draw_line(t - d * 9.0, t - d * 1.0, color, 3.2)
