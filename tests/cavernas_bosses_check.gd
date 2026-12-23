extends SceneTree

## Teste dos chefes das Cavernas de Cristal, nas salas de verdade.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_bosses_check.gd
## Lapidário (K2, Mina dos Lapidários):
## - dorme até o jogador descer para a arena; aí acorda, a tranca da entrada fecha e a barra aparece;
## - lapidação: 4 cortes com a PAUSA antes do último (o ritmo que ensina a contar);
## - estocada: não aparável (dano mesmo aparando) e depois ele fica de costas;
## - corte em X: parry atordoa na hora;
## - na metade da vida "lapida a sala": 3 pontos laranja no chão;
## - morto: grava "lapidario_vencido", abre a tranca e o portão de cristal, vai para o save; voltando à
##   sala ele não está mais lá e o portão continua aberto.
## Túmulo das Lâminas Gêmeas (K2): coberto de cristal enquanto o Lapidário vive; vencido, o cristal se parte,
## aparecem a lápide ("Ler") e as lâminas ("Tomar"); E toma (aprende a arma sem equipar), a cerimônia e a tela
## "Nova arma" passam, a marca "laminas_gemeas" vai
## para o save e, voltando à sala, o túmulo fica vazio (sem "Tomar") e a lápide continua.
## Cristal Vivo (K7, Coração Refletido):
## - acorda quando o jogador cai na arena; com o núcleo fechado a magia volta e o físico tira 0,5×;
## - parry no golpe segurado do reflexo: o reflexo estilhaça e o núcleo abre (2×);
## - a mão segue o jogador, desce e quebra o pilar embaixo; golpes na mão presa tiram postura;
## - o feixe da fase 1 é bloqueado pelos pilares (atrás do pilar não toma dano; na frente, toma);
## - metade da vida: fase 2 (todos os pilares estouram); morto: marca "cristal_vivo_vencido" e save.
## (O save do jogador é guardado antes e devolvido no fim.)

const DIR := "res://scenes/world/cavernas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
# CavernasLapidario.AiState
const L_DORMANT := 0
const L_CUT_WINDUP := 2
const L_CUT := 3
const L_THRUST_WINDUP := 6
const L_EXPOSED := 8
const L_X_HOLD := 9
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func fy(r: float) -> float: return 11.0 + 32.0 * r

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _check_lapidario()
	await _check_cristal_vivo()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _enter(scene: String, entry: String) -> void:
	var gm := root.get_node("GameManager")
	gm.set("_pending_entry", StringName(entry))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + scene)
	for i in 30:
		await physics_frame
	p = current_scene.get_node("Player")
	for i in 240:
		if not bool(p.get("transition").get("is_active")):
			break
		await physics_frame
	await wait(0.2)

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func _until(cond: Callable, max_sec: float) -> bool:
	var t := 0.0
	while t < max_sec:
		if cond.call():
			return true
		await physics_frame
		t += 1.0 / 60.0
	return false

## Player cheio e parado a `dx` px do Lapidário, no chão da arena, de frente para ele.
func _face(l: Node2D, dx: float) -> void:
	p.global_position = Vector2(l.global_position.x + dx, fy(18) - 28.0)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.call("face", -1 if dx > 0.0 else 1)
	p.get_node("Defense").call("reset")

func _check_lapidario() -> void:
	root.get_node("GameManager").new_game()
	await _enter("cavernas_02_mina.tscn", "porta_esq")
	var l: Node2D = current_scene.get_node("Enemies/Lapidario")
	var lock: Node = current_scene.get_node("TrancaDaArena")
	var gate: Node = current_scene.get_node("PortaoDeCristal")
	check(int(l.get("ai_state")) == L_DORMANT, "Lapidário: dorme enquanto o jogador está no degrau da entrada")
	check(not bool(lock.get("is_closed")), "Lapidário: a entrada da arena está aberta antes da luta")
	check(bool(gate.get("is_closed")), "Lapidário: o portão de cristal (para o Poço) está fechado")
	var tomb: Node2D = current_scene.get_node("TumuloDasLaminas")
	check(bool(tomb.get("covered")) and not (tomb.get_node("Lapide") as Node2D).visible \
		and not (tomb.get_node("Laminas") as Node2D).visible, "Túmulo: coberto de cristal enquanto o Lapidário vive")
	# desce para a arena
	_face(l, -300.0)
	var woke: bool = await _until(func() -> bool: return int(l.get("ai_state")) != L_DORMANT, 1.0)
	check(woke, "Lapidário: acorda quando o jogador desce para a arena")
	check(bool(lock.get("is_closed")), "Lapidário: a arena tranca")
	check(bool((l.get_node("HealthBar") as CanvasLayer).visible), "Lapidário: a barra de chefe aparece")
	l.set("rng", _fixed_rng())
	# lapidação: a pausa antes do último corte é a maior
	_face(l, -300.0)
	await wait(0.1)
	var gaps: Array[float] = []
	var t0 := [Time.get_ticks_msec()]
	l.connect("ai_state_changed", func(s: int) -> void:
		if s == L_CUT:
			gaps.append((Time.get_ticks_msec() - t0[0]) / 1000.0)
			t0[0] = Time.get_ticks_msec())
	l.call("start_lapidation")
	await _until(func() -> bool: return gaps.size() >= 4, 3.0)
	check(gaps.size() == 4 and gaps[3] > gaps[1] + 0.3 and gaps[3] > gaps[2] + 0.3,
		"Lapidário: 4 cortes, com a pausa antes do último (%s)" % [gaps])
	await wait(1.0)
	# estocada: aparar não adianta
	_face(l, -150.0)
	l.call("set_facing", -1)
	var hp0: int = p.get("current_hp")
	l.call("start_thrust")
	await _until(func() -> bool: return int(l.get("ai_state")) == L_THRUST_WINDUP, 1.0)
	await _press("parry")
	var exposed: bool = await _until(func() -> bool: return int(l.get("ai_state")) == L_EXPOSED, 1.5)
	check(int(p.get("current_hp")) < hp0, "Lapidário: a estocada não é aparável (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	check(exposed, "Lapidário: depois da estocada fica de costas")
	await wait(1.6)
	# corte em X: parry no tempo atordoa
	_face(l, -44.0)
	l.call("set_facing", -1)
	hp0 = p.get("current_hp")
	l.call("start_x")
	await _until(func() -> bool: return int(l.get("ai_state")) == L_X_HOLD \
		and (l.get_node("StateTimer") as Timer).time_left < 0.06, 2.0)
	await _press("parry")
	await wait(0.3)
	check(bool(l.get("is_stunned")), "Lapidário: parry no corte em X atordoa")
	check(int(p.get("current_hp")) == hp0, "Lapidário: corte em X aparado, sem dano")
	await wait(2.5)
	# metade da vida: lapida a sala
	p.global_position.x = l.global_position.x - 300.0
	var hb: Area2D = l.get_node("HurtBox")
	# a vida muda com o ajuste das faixas: põe logo acima da metade e um golpe pequeno passa dela
	l.set("current_hp", int(l.get("max_hp")) / 2 + 5)
	hb.call("take_damage", 40, l.global_position + Vector2(-30, -30), 0.0, false)
	check(bool(l.get("in_phase2")), "Lapidário: passa da metade da vida")
	await wait(0.1)
	l.call("start_carve")
	await physics_frame
	var marks := 0
	for n: Node in current_scene.get_children():
		if n.name.begins_with("PerigoNoChao"):
			marks += 1
	check(marks == 3, "Lapidário: lapidar a sala marca 3 pontos no chão (%d)" % marks)
	# morte
	await wait(1.5)
	p.global_position.x = l.global_position.x - 300.0
	hb.call("take_damage", 5000, l.global_position + Vector2(-30, -30), 0.0, false)
	await wait(0.5)
	var gm := root.get_node("GameManager")
	check(bool(gm.call("has_flag", "lapidario_vencido")), "Lapidário: a vitória vira marca da história")
	check(not bool(lock.get("is_closed")), "Lapidário: vencido, a tranca da arena abre")
	check(not bool(gate.get("is_closed")), "Lapidário: vencido, o portão de cristal abre")
	await _check_tomb(tomb)
	# voltando à sala
	await _enter("cavernas_02_mina.tscn", "porta_esq")
	check(not current_scene.has_node("Enemies/Lapidario"), "Lapidário: voltando à sala, ele não está mais lá")
	check(not bool(current_scene.get_node("PortaoDeCristal").get("is_closed")), "Lapidário: o portão continua aberto")
	var t2: Node2D = current_scene.get_node("TumuloDasLaminas")
	check(not bool(t2.get("covered")) and (t2.get_node("Lapide") as Node2D).visible, "Túmulo: voltando à sala, aberto e com a lápide")
	check(not t2.has_node("Laminas") or not (t2.get_node("Laminas") as Node2D).visible, "Túmulo: voltando à sala, as lâminas não estão mais lá")

## Lapidário vencido (player na sala): o cristal se parte; "Tomar" perto das lâminas; E toma (cerimônia,
## marca e save).
func _check_tomb(tomb: Node2D) -> void:
	await wait(float(tomb.get("reveal_delay")) + 0.8)
	var stone := tomb.get_node("Lapide") as Node2D
	var blades := tomb.get_node("Laminas") as Node2D
	check(not bool(tomb.get("covered")) and stone.visible and blades.visible, "Túmulo: com o Lapidário vencido, o cristal se parte (lápide e lâminas)")
	p.global_position = Vector2(blades.global_position.x - 10.0, tomb.global_position.y - 28.0)
	p.set("velocity", Vector2.ZERO)
	await wait(0.4)
	var prompt := blades.get_node("Prompt") as Node2D
	check(prompt.visible and str(prompt.get_node("Text").get("text")) == "Tomar", "Túmulo: perto das lâminas aparece \"Tomar\"")
	for pressed: bool in [true, false]: # evento de verdade: o túmulo escuta _unhandled_input
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await physics_frame
	await _close_screens(3.0)
	while paused:
		await _tick_paused()
	var gm := root.get_node("GameManager")
	check(bool(gm.call("has_flag", "laminas_gemeas")), "Túmulo: E toma as Lâminas Gêmeas (marca da história)")
	check(FileAccess.get_file_as_string(SAVE).contains("laminas_gemeas"), "Túmulo: as Lâminas vão no save")
	var weapons := p.get_node("Weapons")
	check(bool(weapons.call("knows", &"laminas_gemeas")), "Túmulo: tomar ensina a arma (Lâminas Gêmeas)")
	check(weapons.get("current").get("id") != &"laminas_gemeas", "Túmulo: tomar não equipa (a troca é na Âncora)")
	check(bool(root.get_node("Inventory").call("owns", "laminas_gemeas")), "Túmulo: as Lâminas aparecem em Objetos")
	check(not prompt.visible, "Túmulo: depois de tomar, sem \"Tomar\"")
	# a lápide lê (LoreStone com o texto do túmulo)
	check(str(stone.get("lore_id")) == "tumulo_laminas" and ResourceLoader.exists("res://data/lore/tumulo_laminas.tres"), "Túmulo: a lápide tem o texto da aprendiz")

## Player cheio, parado no chão da arena do Cristal Vivo em x.
func _stand(x: float) -> void:
	p.global_position = Vector2(x, fy(16) - 28.0)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.get_node("Defense").call("reset")

func _check_cristal_vivo() -> void:
	root.get_node("GameManager").new_game()
	await _enter("cavernas_07_coracao.tscn", "do_coracao")
	var b: Node2D = current_scene.get_node_or_null("Enemies/CristalVivo")
	check(b != null, "Cristal Vivo: está na arena")
	if b == null:
		return
	await _until(func() -> bool: return bool(p.call("is_on_floor")), 3.0)
	await wait(0.3)
	check(int(b.get("ai_state")) != 0, "Cristal Vivo: acorda quando o jogador cai na arena")
	# o teste comanda os golpes: ele descansa "para sempre" entre um e outro
	b.set("idle_time", 999.0)
	b.set("idle_time_phase2", 999.0)
	(b.get_node("StateTimer") as Timer).start(999.0)
	var bx: float = b.global_position.x
	var hb: Area2D = b.get_node("HurtBox")
	# magia no corpo volta
	_stand(bx - 200.0)
	p.call("face", 1)
	await wait(0.2)
	var hp_b: int = b.get("current_hp")
	var spell: Node2D = load("res://scenes/projectiles/eco_projectile.tscn").instantiate()
	spell.set("direction", 1)
	spell.set("caster_stats", p.get("stats"))
	current_scene.add_child(spell)
	spell.global_position = (hb as Node2D).global_position + Vector2(-90, 0)
	var back: bool = await _until(func() -> bool: return current_scene.has_node("TiroRefletido"), 1.0)
	check(back and int(b.get("current_hp")) == hp_b, "Cristal Vivo: núcleo fechado, a magia volta")
	# físico no núcleo fechado: metade
	hp_b = b.get("current_hp")
	hb.call("take_damage", 20, (hb as Node2D).global_position + Vector2(-30, 0), 0.0, false)
	check(hp_b - int(b.get("current_hp")) == 10, "Cristal Vivo: núcleo fechado, golpe físico tira metade (%d)" % (hp_b - int(b.get("current_hp"))))
	# reflexo: parry no segurado abre o núcleo
	_stand(bx - 260.0)
	p.call("face", 1) # o reflexo sai do lado do corpo (à direita do jogador)
	b.call("start_reflection")
	var refl: Array = b.get("reflections")
	check(refl.size() == 1, "Cristal Vivo: solta um reflexo do Vagante")
	var r: Node2D = refl[0]
	var holding: bool = await _until(func() -> bool: return is_instance_valid(r) and bool(r.call("is_holding")) \
		and (r.get_node("StateTimer") as Timer).time_left < 0.06, 6.0)
	check(holding, "Cristal Vivo: o reflexo chega ao golpe segurado")
	await _press("parry")
	await wait(0.3)
	check(bool(b.get("core_open")), "Cristal Vivo: parry no golpe segurado estilhaça o reflexo e abre o núcleo")
	hp_b = b.get("current_hp")
	hb.call("take_damage", 20, (hb as Node2D).global_position + Vector2(-30, 0), 0.0, false)
	check(hp_b - int(b.get("current_hp")) == 40, "Cristal Vivo: núcleo aberto, o dobro (%d)" % (hp_b - int(b.get("current_hp"))))
	await wait(3.2)
	check(not bool(b.get("core_open")), "Cristal Vivo: o núcleo fecha de novo depois de 3 s")
	# a mão quebra o pilar embaixo
	var pillar: Node2D = current_scene.get_node("Pilar3")
	_stand(pillar.global_position.x)
	b.call("start_hand")
	var broke: bool = await _until(func() -> bool: return bool(pillar.get("is_broken")), 4.0)
	check(broke, "Cristal Vivo: a mão desce e quebra o pilar embaixo")
	var hand: Node2D = b.get_node("Mao")
	var posture: Node = b.get_node("Posture")
	var pos0: float = posture.get("current")
	(hand.get_node("HurtBox") as Area2D).call("take_damage", 10, hand.global_position + Vector2(-30, -20), 12.0, false)
	check(float(posture.get("current")) < pos0, "Cristal Vivo: golpe na mão presa tira postura do chefe")
	_stand(bx - 400.0)
	await wait(2.0)
	# feixe: atrás do pilar 2 não toma; entre o pilar e o corpo toma
	var cover: Node2D = current_scene.get_node("Pilar2")
	_stand(cover.global_position.x - 70.0)
	var hp0: int = p.get("current_hp")
	b.call("start_beam")
	await wait(1.0)
	check(int(p.get("current_hp")) == hp0, "Cristal Vivo: atrás do pilar o feixe não acerta")
	(b.get_node("StateTimer") as Timer).start(999.0)
	await wait(0.6)
	_stand(cover.global_position.x + 90.0)
	hp0 = p.get("current_hp")
	b.call("start_beam")
	await wait(1.0)
	check(int(p.get("current_hp")) < hp0, "Cristal Vivo: sem cobertura o feixe acerta")
	(b.get_node("StateTimer") as Timer).start(999.0)
	# fase 2
	_stand(bx - 400.0)
	b.set("current_hp", int(b.get("max_hp")) / 2 + 5) # logo acima da metade (a vida muda com as faixas)
	hb.call("take_damage", 100, (hb as Node2D).global_position + Vector2(-30, 0), 0.0, false)
	await wait(0.2)
	check(bool(b.get("in_phase2")), "Cristal Vivo: passa da metade da vida (fase 2)")
	var whole := 0
	for n: Node in current_scene.get_children():
		if n.name.begins_with("Pilar") and not bool(n.get("is_broken")):
			whole += 1
	check(whole == 0, "Cristal Vivo: na fase 2 os pilares estouram (%d inteiros)" % whole)
	await wait(1.6)
	(b.get_node("StateTimer") as Timer).start(999.0)
	hb.call("take_damage", 5000, (hb as Node2D).global_position + Vector2(-30, 0), 0.0, false)
	await wait(0.5)
	check(bool(root.get_node("GameManager").call("has_flag", "cristal_vivo_vencido")), "Cristal Vivo: a vitória vira marca da história")
	await _check_reward()

## Depois do Cristal Vivo: a recompensa aparece; Fragmento II e Garra vão para o save; a visão vem depois
## da Garra; voltando à sala, nada se repete.
func _check_reward() -> void:
	var gm := root.get_node("GameManager")
	var garra: Node2D = current_scene.get_node("Items/Garra")
	var frag: Node2D = current_scene.get_node("Items/FragmentoDaChama2")
	var visao: Node = current_scene.get_node("Visao")
	check(not garra.visible and not frag.visible, "Recompensa: escondida logo que o chefe cai")
	# a cena da morte (CristalFarewell): os cristais se apagam um a um, só o núcleo fica aceso
	var farewell: Node2D = current_scene.get_node("DespedidaDoCristal")
	var lights := func() -> int:
		var n := 0
		for m: ShaderMaterial in farewell.get("_materials"):
			if float(m.get_shader_parameter("lit")) > 0.5:
				n += 1
		return n
	check(lights.call() == 7, "Morte: os 7 cristais da sala ainda acesos (%d)" % lights.call())
	await wait(3.6)
	check(lights.call() in range(2, 6), "Morte: eles se apagam um a um (%d acesos no meio)" % lights.call())
	check(not garra.visible, "Morte: a recompensa espera a sala se apagar")
	await wait(5.6)
	check(lights.call() == 0, "Morte: no fim todos se apagaram")
	check((farewell.get_node("Nucleo/Luz") as Node2D).visible, "Morte: o núcleo continua aceso, no chão")
	check(garra.visible and frag.visible, "Recompensa: Garra e Fragmento II aparecem na arena")
	check((current_scene.get_node("LuzDaQueda") as Node2D).visible, "Recompensa: as paredes lisas da queda se acendem")
	check(visao.process_mode == Node.PROCESS_MODE_DISABLED, "Recompensa: a visão espera a Garra")
	_stand(frag.global_position.x)
	await _close_screens(3.0)
	check(bool(gm.call("has_flag", "fragmento_chama_2")), "Fragmento II: pego (marca no save, aparece nos Itens)")
	while paused:
		await _tick_paused()
	_stand(garra.global_position.x)
	var got := false
	for i in 120:
		await _tick_paused()
		if bool(p.get("abilities").call("has", &"garra")):
			got = true
			break
	check(got, "Garra: o player ganhou a habilidade")
	check(FileAccess.get_file_as_string(SAVE).contains("\"garra\""), "Garra: vai no save")
	var started := false
	var vision_quiet := false
	var vision_music := false
	var audio: Node = root.get_node("AudioManager")
	for i in 60 * 40:
		await _tick_paused()
		if is_instance_valid(visao) and bool(visao.call("has_started")):
			started = true
		if paused and started and audio.call("ambience_id") == &"":
			vision_quiet = true
		if paused and audio.call("music_id") == &"visao_cavernas":
			vision_music = true
		if started and not paused and not bool(p.get("transition").get("is_active")):
			break
	check(started, "Visão das Cavernas: toca depois da cerimônia da Garra")
	check(not paused and not bool(p.get("transition").get("is_active")), "Visão das Cavernas: no fim o controle volta")
	check(vision_music, "Visão das Cavernas: a música dela toca ao fundo")
	check(vision_quiet, "Visão das Cavernas: o ambiente da sala se cala durante ela")
	check(audio.call("music_id") == &"cavernas", "Visão das Cavernas: no fim volta a música da área")
	check(audio.call("ambience_id") != &"", "Visão das Cavernas: no fim volta o ambiente da sala")
	check(not current_scene.has_node("Escuro") and not (farewell.get_node("Nucleo/Luz") as Node2D).visible,
		"Depois da visão: a sala clareia e o núcleo está apagado")
	check((current_scene.get_node("HUD/Root") as CanvasItem).modulate.a > 0.95, "Depois da visão: a HUD volta")
	# voltando à sala
	await _enter("cavernas_07_coracao.tscn", "do_coracao")
	check(current_scene.has_node("DespedidaDoCristal/Corpo") and not current_scene.has_node("Escuro"),
		"Voltando: o corpo apagado dele continua lá, com a sala clara")
	check(not current_scene.has_node("Enemies/CristalVivo"), "Cristal Vivo: voltando à sala, ele não está mais lá")
	check(not current_scene.has_node("Items/Garra") and not current_scene.has_node("Items/FragmentoDaChama2"),
		"Recompensa: já pega, não aparece de novo")
	await wait(0.5)
	check(not current_scene.has_node("Visao") or not bool(current_scene.get_node("Visao").call("has_started")),
		"Visão das Cavernas: não se repete")

## Fecha as telas de cerimônia (J) enquanto o jogo estiver pausado.
func _close_screens(max_sec: float) -> void:
	var t := 0.0
	while t < max_sec:
		await _tick_paused()
		t += 1.0 / 60.0

var _paused_frames := 0
func _tick_paused() -> void:
	await process_frame
	if paused:
		_paused_frames += 1
		if _paused_frames % 30 == 0:
			for pressed: bool in [true, false]:
				var ev := InputEventAction.new()
				ev.action = "attack"
				ev.pressed = pressed
				Input.parse_input_event(ev)
	else:
		_paused_frames = 0

func _fixed_rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r
