extends SceneTree

## Teste automático das vozes dos NPCs (NpcVoice).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/npc_voice_check.gd
## Confere, com sons de mentira (não depende dos arquivos do dev):
## - toda conversa de NPC aponta para a voz certa; cristais e avisos não têm voz;
## - fala curta usa os sons curtos, longa os longos, sem repetir o anterior; "..." é silêncio;
## - a caixa de diálogo fala a cada linha, cala nos avisos e ao fechar; sem arquivo, nada quebra.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _clip(seconds: float) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(int(seconds * 22050.0) * 2)
	wav.data = bytes
	return wav

func _run() -> void:
	var voice: GDScript = load("res://scripts/systems/npc_voice.gd")
	var dialog: GDScript = load("res://scripts/systems/dialog_data.gd")
	var mute := ["cavernas_cristal", "vila_pedra", "nara_cristal", "bilhete", "escuta_"] # a Escuta tem os sussurros dela (ListeningSpot)
	for file in DirAccess.get_files_at("res://data/dialog"):
		var data: Resource = load("res://data/dialog/" + file.trim_suffix(".remap"))
		var id: String = data.get("id")
		var silent: bool = mute.any(func(m: String) -> bool: return id.begins_with(m))
		if (voice.call("voice_of", data) == "") != silent:
			check(false, "voz de %s" % id)
	check(voice.call("voice_of", dialog.call("find", "vila_dalia_pedido")) == "dalia", "a Dália tem a voz dela atrás da porta")
	check(voice.call("voice_of", dialog.call("find", "liriel_velas_1")) == "liriel", "a Liriel nas velas")
	check(voice.call("pick", "...", 6) == -1 and voice.call("pick", "Oi.", 0) == -1, "reticências e voz sem arquivo: silêncio")
	var good := true
	for i in 60:
		good = good and int(voice.call("pick", "Curta.", 6, 1)) in [0, 2]
		good = good and int(voice.call("pick", "x".repeat(90), 6, 5)) in [3, 4]
	check(good, "curta puxa som curto, longa puxa longo, sem repetir")
	check(int(voice.call("pick", "Oi.", 1, 0)) == 0, "com um som só, repete")

	for name: String in ["liriel", "elowen", "calamo", "nara", "dalia", "vigia", "morador", "vagante_perdido"]:
		var sounds: Array = voice.call("clips", name)
		check(sounds.size() == 6 and (sounds[0] as AudioStream).get_length() < 1.0 and (sounds[5] as AudioStream).get_length() < 4.5, "%s: seis murmúrios" % name)
	var clips: Dictionary = voice.get("_clips")
	clips["liriel"] = [_clip(0.6), _clip(0.8), _clip(1.4), _clip(1.8)]
	clips["elowen"] = []
	var stage := Node2D.new()
	root.add_child(stage)
	current_scene = stage
	var data: Resource = dialog.new()
	data.set("id", "liriel_teste")
	data.set("speaker", "Irmã Liriel")
	data.set("lines", PackedStringArray(["Uma fala curta.", "> Um aviso do jogo.", "Outra."]))
	var box_script: GDScript = load("res://scripts/ui/dialog_box.gd")
	var box: Node = box_script.call("open", self, data)
	await create_timer(0.1).timeout
	var player: AudioStreamPlayer = box.get("_voice")
	check(player.playing and player.stream.get_length() < 1.0, "a fala tem voz, com o jogo pausado")
	box.call("next_line")
	await create_timer(0.25).timeout
	check(not player.playing, "o aviso do jogo cala a voz")
	box.call("next_line")
	await create_timer(0.05).timeout
	check(player.playing and player.volume_db > -10.0, "a próxima fala volta a ter voz, no volume certo")
	box.call("close")
	await create_timer(0.15).timeout
	check(not is_instance_valid(player) or not player.playing, "fechar corta a voz")
	await create_timer(0.3).timeout
	data.set("id", "elowen_teste")
	box = box_script.call("open", self, data)
	await create_timer(0.1).timeout
	check(not (box.get("_voice") as AudioStreamPlayer).playing, "sem arquivo, muda e sem erro")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
