extends CanvasLayer
class_name Hud

## HUD do canto superior esquerdo: medalhão com o cristal, barras de vida, stamina e mana
## (cena hud_bar.tscn), o eco carregado (ícone + número que conta) e as Lascas de Âmbar (cura).
## Escuta os sinais do player e do GameManager (eco perdido apaga o cristal).
## Roda mesmo com o jogo pausado (process_mode = Always): no menu da Âncora o número
## de eco conta enquanto você gasta.

const AMBER_ICON: Texture2D = preload("res://assets/ui/hud/icone_ambar.png")
const AMBER_ICON_SPENT: Texture2D = preload("res://assets/ui/hud/icone_ambar_gasto.png")

## Tempo da contagem do número de eco ao ganhar eco.
@export var eco_count_time: float = 0.6

@onready var hp_bar: HudBar = $Root/Bars/HPBar
@onready var stamina_bar: HudBar = $Root/Bars/StaminaBar
@onready var mana_bar: HudBar = $Root/Bars/ManaBar
@onready var medallion: TextureRect = $Root/Medallion
@onready var crystal_glow: TextureRect = $Root/Medallion/CrystalGlow
@onready var eco_label: Label = $Root/EcoRow/EcoLabel
## Máximo de lascas da última vez (-1 = ainda não recebeu): para saber quando ele sobe.
var _player: Player
var _amber_max: int = -1
@onready var amber_icon: TextureRect = $Root/AmberRow/AmberIcon
@onready var amber_label: Label = $Root/AmberRow/AmberLabel
## Magia ativa: ícone + nome ("Dardo de Eco"), com "[R]" se dá para trocar.
@onready var spell_label: Label = $Root/SpellLabel
@onready var spell_icon: TextureRect = $Root/SpellIcon

var _shown_eco: int = 0
var _eco_tween: Tween
var _glow_tween: Tween
## "+1" ao lado das lascas: Âmbar de Colosso na bolsa, ainda não queimado na Âncora.
var _raw_label: Label
## Cinto: a linha do âmbar mostra o item escolhido (âmbar ou consumível) e, se há mais de um,
## o ícone da tecla de trocar (F / direcional).
var _belt: PlayerBelt
var _switch_prompt: ActionPrompt
## Carga da próxima lasca gasta (recarga lutando), ao lado do ícone do âmbar.
var _charge_gauge: AmberChargeGauge
var _amber: PlayerAmber

func _ready() -> void:
	_use_lining_numbers(eco_label)
	_use_lining_numbers(amber_label)
	_raw_label = Label.new()
	_raw_label.name = "RawAmberLabel"
	_raw_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.25))
	_raw_label.add_theme_font_size_override("font_size", maxi(amber_label.get_theme_font_size("font_size") - 4, 10))
	_raw_label.visible = false
	amber_label.get_parent().add_child(_raw_label)
	_use_lining_numbers(_raw_label)
	_charge_gauge = AmberChargeGauge.new()
	_charge_gauge.name = "AmberChargeGauge"
	amber_icon.get_parent().add_child(_charge_gauge)
	amber_icon.get_parent().move_child(_charge_gauge, amber_icon.get_index() + 1)
	_switch_prompt = ActionPrompt.new()
	_switch_prompt.name = "BeltSwitchPrompt"
	_switch_prompt.actions = [&"switch_item"]
	_switch_prompt.glyph_size = 22.0
	_switch_prompt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_switch_prompt.visible = false
	amber_label.get_parent().add_child(_switch_prompt)
	_start_glow_pulse()

## A Alegreya SC desenha números "antigos" (o 0 parece um o minúsculo). Os recursos
## OpenType "lnum" e "tnum" trocam por números alinhados e de largura igual (não tremem ao contar).
func _use_lining_numbers(label: Label) -> void:
	var text_server := TextServerManager.get_primary_interface()
	var font := FontVariation.new()
	font.base_font = label.get_theme_font("font")
	font.opentype_features = {
		text_server.name_to_tag("lnum"): 1,
		text_server.name_to_tag("tnum"): 1,
	}
	label.add_theme_font_override("font", font)

func connect_to_player(player: Player) -> void:
	_player = player
	player.memories.active_spell_changed.connect(_on_active_spell_changed.bind(player))
	_on_active_spell_changed(player.memories.active_spell(), player)
	player.memories.memories_changed.connect(_on_memories_changed)
	player.hp_changed.connect(_on_hp_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.mana_changed.connect(_on_mana_changed)
	player.mana_gained.connect(func(_amount: int) -> void: mana_bar.flash()) # Sede da Lâmina
	player.eco_changed.connect(_on_eco_changed)
	player.amber.shards_changed.connect(_on_shards_changed)
	player.amber.raw_changed.connect(_on_raw_changed)
	_amber = player.amber
	player.amber.charge_changed.connect(_on_charge_changed)
	player.amber.shard_recharged.connect(_on_shard_recharged)
	_belt = player.belt
	_belt.changed.connect(_on_belt_changed)
	player.residual.residual_changed.connect(hp_bar.set_residual)
	player.residual.recovered.connect(_on_residual_recovered)
	GameManager.eco_lost.connect(_on_eco_lost)
	GameManager.eco_recovered.connect(_on_eco_recovered)

	# O player emite os valores iniciais no _ready() dele, antes desta conexão existir.
	# Por isso a HUD lê o estado atual uma vez aqui.
	_on_hp_changed(player.current_hp, player.max_hp)
	_on_memories_changed()
	_on_stamina_changed(player.current_stamina, player.max_stamina)
	_on_mana_changed(player.current_mana, player.max_mana)
	_set_shown_eco(player.eco)
	_on_shards_changed(player.amber.current_shards, player.amber.max_shards)
	_raw_label.visible = player.amber.raw > 0
	_raw_label.text = "+%d" % player.amber.raw
	_set_crystal_lit(not GameManager.has_lost_eco)
	_on_belt_changed()

func _on_hp_changed(current: int, maximum: int) -> void:
	hp_bar.set_values(current, maximum)

## Sobrecarga de Memórias: a moldura da vida racha enquanto durar.
func _on_memories_changed() -> void:
	hp_bar.set_cracked(_player.memories.is_overloaded())

func _on_stamina_changed(current: float, maximum: float) -> void:
	stamina_bar.set_values(current, maximum)

## Com a Sombra do Eco viva a mana máxima é 2/3: a barra fica no tamanho cheio, com o último terço rachado.
func _on_mana_changed(current: int, maximum: int) -> void:
	var full := _player.full_max_mana() if is_instance_valid(_player) else maximum
	mana_bar.set_values(current, full)
	mana_bar.set_locked(full - maximum)

func _on_residual_recovered(_amount: int) -> void:
	hp_bar.flash()

## Lascas restantes; sem nenhuma, o ícone vira a lasca gasta (opaca e rachada).
## O máximo subiu (Veio de Âmbar): o ícone pulsa dourado.
func _on_shards_changed(current: int, maximum: int) -> void:
	if _belt != null and _belt.selected() != PlayerBelt.AMBER:
		_amber_max = maximum # mostrando um consumível: só guarda o máximo
		_charge_gauge.set_charge(0.0, false)
		return
	_charge_gauge.set_charge(_amber.charge_ratio() if _amber != null else 0.0, current < maximum)
	amber_label.text = str(current)
	amber_icon.texture = AMBER_ICON if current > 0 else AMBER_ICON_SPENT
	if _amber_max >= 0 and maximum > _amber_max:
		_pulse_amber()
	_amber_max = maximum

## Bater encheu um pouco a próxima lasca.
func _on_charge_changed(ratio: float) -> void:
	var on_amber := _belt == null or _belt.selected() == PlayerBelt.AMBER
	_charge_gauge.set_charge(ratio, on_amber and _amber.current_shards < _amber.max_shards)

## Uma lasca voltou lutando: o tubo pisca, o ícone dá um pulinho e toca o som (mesmo mostrando um consumível).
func _on_shard_recharged() -> void:
	_charge_gauge.flash()
	AudioManager.play(&"amber_recharge")
	if _belt == null or _belt.selected() == PlayerBelt.AMBER:
		amber_icon.pivot_offset = amber_icon.size / 2.0
		var tween := create_tween()
		tween.tween_property(amber_icon, "scale", Vector2.ONE * 1.35, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(amber_icon, "modulate", Color(1.7, 1.35, 0.8), 0.1)
		tween.tween_property(amber_icon, "scale", Vector2.ONE, 0.2)
		tween.parallel().tween_property(amber_icon, "modulate", Color.WHITE, 0.2)

## Pegou (ou queimou) Âmbar de Colosso: "+N" ao lado das lascas; ao pegar, dá um pulinho.
## Trocou o item do cinto (ou a quantidade mudou).
func _on_belt_changed() -> void:
	var item := _belt.selected()
	_switch_prompt.visible = _belt.slots().size() > 1
	if item == PlayerBelt.AMBER:
		amber_icon.custom_minimum_size = Vector2(18, 30)
		_on_shards_changed(_belt.player.amber.current_shards, _belt.player.amber.max_shards)
		_raw_label.visible = _belt.player.amber.raw > 0
		return
	if item == PlayerBelt.EMPTY: # tirou tudo do cinto
		amber_icon.texture = null
		amber_label.text = ""
		_raw_label.visible = false
		return
	var data := ConsumableData.find(item)
	amber_icon.custom_minimum_size = Vector2(24, 30)
	amber_icon.texture = data.icon if data != null else null
	amber_label.text = str(_belt.count(item))
	_raw_label.visible = false

func _on_raw_changed(count: int) -> void:
	var grew := count > int(_raw_label.text.trim_prefix("+")) or not _raw_label.visible
	_raw_label.visible = count > 0 and (_belt == null or _belt.selected() == PlayerBelt.AMBER)
	_raw_label.text = "+%d" % count
	if count > 0 and grew:
		_raw_label.pivot_offset = _raw_label.size / 2.0
		var tween := create_tween()
		tween.tween_property(_raw_label, "scale", Vector2.ONE * 1.7, 0.12)
		tween.tween_property(_raw_label, "scale", Vector2.ONE, 0.25)

func _pulse_amber() -> void:
	amber_icon.pivot_offset = amber_icon.size / 2.0
	var tween := create_tween()
	for i in 3:
		tween.tween_property(amber_icon, "scale", Vector2.ONE * 1.6, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(amber_icon, "modulate", Color(1.8, 1.4, 0.8), 0.14)
		tween.tween_property(amber_icon, "scale", Vector2.ONE, 0.22)
		tween.parallel().tween_property(amber_icon, "modulate", Color.WHITE, 0.22)

## Ganhou eco: o número conta até o valor novo. Perdeu (morte): muda na hora.
func _on_eco_changed(amount: int) -> void:
	if _eco_tween:
		_eco_tween.kill()
	if amount < _shown_eco:
		_set_shown_eco(amount)
		return
	_eco_tween = create_tween()
	_eco_tween.tween_method(_set_shown_eco, _shown_eco, amount, eco_count_time)

func _set_shown_eco(value: int) -> void:
	_shown_eco = value
	eco_label.text = str(value)

func _on_eco_lost(_amount: int, _position: Vector2) -> void:
	_set_crystal_lit(false)

func _on_eco_recovered(_amount: int) -> void:
	_set_crystal_lit(true)

## Cristal apagado = há eco seu esperando na sombra.
func _set_crystal_lit(lit: bool) -> void:
	crystal_glow.visible = lit
	medallion.self_modulate = Color(1, 1, 1) if lit else Color(0.55, 0.58, 0.62)

func _start_glow_pulse() -> void:
	_glow_tween = create_tween().set_loops()
	_glow_tween.tween_property(crystal_glow, "modulate:a", 0.45, 1.4).set_trans(Tween.TRANS_SINE)
	_glow_tween.tween_property(crystal_glow, "modulate:a", 1.0, 1.4).set_trans(Tween.TRANS_SINE)

func _on_active_spell_changed(spell: MemoryData, player: Player) -> void:
	spell_icon.texture = spell.icon if spell != null else null
	if spell == null:
		spell_label.text = ""
		return
	var can_switch := player.memories.equipped_spells().size() > 1
	spell_label.text = Lang.t(spell.display_name) + ("  [R]" if can_switch else "")
