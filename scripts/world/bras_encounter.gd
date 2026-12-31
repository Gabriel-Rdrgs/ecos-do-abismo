extends Node2D
class_name BrasEncounter

## Brás, o Invicto (docs/01_game_design/npcs_interativos.md §1.3):
## A figura cômica do jogo — sempre em apuros, jura que nunca caiu e dita os "Preceitos de Brás".
## Modos:
## - "vila", "cavernas", "pantano": Brás está preso (frame 1 se debatendo); golpear a armadilha o solta,
##   ele salta para a pose heroica (frame 0), nega precisar de ajuda, dita um Preceito e libera o item
##   `preceitos_de_bras` no inventário. Ao voltar à sala depois de salvo, já partiu para se gabar no Santuário.
## - "santuario": aparece na Praça do Santuário após ser salvo pelo menos 1 vez (`preceitos_de_bras`),
##   estufando o peito e mudando o discurso conforme quantas vezes (1, 2 ou 3) você o salvou.

signal rescued(mode: String)

const SHEET: Texture2D = preload("res://assets/sprites/npc/bras_sheet.png")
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
var _trap_overlay: Node2D
var _hurt_box: HurtBox
var _talk_area: Area2D
var _prompt: WorldPrompt
var _player: Player = null
var _box: DialogBox = null
var _time: float = 0.0
var _base_scale := Vector2(0.42, 0.42)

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

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = SHEET
	_sprite.hframes = 2
	_sprite.vframes = 1
	_sprite.frame = 1 if trapped else 0
	_sprite.flip_h = face_left
	_sprite.scale = _base_scale
	_sprite.offset = Vector2(0, -88) # ancorado pelos pés
	add_child(_sprite)

	if trapped:
		_trap_overlay = Node2D.new()
		_trap_overlay.name = "Armadilha"
		_trap_overlay.draw.connect(_draw_trap)
		add_child(_trap_overlay)

		_hurt_box = HurtBox.new()
		_hurt_box.name = "HurtBox"
		_hurt_box.collision_layer = 8 # Layer 4 (Enemy HurtBox — golpe do player acerta)
		_hurt_box.collision_mask = 0
		var hshape := CollisionShape2D.new()
		var hrect := RectangleShape2D.new()
		hrect.size = Vector2(64, 72)
		hshape.shape = hrect
		hshape.position = Vector2(0, -36)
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
	trect.size = Vector2(128, 96)
	tshape.shape = trect
	tshape.position = Vector2(0, -48)
	_talk_area.add_child(tshape)
	_talk_area.body_entered.connect(_on_body_entered)
	_talk_area.body_exited.connect(_on_body_exited)
	add_child(_talk_area)

	_prompt = PROMPT_SCENE.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -96)
	_prompt.visible = false
	add_child(_prompt)

func _process(delta: float) -> void:
	_time += delta
	if _sprite == null:
		return
	if trapped:
		# Se debatendo de forma cômica em 60 FPS
		_sprite.rotation = sin(_time * 13.5) * 0.14
		_sprite.position.y = -10.0 + sin(_time * 9.0) * 3.5
		var sq := 1.0 + sin(_time * 13.5) * 0.04
		_sprite.scale = Vector2(_base_scale.x * sq, _base_scale.y / sq)
		if _trap_overlay != null:
			_trap_overlay.queue_redraw()
	else:
		_sprite.rotation = lerpf(_sprite.rotation, 0.0, minf(delta * 10.0, 1.0))
		_sprite.position.y = lerpf(_sprite.position.y, 0.0, minf(delta * 10.0, 1.0))
		var rate := 3.4 if _box != null else 2.2
		var b := sin(_time * rate) * (0.028 if _box != null else 0.018)
		_sprite.scale = Vector2(_base_scale.x * (1.0 - b * 0.5), _base_scale.y * (1.0 + b))

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or trapped or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk()

func _on_trap_hit(_parts: Dictionary, _source: Vector2, _posture: float, _heavy: bool) -> void:
	if not trapped:
		return
	hits_left -= 1
	_spawn_burst(Color(0.82, 0.72, 0.58) if mode == "vila" else (Color(0.55, 0.88, 0.96) if mode == "cavernas" else Color(0.55, 0.78, 0.44)))
	GameFeel.hitstop(0.05)
	GameFeel.shake(3.5, 0.14)
	AudioManager.play(&"vale_pedra_quebra" if mode != "pantano" else &"pantano_prop_quebra", global_position)
	if hits_left > 0:
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color(1.5, 1.5, 1.5), 0.05)
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
		return
	rescue()

## Solta o Brás (também chamado pelos testes), grava a flag, libera os Preceitos e abre a fala cômica.
func rescue() -> void:
	if not trapped:
		return
	trapped = false
	if _hurt_box != null:
		_hurt_box.queue_free()
		_hurt_box = null
	if _trap_overlay != null:
		_trap_overlay.queue_free()
		_trap_overlay = null
	_sprite.frame = 0
	_sprite.position.y = -28.0
	var tw := create_tween()
	tw.tween_property(_sprite, "position:y", 0.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var flag := _save_flag()
	var had_book := GameManager.has_flag(PRECEITOS_FLAG)
	if flag != "":
		GameManager.set_flag(flag)
	GameManager.set_flag(PRECEITOS_FLAG)
	GameManager.save_progress()
	rescued.emit(mode)

	var menu := get_tree().get_first_node_in_group("rest_menu")
	if menu != null and menu.has_method("show_banner"):
		menu.call("show_banner",
			"Preceitos de Brás" if not had_book else "Novo Preceito de Brás",
			"Guardado em Objetos no inventário")
	talk()

func talk() -> void:
	if _box != null:
		return
	if _prompt != null:
		_prompt.visible = false
	if _player != null:
		_sprite.flip_h = _player.global_position.x < global_position.x
	var data := DialogData.new()
	data.speaker = "Brás, o Invicto"
	data.lines = _lines_for_mode()
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_dialog_closed, CONNECT_ONE_SHOT)

func _on_dialog_closed() -> void:
	_box = null
	_refresh_prompt()

func _lines_for_mode() -> PackedStringArray:
	match mode:
		"vila":
			return PackedStringArray([
				"Ei! Quem pediu para cortar a minha corda?! Eu estava testando a resistência do nó!",
				"Um guerreiro invicto como eu não fica preso — eu estava apenas descansando a estratégia de cabeça para baixo.",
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

func _draw_trap() -> void:
	# Envoltório pintado orgânico (corda/cristal/raízes) com textura pintada
	var col := Color(0.68, 0.54, 0.36, 0.85)
	if mode == "cavernas":
		col = Color(0.50, 0.85, 0.96, 0.72)
	elif mode == "pantano":
		col = Color(0.36, 0.56, 0.28, 0.88)
	var wobble := sin(_time * 13.5) * 2.5
	_trap_overlay.draw_texture_rect(TEX_MIST, Rect2(-36.0 + wobble, -62.0, 72.0, 62.0), false, col)
	_trap_overlay.draw_texture_rect(TEX_SPARK, Rect2(-30.0 - wobble, -46.0, 60.0, 18.0), false, col.lightened(0.2))

func _spawn_burst(col: Color) -> void:
	var p := CPUParticles2D.new()
	p.texture = TEX_SPARK
	p.position = global_position + Vector2(0, -36)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 14
	p.lifetime = 0.45
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2(0, 260)
	p.initial_velocity_min = 70.0
	p.initial_velocity_max = 180.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.12
	p.color = col
	p.finished.connect(p.queue_free)
	get_parent().add_child(p)
	p.emitting = true

func _refresh_prompt() -> void:
	if _prompt == null or _player == null or _box != null:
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
