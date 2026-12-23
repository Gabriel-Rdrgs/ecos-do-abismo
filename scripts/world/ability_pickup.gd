extends Area2D
class_name AbilityPickup

## Habilidade guardada no mundo (ex.: o Dash, na estátua do Colosso Veloz).
## Ao tocar, o Eco-Vagante ganha a habilidade na hora (PlayerAbilities) e ela vai para o save (pega
## uma vez só). Habilidade é coisa essencial, então a coleta é a maior cerimônia do jogo: o redemoinho
## sobe e entra no player (ItemGetSequence) e abre a tela de "Nova habilidade" (AbilityGetScreen:
## jogo pausado, medalhão com arte única, nome, descrição, teclas; J continua).
## Visual no mundo: o redemoinho da memória, maior e teal.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

## A tela de "Nova habilidade" fechou (o jogo volta). Ex.: o altar da sala 9 toca a visão aqui.
signal ceremony_finished

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var ability_id: StringName = PlayerAbilities.DASH
@export var title: String = "Dash"
@export var subtitle: String = "Um avanço rápido que cruza vãos e escapa de golpes."
## Lore (linha poética embaixo das teclas, na tela de "Nova habilidade"). Vazio: usa a do
## Inventário (data/items/<ability_id>.tres), para o texto ficar num lugar só.
@export var lore: String = ""
## Arte única da habilidade (medalhão) e as ações mostradas na tela (tecla ou botão do controle).
@export var art: Texture2D = preload("res://assets/ui/habilidades/habilidade_dash.png")
@export var actions: Array[StringName] = [&"dash"]
@export var bob_height: float = 5.0
@export var bob_time: float = 1.4

@onready var visual: Node2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(visual, "position:y", -bob_height, bob_time)
	tween.tween_property(visual, "position:y", 0.0, bob_time)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	player.abilities.unlock(ability_id)
	GameManager.register_collected(self, player)
	var seq := ItemGetSequence.play(self, visual, player, Color(0.45, 0.95, 0.9), PICKUP_VFX)
	seq.finished.connect(_on_absorbed)
	hide()

## A lore mostrada: a do export ou, vazia, a do item da habilidade no Inventário.
func lore_text() -> String:
	if not lore.is_empty():
		return lore
	var info := ItemData.find(str(ability_id))
	return info.lore if info != null else ""

## Entrou no player: a tela de "Nova habilidade".
func _on_absorbed() -> void:
	var screen := AbilityGetScreen.open(get_tree(), title, subtitle, art, actions, lore_text())
	screen.closed.connect(_on_screen_closed)

func _on_screen_closed() -> void:
	ceremony_finished.emit()
	queue_free()
