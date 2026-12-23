extends SceneTree

## Teste automático do som, sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/audio_check.gd
## - todo id da tabela do AudioManager tem arquivo carregado;
## - os buses SFX (com reverberação) e Ambience existem;
## - o intervalo mínimo ("gap") impede o mesmo som duas vezes no mesmo instante;
## - a sala liga o vento em laço (e a camada da masmorra por baixo), e a sala seguinte continua
##   o mesmo laço (não recomeça);
## - a música das Ruínas toca baixa, em laço, no bus "Music";
## - um som com "with" toca o outro junto (parede quebrando = estrondo + entulho gravado);
## - a área das Ruínas carrega os sussurros (pasta) e eles tocam no bus "Ecos";
## - correr toca passos, golpear toca o corte;
## - pousar numa laje pendurada toca o pouso no bus "SFXSeco" (menos reverberação); no chão, no "SFX".
## - árvore de buses: Jogo (Efeitos, Ambience, Music) e UI fora dele; sons de menu no bus UI;
## - volumes do jogador (AudioSettings): mudam o bus, salvam e voltam do arquivo;
## - pausar abafa e baixa o bus Jogo; despausar volta; o menu de pausa abre o painel de Som.
## Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
var fails := 0
var audio: Node

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

## Arquivos (sem pasta nem extensão) que estão tocando agora nos canais do AudioManager.
func _playing() -> PackedStringArray:
	var out := PackedStringArray()
	for child in audio.get_children():
		if (child is AudioStreamPlayer or child is AudioStreamPlayer2D) and child.get("playing"):
			var stream: AudioStream = child.get("stream")
			if stream != null:
				out.append(stream.resource_path.get_file().get_basename())
	return out

func _count(prefix: String) -> int:
	var n := 0
	for f in _playing():
		if f.begins_with(prefix):
			n += 1
	return n

## Bus de quem está tocando um arquivo que começa com `prefix` ("" se ninguém).
func _bus_of(prefix: String) -> StringName:
	for child in audio.get_children():
		if child is AudioStreamPlayer2D and child.get("playing"):
			var stream: AudioStream = child.get("stream")
			if stream != null and stream.resource_path.get_file().begins_with(prefix):
				return child.get("bus")
	return &""

func _stop_all() -> void:
	for child in audio.get_children():
		if child is AudioStreamPlayer2D or (child is AudioStreamPlayer and child.get("bus") != &"Ambience"):
			child.call("stop")

func _press(action: String, hold: float = 0.0) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	if hold > 0.0:
		await wait(hold)
	else:
		await process_frame
	var up := InputEventAction.new()
	up.action = action
	Input.parse_input_event(up)

func _run() -> void:
	audio = root.get_node("AudioManager")
	var sounds: Dictionary = audio.get("SOUNDS")
	var streams: Dictionary = audio.get("_streams")
	var missing := PackedStringArray()
	for id: StringName in sounds:
		var list: Array = streams.get(id, [])
		if list.size() != (sounds[id]["files"] as Array).size():
			missing.append(str(id))
	check(missing.is_empty(), "todos os %d sons carregam %s" % [sounds.size(), missing])
	check(AudioServer.get_bus_index(&"SFX") > 0 and AudioServer.get_bus_index(&"Ambience") > 0,
		"buses SFX e Ambience existem")
	var sfx := AudioServer.get_bus_index(&"SFX")
	check(sfx > 0 and AudioServer.get_bus_effect_count(sfx) > 0 and AudioServer.get_bus_effect(sfx, 0) is AudioEffectReverb,
		"bus SFX tem reverberação de ruína")

	# gap: dois "hit" no mesmo instante viram um só
	audio.call("play", &"hit", Vector2(100, 100))
	audio.call("play", &"hit", Vector2(100, 100))
	await process_frame
	check(_count("rec_hit_") == 1, "gap: dois acertos no mesmo frame tocam uma vez só (%s)" % [_playing()])
	_stop_all()

	# vento da sala, em laço, contínuo entre salas
	root.get_node("GameManager").new_game()
	change_scene_to_file(DIR + "ruinas_02_escadaria.tscn")
	await wait(2.0)
	check(audio.call("ambience_id") == &"ruinas", "sala liga o vento das Ruínas")
	var amb: AudioStreamPlayer = audio.get_node_or_null("AmbienceLoop")
	var bed: AudioStreamPlayer = audio.get_node_or_null("AmbienceBed")
	check(amb != null and amb.playing, "vento tocando")
	var music: AudioStreamPlayer = null
	for m in [audio.get_node_or_null("Music1"), audio.get_node_or_null("Music2")]:
		if m != null and m.playing:
			music = m
	check(audio.call("music_id") == &"ruinas" and music != null and music.bus == &"Music"
		and (music.stream as AudioStreamOggVorbis).loop, "música das Ruínas tocando em laço no bus Music")
	check(music != null and music.volume_db < -8.0, "música das Ruínas baixa, atrás do vento (%.1f dB)" % (music.volume_db if music else 0.0))
	check(bed != null and bed.playing and bed.bus == &"Ambience" and (bed.stream as AudioStreamOggVorbis).loop,
		"camada da masmorra (gotas, vento grave) tocando em laço por baixo")
	check(amb != null and (amb.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "vento em laço")
	var stream_before: AudioStream = amb.stream if amb != null else null
	change_scene_to_file(DIR + "ruinas_03_limiar.tscn")
	await wait(0.5)
	check(amb != null and amb.playing and amb.stream == stream_before and amb.volume_db > -1.0,
		"outra sala das Ruínas continua o mesmo vento (sem recomeçar nem baixar)")

	# Santuário: música própria, sem a camada da masmorra
	change_scene_to_file("res://scenes/world/santuario/santuario_02_praca.tscn")
	await wait(3.5)
	check(audio.call("ambience_id") == &"santuario", "Santuário liga o próprio ambiente")
	var sant_music: AudioStreamPlayer = null
	for m in [audio.get_node_or_null("Music1"), audio.get_node_or_null("Music2")]:
		if m != null and m.playing:
			sant_music = m
	check(audio.call("music_id") == &"santuario" and sant_music != null
		and (sant_music.stream as AudioStreamOggVorbis).loop, "música do Santuário (outra que a das Ruínas) em laço")
	await create_timer(3.5).timeout # a camada velha some e a nova entra (fade)
	var bed_path := str((audio.get("_layer_path") as Dictionary).get(bed, "")) if bed != null else ""
	check(bed != null and bed.playing and bed_path.ends_with("santuario_vento.ogg"),
		"Santuário sem as gotas da masmorra (a camada de baixo é o vento do alto: %s)" % bed_path)
	change_scene_to_file(DIR + "ruinas_03_limiar.tscn")
	await wait(0.5)

	# passos, corte e impacto
	var p: CharacterBody2D = current_scene.get_node("Player")
	await wait(0.3)
	_stop_all()
	var step_timer: Timer = p.get_node("Audio/StepTimer")
	Input.action_press("move_right")
	await wait(0.5)
	check(not step_timer.is_stopped(), "correndo: o timer de passos roda")
	check(_count("rec_step_") >= 1, "correndo: toca passo na pedra (%s)" % [_playing()])
	Input.action_release("move_right")
	await wait(0.2)
	check(step_timer.is_stopped(), "parado: sem passos")

	_stop_all()
	await wait(0.6)
	_press("attack")
	await wait(0.05)
	check(_count("ia_swing_") >= 1, "golpe toca o corte (%s)" % [_playing()])

	# camada: cristal quebrando = estrondo sintetizado + entulho gravado, juntos
	_stop_all()
	audio.call("play", &"crystal_break", p.global_position)
	await process_frame
	check(_count("wall_break") == 1 and _count("rec_rubble_") == 1,
		"cristal quebrando toca o estrondo e o entulho juntos (%s)" % [_playing()])

	# sussurros dos ecos
	var whispers: Node = audio.call("whispers")
	check(int(whispers.call("count")) >= 1, "Ruínas: sussurros carregados (%d)" % int(whispers.call("count")))
	whispers.call("whisper")
	await process_frame
	check(bool(whispers.call("is_whispering")), "sussurro toca")
	var wp: AudioStreamPlayer2D = null
	for c in whispers.get_children():
		if c is AudioStreamPlayer2D:
			wp = c
	check(wp != null and wp.bus == &"Ecos", "sussurro no bus Ecos")
	var cam := root.get_viewport().get_camera_2d()
	check(wp != null and cam != null and absf(wp.global_position.x - cam.get_screen_center_position().x) >= 200.0,
		"sussurro vem de um lado da câmera")

	# pouso: chão (SFX) e laje (SFXSeco)
	change_scene_to_file(DIR + "ruinas_04_salao.tscn")
	await wait(0.6)
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	p = current_scene.get_node("Player")
	var slab: Node2D = null
	for s: Node in current_scene.get_node("Slabs").get_children():
		if int(s.get("chain_count")) == 2:
			slab = s
			break
	check(slab != null, "Salão tem laje de 2 correntes")
	if slab != null:
		_stop_all()
		p.global_position = Vector2(slab.global_position.x, slab.global_position.y - 28.0 - 70.0) # 70 px: velocidade de pouso ~370 px/s
		p.velocity = Vector2.ZERO
		var bus := &""
		for i in 90:
			await physics_frame
			bus = _bus_of("ia_land")
			if bus != &"":
				break
		check(bus == &"SFXSeco", "pouso na laje: mesmo som, bus seco (%s)" % bus)

	await _check_mix()

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _parent_bus(bus: StringName) -> StringName:
	return AudioServer.get_bus_send(AudioServer.get_bus_index(bus))

func _check_mix() -> void:
	# cada inimigo com seu som de morte (Oco: o padrão; Mariposa: o dela)
	var moth: Node = (load("res://scenes/enemy/enemy_moth.tscn") as PackedScene).instantiate()
	var oco: Node = (load("res://scenes/enemy/enemy_basic.tscn") as PackedScene).instantiate()
	check(moth.get("death_sound") == &"moth_death" and oco.get("death_sound") == &"enemy_death",
		"morte: Mariposa e Oco com sons diferentes")
	moth.free()
	oco.free()
	# bíblia de som (21/12): cada inimigo e chefe com sons próprios, nenhum morre com o som do Oco
	var sounds: Dictionary = audio.get("SOUNDS")
	var deaths := {}
	for scene in ["vila_partido", "vila_lanterneiro", "cavernas_eco_retido", "cavernas_prisma", "cavernas_golem", "cavernas_golem_espelhado",
			"cavernas_reflexo", "cavernas_lapidario", "cavernas_cristal_vivo", "vila_carrasco", "vila_vigilia", "boss_guardiao"]:
		var e: Node = (load("res://scenes/enemy/%s.tscn" % scene) as PackedScene).instantiate()
		var d: StringName = e.get("death_sound")
		check(d != &"enemy_death" and (d == &"" or sounds.has(d)), "%s: morte própria (%s)" % [scene, d])
		if d != &"":
			check(not deaths.has(d), "%s: som de morte não repete o de outro inimigo" % scene)
			deaths[d] = true
		e.free()
	# ids de inimigo (prefixo = dono) nunca usam o arquivo de outro dono
	var owner_of := {}
	for id: StringName in sounds:
		var prefix := String(id).split("_")[0]
		if not prefix in ["partido", "lanterneiro", "carrasco", "eco", "prisma", "golem", "reflexo", "lapidario",
				"cristal", "mao", "guardiao", "oco", "moth", "vigilia"]:
			continue
		for f: String in sounds[id]["files"]:
			if owner_of.has(f) and owner_of[f] != prefix:
				check(false, "%s reaproveita o arquivo %s de %s" % [id, f, owner_of[f]])
			owner_of[f] = prefix
	check(true, "ids de inimigo conferidos (%d arquivos)" % owner_of.size())
	for id: StringName in [&"swing", &"hit", &"player_hurt", &"pogo", &"pogo_soft", &"enemy_death", &"moth_death",
			&"oco_windup", &"oco_attack", &"moth_windup", &"moth_dive"]:
		var files: Array = audio.get("SOUNDS")[id]["files"]
		check(str(files[0]).begins_with("rec_") or str(files[0]).begins_with("ia_"),
			"%s usa som gravado ou gerado por IA, não sintetizado (%s)" % [id, files[0]])
	# árvore de buses
	check(_parent_bus(&"Efeitos") == &"Jogo" and _parent_bus(&"SFX") == &"Efeitos"
		and _parent_bus(&"SFXSeco") == &"Efeitos" and _parent_bus(&"Ambience") == &"Jogo"
		and _parent_bus(&"Music") == &"Jogo" and _parent_bus(&"UI") == &"Master",
		"buses: Jogo > Efeitos/Ambience/Music; UI direto no Master")
	_stop_all()
	audio.call("play", &"ui_move")
	await process_frame
	var ui_bus := &""
	for child in audio.get_children():
		if child is AudioStreamPlayer and child.get("playing") and child.get("bus") != &"Ambience" \
				and not str(child.name).begins_with("Music"):
			ui_bus = child.get("bus")
	check(ui_bus == &"UI", "som de menu toca no bus UI (fora do abafamento da pausa) (%s)" % ui_bus)

	# volumes do jogador
	var settings: GDScript = load("res://scripts/systems/audio_settings.gd")
	var old_music: float = settings.call("get_volume", &"musica")
	var music_bus := AudioServer.get_bus_index(&"Music")
	settings.call("set_volume", &"musica", 0.5)
	check(absf(AudioServer.get_bus_volume_db(music_bus) - linear_to_db(0.5)) < 0.01,
		"volume da música a 50%% baixa o bus Music (%.1f dB)" % AudioServer.get_bus_volume_db(music_bus))
	settings.call("set_volume", &"musica", 0.0)
	check(AudioServer.is_bus_mute(music_bus), "música a 0% fica muda")
	settings.call("set_volume", &"musica", 0.35)
	settings.call("save")
	settings.call("set_volume", &"musica", 1.0)
	settings.call("load_and_apply")
	check(absf(float(settings.call("get_volume", &"musica")) - 0.35) < 0.001, "volume salvo volta do arquivo")
	settings.call("set_volume", &"musica", old_music)
	settings.call("save")

	# pausa: abafa e baixa
	var jogo := AudioServer.get_bus_index(&"Jogo")
	var pause: Node = current_scene.get_node("PauseMenu")
	pause.call("open")
	await wait(0.5)
	check(paused and AudioServer.get_bus_volume_db(jogo) < -8.0 and AudioServer.is_bus_effect_enabled(jogo, 0),
		"pausado: bus Jogo mais baixo (%.1f dB) e abafado" % AudioServer.get_bus_volume_db(jogo))
	pause.get_node("Root/Menu/SoundButton").emit_signal("pressed")
	await process_frame
	var panel: Control = pause.get_node("Root/Volume")
	check(panel.visible and not (pause.get_node("Root/Menu") as Control).visible,
		"botão Som abre o painel de volume no lugar do menu")
	var sliders := panel.find_children("*", "HSlider", true, false)
	check(sliders.size() == 4, "painel tem 4 controles (%d)" % sliders.size())
	panel.call("close")
	await process_frame
	check(not panel.visible and (pause.get_node("Root/Menu") as Control).visible, "Voltar devolve o menu")
	pause.call("close")
	await wait(0.5)
	check(not paused and absf(AudioServer.get_bus_volume_db(jogo)) < 0.01 and not AudioServer.is_bus_effect_enabled(jogo, 0),
		"despausado: bus Jogo volta ao normal, sem filtro")
