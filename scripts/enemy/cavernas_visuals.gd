extends Node2D
class_name CavernasVisuals

## Base dos visuais PROVISÓRIOS dos inimigos das Cavernas (desenhados em código até a arte chegar;
## prompts em docs/05_ai_handoffs/prompts_arte_cavernas_inimigos.md). Escuta o sinal ai_state_changed do dono,
## guarda o estado e há quanto tempo ele começou, e redesenha. Desenhe sempre virado para a DIREITA:
## o EnemyBase espelha o nó Visual (scale.x) quando o inimigo vira.
## Cores da convenção: teal = aparável / eco; laranja = não aparável.

const ROCK := Color(0.2, 0.21, 0.25)
const ROCK_LIGHT := Color(0.32, 0.34, 0.39)
const CRYSTAL := Color(0.55, 0.86, 0.86)
const CRYSTAL_DIM := Color(0.36, 0.6, 0.64)
const TEAL := Color(0.42, 0.95, 0.88)
const ORANGE := Color(1.0, 0.56, 0.2)
const BONE := Color(0.86, 0.83, 0.74)
const OUTLINE := Color(0.05, 0.05, 0.07)

var enemy: EnemyBase
var state: int = 0
## Segundos desde que o estado atual começou (e desde o começo, para ondas).
var state_time: float = 0.0
var time: float = 0.0

func setup(owner_enemy: EnemyBase) -> void:
	enemy = owner_enemy
	if enemy.has_signal("ai_state_changed"):
		enemy.connect("ai_state_changed", _on_state_changed)
	state = int(enemy.get("ai_state"))

func _on_state_changed(new_state: int) -> void:
	state = new_state
	state_time = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	state_time += delta
	time += delta
	queue_redraw()

## Polígono com contorno escuro (silhueta legível sobre o fundo).
func shape(points: PackedVector2Array, color: Color, outline := OUTLINE) -> void:
	draw_colored_polygon(points, color)
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, outline, 1.5)

## Cristal pontudo de base `base`, altura `h`, largura `w`, inclinado `lean` px.
func crystal(base: Vector2, w: float, h: float, color: Color, lean := 0.0) -> void:
	shape(PackedVector2Array([base + Vector2(-w / 2, 0), base + Vector2(-w / 3, -h * 0.7),
		base + Vector2(lean, -h), base + Vector2(w / 3, -h * 0.7), base + Vector2(w / 2, 0)]), color)
