extends SceneTree

## Teste automático da capa da tela inicial.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/title_cover_check.gd
## Confere: a água abre o jogo; depois do fim (GameEnding) é o cálice, em qualquer save, e na 1ª vez a taça se enche;
## o menu fica em coluna na água e em linha no cálice, sempre dentro da tela, com um botão em foco.
## Sem tipos do jogo (ver room_transition_check.gd).

const TITLE := "res://scenes/ui/title_screen.tscn"
var fails := 0
var ending: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _open() -> void:
	change_scene_to_file(TITLE)
	await create_timer(0.4).timeout

func _wake() -> float:
	return float(((current_scene.get_node("Background") as TextureRect).material as ShaderMaterial).get_shader_parameter("wake"))

func _check_screen(file: String, column: bool) -> void:
	var art := (current_scene.get_node("Background") as TextureRect).texture.resource_path
	check(art.ends_with(file), "a pintura é %s" % file)
	var menu := current_scene.get_node("Menu") as BoxContainer
	check(menu.vertical == column, "o menu fica em %s" % ("coluna" if column else "linha"))
	for button: Button in menu.get_children():
		button.visible = true
	await process_frame
	await process_frame
	var screen := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	check(menu.get_children().all(func(b: Button) -> bool: return screen.encloses(b.get_global_rect())), "as 6 opções cabem na tela")
	check(root.gui_get_focus_owner() is Button, "há um botão em foco")

func _run() -> void:
	ending = load("res://scripts/systems/game_ending.gd")
	var path := ProjectSettings.globalize_path("user://fim.cfg")
	var had: bool = ending.call("was_seen")
	if had:
		DirAccess.remove_absolute(path)
	await _open()
	await _check_screen("capa_agua.png", true)
	check(_wake() < 0.5, "na 1ª vez a cidade começa apagada")
	ending.call("mark_seen")
	check(ending.call("was_seen"), "o fim fica gravado")
	await _open()
	await _check_screen("capa_calice.png", false)
	check(_wake() < 0.5, "logo depois do fim, a taça começa vazia")
	await _open()
	check((current_scene.get_node("Background") as TextureRect).texture.resource_path.ends_with("capa_calice.png"), "o cálice fica")
	if not had:
		DirAccess.remove_absolute(path)
	print("FALHAS: %d" % fails)
	quit(fails)
