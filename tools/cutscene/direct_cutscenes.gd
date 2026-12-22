extends SceneTree

## A "direção" das cutscenes: sons no tempo, fundo, névoa, luzes e o instante de cada linha.
## Uso (na raiz do projeto):
##     godot --headless --path . -s res://tools/cutscene/direct_cutscenes.gd
## Grava em data/cutscenes/*.tres por cima desses campos; texto, pinturas e câmera ficam como estão.
## `duration` mantém o começo de cada quadro: as músicas foram cortadas para o clarão cair no lugar certo.

const DIR := "res://data/cutscenes/"
const WARM: Texture2D = preload("res://assets/cutscenes/brilho_quente.tres")
const TEAL_GLOW: Texture2D = preload("res://assets/cutscenes/brilho_eco.tres")

## Por quadro: dur, lines (s), amb [chave, dB], fog, cues [[instante, som, dB, {times, every, shake, punch, hush}]],
## tint [começo, fim], slide {índice da camada: deslize final}, color {índice da camada: cor},
## before = [pintura, instante]: ela aparece primeiro e a do quadro só surge naquele instante (no clarão),
## scene = função que devolve as camadas de uma cena animada, que toma o lugar da pintura no meio do quadro (_rua),
## clean = tira as artes provisórias que sobraram por cima da pintura final (camadas sem `image`), glow [[quente?, deslocamento (fração da tela), altura (fração), alfa, pulso, velocidade]].
## Centro de cada casa que se fecha, na faixa da rua (saída de build_rua.py).
const RUA_HOUSES: Array[float] = [-0.5013, -0.1176, 0.2322, 0.6159]
var intro: Array[Dictionary] = [
	{"dur": 13.4, "lines": [2.0, 5.2], "amb": [&"abismo", 2.0], "fog": Color(0.25, 0.45, 0.48, 0.4),
		"cues": [[2.4, &"cine_eco", 0.0, {"times": 5, "every": 2.1}]]},
	{"dur": 12.57, "lines": [1.4, 6.0], "amb": [&"vento", 0.0], "fog": Color(0.7, 0.68, 0.6, 0.35),
		"cues": [[1.7, &"cine_cinzel", 0.0, {"times": 5, "every": 2.0, "shake": 2.0, "punch": 0.006}],
			[3.9, &"rubble", -14.0, {"times": 2, "every": 4.0}]]},
	{"dur": 11.23, "lines": [0.8, 6.0], "amb": [&"abismo", 0.0],
		"cues": [[0.7, &"cine_heartbeat", -3.0, {"times": 2, "every": 1.2}], [1.7, &"cine_suga", -4.0, {}],
			[3.4, &"cine_vozes", 0.0, {}], [7.6, &"cine_queda", 0.0, {"shake": 7.0, "punch": 0.02, "hush": true}],
			[9.0, &"cine_queda", -7.0, {"shake": 3.0}]]},
	{"dur": 16.93, "lines": [1.4, 7.0], "amb": [&"abismo", 0.0], "fog": Color(0.45, 0.55, 0.75, 0.3),
		"cues": [[0.4, &"cine_whoosh", -4.0, {}], [3.6, &"cine_arranca", 0.0, {"times": 3, "every": 3.1, "punch": 0.006}],
			[12.6, &"queda_cristal_shatter", -14.0, {"hush": true}]]},
	{"dur": 15.67, "lines": [1.4, 6.6], "amb": [&"fogo", 3.0], "fog": Color(0.9, 0.85, 0.7, 0.18),
		"glow": [[true, Vector2(0.0, -0.05), 0.85, 0.42, 0.16, 2.3]],
		"cues": [[0.5, &"sino_grande", -9.0, {}], [1.2, &"cine_coro", 0.0, {}], [7.4, &"amber_burn", -5.0, {}],
			[10.6, &"door_open", -5.0, {"shake": 2.5}], [13.0, &"cine_portas", 0.0, {"shake": 5.0, "punch": 0.012}]]},
	{"dur": 13.24, "lines": [0.6, 5.4], "before": ["res://assets/cutscenes/intro/intro_05_chama_branca", 3.35], "fog": Color(0.75, 0.42, 0.25, 0.25), "amb": [&"fogo", 0.0],
		"cues": [[1.7, &"cine_suga", 0.0, {}], [3.38, &"wall_break", -2.0, {"punch": 0.07}],
			[6.4, &"cine_impacto", -2.0, {"times": 6, "every": 0.95, "shake": 3.5, "punch": 0.008}]]},
	{"dur": 11.48, "lines": [1.6, 5.3], "amb": [&"vento", 2.0], "fog": Color(0.6, 0.63, 0.68, 0.45),
		"cues": [[1.0, &"sino_caido", -13.0, {}], [3.2, &"rubble", -12.0, {}], [6.0, &"cine_eco", -2.0, {"times": 3, "every": 1.5}],
			[7.0, &"cine_vozes", -8.0, {}]]},
	{"dur": 9.8, "lines": [1.2, 5.0], "scene": "_rua", "amb": [&"vento", 0.0], "fog": Color(0.55, 0.55, 0.6, 0.4),
		"glow": [[true, Vector2(0.14, 0.24), 0.6, 0.4, 0.2, 0.7]],
		"cues": [[4.45, &"step", 0.0, {"times": 11, "every": 0.45}],
			[5.5, &"cine_portas", -8.0, {"times": 4, "every": 0.75, "shake": 1.5}], [7.0, &"cine_vozes", -7.0, {}]]},
	{"dur": 9.97, "lines": [1.2, 3.7], "fog": Color(0.2, 0.35, 0.38, 0.3),
		"cues": [[0.8, &"cine_eco", 0.0, {}], [5.6, &"cine_heartbeat", -9.0, {}], [7.4, &"cine_heartbeat", -5.0, {}],
			[8.9, &"cine_heartbeat", -2.0, {"punch": 0.01}]]},
	{"dur": 5.5, "lines": [0.9, 2.6], "cues": [[2.6, &"cine_queda", -4.0, {"shake": 3.0}]]},
	{"dur": 3.6, "lines": [0.7], "cues": [[1.9, &"cine_heartbeat", 1.0, {"punch": 0.03}]]},
]
var visao_ruinas: Array[Dictionary] = [
	{"dur": 6.35, "lines": [1.4], "amb": [&"vento", -3.0], "fog": Color(0.95, 0.95, 0.88, 0.3), "cues": [[0.8, &"cine_coro", -2.0, {}]]},
	{"dur": 9.89, "lines": [0.8, 4.6], "amb": [&"vento", -3.0],
		"cues": [[0.6, &"cine_eco", 0.0, {"times": 5, "every": 0.75}], [4.4, &"wake_gather", 0.0, {}],
			[7.6, &"wake_form", -6.0, {"punch": 0.015}]]},
	{"dur": 7.71, "lines": [0.6, 4.5], "amb": [&"abismo", 0.0],
		"cues": [[1.6, &"cine_heartbeat", 0.0, {"punch": 0.008}], [2.0, &"cine_vozes", 0.0, {}],
			[2.9, &"cine_heartbeat", 0.0, {"punch": 0.01}], [3.9, &"cine_heartbeat", 0.0, {"punch": 0.012}],
			[4.7, &"cine_heartbeat", 0.0, {"punch": 0.014}], [5.35, &"cine_heartbeat", 0.0, {"punch": 0.016}],
			[6.1, &"cine_suga", 2.0, {"hush": true}]]},
	{"dur": 5.0, "lines": [1.4], "fog": Color(0.8, 0.4, 0.22, 0.25),
		"cues": [[0.35, &"cine_grito", -4.0, {"punch": 0.09}], [0.5, &"wall_break", -3.0, {}],
			[1.3, &"rubble", -6.0, {"times": 5, "every": 0.55, "shake": 4.0}]]},
	{"dur": 11.81, "lines": [1.4, 5.6], "tint": [Color(0.85, 0.6, 0.5), Color(0.5, 0.48, 0.52)],
		"color": {1: Color(0.42, 0.36, 0.38)}, "slide": {2: Vector2(0.0, 0.07)}, "amb": [&"vento", 0.0], "fog": Color(0.45, 0.42, 0.42, 0.55),
		"cues": [[1.0, &"cine_queda", 0.0, {"shake": 8.0, "punch": 0.02}], [2.9, &"cine_queda", -5.0, {"shake": 4.0}],
			[4.4, &"cine_queda", -10.0, {"shake": 2.0}], [6.4, &"rubble", -14.0, {"hush": true}]]},
	{"dur": 6.0, "lines": [1.0, 3.1], "clean": true, "glow": [[false, Vector2(0.27, 0.0), 0.06, 0.9, 0.25, 0.7]],
		"cues": [[0.6, &"cine_eco", 2.0, {}], [3.1, &"cine_vozes", -12.0, {}]]},
]
var visao_cavernas: Array[Dictionary] = [
	{"dur": 6.73, "lines": [1.0, 3.3], "clean": true, "glow": [[false, Vector2(0.205, 0.18), 0.32, 0.5, 0.25, 0.6]], "amb": [&"abismo", 2.0], "fog": Color(0.25, 0.5, 0.5, 0.35),
		"cues": [[1.6, &"lapidario_cut", -9.0, {"times": 2, "every": 1.1}], [3.2, &"cine_arranca", 0.0, {"punch": 0.008}]]},
	{"dur": 5.78, "lines": [0.8, 2.85], "clean": true, "glow": [[false, Vector2(-0.01, 0.01), 0.4, 0.45, 0.3, 0.7]], "amb": [&"abismo", 2.0],
		"cues": [[0.9, &"queda_cristal_warn", -4.0, {}], [2.85, &"hit_stone", -4.0, {"shake": 2.0, "punch": 0.012}],
			[3.4, &"cine_vozes", -8.0, {}]]},
	{"dur": 5.51, "lines": [0.5, 2.6], "clean": true, "amb": [&"abismo", 4.0], "fog": Color(0.2, 0.5, 0.5, 0.35),
		"glow": [[false, Vector2(0.07, -0.08), 1.1, 0.3, 0.25, 0.8]],
		"cues": [[0.3, &"cristal_spike", -5.0, {"times": 5, "every": 0.5, "shake": 1.5}],
			[2.6, &"cristal_vivo_wake_voice", 0.0, {"shake": 5.0, "punch": 0.03}]]},
	{"dur": 6.0, "lines": [1.0, 3.0], "clean": true, "caption": true, "glow": [[false, Vector2(0.09, 0.12), 0.4, 0.55, 0.3, 0.5]],
		"cues": [[1.0, &"lapidario_cut", -14.0, {"times": 4, "every": 1.25}]]},
]

func _initialize() -> void:
	_direct("intro", intro)
	_direct("visao_ruinas", visao_ruinas)
	_direct("visao_cavernas", visao_cavernas)
	quit()

func _direct(id: String, plan: Array[Dictionary]) -> void:
	var data := load(DIR + id + ".tres") as CutsceneData
	assert(data.shots.size() == plan.size())
	for i in plan.size():
		var shot := data.shots[i]
		var p := plan[i]
		shot.duration = p["dur"]
		shot.line_times = PackedFloat32Array(p["lines"])
		shot.text_at = p["lines"][0]
		if p.get("caption", false): # a frase grande no meio tapava o rosto do Lapidário
			shot.text_centered = false
		shot.fog = p.get("fog", Color(0.6, 0.65, 0.7, 0.0))
		shot.ambience = p.get("amb", [&"", 0.0])[0]
		shot.ambience_volume = p.get("amb", [&"", 0.0])[1]
		var cues: Array[CutsceneCue] = []
		for c: Array in p.get("cues", []):
			var cue := CutsceneCue.new()
			cue.at = c[0]
			cue.sound = c[1]
			cue.volume = c[2]
			for key: String in c[3]:
				cue.set(key, c[3][key])
			cues.append(cue)
		shot.cues = cues
		var layers: Array[CutsceneLayer] = []
		for l: CutsceneLayer in shot.layers:
			var mine := l.resource_name in ["luz", "antes", "cena"] # postas por este script
			if not mine and not (p.get("clean", false) and l.image.is_empty()):
				layers.append(l)
		if p.has("before"):
			for l: CutsceneLayer in layers:
				l.appear_at = p["before"][1]
			var first := CutsceneLayer.new()
			first.resource_name = "antes"
			first.image = p["before"][0]
			first.placeholder = layers[0].placeholder
			first.pulse = 0.14
			first.pulse_speed_from = 0.8
			first.pulse_speed_to = 14.0
			layers.push_front(first)
		for k: int in p.get("slide", {}):
			layers[k].slide_to = p["slide"][k]
		for k: int in p.get("color", {}):
			layers[k].color = p["color"][k]
		if p.has("tint"):
			shot.tint_from = p["tint"][0]
			shot.tint_to = p["tint"][1]
		for g: Array in p.get("glow", []):
			var glow := CutsceneLayer.new()
			glow.resource_name = "luz"
			glow.placeholder = WARM if g[0] else TEAL_GLOW
			glow.additive = true
			glow.placeholder_offset = g[1]
			glow.placeholder_height = g[2]
			glow.color = Color(1, 1, 1, g[3])
			glow.pulse = g[4]
			glow.pulse_speed_from = g[5]
			glow.pulse_speed_to = g[5]
			layers.append(glow)
		if p.has("scene"):
			layers.append_array(call(p["scene"]))
		shot.layers = layers
	print(id, ": ", error_string(ResourceSaver.save(data)))

# ---------------------------------------------------------------- cenas animadas: cenário em camadas + personagens
## Uma peça da cena: centro em `at` (fração da tela), altura em fração da tela; surge em `start`.
func _piece(path: String, at: Vector2, height: float, start: float, slide := Vector2.ZERO, fade := 0.5) -> CutsceneLayer:
	var l := CutsceneLayer.new()
	l.resource_name = "cena"
	l.piece = true
	l.placeholder = load(path)
	l.placeholder_offset = at
	l.placeholder_height = height
	l.appear_at = start
	l.fade_in = fade
	l.slide_to = slide
	l.slide_linear = true
	return l

## "Fecham as portas quando elas passam": um Vagante atravessa a rua da Vila ao anoitecer e as casas se fecham uma a
## uma diante dele. Cenário: tools/cutscene/build_rua.py; as casas fechadas ficam por cima das abertas.
func _rua() -> Array[CutsceneLayer]:
	const DIR_RUA := "res://assets/cutscenes/cenas/rua_"
	const START := 4.3
	const FOLLOW := Vector2(-0.85, 0.0) # quanto a rua anda para trás no quadro inteiro (o passo do Vagante)
	var out: Array[CutsceneLayer] = []
	out.append(_piece(DIR_RUA + "ceu.png", Vector2.ZERO, 1.08, START, Vector2(-0.02, 0.0)))
	out.append(_piece(DIR_RUA + "longe.png", Vector2(0.1, 0.0), 1.0, START, FOLLOW * 0.22))
	out.append(_piece(DIR_RUA + "casas.png", Vector2(0.42, 0.0), 1.0, START, FOLLOW))
	var i := 0
	for x: float in RUA_HOUSES:
		var shut := _piece(DIR_RUA + "casa_%d_fechada.png" % i, Vector2(0.42 + x, 0.0), 1.0, 5.5 + 0.75 * i, FOLLOW, 0.08)
		out.append(shut)
		i += 1
	var walker := _piece("res://assets/sprites/enemy/vila_partido_sheet.png", Vector2(-0.12, 0.131), 0.37, START)
	walker.hframes = 6
	walker.vframes = 12
	walker.frames = PackedInt32Array([0, 1, 2, 3, 4, 5])
	walker.fps = 6.67
	walker.color = Color(0.85, 0.9, 1.0)
	out.append(walker)
	out.append(_piece(DIR_RUA + "frente.png", Vector2(2.75, 0.0), 1.1, START, FOLLOW * 4.2))
	return out
