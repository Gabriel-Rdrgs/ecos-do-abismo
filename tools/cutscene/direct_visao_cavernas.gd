extends "res://tools/cutscene/direct_visao_ruinas.gd"

## Direção da visão das Cavernas, "a última lição" (docs/01_game_design/proposta_visao_cavernas.md): de onde vieram o
## Cristal Vivo e a Garra. Grava data/cutscenes/visao_cavernas.tres. Vídeos: tools/cutscene/grade_licao.py.
## Os instantes dos sons são os dos vídeos tratados: mudou o tempo lá, acerte aqui.
## Uso (na raiz): godot --headless --path . -s res://tools/cutscene/direct_visao_cavernas.gd

func _initialize() -> void:
	var data := CutsceneData.new()
	data.id = "visao_cavernas"
	data.fade_out = 1.4
	data.music = &"visao_cavernas" # bem ao fundo; os silêncios dela estão em tools/audio/build_music.py
	data.shots = [_licao(), _fio(), _esqueceu(), _prateleira(), _lapidario(), _cresce(), _mao(), _riscos()]
	print("visao_cavernas: ", error_string(ResourceSaver.save(data, "res://data/cutscenes/visao_cavernas.tres")))
	quit()

## A mão velha guia o primeiro corte; os outros dois ela faz sozinha.
func _licao() -> CutsceneShot:
	return _shot(6.0, [_film("c1_licao")], [[1.1, &"licao_corte", 0.0], [3.9, &"licao_corte", 0.0], [5.0, &"licao_corte", 0.0]], 0.6)

## O ofício é cortado dela. Depois do estalo, nada.
func _fio() -> CutsceneShot:
	return _shot(3.0, [_film("c7_fio")], [[1.13, &"licao_fio", 0.0]], 0.15)

## As mesmas mãos, o mesmo quadro: os dedos não sabem mais. Tudo se apaga antes da queda: o tinido vem no escuro.
func _esqueceu() -> CutsceneShot:
	return _shot(7.6, [_film("c2_esqueceu")], [[5.85, &"licao_lamina_cai", 0.0]], 0.9)

## Mais um na prateleira. Só esse continua batendo.
func _prateleira() -> CutsceneShot:
	var cues := [[2.5, &"licao_corte", -12.0]] # a pedra toca a madeira
	for i in 4:
		cues.append([4.5 + i * 1.1, &"cine_heartbeat", -9.0 + i * 1.5])
	var s := _shot(9.2, [_film("c3_prateleira")], cues, 1.0)
	s.ambience = &"abertura_vento"
	s.ambience_volume = -10.0
	return s

## Só os cortes acendem a cena. Entre eles, a mão procura a dela e se fecha no vazio.
func _lapidario() -> CutsceneShot:
	return _shot(9.2, [_film("c4_lapidario")], [[0.7, &"licao_corte", -2.0, {"punch": 0.004}], [2.1, &"licao_corte", -3.0, {"punch": 0.004}],
		[5.5, &"abertura_suspiro", -10.0], [7.9, &"licao_corte", -2.0, {"punch": 0.006}]], 0.3)

## O cristal dela cresce aos trancos e engole a sala.
func _cresce() -> CutsceneShot:
	var cues := [[0.0, &"licao_cristal_cresce", 0.0]]
	var at: Array[float] = [0.55, 1.65, 2.55, 3.25, 3.8, 4.25, 4.6]
	for i in at.size():
		cues.append([at[i], &"cine_heartbeat", -6.0 + i, {"shake": 1.5 + i, "punch": 0.004 + i * 0.002}])
	return _shot(5.0, [_film("c8_cresce")], cues, 0.6)

## A primeira forma que ele faz é uma mão, e ela não solta.
func _mao() -> CutsceneShot:
	return _shot(4.8, [_film("c5_mao")], [[0.3, &"licao_garra_rasga", 0.0, {"shake": 9.0}], [1.5, &"", 0.0, {"shake": 5.0}], [2.6, &"", 0.0, {"shake": 3.0}]], 0.1)

## Os três riscos da Garra; a mão que os recebe é a do jogador.
func _riscos() -> CutsceneShot:
	var s := _say(_shot(14.4, [_film("c6_riscos")], [[4.6, &"visao_pega_luz", 0.0], [5.6, &"cine_heartbeat", -4.0], [6.8, &"cine_heartbeat", -8.0],
		[13.4, &"cine_heartbeat", 0.0]], 1.6), "A pedra não esquece.\nSó pesa.", [8.8, 10.8])
	s.ambience = &"abertura_vento"
	return s
