extends "res://tools/cutscene/direct_abertura.gd"

## Direção da visão das Ruínas, "a corrida do Veloz" (docs/01_game_design/proposta_visao_ruinas.md): de onde veio o Dash
## que o jogador acabou de pegar. Grava data/cutscenes/visao_ruinas.tres. Vídeos: tools/cutscene/grade_veloz.py.
## Uso (na raiz): godot --headless --path . -s res://tools/cutscene/direct_visao_ruinas.gd

func _initialize() -> void:
	var data := CutsceneData.new()
	data.id = "visao_ruinas"
	data.fade_out = 1.4
	data.shots = [_costas(), _pes(), _punho(), _vale(), _abre(), _luva(), _fim()]
	print("visao_ruinas: ", error_string(ResourceSaver.save(data, "res://data/cutscenes/visao_ruinas.tres")))
	quit()

func _film(name: String) -> CutsceneLayer:
	return _l("palma_escura.jpg", {"video": load("res://assets/cutscenes/visao/video/" + name + ".ogv"), "color": Color.WHITE})

## O grito, visto de longe. Ele fecha a mão num eco pequeno e vira as costas.
func _costas() -> CutsceneShot:
	var s := _shot(7.0, [_film("r1_costas")], [[0.1, &"visao_grito_longe", 0.0, {"shake": 3.0}], [6.1, &"visao_passo", -5.0, {"shake": 4.0}]], 0.6)
	s.ambience = &"abertura_vento"
	s.ambience_volume = 2.0
	return s

## Só os pés. As pisadas caem com o pé do vídeo (r2_pes).
func _pes() -> CutsceneShot:
	var cues := [[0.0, &"visao_desaba", 0.0]]
	for at: float in [0.53, 1.56, 2.47, 3.19, 4.3]:
		cues.append([at, &"visao_passo", 0.0, {"shake": 8.0, "punch": 0.012}])
	return _shot(4.8, [_film("r2_pes")], cues, 0.35)

## O eco guardado contra o peito; a pedra racha, e ele continua.
func _punho() -> CutsceneShot:
	var cues := [[0.2, &"visao_folego", 0.0], [2.95, &"abertura_rachadura", -5.0, {"shake": 3.0}], [5.2, &"abertura_rachadura", -10.0]]
	for at: float in [0.3, 1.2, 2.1]:
		cues.append([at, &"visao_passo", -13.0, {"shake": 2.5}])
	for i in 4:
		cues.append([3.3 + i * 0.9, &"cine_heartbeat", -5.0 + i])
	return _shot(7.2, [_film("r3_punho")], cues, 0.5)

## De longe: um ponto de luz corre, e o vale cai atrás dele. Tudo cresce e corta no silêncio.
func _vale() -> CutsceneShot:
	return _shot(4.9, [_film("r6_vale")], [[0.0, &"visao_desaba_cresce", 0.0, {"shake": 2.0}], [1.6, &"", 0.0, {"shake": 4.0}],
		[2.6, &"", 0.0, {"shake": 6.0}], [3.5, &"", 0.0, {"shake": 9.0}], [4.5, &"", 0.0, {"hush": true}]], 0.35)

## Ele abre a mão e vira pedra esperando.
func _abre() -> CutsceneShot:
	return _shot(7.0, [_film("r5_abre")], [[1.0, &"abertura_suspiro", -4.0], [3.3, &"visao_vira_pedra", 0.0]], 1.2)

## Séculos depois, a mão que chega é a do jogador.
func _luva() -> CutsceneShot:
	var s := _shot(14.2, [_film("r4_palma")], [[3.3, &"visao_pega_luz", 0.0], [4.4, &"cine_heartbeat", -3.0], [5.7, &"cine_heartbeat", -6.0],
		[7.0, &"cine_heartbeat", -10.0]], 1.8)
	s.ambience = &"abertura_vento"
	s.particles = &"ash"
	s.text = "Somos a pedra onde você pisa,\no pó que você respira."
	s.text_at = 8.4
	s.line_times = PackedFloat32Array([8.4, 10.6])
	return s

func _fim() -> CutsceneShot:
	return _say(_shot(6.4, [], [[5.4, &"cine_heartbeat", 0.0]], 1.4), "Lembre-se de nós, Eco.\nMas nunca lembre de tudo.", [0.8, 2.8])
