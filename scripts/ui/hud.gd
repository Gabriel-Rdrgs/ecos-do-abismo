extends CanvasLayer
class_name Hud

@onready var hp_label: Label = $Panel/StatsList/HPLabel
@onready var stamina_label: Label = $Panel/StatsList/StaminaLabel
@onready var mana_label: Label = $Panel/StatsList/ManaLabel
@onready var eco_label: Label = $Panel/StatsList/EcoLabel

func connect_to_player(player: Player) -> void:
	player.hp_changed.connect(_on_hp_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.mana_changed.connect(_on_mana_changed)
	player.eco_changed.connect(_on_eco_changed)

	# O player emite os valores iniciais no _ready() dele, antes desta conexão existir.
	# Por isso a HUD lê o estado atual uma vez aqui.
	_on_hp_changed(player.current_hp, player.max_hp)
	_on_stamina_changed(player.current_stamina, player.max_stamina)
	_on_mana_changed(player.current_mana, player.max_mana)
	_on_eco_changed(player.eco)

func _on_hp_changed(current: int, maximum: int) -> void:
	hp_label.text = "HP: %d / %d" % [current, maximum]

func _on_stamina_changed(current: float, maximum: float) -> void:
	stamina_label.text = "Stamina: %d / %d" % [int(current), int(maximum)]

func _on_mana_changed(current: int, maximum: int) -> void:
	mana_label.text = "Mana: %d / %d" % [current, maximum]

func _on_eco_changed(amount: int) -> void:
	eco_label.text = "Eco: %d" % amount
