extends SceneTree

## Teste automático do layout de controle (estilo Souls, decisão do dev em 16/12).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/controls_check.gd
## Confere, no Mapa de entrada (project.godot):
## - cada ação tem a tecla e o botão de controle combinados (tabela abaixo);
## - o direcional não move mais o personagem (é troca de magia / item); o analógico esquerdo move;
## - nenhum botão do controle está em duas ações de jogo ao mesmo tempo;
## e no jogo: direcional ↑ / ↓ trocam a magia para a frente e para trás.
## Sem tipos do jogo (ver room_transition_check.gd).

const KEY := 0
const BUTTON := 1
const AXIS := 2
# Xbox: A 0, B 1, X 2, Y 3, Select 4, Start 6, LB 9, RB 10, direcional ↑ 11 ↓ 12 ← 13 → 14; LT eixo 4, RT eixo 5
const LAYOUT := {
	"jump": [[KEY, KEY_SPACE], [BUTTON, JOY_BUTTON_A]],
	"attack": [[KEY, KEY_J], [BUTTON, JOY_BUTTON_RIGHT_SHOULDER]],
	"heavy_attack": [[KEY, KEY_L], [AXIS, JOY_AXIS_TRIGGER_RIGHT]],
	"dash": [[KEY, KEY_SHIFT], [AXIS, JOY_AXIS_TRIGGER_LEFT]],
	"parry": [[KEY, KEY_U], [BUTTON, JOY_BUTTON_LEFT_SHOULDER]],
	"cast_spell": [[KEY, KEY_K], [BUTTON, JOY_BUTTON_B]],
	"heal": [[KEY, KEY_Q], [BUTTON, JOY_BUTTON_X]],
	"interact": [[KEY, KEY_E], [BUTTON, JOY_BUTTON_Y]],
	"switch_spell": [[KEY, KEY_R], [BUTTON, JOY_BUTTON_DPAD_UP]],
	"switch_spell_prev": [[BUTTON, JOY_BUTTON_DPAD_DOWN]],
	"switch_item": [[KEY, KEY_F], [BUTTON, JOY_BUTTON_DPAD_RIGHT]],
	"switch_item_prev": [[BUTTON, JOY_BUTTON_DPAD_LEFT]],
	"pause": [[KEY, KEY_ESCAPE], [BUTTON, JOY_BUTTON_START]],
	"inventory": [[KEY, KEY_TAB], [BUTTON, JOY_BUTTON_BACK]],
}
const MOVES := ["move_left", "move_right", "move_up", "move_down"]
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_layout()
	_check_moves()
	_check_no_duplicates()
	await _check_spell_cycle()
	print("FALHAS: %d" % fails)
	quit(fails)

func _has(action: String, kind: int, code: int) -> bool:
	if not InputMap.has_action(action):
		return false
	for e: InputEvent in InputMap.action_get_events(action):
		match kind:
			KEY:
				if e is InputEventKey and (e as InputEventKey).physical_keycode == code:
					return true
			BUTTON:
				if e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == code:
					return true
			AXIS:
				if e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis == code and (e as InputEventJoypadMotion).axis_value > 0.0:
					return true
	return false

func _check_layout() -> void:
	for action: String in LAYOUT:
		for pair: Array in LAYOUT[action]:
			check(_has(action, pair[0], pair[1]), "%s: %s %d" % [action, ["tecla", "botão", "gatilho"][pair[0]], pair[1]])

func _check_moves() -> void:
	var dpad := false
	for action: String in MOVES:
		for e: InputEvent in InputMap.action_get_events(action):
			if e is InputEventJoypadButton:
				dpad = true
	check(not dpad, "o direcional não move o personagem (só o analógico esquerdo)")
	check(_has_stick("move_left", 0, -1.0) and _has_stick("move_right", 0, 1.0)
		and _has_stick("move_up", 1, -1.0) and _has_stick("move_down", 1, 1.0), "o analógico esquerdo move nas 4 direções")

func _has_stick(action: String, axis: int, value: float) -> bool:
	for e: InputEvent in InputMap.action_get_events(action):
		if e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis == axis and signf((e as InputEventJoypadMotion).axis_value) == value:
			return true
	return false

func _check_no_duplicates() -> void:
	var seen := {}
	var dup := []
	for action: String in LAYOUT.keys() + MOVES:
		for e: InputEvent in InputMap.action_get_events(action):
			var id := ""
			if e is InputEventJoypadButton:
				id = "b%d" % (e as InputEventJoypadButton).button_index
			elif e is InputEventJoypadMotion:
				id = "a%d%s" % [(e as InputEventJoypadMotion).axis, "+" if (e as InputEventJoypadMotion).axis_value > 0 else "-"]
			if id.is_empty():
				continue
			if seen.has(id):
				dup.append("%s/%s" % [seen[id], action])
			seen[id] = action
	check(dup.is_empty(), "nenhum botão do controle em duas ações %s" % [dup])

func _check_spell_cycle() -> void:
	root.get_node("GameManager").new_game()
	change_scene_to_file("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	await create_timer(0.8).timeout
	var memories: Node = current_scene.get_node("Player").get("memories")
	# só a troca importa aqui (espaço e requisitos de memória têm outro teste)
	var both: Array[String] = ["dardo_de_eco", "lanca_cristalina"]
	memories.set("known", both.duplicate())
	memories.set("equipped", both.duplicate())
	var first: Resource = memories.call("active_spell")
	memories.call("cycle_spell")
	var second: Resource = memories.call("active_spell")
	memories.call("cycle_spell", -1)
	var back: Resource = memories.call("active_spell")
	check(first != second and back == first, "↑ troca para a próxima magia e ↓ volta para a anterior")
