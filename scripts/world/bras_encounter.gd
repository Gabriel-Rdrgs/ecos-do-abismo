extends Node2D
class_name BrasEncounter

## Brás, o Invicto (docs/01_game_design/npcs_interativos.md §1.3):
## Encontro cômico sóbrio no tom de Dark Souls / Hollow Knight:
## - "vila", "cavernas", "pantano": Brás está preso no chão (nunca flutuando!) por um prop real do bioma
##   (cordas/madeira, cristal ou raízes). Golpear a armadilha a estilhaça; Brás se recompõe no chão,
##   pousa firme com poeira pintada e só então abre o diálogo ditando seus Preceitos.
## - "santuario": aparece na Praça do Santuário após ser salvo pelo menos 1 vez (`preceitos_de_bras`).
## - Suporte nativo às tiras completas (`bras_idle_tira.png`, `bras_talk_tira.png`, `bras_trapped_tira.png`,
##   `bras_free_tira.png`) e props dedicados (`bras_armadilha_*.png`), com fallback limpo enquanto não chegam.

signal rescued(mode: String)

const SHEET_FALLBACK: Texture2D = preload("res://assets/sprites/npc/bras_sheet.png")
const STRIP_IDLE := "res://assets/sprites/npc/bras_idle_tira.png"
const STRIP_TALK := "res://assets/sprites/npc/bras_talk_tira.png"
const STRIP_TRAPPED := "res://assets/sprites/npc/bras_trapped_tira.png"
const STRIP_FREE := "res://assets/sprites/npc/bras_free_tira.png"

const TRAP_ART := {
	"vila": "res://assets/sprites/npc/bras_armadilha_cordas.png",
	"cavernas": "res://assets/sprites/npc/bras_armadilha_cristal.png",
	"pantano": "res://assets/sprites/npc/bras_armadilha_raizes.png",
}
const TRAP_FALLBACK := {
	"vila": "res://assets/sprites/world/vila/deco_lenha.png",
	"cavernas": "res://assets/sprites/world/ruinas/deco_cristais.png",
	"pantano": "res://assets/sprites/world/pantano/pantano_porta_raiz.png",
}

const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
const TEX_MIST: Texture2D = preload("res://assets/vfx/vfx_nevoa_rastro.png")
const PRECEITOS_FLAG := "preceitos_de_bras"
const SAVE_FLAGS := {
	"vila": "bras_salvo_vila",
	"cavernas": "bras_salvo_cavernas",
	"pantano": "bras_salvo_pantano",
}

@export_enum("vila", "cavernas", "pantano", "santuario") var mode: String = "vila"
@export var hits_to_free: int = 1
@export var face_left: bool = false

var trapped: bool = true
var hits_left: int = 1

var _sprite: Sprite2D
var _trap_sprite: Sprite2D
var _hurt_box: HurtBox
var _talk_area: Area2D
var _prompt: WorldPrompt
var _player: Player = null
var _box: DialogBox = null
var _time: float = 0.0
var _anim_state: StringName = &"idle"
var _anim_frame: int = 0
var _anim_accum: float = 0.0
var _recovering: bool = false
var _strips: Dictionary = {}
var _base_scale := Vector2(0.38, 0.38)

func _ready() -> void:
	if mode == "santuario":
		if not GameManager.has_flag(PRECEITOS_FLAG):
			queue_free()
			return
		trapped = false
	else:
		var flag := _save_flag()
		if flag != "" and GameManager.has_flag(flag):
			queue_free()
			return
		trapped = true
		hits_left = maxi(hits_to_free, 1)

	_load_strips()

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.flip_h = face_left
	add_child(_sprite)
	_apply_anim(&"trapped" if trapped else &"idle")
	GroundShadow.attach(self, 46.0, 10.0, 0.0, 0.46)

	if trapped:
		_setup_trap_prop()

		_hurt_box = HurtBox.new()
		_hurt_box.name = "HurtBox"
		_hurt_box.collision_layer = 8 # Layer 4 (Enemy HurtBox — golpe do player acerta)
		_hurt_box.collision_mask = 0
		var hshape := CollisionShape2D.new()
		var hrect := RectangleShape2D.new()
		hrect.size = Vector2(56, 68)
		hshape.shape = hrect
		hshape.position = Vector2(0, -34)
		_hurt_box.add_child(hshape)
		_hurt_box.hit.connect(_on_trap_hit)
		add_child(_hurt_box)

	_talk_area = Area2D.new()
	_talk_area.name = "TalkArea"
	_talk_area.collision_layer = 0
	_talk_area.collision_mask = 1
	_talk_area.monitorable = false
	var tshape := CollisionShape2D.new()
	var trect := RectangleShape2D.new()
	trect.size = Vector2(116, 92)
	tshape.shape = trect
	tshape.position = Vector2(0, -46)
	_talk_area.add_child(tshape)
	_talk_area.body_entered.connect(_on_body_entered)
	_talk_area.body_exited.connect(_on_body_exited)
	add_child(_talk_area)

	_prompt = PROMPT_SCENE.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -88)
	_prompt.visible = false
	add_child(_prompt)

func _load_strips() -> void:
	for key: StringName in [&"idle", &"talk", &"trapped", &"free"]:
		var path := ""
		match key:
			&"idle": path = STRIP_IDLE
			&"talk": path = STRIP_TALK
			&"trapped": path = STRIP_TRAPPED
			&"free": path = STRIP_FREE
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				_strips[key] = tex

func _apply_anim(state: StringName) -> void:
	_anim_state = state
	_anim_frame = 0
	_anim_accum = 0.0
	if _strips.has(state):
		var tex: Texture2D = _strips[state]
		_sprite.texture = tex
		_sprite.hframes = 4
		_sprite.vframes = 1
		_sprite.frame = 0
		var cell_h := float(tex.get_height())
		var s := 74.0 / maxf(cell_h, 1.0)
		_base_scale = Vector2(s, s)
		_sprite.scale = _base_scale
		_sprite.offset = Vector2(0.0, -cell_h * 0.5 + 8.0)
	else:
		_sprite.texture = SHEET_FALLBACK
		_sprite.hframes = 2
		_sprite.vframes = 1
		_sprite.frame = 1 if state == &"trapped" else 0
		var cell_h := float(SHEET_FALLBACK.get_height())
		var s := 72.0 / maxf(cell_h, 1.0)
		_base_scale = Vector2(s, s)
		_sprite.scale = _base_scale
		_sprite.offset = Vector2(0.0, -cell_h * 0.5 + 14.0)

func _setup_trap_prop() -> void:
	var path := str(TRAP_ART.get(mode, ""))
	var tex: Texture2D = null
	var is_custom := false
	if path != "" and ResourceLoader.exists(path):
		tex = load(path) as Texture2D
		is_custom = tex != null
	if tex == null:
		var fb := str(TRAP_FALLBACK.get(mode, ""))
		if fb != "" and ResourceLoader.exists(fb):
			tex = load(fb) as Texture2D
	if tex == null:
		return
	_trap_sprite = Sprite2D.new()
	_trap_sprite.name = "Armadilha"
	_trap_sprite.texture = tex
	_trap_sprite.z_index = 1
	var target_h := 54.0 if is_custom else 42.0
	var s := target_h / maxf(float(tex.get_height()), 1.0)
	_trap_sprite.scale = Vector2(s, s)
	_trap_sprite.position = Vector2(0.0, -target_h * 0.5 + 4.0)
	if not is_custom:
		if mode == "cavernas":
			_trap_sprite.modulate = Color(0.72, 0.94, 1.0, 0.84)
		elif mode == "pantano":
			_trap_sprite.modulate = Color(0.68, 0.78, 0.62, 0.92)
		else:
			_trap_sprite.modulate = Color(0.84, 0.78, 0.72, 0.95)
	add_child(_trap_sprite)

func _process(delta: float) -> void:
	_time += delta
	if _sprite == null:
		return
	# Avança quadros se estiver usando a folha completa de 4 quadros
	if _strips.has(_anim_state):
		var fps := 8.0 if _anim_state == &"free" else (6.0 if _anim_state != &"idle" else 4.5)
		_anim_accum += delta * fps
		while _anim_accum >= 1.0:
			_anim_accum -= 1.0
			if _anim_state == &"free":
				if _anim_frame < 3:
					_anim_frame += 1
				else:
					_apply_anim(&"talk" if _box != null else &"idle")
			else:
				_anim_frame = (_anim_frame + 1) % 4
		_sprite.frame = _anim_frame

	if trapped:
		# Esforço sutil e ritmado com os pés firmes no chão (nunca flutuando nem girando)
		var pulse := maxf(sin(_time * 3.4), 0.0)
		var tug := pow(pulse, 4.0)
		_sprite.rotation = sin(_time * 14.0) * 0.035 * tug
		_sprite.position.y = 0.0
		_sprite.scale = Vector2(_base_scale.x * (1.0 + tug * 0.04), _base_scale.y * (1.0 - tug * 0.03))
		if _trap_sprite != null:
			_trap_sprite.rotation = _sprite.rotation * 0.45
	elif not _recovering:
		_sprite.rotation = lerpf(_sprite.rotation, 0.0, minf(delta * 12.0, 1.0))
		_sprite.position.y = lerpf(_sprite.position.y, 0.0, minf(delta * 12.0, 1.0))
		var rate := 3.0 if _box != null else 2.0
		var b := sin(_time * rate) * (0.022 if _box != null else 0.014)
		_sprite.scale = Vector2(_base_scale.x * (1.0 - b * 0.4), _base_scale.y * (1.0 + b))

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or trapped or _recovering or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk()

func _on_trap_hit(_parts: Dictionary, _source: Vector2, _posture: float, _heavy: bool) -> void:
	if not trapped:
		return
	hits_left -= 1
	_spawn_burst(Color(0.76, 0.64, 0.48) if mode == "vila" else (Color(0.55, 0.88, 0.96) if mode == "cavernas" else Color(0.50, 0.72, 0.40)))
	GameFeel.hitstop(0.05)
	GameFeel.shake(3.0, 0.14)
	AudioManager.play(&"vale_pedra_quebra" if mode != "pantano" else &"pantano_prop_quebra", global_position)
	if hits_left > 0:
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color(1.4, 1.4, 1.4), 0.05)
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
		if _trap_sprite != null:
			var ttw := create_tween()
			ttw.tween_property(_trap_sprite, "modulate", Color(1.5, 1.5, 1.5), 0.05)
			ttw.tween_property(_trap_sprite, "modulate", Color.WHITE, 0.12)
		return
	rescue()

## Solta o Brás, grava as flags imediatamente, recompõe a pose firme no chão e só então abre o diálogo.
func rescue() -> void:
	if not trapped:
		return
	trapped = false
	_recovering = true
	if _prompt != null:
		_prompt.visible = false
	if _hurt_box != null:
		_hurt_box.queue_free()
		_hurt_box = null
	if _trap_sprite != null:
		_trap_sprite.queue_free()
		_trap_sprite = null

	var flag := _save_flag()
	var had_book := GameManager.has_flag(PRECEITOS_FLAG)
	if flag != "":
		GameManager.set_flag(flag)
	GameManager.set_flag(PRECEITOS_FLAG)
	GameManager.save_progress()
	rescued.emit(mode)

	if _player != null:
		_sprite.flip_h = _player.global_position.x < global_position.x

	_apply_anim(&"free" if _strips.has(&"free") else &"idle")
	_sprite.rotation = 0.0
	_sprite.position.y = 0.0
	_spawn_dust()

	# Pequena recomposição firme no chão antes de pausar o jogo para o diálogo (nunca congela no ar!)
	var tw := create_tween()
	tw.tween_property(_sprite, "scale", Vector2(_base_scale.x * 1.14, _base_scale.y * 0.86), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_sprite, "scale", Vector2(_base_scale.x * 0.96, _base_scale.y * 1.05), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_sprite, "scale", _base_scale, 0.12)
	tw.tween_callback(func() -> void:
		_recovering = false
		var menu := get_tree().get_first_node_in_group("rest_menu")
		if menu != null and menu.has_method("show_banner"):
			menu.call("show_banner",
				"Preceitos de Brás" if not had_book else "Novo Preceito de Brás",
				"Guardado em Objetos no inventário")
		talk()
	)

func talk() -> void:
	if _box != null:
		return
	if _prompt != null:
		_prompt.visible = false
	if _player != null:
		_sprite.flip_h = _player.global_position.x < global_position.x
	if _strips.has(&"talk"):
		_apply_anim(&"talk")
	var data := DialogData.new()
	data.speaker = "Brás, o Invicto"
	data.lines = _lines_for_mode()
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_dialog_closed, CONNECT_ONE_SHOT)

func _on_dialog_closed() -> void:
	_box = null
	if _strips.has(&"idle"):
		_apply_anim(&"idle")
	_refresh_prompt()

func _lines_for_mode() -> PackedStringArray:
	match mode:
		"vila":
			return PackedStringArray([
				"Ei! Quem pediu para cortar a minha corda?! Eu estava testando a resistência do nó!",
				"Um guerreiro invicto como eu não fica preso — eu estava apenas descansando a estratégia rente ao chão.",
				"Anote aí, novato — Preceito 1 de Brás: 'Nunca diga que caiu. Diga que inspecionou o chão de perto.'",
				"Agora licença, tenho lendas para vencer lá no Santuário!"
			])
		"cavernas":
			return PackedStringArray([
				"Ah, ótimo! Você estragou a minha meditação em formato de prisma!",
				"Aquele cristal tentou me prender, mas eu já estava prestes a derrotá-lo usando apenas o poder do meu olhar severo.",
				"Escute bem — Preceito 4 de Brás: 'Quem olha para trás vê o próprio passado. Por isso eu ando de costas.'",
				"Não precisa agradecer pela lição gratuita!"
			])
		"pantano":
			return PackedStringArray([
				"Cuidado com essa lâmina! Eu estava fazendo uma emboscada subterrânea contra o rei dos fungos!",
				"Essas raízes? Eram camuflagem tática. Os sapos já estavam tremendo só de sentir a minha aura imóvel.",
				"Grave isto — Preceito 12 de Brás: 'Se o chão te engole, finja que era um túnel secreto.'",
				"Nos vemos na Praça! Se conseguir me alcançar, claro."
			])
		_:
			var n := rescued_count()
			if n >= 3:
				return PackedStringArray([
					"Três regiões inteiras já conhecem o nome de Brás, o Invicto! Vila, Cavernas, Pântano — tudo resolvido por mim!",
					"Você apareceu nos momentos finais das minhas vitórias, admito. Boa plateia!",
					"Leia sempre os meus Preceitos no seu inventário. Um dia, quem sabe, você chega perto da minha metade."
				])
			elif n == 2:
				return PackedStringArray([
					"Ah, meu fã número um! Já sobrevivi a cordas traiçoeiras e armadilhas de cristal sem um único arranhão!",
					"Se me vir imóvel em alguma outra área, não atrapalhe — é apenas a minha técnica secreta de concentração."
				])
			else:
				return PackedStringArray([
					"Bem-vindo à presença de Brás, o Invicto! Sim, o mesmo que dominou aquela armadilha na estrada sem suar!",
					"Guarde bem o caderninho de Preceitos. A cada expedição minha, a sabedoria só aumenta!"
				])

static func rescued_count() -> int:
	var n := 0
	for flag: String in SAVE_FLAGS.values():
		if GameManager.has_flag(flag):
			n += 1
	return n

func _save_flag() -> String:
	return str(SAVE_FLAGS.get(mode, ""))

func _spawn_burst(col: Color) -> void:
	var p := CPUParticles2D.new()
	p.light_mask = 0
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = unshaded
	p.texture = TEX_SPARK
	p.position = global_position + Vector2(0, -28)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 14
	p.lifetime = 0.42
	p.direction = Vector2.UP
	p.spread = 150.0
	p.gravity = Vector2(0, 280)
	p.initial_velocity_min = 65.0
	p.initial_velocity_max = 165.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.04
	p.scale_amount_max = 0.10
	p.color = col
	p.finished.connect(p.queue_free)
	get_parent().add_child(p)
	p.emitting = true

func _spawn_dust() -> void:
	var p := CPUParticles2D.new()
	p.light_mask = 0
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = unshaded
	p.texture = TEX_MIST
	p.position = global_position + Vector2(0, -4)
	p.z_index = 4
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 8
	p.lifetime = 0.45
	p.direction = Vector2.UP
	p.spread = 80.0
	p.gravity = Vector2(0, 40)
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.14
	p.color = Color(0.76, 0.74, 0.70, 0.55)
	p.finished.connect(p.queue_free)
	get_parent().add_child(p)
	p.emitting = true

func _refresh_prompt() -> void:
	if _prompt == null or _player == null or _box != null or _recovering:
		if _prompt != null:
			_prompt.visible = false
		return
	if trapped:
		_prompt.show_text("Golpeie para soltar", false)
	else:
		_prompt.show_text("Falar", true)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_refresh_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		if _prompt != null:
			_prompt.visible = false
