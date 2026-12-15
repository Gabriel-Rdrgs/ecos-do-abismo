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
	check(_count("hit_") == 1, "gap: dois acertos no mesmo frame tocam uma vez só (%s)" % [_playing()])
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
	check(_count("swing_") >= 1, "golpe toca o corte (%s)" % [_playing()])

	# camada: parede rachada = estrondo sintetizado + entulho gravado, juntos
	_stop_all()
	audio.call("play", &"wall_break", p.global_position)
	await process_frame
	check(_count("wall_break") == 1 and _count("rec_rubble_") == 1,
		"parede quebrando toca o estrondo e o entulho juntos (%s)" % [_playing()])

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
			bus = _bus_of("land")
			if bus != &"":
				break
		check(bus == &"SFXSeco", "pouso na laje: mesmo som, bus seco (%s)" % bus)

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
