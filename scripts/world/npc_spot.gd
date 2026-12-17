extends Node2D
class_name NpcSpot

## Lugar de um NPC no hub (Santuário). Começa vazio: só os objetos do ofício e uma lanterna apagada.
## Quando o NPC existir, ele aparece aqui conforme o progresso (grupo `npc_spot`, procurar por `npc_id`).
## Origem: no chão. Arte A4 por ofício (a banca já tem a sua lanterna); o lugar ainda sem dono ("") é só a
## lanterna apagada, desenhada em código.

const GROUP: StringName = &"npc_spot"

@export var npc_id: StringName = &""
## "capela", "leitoril", "banca" ou "" (só a lanterna).
@export var kind: String = ""

const ART: Dictionary = {
	"capela": preload("res://assets/sprites/world/santuario/lugar_capela.png"), # altarzinho do Conclave com velas apagadas
	"leitoril": preload("res://assets/sprites/world/santuario/lugar_leitoril.png"), # estante de leitura com livro aberto
	"banca": preload("res://assets/sprites/world/santuario/lugar_banca.png"), # mesa de mapas, banquinho e lanterna
}
## Altura no jogo (px) de cada arte; a base fica no chão.
const ART_HEIGHT: Dictionary = {"capela": 60.0, "leitoril": 62.0, "banca": 92.0}
const IRON := Color(0.2, 0.2, 0.22)
## NPCs que já existem: aparecem no lugar deles, ao lado (NPC_OFFSET) da arte do ofício.
const NPCS: Dictionary = {
	&"cartografo": "res://scenes/npc/calamo.tscn",
	&"liriel": "res://scenes/npc/liriel.tscn",
	&"elowen": "res://scenes/npc/elowen.tscn",
}
const NPC_OFFSET := Vector2(-84, 0)
## Quem fica em outro lugar: Elowen à direita do atril (à esquerda há a corrente da lanterna).
const NPC_OFFSETS: Dictionary = {&"elowen": Vector2(76, 0)}

func _ready() -> void:
	add_to_group(GROUP)
	if NPCS.has(npc_id):
		var npc := (load(NPCS[npc_id]) as PackedScene).instantiate() as Node2D
		npc.position = NPC_OFFSETS.get(npc_id, NPC_OFFSET)
		add_child(npc)
		if kind == "capela": # com a Liriel na Capela, as velas do altar ficam acesas
			_light_altar()

## As duas velas do altar da Capela (pavios em px da arte, 201 x 120, desenhada com altura 60).
func _light_altar() -> void:
	var flames := CandleFlames.new()
	flames.name = "VelasDoAltar"
	flames.points = PackedVector2Array([Vector2(-25.25, -55.5), Vector2(22.75, -53.0)])
	flames.flame_height = 5.0
	flames.glow_radius = 12.0
	add_child(flames)
	var moths := MothSwarm.new()
	moths.name = "Mariposas"
	moths.position = Vector2(-25, -66)
	moths.count = 2
	add_child(moths)

func _draw() -> void:
	if ART.has(kind):
		var tex: Texture2D = ART[kind]
		var h: float = ART_HEIGHT[kind]
		var w := h * tex.get_width() / tex.get_height()
		draw_texture_rect(tex, Rect2(-w / 2.0, 2.0 - h, w, h), false) # 2 px da sombra entram no chão
		return
	# lanterna apagada num poste (o sinal de "alguém vai morar aqui")
	draw_rect(Rect2(40, -72, 4, 72), IRON)
	draw_rect(Rect2(34, -84, 16, 14), IRON)
	draw_rect(Rect2(37, -81, 10, 8), Color(0.12, 0.12, 0.13))
