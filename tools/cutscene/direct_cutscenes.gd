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

func _initialize() -> void:
	print("Nenhuma cutscene usa esta direção hoje: a abertura e as visões têm a delas (direct_abertura, direct_visao_*).")
	# _direct("id", plano) para dirigir uma nova, feita de pinturas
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
