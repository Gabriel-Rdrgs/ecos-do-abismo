extends StaticBody2D
class_name OneWayDoor

## Porta de um lado só (atalhos): bloqueia como o cenário (Layer 5 / Mask 0) e só abre
## com "interact" (E) do lado `open_side` (1 = pela direita, -1 = pela esquerda).
## Do outro lado mostra "Não abre deste lado". Aberta, vai para o save como "coletada":
## ao voltar à sala ela não existe mais.
## Visual: pilar de pedra (Pillar, desenhado pelo RuinTerrainArt) que se desfaz ao abrir.
## Nós: CollisionShape2D, Pillar/Art, OpenZone, LockedZone (Area2D, Mask 1), Prompt, Dust.

const PILLAR_TILES: int = 4
## Largura de cada zona de interação, de cada lado da porta (px).
const ZONE_WIDTH: float = 72.0
const SWAMP_DOOR_TEX: Texture2D = preload("res://assets/sprites/world/pantano/pantano_porta_raiz.png")
const DUST_TEX: Texture2D = preload("res://assets/vfx/vfx_nevoa_rastro.png")

@export_enum("Esquerda:-1", "Direita:1") var open_side: int = 1
@export var open_time: float = 0.7
## No Pântano a porta é raiz e madeira molhada, no vão da parede, não o pilar cinza das Ruínas.
@export var swamp_look: bool = false

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var pillar: TileMapLayer = $Pillar
@onready var open_zone: Area2D = $OpenZone
@onready var locked_zone: Area2D = $LockedZone
@onready var prompt: Node2D = $Prompt
@onready var prompt_key: Control = $Prompt/Key
@onready var prompt_text: Label = $Prompt/Text
@onready var dust: CPUParticles2D = $Dust

var _player: Player = null
var _opening: bool = false
var _swamp_sprite: Sprite2D = null

func _ready() -> void:
	# Poeira pintada (zero quadradinhos geométricos) ao abrir qualquer porta
	if dust != null:
		dust.texture = DUST_TEX
		dust.angle_max = 360.0
		dust.scale_amount_min = 0.05
		dust.scale_amount_max = 0.14
	if swamp_look:
		pillar.visible = false
		_swamp_sprite = Sprite2D.new()
		_swamp_sprite.name = "SwampArt"
		_swamp_sprite.texture = SWAMP_DOOR_TEX
		_swamp_sprite.scale = Vector2(0.56, 0.50)
		add_child(_swamp_sprite)
	else:
		for y: int in PILLAR_TILES:
			pillar.set_cell(Vector2i(0, y), 0, RuinTerrainArt.SOLID)
	var offset := 16.0 + ZONE_WIDTH / 2.0
	open_zone.position.x = offset * open_side
	locked_zone.position.x = -offset * open_side
	prompt.visible = false
	open_zone.body_entered.connect(_on_open_zone_entered)
	open_zone.body_exited.connect(_on_open_zone_exited)
	locked_zone.body_entered.connect(_on_locked_zone_entered)
	locked_zone.body_exited.connect(_on_locked_zone_exited)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _opening or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		open()

## Abre (também usado direto pelos testes): salva na hora e o pilar se desfaz.
func open() -> void:
	if _opening:
		return
	_opening = true
	prompt.visible = false
	shape.set_deferred("disabled", true)
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	dust.restart()
	AudioManager.play(&"door_open", global_position)
	var tween := create_tween().set_parallel()
	if swamp_look and _swamp_sprite != null:
		tween.tween_property(_swamp_sprite, "modulate:a", 0.0, open_time)
		tween.tween_property(_swamp_sprite, "position:y", _swamp_sprite.position.y - 18.0, open_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	elif swamp_look:
		tween.tween_property(self, "modulate:a", 0.0, open_time)
	else:
		tween.tween_property(pillar, "modulate:a", 0.0, open_time)
		tween.tween_property(pillar, "position:y", pillar.position.y - 24.0, open_time)
	tween.chain().tween_callback(queue_free)

func _on_open_zone_entered(body: Node2D) -> void:
	if body is Player and not _opening:
		_player = body as Player
		_show_prompt(true)

func _on_locked_zone_entered(body: Node2D) -> void:
	if body is Player and not _opening:
		_show_prompt(false)

func _on_open_zone_exited(body: Node2D) -> void:
	if body is Player:
		_player = null
		prompt.visible = false

## Só esconde a placa se o player não estiver do lado certo (a saída de uma zona pode
## chegar depois da entrada na outra).
func _on_locked_zone_exited(body: Node2D) -> void:
	if body is Player and _player == null:
		prompt.visible = false

func _show_prompt(can_open: bool) -> void:
	prompt_key.visible = can_open
	prompt_text.text = "Abrir" if can_open else "Não abre deste lado"
	prompt.visible = true
