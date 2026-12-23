extends "res://tests/ruinas_critical_path_check.gd"

## Teste de rota de PORTA A PORTA do Santuário das Almas (salas S1–S5), sem teletransporte.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/santuario_route_check.gd
##
## Usa os mesmos movimentos do ruinas_critical_path_check (teclas simuladas: andar, pular guiando no ar,
## dash no alto do pulo) e passa pelas saídas de verdade, incluindo os poços (subir pulando, descer caindo).
##   1. Rota: sala 9 das Ruínas (com o Dash) → poço do teto → S1 (vão de dash) → S2 (Colosso, ponte) →
##      S3 (poça) e volta → S2 → S4 (elevador trancado, alçapão, Fenda com dash, fundo da Fenda) e volta →
##      S2 → S5 (cinco lances) → destrava o elevador da torre e desce nele → cai pelo poço de volta à S2.
##   2. Descidas: S2 → S1 pelo poço do chão (pousa na sacada) e S1 → sala 9 (pousa no beiral).
##   3. Sem habilidade não passa: o vão de 7 da S1 sem dash; o nicho da S3 e o Portão Branco da S5 (Pulo Duplo).
##   4. Elevador da torre: o painel de baixo diz "Preso lá em cima" antes; a trava solta vai para o save.
##   5. Nada solto no ar: pedra, viga e decoração (as regras do ruinas_v2_route_check).
## Passos novos (além dos do teste das Ruínas):
##   ["up", dir, cena]               pula (segurando dir) para dentro do poço do teto até a sala trocar
##   ["prompt", nó, texto]           o aviso do painel/alçapão `nó` está visível e contém `texto`
##   ["miss", dir, r, c0, c1, nome]  um pulo para lá NÃO chega (lugar só para depois)
##   ["ride", nó, parada]            espera a plataforma `nó` chegar à parada
##   ["no_node", nó, nome]           o nó sumiu (ex.: a trava solta)
##   ["saved", nó, nome]             o nó está no save como coletado

const SAN := "res://scenes/world/santuario/"
const R9_SCENE := "res://scenes/world/ruinas/ruinas_09_visao.tscn"

const R9_UP := [ # da porta da esquerda: sobe no altar (o Dash já foi pego), pulo + dash até o beiral e vai ao poço
	["walk", 6],
	["hop", "move_right", 2, 8, 9, "sala 9: degrau do altar"],
	["hop", "move_right", 0, 10, 12, "sala 9: topo do altar"],
	["edge", 12],
	["dash", 0, 20, 23, "sala 9: pulo + dash até o beiral da direita"],
	["hop", "", -3, 19, 23, "sala 9: beiral de cima"],
	["up", "", "santuario_01_escada.tscn"],
]
const S1_BOTTOM := [ # chegou pulando do poço do chão: sobe pela esquerda até o andar 1
	["land", 4, 8, 18, "sai do poço e pousa na beirada"],
	["walk", 1],
	["hop", "", 1, 0, 2, "beiral"],
	["hop", "", -2, 0, 2, "beiral"],
	["hop", "", -5, 0, 8, "andar 1"],
	["edge", 8],
]
const S1_TOP_A := [
	["dash", -5, 16, 23, "andar 1: vão de 7 com pulo + dash"],
	["walk", 21],
	["hop", "", -8, 20, 23, "beiral"],
	["hop", "", -11, 20, 23, "beiral"],
	["hop", "", -14, 20, 23, "andar 2"],
	["walk", 9],
	["hop", "move_left", -16, 5, 6, "andar 2: laje fixa"],
	["hop", "move_left", -17, 0, 2, "da laje direto ao beiral da esquerda"],
	["hop", "", -20, 0, 2, "beiral"],
	["hop", "", -23, 0, 11, "andar 3"],
	["walk", 11],
	["hop", "move_right", -23, 14, 15, "andar 3: laje que vira"],
	["hop", "move_right", -23, 18, 23, "andar 3 (direita)"],
	["walk", 21],
	["hop", "", -26, 20, 23, "beiral"],
	["hop", "", -29, 20, 23, "beiral"],
	["hop", "", -32, 20, 23, "beiral"],
]
const S1_TOP_B := [
	["walk", 20],
	["hop", "move_left", -34, 12, 15, "laje fixa do alto"],
	["walk", 12],
	["hop", "move_left", -36, 0, 7, "sacada"],
	["walk", 5],
	["up", "", "santuario_02_praca.tscn"],
]
const S1_NICHE := [ # desvio: nicho da parede direita (Veio de Âmbar)
	["walk", 22],
	["hop", "", -35, 21, 23, "beiral curto do desvio"],
	["hop", "move_right", -38, 24, 26, "nicho na parede"],
	["got", "VeioDeAmbar1", "Veio de Âmbar no nicho da S1"],
]
const S2_TO_S3 := [ # da Âncora: beirais da parede esquerda até o terraço e a porta da S3
	["land", 24, 56, 63, "sai do poço ao lado da Âncora"],
	["walk", 56],
	["hop", "move_left", 24, 40, 51, "pula o poço do chão"],
	["walk", 1],
	["hop", "", 21, 0, 3, "beiral"],
	["hop", "", 18, 0, 3, "beiral"],
	["hop", "", 15, 0, 3, "beiral"],
	["hop", "", 12, 0, 3, "terraço da esquerda"],
	["exit", "move_left", "santuario_03_passagem.tscn"],
]
const S3 := [
	["walk", 66],
	["hop", "move_left", 8, 40, 60, "pula a poça"],
	["walk", 46],
	["miss", "", 2, 44, 52, "nicho do teto: não alcança sem Pulo Duplo"],
	["walk", 64],
	["land", 12, 62, 65, "cai na poça"],
	["hop", "move_left", 10, 61, 61, "poça: degrau"],
	["hop", "move_left", 8, 50, 60, "sai da poça"],
	["edge", 60],
	["hop", "move_right", 8, 66, 95, "pula a poça de volta"],
	["exit", "move_right", "santuario_02_praca.tscn"],
]
const S2_TO_S4 := [ # chegou pela porta de cima à esquerda: ponte, cai no vão e vai à porta de baixo
	["edge", 63],
	["hop", "move_right", 12, 68, 70, "ponte -> cabeça do Colosso"],
	["walk", 72],
	["land", 18, 70, 75, "desce pelo vão da ponte (degraus do Colosso)"],
	["exit", "move_right", "santuario_04_fenda.tscn"],
]
const S4 := [
	["walk", 30],
	["prompt", "PainelDoElevador", "Chave do Elevador"],
	["walk", 59],
	["prompt", "Alcapao", "Não abre deste lado"],
	["edge", 76],
	["dash", 8, 84, 95, "a Fenda: vão de 7 com pulo + dash"],
	["walk", 80],
	["land", 14, 79, 83, "fundo da Fenda (lápide)"],
	["hop", "move_left", 11, 77, 78, "Fenda: degrau"],
	["hop", "move_left", 8, 60, 76, "sai da Fenda"],
	["exit", "move_left", "santuario_02_praca.tscn"],
]
const S2_TO_S5 := [ # chegou pela porta de baixo à direita: sobe o Colosso, ponte, terraço, base da torre
	["walk", 78],
	["hop", "move_left", 21, 74, 75, "Colosso: entulho"],
	["hop", "move_left", 18, 72, 73, "Colosso: mão"],
	["hop", "move_left", 15, 70, 71, "Colosso: ombro"],
	["hop", "move_left", 12, 68, 70, "Colosso: cabeça"],
	["edge", 69],
	["hop", "move_right", 12, 74, 81, "cabeça -> ponte (direita)"],
	["walk", 117],
	["hop", "", 9, 116, 119, "base da torre: beiral"],
	["hop", "", 6, 116, 119, "base da torre: beiral"],
	["up", "", "santuario_05_torre.tscn"],
]
const S5 := [
	["land", 4, 8, 19, "sai do poço na base da torre"],
	["edge", 19],
	["hop", "move_right", 4, 24, 40, "pula o poço do chão"],
	["walk", 40],
	["prompt", "PainelDeBaixo", "Preso lá em cima"],
	["walk", 24],
	["hop", "move_left", 4, 8, 19, "pula o poço de volta"],
	["walk", 1],
	["hop", "", 1, 0, 3, "A: beiral"],
	["hop", "", -2, 0, 3, "A: beiral"],
	["hop", "", -5, 0, 3, "A: beiral"],
	["hop", "", -7, 0, 3, "A: piso"],
	["walk", 24],
	["hop", "move_right", -10, 25, 27, "B: laje fixa"],
	["hop", "move_right", -12, 30, 32, "B: laje que vira"],
	["hop", "move_right", -15, 34, 40, "B: beiral da coluna"],
	["hop", "", -18, 34, 40, "B: viga"],
	["walk", 20],
	["hop", "move_left", -18, 0, 14, "C: vão de 5"],
	["walk", 1],
	["hop", "", -21, 0, 3, "C: beiral"],
	["hop", "", -24, 0, 3, "C: beiral"],
	["hop", "", -27, 0, 3, "C: beiral"],
	["hop", "", -29, 0, 3, "C: piso"],
	["edge", 14],
	["dash", -29, 22, 40, "D: vão de 7 com pulo + dash"],
	["walk", 26],
	["got", "PergaminhoDardoErrante", "D: o Pergaminho Selado, logo depois do vão"],
	["walk", 38],
	["hop", "", -32, 37, 40, "D: beiral"],
	["hop", "", -35, 37, 40, "D: beiral"],
	["hop", "", -38, 37, 40, "D: beiral"],
	["hop", "", -40, 37, 40, "D: piso"],
	["walk", 1],
	["hop", "", -43, 0, 3, "E: beiral"],
	["hop", "", -46, 0, 3, "E: beiral"],
	["hop", "", -49, 0, 3, "andar da Vila"],
	["walk", 39],
	["prompt", "PainelDeCima", "Destravar"],
	["interact"],
	["no_node", "TravaDoElevador", "a trava do elevador se solta"],
	["saved", "TravaDoElevador", "a trava solta vai para o save"],
	["edge", 42],
	["miss", "move_right", -55, 43, 47, "Portão Branco: não alcança sem Pulo Duplo"],
	["walk", 45], # basta subir: ele afunda um pouco e desce sozinho
	["ride", "ElevadorDaTorre", 1],
	["land", 4, 43, 47, "o elevador desce com o player em cima"],
	["walk", 38],
	["exit", "move_left", "santuario_02_praca.tscn"],
]

var _fails_at_start := 0

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _main_route()
	await _descents()
	await _without_ability()
	_nothing_floats()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _main_route() -> void:
	await _enter_at(R9_SCENE, "porta_esq", true)
	var vision := current_scene.get_node_or_null("Visao")
	if vision != null:
		vision.free() # a visão é testada no ruinas_critical_path_check
	var legs := [["Sala 9 -> S1", R9_UP], ["S1 Escada", S1_BOTTOM + S1_TOP_A + S1_TOP_B], ["S2 -> S3", S2_TO_S3], ["S3 Passagem", S3],
		["S2 -> S4", S2_TO_S4], ["S4 Fenda", S4], ["S2 -> S5", S2_TO_S5], ["S5 Torre", S5]]
	for leg: Array in legs:
		if not await _route("Rota " + leg[0], leg[1]):
			print("     (a rota parou aqui)")
			return
	check(p.global_position.y < py(6) + 20.0, "Rota S5 -> S2: cai pelo poço e pousa no beiral da base da torre (%s)" % p.global_position)
	await _enter_at(SAN + "santuario_01_escada.tscn", "da_visao", true)
	await _route("Desvio S1 (Veio de Âmbar)", S1_BOTTOM + S1_TOP_A + S1_NICHE)

## Descidas: S2 -> S1 (pousa na sacada embaixo do poço) e S1 -> sala 9 (pousa no beiral).
func _descents() -> void:
	await _enter_at(SAN + "santuario_02_praca.tscn", "da_escada", true)
	await _route("Descida S2 -> S1", [["land", 24, 56, 63, "chega"], ["exit", "move_left", "santuario_01_escada.tscn"]])
	await _route("Descida S2 -> S1", [["land", -36, 0, 7, "cai na sacada embaixo do poço"]])
	await _enter_at(SAN + "santuario_01_escada.tscn", "da_visao", true)
	await _route("Descida S1 -> sala 9", [["land", 4, 8, 18, "chega"], ["exit", "move_right", "ruinas_09_visao.tscn"]])
	await _route("Descida S1 -> sala 9", [["land", -3, 19, 23, "cai no beiral embaixo do poço"]])

## Sem Dash o vão de 7 da S1 não passa (cai no andar de baixo e pode tentar de novo).
func _without_ability() -> void:
	await _enter_at(SAN + "santuario_01_escada.tscn", "da_visao", false)
	await _route("Sem dash", S1_BOTTOM + [["miss", "move_right", -5, 16, 23, "S1: o vão de 7 não passa só pulando"],
		["land", 4, 0, 18, "quem cai volta ao andar 0"]])

## As mesmas regras das Ruínas (do ruinas_v2_route_check): nenhuma pedra, viga ou decoração solta no ar.
func _nothing_floats() -> void:
	var rules: Object = load("res://tests/ruinas_v2_route_check.gd").new()
	for scene in ["santuario_01_escada.tscn", "santuario_02_praca.tscn", "santuario_03_passagem.tscn",
			"santuario_04_fenda.tscn", "santuario_05_torre.tscn"]:
		rules.call("_check_decor_grounded", load(SAN + scene).instantiate())
		rules.call("_check_nothing_floats", load(SAN + scene).instantiate())
	fails += int(rules.get("fails"))
	rules.free()

# ---------------------------------------------------------------- passos novos

## Abre a sala `scene` como se o player tivesse chegado pela entrada `entry`.
func _enter_at(scene: String, entry: String, with_dash: bool) -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", StringName(entry))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(scene)
	await _settle_room()
	if with_dash:
		p.get("abilities").call("unlock", &"dash")

## Roda os passos; os do teste das Ruínas vão para o _play dele. Devolve se a rota inteira deu certo.
func _route(label: String, steps: Array) -> bool:
	_fails_at_start = fails
	for s: Array in steps:
		match s[0]:
			"up":
				var ok := await _jump_up(s[1], s[2])
				check(ok, "%s: pula no poço do teto e sobe para %s (parou em %s)" % [label, s[2], p.global_position])
			"prompt":
				await _wait(0.2)
				var node: Node = current_scene.get_node_or_null(s[1])
				var prompt: Node = node.get("prompt") if node != null else null
				var text: String = str(prompt.get_node("Text").text) if prompt != null else ""
				check(prompt != null and prompt.visible and text.contains(s[2]),
					"%s: o aviso de %s diz \"%s\" (\"%s\")" % [label, s[1], s[2], text])
			"miss":
				var pos := await _hop(s[1], s[2], s[3], s[4])
				check(not _landed(pos, s[2], s[3], s[4]), "%s: %s (%s)" % [label, s[5], pos])
				await _until_floor()
			"ride":
				var plat: Node = current_scene.get_node(s[1])
				for i in 900:
					await _tick()
					if not bool(plat.get("is_moving")) and int(plat.get("stop")) == s[2]:
						break
				check(int(plat.get("stop")) == s[2] and not bool(plat.get("is_moving")), "%s: o elevador chega à parada %d" % [label, s[2]])
			"saved":
				var keys: Array = root.get_node("GameManager").get("collected_items")
				var found := false
				for k: String in keys:
					found = found or k.ends_with("::" + str(s[1]))
				check(found, "%s: %s (%s)" % [label, s[2], keys])
			"no_node":
				await _wait(0.8)
				check(not current_scene.has_node(s[1]), "%s: %s" % [label, s[2]])
			_:
				await _play(label, [s])
		if fails > _fails_at_start:
			_release_all()
			return false
	_release_all()
	return true

## Pula (segurando o pulo e `dir`) até a sala trocar para `scene`: a saída do alto do poço funciona.
func _jump_up(dir: String, scene: String) -> bool:
	await _until_floor()
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	var ok := false
	for i in 240:
		await _tick()
		if current_scene != null and current_scene.scene_file_path.ends_with(scene):
			ok = true
			break
	_release_all()
	if ok:
		await _settle_room()
	return ok
