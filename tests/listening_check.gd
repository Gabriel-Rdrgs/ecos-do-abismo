extends SceneTree

## Teste automático da Escuta (proposta_escuta.md): parar para ouvir.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/listening_check.gd
## Confere, em cada um dos 11 lugares: o chão existe e o player para ali; parado 2 s, ouvem-se todas as falas; e, num deles:
## andando não se ouve, inimigo por perto impede, andar corta e a música volta, dá para ouvir de novo; a mesa da Mina espera
## o Lapidário. Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const W := "res://scenes/world/"
## sala, nome do nó, quantas falas, marca da história
const SPOTS := [
	["ruinas/ruinas_02_escadaria", "ruinas_nicho", 2], ["ruinas/ruinas_03_limiar", "ruinas_estatua", 2],
	["ruinas/ruinas_07_ancora_colosso", "ruinas_rosto", 2], ["santuario/santuario_02_praca", "santuario_colosso", 2],
	["santuario/santuario_03_passagem", "santuario_peregrino", 2], ["santuario/santuario_04_fenda", "santuario_elevador", 3],
	["vila/vila_01_portoes", "vila_muralha", 2], ["vila/vila_02_ruas", "vila_janela", 2],
	["vila/vila_03_capela", "vila_banco", 2], ["cavernas/cavernas_02_mina", "cavernas_mina", 2],
	["cavernas/cavernas_08_descida", "cavernas_descida", 3],
]
var fails := 0
var p: Node2D
var spot: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _open(room: String, id: String, keep_enemies := false) -> void:
	change_scene_to_file(W + room + ".tscn")
	await wait(0.4)
	p = current_scene.get_node("Player")
	spot = current_scene.get_node("Decor/Escuta_" + id)
	if not keep_enemies and current_scene.has_node("Enemies"):
		for e: Node in current_scene.get_node("Enemies").get_children():
			e.free()
	p.global_position = spot.global_position + Vector2(0, -28)
	p.set("velocity", Vector2.ZERO)

func _playing() -> bool:
	return spot.get("is_playing")

func _run() -> void:
	var gm := root.get_node("GameManager")
	var audio := root.get_node("AudioManager")
	gm.call("new_game")
	for flag: String in ["ruinas_visitada", "santuario_visitado", "vila_visitada", "cavernas_visitadas"]:
		gm.call("set_flag", flag)

	await _open(SPOTS[1][0], SPOTS[1][1])
	await wait(1.0)
	check(not _playing(), "antes de 2 s, nada")
	await wait(1.7)
	check(_playing() and bool(audio.call("is_music_hushed")), "parado 2 s: a conversa começa e a música abaixa")
	check((spot.get("_hush_sound") as AudioStreamPlayer2D).playing, "o ar que para toca primeiro")
	Input.action_press("move_right")
	await wait(0.15)
	Input.action_release("move_right")
	check(not _playing() and not bool(audio.call("is_music_hushed")), "andou: corta, e a música volta")
	await wait(1.0)
	check((spot.get("labels") as Array).is_empty(), "as falas somem da tela")
	await wait(1.8)
	check(_playing(), "parou de novo: ouve de novo")
	p.call("take_damage", 1)
	await wait(0.1)
	check(not _playing(), "apanhou: corta")

	await _open(SPOTS[1][0], SPOTS[1][1], true)
	var foe: Node2D = current_scene.get_node("Enemies").get_child(0)
	foe.set_physics_process(false)
	foe.global_position = spot.global_position + Vector2(200, -28)
	await wait(2.8)
	check(not _playing(), "inimigo vivo por perto: não se ouve")
	foe.global_position.x += 3000.0
	await wait(2.3)
	check(_playing(), "longe dele, a conversa começa sem precisar andar")

	await _open("cavernas/cavernas_02_mina", "cavernas_mina")
	await wait(2.8)
	check(not _playing(), "Mina: nada enquanto o Lapidário corta")
	gm.call("set_flag", "lapidario_vencido")

	for s: Array in SPOTS:
		await _open(s[0], s[1])
		var got := [false]
		spot.connect("heard", func() -> void: got[0] = true)
		await wait(0.6)
		var on_floor: bool = p.call("is_on_floor") and absf(p.global_position.y - (spot.global_position.y - 28.0)) < 20.0
		var voice := spot.get("_voice") as AudioStreamPlayer2D
		var spoke := false
		var left := 9.0
		while left > 0.0 and not got[0]:
			await wait(0.1)
			left -= 0.1
			spoke = spoke or (voice.playing and "ia_escuta_" in voice.stream.resource_path)
		check(on_floor and spoke and got[0] and (spot.get("labels") as Array).size() == int(s[2]), "%s: ouvem-se as %d falas, com a voz" % [s[1], s[2]])
	root.get_node("SaveManager").call("delete_save")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
