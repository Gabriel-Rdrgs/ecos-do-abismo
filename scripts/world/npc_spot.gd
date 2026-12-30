extends Node2D
class_name NpcSpot

## Lugar de um NPC no hub (Santuário). Começa vazio: só os objetos do ofício e uma lanterna apagada.
## Quando o NPC existir, ele aparece aqui conforme o progresso (grupo `npc_spot`, procurar por `npc_id`).
## Origem: no chão. Arte A4 por ofício (a banca já tem a sua lanterna); o lugar ainda sem dono ("") é só a
## lanterna apagada, desenhada em código.

const GROUP: StringName = &"npc_spot"

@export var npc_id: StringName = &""
## "capela", "leitoril", "banca", "forja" / "forja_mina" (MartaForge, só com a Marta lá) ou "" (só a lanterna).
@export var kind: String = ""
## O NPC só está aqui com esta marca da história (vazio = sempre) e enquanto não tiver a outra (vazio = para sempre).
## É assim que um NPC muda de sala (a Marta: Mina -> Praça). Vale ao entrar na sala.
@export var needs_flag: String = ""
@export var gone_flag: String = ""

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
	&"elowen_espelhos": "res://scenes/npc/elowen.tscn",
	&"elowen_mirante": "res://scenes/npc/elowen.tscn",
	&"marta": "res://scenes/npc/marta.tscn",
	&"ivo": "res://scenes/npc/ivo.tscn",
}
const NPC_OFFSET := Vector2(-84, 0)
## Quem fica em outro lugar: Elowen à direita do atril (à esquerda há a corrente da lanterna).
const NPC_OFFSETS: Dictionary = {
	&"elowen": Vector2(76, 0),
	&"elowen_espelhos": Vector2(0, 0),
	&"elowen_mirante": Vector2(0, 0),
	&"marta": Vector2(-12, 0),
	&"ivo": Vector2(0, 0),
}
const LANTERN_LIGHT := Color(1.0, 0.78, 0.45)

var occupied := false

func _ready() -> void:
	add_to_group(GROUP)
	occupied = NPCS.has(npc_id) and _is_here()
	if occupied:
		var npc := (load(NPCS[npc_id]) as PackedScene).instantiate() as Node2D
		npc.position = NPC_OFFSETS.get(npc_id, NPC_OFFSET)
		if kind.begins_with("forja"):
			_build_forge(npc as TalkingNpc)
		elif npc_id == &"elowen_espelhos" and npc is TalkingNpc:
			var t := npc as TalkingNpc
			var silence_script: GDScript = preload("res://scripts/world/elowen_silence_spot.gd")
			t.shop_id = ""
			t.custom_dialog_id = "elowen_espelho_silencio" if GameManager.has_flag("elowen_espelho_silencio") else "elowen_espelho_espera"
			t.custom_done_flag = ""
			var spot := Area2D.new()
			spot.name = "SilencioEspelho"
			spot.set_script(silence_script)
			spot.set("npc", t)
			add_child(spot)
		elif npc_id == &"elowen_mirante" and npc is TalkingNpc:
			var t := npc as TalkingNpc
			t.shop_id = ""
			t.face_left = false
			t.custom_dialog_id = "elowen_mirante"
			t.custom_done_flag = "elowen_mirante_visto"
		add_child(npc)
		if kind == "capela": # com a Liriel na Capela, as velas do altar ficam acesas
			_light_altar()
		elif kind == "": # a lanterna do poste, enfim acesa
			add_child(_lantern_light())
	elif kind == "forja":
		_build_cold_furnace()

## A oficina fica atrás da Marta, com a bigorna no ponto em que o martelo cai.
func _build_forge(smith: TalkingNpc) -> void:
	var forge := MartaForge.new()
	forge.name = "Forja"
	forge.at_mine = kind == "forja_mina"
	forge.strike_x = smith.position.x + smith.work_point.x
	add_child(forge)
	smith.worked.connect(forge.spark)

## Antes de a Marta chegar: a fornalha fria, sem dono, atrás da lanterna apagada.
func _build_cold_furnace() -> void:
	var furnace := Sprite2D.new()
	furnace.name = "FornalhaFria"
	furnace.texture = load(MartaForge.FOLDER % "fornalha_apagada")
	furnace.scale = Vector2.ONE * MartaForge.ART_SCALE
	furnace.position = Vector2(MartaForge.FURNACE_X, 2.0 - furnace.texture.get_height() * MartaForge.ART_SCALE / 2.0)
	furnace.show_behind_parent = true
	add_child(furnace)

func _is_here() -> bool:
	return (needs_flag == "" or GameManager.has_flag(needs_flag)) and (gone_flag == "" or not GameManager.has_flag(gone_flag))

func _lantern_light() -> PointLight2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	var light := PointLight2D.new()
	light.name = "Lanterna"
	light.texture = tex
	light.texture_scale = 2.0
	light.color = LANTERN_LIGHT
	light.energy = 0.35
	light.position = Vector2(42, -77)
	return light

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
	if kind.begins_with("forja") and occupied: # a lanterna do poste foi para o gancho da oficina
		return
	if gone_flag != "" and not occupied: # lugar de passagem: sem ninguém, não sobra nada
		return
	if kind == "forja": # o poste fica ao lado da fornalha fria, sem tapar a boca
		draw_set_transform(Vector2(-66, 0))
	# lanterna num poste: apagada, é o sinal de "alguém vai morar aqui"; acesa, alguém mora
	draw_rect(Rect2(40, -72, 4, 72), IRON)
	draw_rect(Rect2(34, -84, 16, 14), IRON)
	draw_rect(Rect2(37, -81, 10, 8), Color(0.62, 0.4, 0.18) if occupied else Color(0.12, 0.12, 0.13))
	if occupied:
		draw_circle(Vector2(42, -77), 2.5, LANTERN_LIGHT)
