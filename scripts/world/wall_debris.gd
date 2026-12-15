extends Node2D
class_name WallDebris

## Desmoronamento da parede falsa: a parede vira pedaços de pedra (com a mesma arte do Terrain)
## que voam para longe de quem bateu, caem com gravidade, quicam no chão e somem.
## Os blocos não saem todos juntos: começam pelo lado do golpe e de cima para baixo (parece ruir).
## Criado por BreakableWall._break() com WallDebris.spawn(); some sozinho (FreeTimer).
## Só visual: sem colisão, não atrapalha o jogador.

const CHUNK := 16.0
const GRAVITY := 900.0
## Quanto tempo cada pedaço fica (depois apaga em FADE_TIME).
const LIFETIME := 1.3
const FADE_TIME := 0.35
## Atraso máximo entre o primeiro e o último pedaço a se soltar.
const STAGGER := 0.18

var _chunks: Array[Sprite2D] = []
var _velocity: Array[Vector2] = []
var _spin: Array[float] = []
var _delay: Array[float] = []
var _start: Array[Vector2] = []
var _age: float = 0.0
## y do chão (pé da parede, em coordenadas deste nó): os pedaços quicam aqui.
var _floor_y: float = 0.0

## rect: retângulo da parede em coordenadas globais; push: 1 = voa para a direita, -1 = esquerda.
static func spawn(parent: Node, rect: Rect2, push: int) -> WallDebris:
	var debris := WallDebris.new()
	debris.name = "WallDebris"
	debris.z_index = 2
	parent.add_child(debris)
	debris.global_position = rect.position
	debris._build(rect.size, push)
	return debris

func _build(size: Vector2, push: int) -> void:
	_floor_y = size.y
	var cols := maxi(1, int(size.x / CHUNK))
	var rows := maxi(1, int(size.y / CHUNK))
	var tex_size := float(RuinDualPieces.TEX_SIZE)
	var solid_columns := _solid_columns()
	for row: int in rows:
		for col: int in cols:
			var sprite := Sprite2D.new()
			var atlas := AtlasTexture.new()
			atlas.atlas = RuinTerrainArt.DUAL_TEX
			# peça "toda pedra" (máscara 15) do dual grid; um quarto dela = um bloco de 16 px
			var column: int = solid_columns[randi() % solid_columns.size()]
			var quarter := Vector2(randi() % 2, randi() % 2) * tex_size / 2.0
			atlas.region = Rect2(Vector2(column * tex_size, 15 * tex_size) + quarter, Vector2.ONE * tex_size / 2.0)
			sprite.texture = atlas
			sprite.scale = Vector2.ONE * (CHUNK / (tex_size / 2.0)) * randf_range(0.75, 1.0)
			sprite.position = Vector2(col + 0.5, row + 0.5) * CHUNK
			sprite.rotation = randf_range(-0.2, 0.2)
			add_child(sprite)
			_chunks.append(sprite)
			_start.append(sprite.position)
			# mais força em cima e no lado do golpe; um pouco para cima
			var height := 1.0 - float(row) / rows
			_velocity.append(Vector2(push * randf_range(40.0, 160.0) * (0.6 + height),
				-randf_range(60.0, 200.0) * (0.4 + height)))
			_spin.append(randf_range(-9.0, 9.0))
			var from_hit := float(col) / cols if push > 0 else 1.0 - float(col) / cols
			_delay.append(STAGGER * (from_hit * 0.6 + (1.0 - height) * 0.4) + randf_range(0.0, 0.04))
	var timer := Timer.new()
	timer.name = "FreeTimer"
	timer.one_shot = true
	timer.wait_time = LIFETIME + STAGGER + 0.1
	timer.timeout.connect(queue_free)
	add_child(timer)
	timer.start()

static func _solid_columns() -> Array:
	var columns: Array = []
	for piece: Vector3i in RuinDualPieces.PIECES:
		if piece.x == 15:
			columns.append(piece.z)
	if columns.is_empty():
		columns.append(0)
	return columns

func _process(delta: float) -> void:
	_age += delta
	for i: int in _chunks.size():
		if _age < _delay[i]:
			continue
		var chunk := _chunks[i]
		_velocity[i].y += GRAVITY * delta
		chunk.position += _velocity[i] * delta
		chunk.rotation += _spin[i] * delta
		# quica no chão uma vez e vai perdendo força
		if chunk.position.y > _floor_y - CHUNK * 0.3 and _velocity[i].y > 0.0:
			chunk.position.y = _floor_y - CHUNK * 0.3
			_velocity[i] = Vector2(_velocity[i].x * 0.45, -_velocity[i].y * 0.3)
			_spin[i] *= 0.4
		var left := LIFETIME + _delay[i] - _age
		chunk.modulate.a = clampf(left / FADE_TIME, 0.0, 1.0)

## Quantos pedaços ainda estão visíveis (para o teste).
func visible_chunks() -> int:
	var count := 0
	for chunk: Sprite2D in _chunks:
		if chunk.modulate.a > 0.01:
			count += 1
	return count

## Maior distância que algum pedaço já andou desde a parede (para o teste).
func max_travel() -> float:
	var best := 0.0
	for i: int in _chunks.size():
		best = maxf(best, _chunks[i].position.distance_to(_start[i]))
	return best
