extends SceneTree

## Teste automático dos ícones de teclado/controle (placas de tutorial e avisos).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/input_glyph_check.gd
## Confere:
## - InputDevice: botão ou analógico do controle liga o modo controle; tecla ou clique volta ao teclado;
##   analógico quase parado (deriva) não troca;
## - InputGlyph.describe: cada ação das placas mostra a tecla certa (com arte quando existe) e o botão
##   certo do controle (A, RB, RT, LB, X, B, Y, analógico ↓);
## - ActionPrompt: no controle, Andar (move_left + move_right) vira um analógico só com setas ← →;
##   `gamepad_actions` troca a ação no controle (tela de habilidade: J no teclado, A no controle);
## - TutorialHint: a placa troca o ícone e ajusta o tamanho quando o aparelho muda;
## - Âncora, porta e lápide mostram E no teclado e Y no controle.
## Sem tipos do jogo (ver room_transition_check.gd).

const GLYPH := "res://scripts/ui/input_glyph.gd"
const PROMPT := "res://scripts/ui/action_prompt.gd"
const HINT := "res://scenes/world/tutorial_hint.tscn"
const PROMPT_SCENES := ["res://scenes/world/checkpoint.tscn", "res://scenes/world/one_way_door.tscn", "res://scenes/world/lore_stone.tscn"]
# InputGlyph.Kind
const TEXTURE := 0
const KEY := 1
const FACE := 2
const SHOULDER := 3
const TRIGGER := 4
const STICK := 5

var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var device: Node = root.get_node("InputDevice")
	var glyph_script: GDScript = load(GLYPH)

	# --- InputDevice
	device.call("set_gamepad", false)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	Input.parse_input_event(pad)
	await process_frame
	await process_frame
	check(device.get("using_gamepad") == true, "botão do controle liga o modo controle")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_J
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	check(device.get("using_gamepad") == false, "tecla volta ao modo teclado")
	var drift := InputEventJoypadMotion.new()
	drift.axis = JOY_AXIS_LEFT_X
	drift.axis_value = 0.2
	Input.parse_input_event(drift)
	await process_frame
	check(device.get("using_gamepad") == false, "deriva do analógico (0,2) não troca")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.9
	Input.parse_input_event(stick)
	await process_frame
	check(device.get("using_gamepad") == true, "analógico inclinado liga o modo controle")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	Input.parse_input_event(click)
	await process_frame
	check(device.get("using_gamepad") == false, "clique do mouse volta ao modo teclado")
	device.call("set_gamepad", false)

	# --- describe: teclado
	var keyboard := {
		&"jump": [TEXTURE, "Espaço"], &"attack": [TEXTURE, "J"], &"move_left": [TEXTURE, "A"],
		&"heavy_attack": [KEY, "L"], &"parry": [KEY, "U"], &"heal": [KEY, "Q"], &"move_down": [KEY, "S"],
		&"cast_spell": [TEXTURE, "K"], &"interact": [TEXTURE, "E"], &"dash": [TEXTURE, "Shift"],
	}
	for action: StringName in keyboard:
		var info: Dictionary = glyph_script.call("describe", action, false)
		check(info.kind == keyboard[action][0] and info.label == keyboard[action][1],
			"teclado %s = %s (%s)" % [action, keyboard[action][1], info.label])
	# --- describe: controle
	var gamepad := {
		&"jump": [FACE, "A"], &"attack": [SHOULDER, "RB"], &"heavy_attack": [TRIGGER, "RT"],
		&"parry": [SHOULDER, "LB"], &"dash": [TRIGGER, "LT"], &"heal": [FACE, "X"],
		&"cast_spell": [FACE, "B"], &"interact": [FACE, "Y"], &"move_down": [STICK, "L"],
	}
	for action: StringName in gamepad:
		var info: Dictionary = glyph_script.call("describe", action, true)
		check(info.kind == gamepad[action][0] and info.label == gamepad[action][1],
			"controle %s = %s (%s)" % [action, gamepad[action][1], info.label])
	var down: Dictionary = glyph_script.call("describe", &"move_down", true)
	check(down.direction == Vector2.DOWN, "golpe para baixo: analógico com seta para baixo")
	check(glyph_script.call("describe", &"acao_que_nao_existe", true).label == "?", "ação inexistente aparece como ?")

	# --- ActionPrompt
	var prompt: HBoxContainer = (load(PROMPT) as GDScript).new()
	prompt.set("actions", [&"move_left", &"move_right"] as Array[StringName])
	root.add_child(prompt)
	await process_frame
	check(prompt.call("describe_shown") == ["TEXTURE:A", "TEXTURE:D"], "Andar no teclado: [A][D] (%s)" % [prompt.call("describe_shown")])
	device.call("set_gamepad", true)
	await process_frame
	check(prompt.call("describe_shown") == ["STICK:L<>"], "Andar no controle: um analógico ← → (%s)" % [prompt.call("describe_shown")])
	device.call("set_gamepad", false)
	prompt.queue_free()

	var confirm: HBoxContainer = (load(PROMPT) as GDScript).new()
	confirm.set("actions", [&"attack"] as Array[StringName])
	confirm.set("gamepad_actions", [&"jump"] as Array[StringName])
	root.add_child(confirm)
	await process_frame
	check(confirm.call("describe_shown") == ["TEXTURE:J"], "Continuar no teclado: J")
	device.call("set_gamepad", true)
	await process_frame
	check(confirm.call("describe_shown") == ["FACE:A"], "Continuar no controle: A")
	device.call("set_gamepad", false)
	confirm.queue_free()

	# --- TutorialHint
	var hint: Node2D = (load(HINT) as PackedScene).instantiate()
	hint.set("actions", [&"move_down", &"attack"] as Array[StringName])
	hint.set("text", "No ar: golpe para baixo")
	root.add_child(hint)
	await process_frame
	await process_frame
	var hint_prompt: Node = _find_prompt(hint)
	check(hint_prompt != null and hint_prompt.call("describe_shown") == ["KEY:S", "TEXTURE:J"], "placa no teclado: [S][J]")
	var plate: Control = hint.get_node("Sign").get_child(0)
	var keyboard_width := plate.size.x
	device.call("set_gamepad", true)
	await process_frame
	await process_frame
	check(hint_prompt.call("describe_shown") == ["STICK:L", "SHOULDER:RB"], "placa no controle: analógico ↓ + RB (%s)" % [hint_prompt.call("describe_shown")])
	check(not is_equal_approx(plate.size.x, keyboard_width), "a placa muda de tamanho junto (%.0f → %.0f)" % [keyboard_width, plate.size.x])
	var row: Control = hint.get_node("Sign").get_child(1)
	check(is_equal_approx(row.position.x, -row.size.x / 2.0), "fileira continua centralizada")
	device.call("set_gamepad", false)
	hint.queue_free()

	# --- Âncora, porta, lápide: E / Y
	for path: String in PROMPT_SCENES:
		var node: Node = (load(path) as PackedScene).instantiate()
		root.add_child(node)
		await process_frame
		var key_prompt: Node = node.get_node("Prompt/Key")
		check(key_prompt.call("describe_shown") == ["TEXTURE:E"], "%s: E no teclado" % path.get_file())
		device.call("set_gamepad", true)
		await process_frame
		check(key_prompt.call("describe_shown") == ["FACE:Y"], "%s: Y no controle" % path.get_file())
		device.call("set_gamepad", false)
		node.queue_free()
		await process_frame

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _find_prompt(node: Node) -> Node:
	for child: Node in node.get_children():
		if child.has_method("describe_shown"):
			return child
		var found := _find_prompt(child)
		if found != null:
			return found
	return null
