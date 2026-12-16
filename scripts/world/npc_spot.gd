extends Node2D
class_name NpcSpot

## Lugar de um NPC no hub (Santuário). Começa vazio: só os objetos do ofício e uma lanterna apagada.
## Quando o NPC existir, ele aparece aqui conforme o progresso (grupo `npc_spot`, procurar por `npc_id`).
## Origem: no chão. Visual provisório desenhado em código (arte A4 depois).

const GROUP: StringName = &"npc_spot"

@export var npc_id: StringName = &""
## "capela", "leitoril", "banca" ou "" (só a lanterna).
@export var kind: String = ""

const STONE := Color(0.55, 0.54, 0.5)
const WOOD := Color(0.36, 0.27, 0.2)
const IRON := Color(0.2, 0.2, 0.22)
const CLOTH := Color(0.78, 0.75, 0.66)

func _ready() -> void:
	add_to_group(GROUP)

func _draw() -> void:
	match kind:
		"capela": # altarzinho do Conclave com velas apagadas
			draw_rect(Rect2(-28, -30, 56, 30), Color(0.78, 0.76, 0.7))
			draw_rect(Rect2(-34, -36, 68, 8), CLOTH)
			for x: float in [-20.0, 20.0]:
				draw_rect(Rect2(x - 3.0, -50, 6, 14), Color(0.86, 0.84, 0.76))
		"leitoril": # estante de leitura com livro aberto
			draw_rect(Rect2(-6, -40, 12, 40), WOOD)
			draw_colored_polygon(PackedVector2Array([Vector2(-26, -40), Vector2(26, -48), Vector2(26, -42), Vector2(-26, -34)]), WOOD)
			draw_rect(Rect2(-22, -50, 40, 6), CLOTH)
		"banca": # mesa baixa com mapas enrolados
			draw_rect(Rect2(-36, -24, 72, 6), WOOD)
			for x: float in [-30.0, 26.0]:
				draw_rect(Rect2(x, -18, 4, 18), WOOD)
			for x: float in [-20.0, -4.0, 12.0]:
				draw_rect(Rect2(x, -32, 12, 8), CLOTH)
	# lanterna apagada num poste (o sinal de "alguém vai morar aqui")
	draw_rect(Rect2(40, -72, 4, 72), IRON)
	draw_rect(Rect2(34, -84, 16, 14), IRON)
	draw_rect(Rect2(37, -81, 10, 8), Color(0.12, 0.12, 0.13))
