extends SceneTree

## Direção do TESTE da abertura sem texto (docs/01_game_design/proposta_abertura_sem_texto.md): uma pintura escura
## por plano, uma única coisa viva nela, preto entre os planos, som que cresce até o silêncio.
## Imagens: tools/cutscene/build_abertura.py. Grava data/cutscenes/abertura_teste.tres (o jogo ainda usa a intro).
## Uso (na raiz): godot --headless --path . -s res://tools/cutscene/direct_abertura.gd

const DIR := "res://assets/cutscenes/abertura/"
const GLOW: Texture2D = preload("res://assets/cutscenes/brilho_eco.tres")
const WARM: Texture2D = preload("res://assets/cutscenes/brilho_quente.tres")
const FULL := 1.08 # altura das pinturas: sobra uma beira para a câmera andar

func _initialize() -> void:
	var data := CutsceneData.new()
	data.id = "abertura_teste"
	data.fade_out = 1.6
	data.shots = [_frase_inicial(), _palma(), _rosto(), _contraluz(), _coracao(), _olho(), _grito(), _estatua(), _brasa(), _vagante(), _frase_final()]
	print("abertura_teste: ", error_string(ResourceSaver.save(data, "res://data/cutscenes/abertura_teste.tres")))
	quit()

func _shot(dur: float, layers: Array, cues: Array, fade := 1.6) -> CutsceneShot:
	var s := CutsceneShot.new()
	s.duration = dur
	s.zoom_to = 1.03 # a câmera mal respira
	s.parallax = 0.0
	s.transition = CutsceneShot.Transition.BLACK
	s.transition_time = fade
	for l: CutsceneLayer in layers:
		s.layers.append(l)
	for c: Array in cues: # [instante, som, volume, {ajustes}]
		var cue := CutsceneCue.new()
		cue.at = c[0]
		cue.sound = c[1]
		cue.volume = c[2]
		if c.size() > 3:
			for key: String in c[3]:
				cue.set(key, c[3][key])
		s.cues.append(cue)
	return s

## Uma peça do plano; `o` ajusta qualquer propriedade de CutsceneLayer.
func _l(tex: Variant, o := {}) -> CutsceneLayer:
	var l := CutsceneLayer.new()
	l.piece = true
	l.placeholder = tex if tex is Texture2D else load(DIR + str(tex))
	l.placeholder_height = FULL
	for key: String in o:
		l.set(key, o[key])
	return l

func _say(s: CutsceneShot, text: String, times: Array) -> CutsceneShot:
	s.text = text
	s.text_centered = true
	s.text_at = times[0]
	s.line_times = PackedFloat32Array(times)
	return s

func _frase_inicial() -> CutsceneShot:
	return _say(_shot(5.0, [], []), "Houve um tempo em que nada se perdia.", [0.8])

## Vídeo tratado por tools/cutscene/grade_videos.py: a luz e o escuro já vêm nele.
func _film(name: String) -> CutsceneLayer:
	return _l("palma_escura.jpg", {"video": load(DIR + "video/" + name + ".ogv"), "color": Color.WHITE})

## Uma luz minúscula pousa na palma de pedra, e é ela que revela a mão; os dedos se fecham em volta.
func _palma() -> CutsceneShot:
	var s := _shot(9.0, [
		_film("v1_palma"),
		_l(GLOW, {"additive": true, "placeholder_height": 0.16, "slide_from": Vector2(0.09, -0.62), "slide_to": Vector2(0.03, 0.02),
			"slide_at": 0.6, "slide_time": 3.6, "pulse": 0.15, "pulse_speed_from": 0.8, "pulse_speed_to": 0.8}),
	], [[4.1, &"cine_eco", -8.0]])
	s.ambience = &"vento"
	s.ambience_volume = -6.0
	return s

## O rosto do Colosso: ergue o olhar para a luz, fecha os olhos, e ela vai embora.
func _rosto() -> CutsceneShot:
	var s := _shot(7.8, [_film("v2_rosto")], [[0.9, &"cine_vozes", -14.0]])
	s.pan_from = Vector2(10, 0)
	s.pan_to = Vector2(-10, 0)
	s.ambience = &"vento"
	s.ambience_volume = -6.0
	return s

## Contraluz: todos dão a sua luz ao coração, que bate.
func _contraluz() -> CutsceneShot:
	var s := _shot(8.0, [
		_l("vale_noite.jpg"),
		_l(GLOW, {"additive": true, "placeholder_height": 1.5, "placeholder_offset": Vector2(0, -0.08), "color": Color(1, 1, 1, 0.55),
			"pulse": 0.35, "pulse_speed_from": 0.9, "pulse_speed_to": 0.9}),
		_l(load("res://assets/cutscenes/visao/visao_v3_eco_perfeito.png"),
			{"placeholder_height": 0.5, "placeholder_offset": Vector2(0, -0.09), "pulse": 0.3, "pulse_speed_from": 0.9, "pulse_speed_to": 0.9}),
		_l("vulto_colossos.png", {"slide_from": Vector2(0, 0.05), "slide_to": Vector2(0, 0.02), "placeholder_height": 1.1}),
	], [[1.1, &"cine_heartbeat", -8.0, {"times": 6, "every": 1.1}], [0.5, &"cine_coro", -12.0]])
	s.particles = &"converge"
	s.ambience = &"abismo"
	s.ambience_volume = -4.0
	return s

## Cheio demais: a rachadura cresce a cada batida, até tudo parar.
func _coracao() -> CutsceneShot:
	var layers := [_l("coracao.jpg", {"pulse": 0.22, "pulse_speed_from": 0.9, "pulse_speed_to": 3.2, "scale_to": 1.08})]
	var cues := []
	var beats := [0.8, 1.8, 2.7, 3.5, 4.2, 4.8, 5.3, 5.7, 6.05, 6.35]
	for i in beats.size():
		cues.append([beats[i], &"cine_heartbeat", -7.0 + i * 0.9, {"punch": 0.006 + 0.003 * i, "shake": 0.6 * i}])
	for i in 4: # a luz que escapa pelas rachaduras
		var at: float = beats[2 + i * 2]
		layers.append(_l("ruptura.jpg", {"additive": true, "placeholder_height": 0.55 + 0.25 * i, "placeholder_offset": Vector2(-0.03, -0.02),
			"color": Color(1, 1, 1, 0.22 + 0.1 * i), "appear_at": at, "fade_in": 0.12}))
		cues.append([at, &"cristal_spike", -9.0 + i * 2.0])
	cues.append([4.6, &"cine_suga", -4.0])
	cues.append([6.6, &"", 0.0, {"hush": true}])
	var s := _shot(6.75, layers, cues, 1.0)
	s.ambience = &"abismo"
	return s

## Silêncio. Dentro do coração, um olho se abre.
func _olho() -> CutsceneShot:
	var open := {"slide_at": 1.7, "slide_time": 0.45}
	var s := _shot(4.6, [
		_l("olho.jpg", {"pulse": 0.05, "pulse_speed_from": 2.0, "pulse_speed_to": 2.0, "scale_from": 0.94, "scale_to": 1.04}),
		_l("palpebra_cima.png", open.merged({"slide_to": Vector2(0, -0.36), "placeholder_height": 1.3})),
		_l("palpebra_baixo.png", open.merged({"slide_to": Vector2(0, 0.32), "placeholder_height": 1.3})),
	], [[1.7, &"cine_eco", -16.0]], 0.3)
	return s

## O grito: a luz engole tudo e os Colossos caem contra ela.
func _grito() -> CutsceneShot:
	var s := _shot(6.0, [
		_l(WARM, {"additive": true, "placeholder_height": 2.6, "color": Color(1, 1, 1, 1.0), "vanish_at": 1.6, "fade_out": 3.6}),
		_l(GLOW, {"additive": true, "placeholder_height": 2.2, "vanish_at": 0.8, "fade_out": 2.6}),
		_l("ruptura.jpg", {"additive": true, "scale_from": 1.0, "scale_to": 1.5, "vanish_at": 1.0, "fade_out": 3.2}),
		_l("vulto_colossos.png", {"placeholder_height": 1.1, "slide_from": Vector2(0, 0.02), "vanish_at": 1.5, "fade_out": 0.7}),
		_l("vulto_colossos_caidos.png", {"placeholder_height": 1.1, "appear_at": 1.4, "fade_in": 0.7, "slide_from": Vector2(0, 0.02),
			"slide_to": Vector2(0, 0.3), "slide_at": 2.0, "slide_time": 3.2}),
	], [[0.05, &"cine_grito", 0.0, {"shake": 14.0, "punch": 0.06}], [2.6, &"cine_queda", -4.0, {"shake": 6.0}],
		[3.7, &"cine_queda", -7.0, {"shake": 4.0}]], 0.25)
	s.transition = CutsceneShot.Transition.WHITE
	s.flash_at = 0.05
	s.shake = 14.0
	s.particles = &"embers"
	return s

## O que sobrou deles.
func _estatua() -> CutsceneShot:
	var s := _shot(6.5, [_film("v3_estatua")], [], 2.0)
	s.particles = &"ash"
	s.pan_from = Vector2(-12, 6)
	s.pan_to = Vector2(12, -6)
	s.ambience = &"vento"
	return s

## Do fundo sobe uma única brasa. Quase apaga. Volta a acender.
func _brasa() -> CutsceneShot:
	var path := {"additive": true, "slide_from": Vector2(0, 0.5), "slide_to": Vector2(0, -0.3), "slide_linear": true,
		"pulse": 0.2, "pulse_speed_from": 0.9, "pulse_speed_to": 0.9}
	var s := _shot(9.0, [
		_l("poco.jpg"),
		_l(GLOW, path.merged({"placeholder_height": 0.2, "vanish_at": 3.6, "fade_out": 0.7})),
		_l(GLOW, path.merged({"placeholder_height": 0.05, "color": Color(1, 1, 1, 0.5)})),
		_l(GLOW, path.merged({"placeholder_height": 0.3, "appear_at": 5.6, "fade_in": 0.5})),
	], [[1.5, &"cine_heartbeat", -12.0], [2.9, &"cine_heartbeat", -15.0], [5.6, &"cine_heartbeat", -4.0, {"times": 3, "every": 1.2}],
		[5.6, &"cine_eco", -10.0]], 2.0)
	s.ambience = &"vento"
	s.ambience_volume = -8.0
	return s

## É você. Quase só a silhueta, e a runa batendo; no fim, ele ergue a cabeça.
func _vagante() -> CutsceneShot:
	var film := _film("v4_vagante")
	film.placeholder_offset = Vector2(0, 0.032) # o capuz longe da borda
	var s := _shot(8.0, [film], [[1.35, &"cine_heartbeat", -9.0, {"times": 5, "every": 1.35}]], 1.8)
	s.ambience = &"vento"
	s.ambience_volume = -2.0
	return s

func _frase_final() -> CutsceneShot:
	return _say(_shot(6.5, [], [[5.6, &"cine_heartbeat", 0.0]]), "O mundo esqueceu quase tudo.\nO Abismo, não.", [0.8, 2.8])
