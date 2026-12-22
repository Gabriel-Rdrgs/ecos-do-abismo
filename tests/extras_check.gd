extends SceneTree

## Teste automático da tela "Extras → Trilha sonora".
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/extras_check.gd
## Confere:
## - a música das Cavernas (M1) ligada à área, com o laço dentro do arquivo; a do Pântano (M5) e a do Vale (M6) prontas (e ligadas,
##   quando a área existir);
## - o Lapidário, o Cristal Vivo e o Carrasco com as duas fases da M2, M3 e M4;
## - toda faixa de SoundtrackData tem título, onde toca, arquivo .ogg e capa quadrada que carregam;
## - título: o botão "Extras" existe e abre a tela; o menu cabe na tela com 6 botões;
## - Extras: mostra a capa e o título da 1ª faixa; escolher toca; apertar de novo pausa e continua;
## - ao acabar a faixa passa para a próxima (ou recomeça, se só há uma);
## - Esc volta ao título.
## Sem tipos do jogo (ver room_transition_check.gd).

const TITLE := "res://scenes/ui/title_screen.tscn"
const EXTRAS := "res://scenes/ui/extras_screen.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec, true).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_data()
	await _check_title()
	await _check_player()
	print("FALHAS: %d" % fails)
	quit(fails)

func _scene_path() -> String:
	return current_scene.scene_file_path if current_scene != null else ""

func _check_data() -> void:
	var tracks: Array = load("res://scripts/ui/soundtrack_data.gd").get_script_constant_map()["TRACKS"]
	check(tracks.size() >= 1, "Trilha: há faixas (%d)" % tracks.size())
	for t: Dictionary in tracks:
		var title := str(t.get("title", ""))
		check(title != "" and str(t.get("where", "")) != "", "Trilha: '%s' tem título e onde toca" % title)
		var stream := load(str(t.get("file", ""))) as AudioStreamOggVorbis
		check(stream != null and stream.get_length() > 10.0, "Trilha: '%s' tem o .ogg" % title)
		var cover := load(str(t.get("cover", ""))) as Texture2D
		check(cover != null and cover.get_width() == cover.get_height() and cover.get_width() >= 256,
			"Trilha: '%s' tem capa quadrada" % title)

	# músicas de área geradas pelo dev: ligadas à área e com o laço dentro do arquivo
	var am: Node = root.get_node("AudioManager")
	var music: Dictionary = am.get("MUSIC")
	var amb: Dictionary = am.get("AMBIENCE")
	check(amb[&"cavernas"]["music"] == &"cavernas", "Cavernas: tocam a música própria (M1)")
	var vis := load("res://data/cutscenes/visao_ruinas.tres") as CutsceneData
	check(vis.music == &"visao_ruinas" and music.has(&"visao_ruinas") and not bool(music[&"visao_ruinas"].get("loop", true)),
		"Visão das Ruínas: toca a M10, uma vez só (sem laço)")
	var visc := load("res://data/cutscenes/visao_cavernas.tres") as CutsceneData
	check(visc.music == &"visao_cavernas" and music.has(&"visao_cavernas") and not bool(music[&"visao_cavernas"].get("loop", true)),
		"Visão das Cavernas: toca o Tema do Eco, uma vez só (sem laço)")
	var intro := load("res://data/cutscenes/intro.tres") as CutsceneData
	check(intro.music == &"abertura" and music.has(&"abertura") and not bool(music[&"abertura"].get("loop", true)),
		"Abertura: toca a música dela (Kingdom of Stilled Stone), uma vez só")
	var cav := load(str(music[&"cavernas"]["file"])) as AudioStream
	check(cav != null and float(music[&"cavernas"]["loop_offset"]) < cav.get_length() - 30.0,
		"Cavernas: o laço volta para dentro do arquivo")
	var pan := load(str(music[&"pantano"]["file"])) as AudioStream
	check(pan != null and float(music[&"pantano"]["loop_offset"]) < pan.get_length() - 30.0,
		"Pântano: música pronta (M5), com o laço dentro do arquivo")
	if amb.has(&"pantano"):
		check(amb[&"pantano"]["music"] == &"pantano", "Pântano: a área toca a M5")
	var vale := load(str(music[&"vale"]["file"])) as AudioStream
	check(vale != null and float(music[&"vale"]["loop_offset"]) < vale.get_length() - 30.0,
		"Vale: música pronta (M6), com o laço dentro do arquivo")
	if amb.has(&"vale"):
		check(amb[&"vale"]["music"] == &"vale", "Vale: a área toca a M6")
	# Lapidário (M2) e Cristal Vivo (M3): duas fases próprias, ligadas na cena
	for id: StringName in [&"lapidario_1", &"lapidario_2", &"cristal_vivo_1", &"cristal_vivo_2", &"carrasco_1", &"carrasco_2"]:
		var st := load(str(music[id]["file"])) as AudioStream
		check(st != null and float(music[id]["loop_offset"]) < st.get_length() - 10.0, "Chefes: %s com laço" % id)
	var lap: Node = load("res://scenes/enemy/cavernas_lapidario.tscn").instantiate()
	var lm: Node = lap.get_node("Music")
	check(lm.get("phase1") == &"lapidario_1" and lm.get("phase2") == &"lapidario_2",
		"Lapidário: a cena usa as duas fases da M2")
	lap.free()
	var cv: Node = load("res://scenes/enemy/cavernas_cristal_vivo.tscn").instantiate()
	var cm: Node = cv.get_node("Music")
	check(cm.get("phase1") == &"cristal_vivo_1" and cm.get("phase2") == &"cristal_vivo_2",
		"Cristal Vivo: a cena usa as duas fases da M3")
	cv.free()
	var ca: Node = load("res://scenes/enemy/vila_carrasco.tscn").instantiate()
	var cam: Node = ca.get_node_or_null("Music")
	check(cam != null and cam.get("phase1") == &"carrasco_1" and cam.get("phase2") == &"carrasco_2",
		"Carrasco: a cena usa as duas fases da M4")
	ca.free()

func _check_title() -> void:
	change_scene_to_file(TITLE)
	await wait(1.0)
	var menu: Control = current_scene.get_node("Menu")
	var shown := 0
	for b: Node in menu.get_children():
		if b is Button:
			b.visible = true # como se houvesse save: Continuar e Selecionar Save aparecem
			shown += 1
	await process_frame
	await process_frame
	check(shown == 6, "Título: 6 botões no menu (%d)" % shown)
	var am: Node = root.get_node("AudioManager")
	check(am.call("music_id") == &"titulo" and am.call("ambience_id") == &"titulo",
		"Título: toca a música própria (M9) com o vento das Ruínas")
	var amb: Dictionary = am.get("AMBIENCE")
	check(amb[&"titulo"]["loop"] == amb[&"ruinas"]["loop"] and amb[&"titulo"]["bed"] == amb[&"ruinas"]["bed"],
		"Título: o vento é o mesmo das Ruínas (continua sem emenda ao começar o jogo)")
	check(menu.get_global_rect().end.y <= 648.0, "Título: o menu cabe na tela (fim em %.0f)" % menu.get_global_rect().end.y)
	var button: Button = current_scene.get_node_or_null("Menu/ExtrasButton")
	check(button != null, "Título: tem o botão Extras")
	if button == null:
		return
	button.pressed.emit()
	await wait(1.2)
	check(_scene_path() == EXTRAS, "Título: Extras abre a tela (%s)" % _scene_path())

func _check_player() -> void:
	if _scene_path() != EXTRAS:
		change_scene_to_file(EXTRAS)
		await wait(0.6)
	var ex := current_scene
	var cover: TextureRect = null
	for c: Node in ex.get_children():
		if c is TextureRect and (c as TextureRect).size.x == 360.0:
			cover = c
	check(cover != null and cover.texture != null, "Extras: mostra a capa da 1ª faixa")
	check(int(ex.call("current_track")) == 0 and not bool(ex.call("is_playing")), "Extras: abre parada na 1ª faixa")
	ex.call("select_track", 0)
	await wait(1.0)
	check(bool(ex.call("is_playing")), "Extras: escolher a faixa toca")
	var player: AudioStreamPlayer = null
	for c: Node in ex.get_children():
		if c is AudioStreamPlayer:
			player = c
	check(player != null and player.bus == &"Music", "Extras: toca no barramento Music")
	ex.call("select_track", 0)
	await wait(0.2)
	check(not bool(ex.call("is_playing")), "Extras: apertar de novo pausa")
	ex.call("select_track", 0)
	await wait(0.2)
	check(bool(ex.call("is_playing")), "Extras: e de novo continua")
	var count: int = load("res://scripts/ui/soundtrack_data.gd").get_script_constant_map()["TRACKS"].size()
	player.finished.emit()
	await wait(0.3)
	check(int(ex.call("current_track")) == 1 % count and bool(ex.call("is_playing")),
		"Extras: no fim passa para a próxima faixa (%d)" % int(ex.call("current_track")))
	var ev := InputEventAction.new()
	ev.action = &"ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await wait(1.2)
	check(_scene_path() == TITLE, "Extras: Esc volta ao título")
