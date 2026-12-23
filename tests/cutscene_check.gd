extends SceneTree

## Teste automático das cutscenes (intro, visão) e do despertar da sala 0.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cutscene_check.gd
## Confere:
## - os dados: a intro e a visão têm quadros com texto; os sons usados existem; as artes finais
##   ficam em assets/cutscenes/ e cada camada tem arte substituta enquanto a final não existe;
## - o CutscenePlayer passa de quadro sozinho e com J (J no meio da frase só a completa); segurar Esc
##   pula tudo; no modo "volta ao jogo" a tela clareia e ele sai da árvore;
## - "Novo jogo" abre a intro, e a intro leva à sala 0;
## - sala 0: o despertar prende o player (não anda) e esconde a HUD; no fim o controle e a HUD voltam
##   e aparece o letreiro da área; voltando à sala ele não se repete; as portas 0 <-> 1 se ligam;
## - sala 9: a visão começa ao entrar, pausa o jogo, devolve o controle no fim e não se repete.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
const PLAYER_SCRIPT := "res://scripts/cutscene/cutscene_player.gd"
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
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	_check_data()
	await _check_player()
	await _check_intro_flow()
	await _check_awakening()
	await _check_vision()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

# ---------------------------------------------------------------- dados
func _check_data() -> void:
	var sounds: Dictionary = root.get_node("AudioManager").get("SOUNDS")
	for id: String in ["intro", "visao_ruinas", "visao_cavernas"]:
		var data: Resource = load("res://data/cutscenes/%s.tres" % id)
		check(data != null, "%s: data/cutscenes/%s.tres existe" % [id, id])
		if data == null:
			continue
		var shots: Array = data.get("shots")
		check(shots.size() >= {"intro": 10, "visao_ruinas": 6, "visao_cavernas": 8}[id], "%s: %d quadros" % [id, shots.size()])
		var texts := 0
		var bad_art := []
		var bad_sound := []
		var bad_time := []
		var silent := 0
		for shot: Resource in shots:
			if not str(shot.get("text")).strip_edges().is_empty():
				texts += 1
			for snd: StringName in [shot.get("sound"), shot.get("flash_sound")]:
				if snd != &"" and not sounds.has(snd):
					bad_sound.append(snd)
			for cue: Resource in shot.get("cues"):
				if cue.get("sound") != &"" and not sounds.has(cue.get("sound")):
					bad_sound.append(cue.get("sound"))
				if float(cue.get("at")) + (int(cue.get("times")) - 1) * float(cue.get("every")) > float(shot.get("duration")):
					bad_time.append(cue.get("sound"))
			if (shot.get("cues") as Array).is_empty() and shot.get("sound") == &"":
				silent += 1
			for layer: Resource in shot.get("layers"):
				var image: String = layer.get("image")
				if not image.is_empty() and not image.begins_with("res://assets/cutscenes/"):
					bad_art.append(image)
				if layer.call("final_texture") == null and layer.get("placeholder") == null:
					bad_art.append(image + " (sem substituta)")
		if id == "visao_cavernas": # uma frase só, no fim
			check(texts == 1 and not str(shots[-1].get("text")).is_empty(), "visao_cavernas: só o último quadro tem texto (%d)" % texts)
		elif id == "visao_ruinas": # quase sem palavras: só as falas do fim
			check(texts == 2, "visao_ruinas: só 2 quadros com texto (%d)" % texts)
		elif id == "intro": # contada quase sem palavras: uma frase no começo, uma no fim e o "Desperte."
			check(texts == 3 and str(shots[-1].get("text")) == "Desperte.", "intro: só 3 quadros com texto, e o último é \"Desperte.\" (%d)" % texts)
		else:
			check(texts == shots.size(), "%s: todo quadro tem texto (%d de %d)" % [id, texts, shots.size()])
		check(bad_art.is_empty(), "%s: artes em assets/cutscenes/ e com substituta %s" % [id, bad_art])
		check(silent <= (3 if id == "intro" else 0), "%s: todo quadro tem som próprio (%d sem)" % [id, silent])
		check(bad_time.is_empty(), "%s: os sons cabem no tempo do quadro %s" % [id, bad_time])
		check(bad_sound.is_empty(), "%s: os sons existem no AudioManager %s" % [id, bad_sound])

# ---------------------------------------------------------------- tocador
func _open(id: String, back_to_game := false) -> Node:
	var data: Resource = load("res://data/cutscenes/%s.tres" % id)
	return load(PLAYER_SCRIPT).open(root, data, back_to_game)

func _check_player() -> void:
	var cs := _open("intro")
	var done := [false]
	cs.connect("finished", func() -> void: done[0] = true)
	await wait(0.3)
	check(int(cs.call("shot_index")) == 0, "Cutscene: começa no 1º quadro")
	# J no meio da frase só completa o texto; o próximo J passa de quadro
	await wait(0.8) # a frase curta da abertura fica inteira aos 1,7 s
	cs.call("advance")
	await wait(0.1)
	check(int(cs.call("shot_index")) == 0 and bool(cs.call("text_complete")),
		"Cutscene: J no meio da frase completa o texto (sem pular o quadro)")
	await wait(0.5)
	cs.call("advance")
	await wait(0.1)
	check(int(cs.call("shot_index")) == 1, "Cutscene: J com a frase completa passa ao próximo quadro")
	# o quadro passa sozinho quando o tempo acaba
	var total: float = (cs.get("_current") as Dictionary)["total"]
	await wait(total + 0.3)
	check(int(cs.call("shot_index")) == 2, "Cutscene: o quadro passa sozinho depois de %.1f s" % total)
	# segurar Esc pula tudo
	Input.action_press("pause")
	await wait(1.2)
	Input.action_release("pause")
	await wait(1.0)
	check(done[0] and bool(cs.call("is_finished")), "Cutscene: segurar Esc por 1 s pula a cutscene")
	cs.queue_free()

	var back := _open("visao_ruinas", true)
	var closed := [false]
	back.connect("closed", func() -> void: closed[0] = true)
	await wait(0.5)
	back.call("skip")
	await wait(3.0)
	check(closed[0] and not is_instance_valid(back), "Cutscene (visão): no fim a tela clareia e ela sai da árvore")

# ---------------------------------------------------------------- título -> intro -> sala 0
func _check_intro_flow() -> void:
	var title: Node = load("res://scenes/ui/title_screen.tscn").instantiate()
	check(str(title.get("first_scene")) == "res://scenes/cutscenes/intro.tscn", "Título: \"Novo jogo\" abre a intro")
	title.free()
	root.get_node("GameManager").new_game()
	change_scene_to_file("res://scenes/cutscenes/intro.tscn")
	await wait(0.5)
	check(current_scene != null and current_scene.scene_file_path == "res://scenes/cutscenes/intro.tscn", "Intro: a cena abre")
	(current_scene.get("player") as Node).call("skip")
	await wait(2.5)
	check(current_scene != null and current_scene.scene_file_path == DIR + "ruinas_00_leito.tscn", "Intro: no fim leva à sala 0 (Leito de Cinzas)")

# ---------------------------------------------------------------- sala 0
func _check_awakening() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	change_scene_to_file(DIR + "ruinas_00_leito.tscn")
	await wait(0.6)
	var room := current_scene
	var p: Node = room.get_node("Player")
	var wake: Node = room.get_node_or_null("Despertar")
	check(wake != null and bool(wake.call("is_running")), "Sala 0: o despertar começa num jogo novo")
	check(bool(p.get("transition").get("is_active")), "Sala 0: o player fica preso durante o despertar")
	check(not (room.get_node("HUD") as CanvasLayer).visible, "Sala 0: a HUD some durante o despertar")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	check(anim.current_animation == "wake", "Sala 0: toca a animação \"wake\" do player")
	var x0: float = p.global_position.x
	Input.action_press("move_right")
	await wait(0.6)
	Input.action_release("move_right")
	check(absf(p.global_position.x - x0) < 1.0, "Sala 0: andar não faz nada enquanto ele acorda")
	await wait(10.4)
	check(not bool(p.get("transition").get("is_active")), "Sala 0: no fim o controle volta")
	check((room.get_node("HUD") as CanvasLayer).visible, "Sala 0: no fim a HUD volta")
	var titled := false
	for child: Node in room.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("area_title.gd"):
			titled = true
	check(titled, "Sala 0: aparece o letreiro \"Ruínas Cinzentas\"")
	check(anim.current_animation != "wake", "Sala 0: depois do despertar volta às animações normais (%s)" % anim.current_animation)

	# portas 0 <-> 1
	var to_one: Node = room.get_node_or_null("Exits/ParaDireita")
	check(to_one != null and str(to_one.get("target_scene")) == DIR + "ruinas_01_despertar.tscn"
		and to_one.get("target_entry") == &"porta_esq", "Sala 0: a porta da direita leva à entrada esquerda da sala 1")
	var one: Node = load(DIR + "ruinas_01_despertar.tscn").instantiate()
	var back: Node = one.get_node_or_null("Exits/ParaEsquerda")
	check(back != null and str(back.get("target_scene")) == DIR + "ruinas_00_leito.tscn"
		and back.get("target_entry") == &"porta_dir", "Sala 1: a porta da esquerda volta ao Leito de Cinzas")
	check(one.get_node_or_null("Entries/PortaEsq") != null, "Sala 1: tem a entrada da esquerda")
	one.free()

	# voltando à sala 0 (pela porta), o despertar não se repete
	gm.set("_pending_entry", &"porta_dir")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + "ruinas_00_leito.tscn")
	await wait(1.5)
	var again: Node = current_scene.get_node_or_null("Despertar")
	check(again == null or not bool(again.call("is_running")), "Sala 0: voltando pela porta, o despertar não se repete")
	check(not bool(current_scene.get_node("Player").get("transition").get("is_active")), "Sala 0: voltando, o controle é normal")

	# apressar: J depois do 1º segundo vai direto ao fim
	gm.new_game()
	change_scene_to_file(DIR + "ruinas_00_leito.tscn")
	await wait(1.4)
	var ev := InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	Input.parse_input_event(ev)
	await wait(0.3)
	var up := InputEventAction.new()
	up.action = "attack"
	Input.parse_input_event(up)
	check(not bool(current_scene.get_node("Player").get("transition").get("is_active")), "Sala 0: J apressa o despertar")

# ---------------------------------------------------------------- sala 9
func _check_vision() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", &"porta_esq")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + "ruinas_09_visao.tscn")
	await wait(1.5)
	var p: Node = current_scene.get_node("Player")
	var area: Node = current_scene.get_node_or_null("Visao")
	check(area != null, "Sala 9: tem a área da visão")
	# entrar não basta: a visão toca quando a tela do Dash (pego no altar) fecha
	await wait(1.0)
	check(area != null and not bool(area.call("has_started")), "Sala 9: entrar na sala não toca a visão")
	var item: Node2D = current_scene.get_node("Items/DashColossoVeloz")
	p.global_position = item.global_position
	for i in 900:
		await physics_frame
		if area != null and bool(area.call("has_started")):
			break
		for n: Node in current_scene.get_children():
			if n.get_class() == "CanvasLayer" and n.has_signal("closed") and n.has_method("close") and i > 200:
				n.call("close")
	check(area != null and bool(area.call("has_started")), "Sala 9: a visão começa quando a tela do Dash fecha")
	check(bool(p.get("transition").get("is_active")), "Sala 9: o player para (se ajoelha) para a visão")
	# antes do clarão: a sala escurece e os colossos viram a cabeça (ColossusWatch)
	await wait(4.4)
	check(not paused, "Sala 9: a cena dos colossos roda na sala, sem pausar")
	check(current_scene.get_node_or_null("Escuro") != null, "Sala 9: a sala escurece antes da visão")
	var near: Node = current_scene.get_node("DecorBack/EstatuaColosso3")
	check(float(near.get("material").call("get_shader_parameter", "turn")) < -0.9, "Sala 9: o colosso de perto vira a cabeça para o altar")
	var esc := InputEventAction.new() # Esc pula para a visão
	esc.action = &"pause"
	esc.pressed = true
	Input.parse_input_event(esc)
	await wait(0.1)
	esc = InputEventAction.new()
	esc.action = &"pause"
	Input.parse_input_event(esc)
	await wait(1.6)
	check(not bool(current_scene.get_node("PauseMenu").get("visible")) or not bool(current_scene.get_node("PauseMenu").call("is_open") if current_scene.get_node("PauseMenu").has_method("is_open") else false), "Sala 9: o Esc não abre o menu de pausa")
	check(current_scene.get_node_or_null("Escuro") == null, "Sala 9: com a tela branca, a luz da sala volta")
	check(is_equal_approx(float((current_scene.get_node("HUD/Root") as CanvasItem).modulate.a), 1.0), "Sala 9: o HUD volta")
	check(paused, "Sala 9: durante a visão o jogo fica pausado")
	var cs: Node = null
	for child: Node in current_scene.get_children():
		if child.has_method("shot_index"):
			cs = child
	check(cs != null, "Sala 9: a cutscene da visão está na tela")
	if cs != null:
		cs.call("skip")
	await wait(3.5)
	check(not paused, "Sala 9: no fim da visão o jogo volta")
	check(not bool(p.get("transition").get("is_active")), "Sala 9: e o controle também")
	# não repete (fica no save)
	gm.set("_pending_entry", &"porta_esq")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + "ruinas_09_visao.tscn")
	await wait(1.0)
	var again: Node = current_scene.get_node_or_null("Visao")
	check(again == null or again.is_queued_for_deletion(), "Sala 9: a visão não se repete ao voltar")
	near = current_scene.get_node("DecorBack/EstatuaColosso3")
	check(float(near.get("material").call("get_shader_parameter", "turn")) < -0.9, "Sala 9: ao voltar, a cabeça do colosso continua virada")
