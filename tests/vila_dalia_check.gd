extends SceneTree

## Teste automático do arco da Dália ("A xícara a mais", layout_vila.md seção 12).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vila_dalia_check.gd
## Confere:
##   1. As 5 etapas na ordem (encontro -> pedido com carrasco_vencido -> caixa 17 -> soleira -> desfecho).
##   2. A caixa 17 em V4 só libera "Pegar" depois da etapa 2.
##   3. O Cavalinho de Madeira (KEY) entra no inventário ao pegar e sai ao deixar na soleira.
##   4. A janela da casa da Dália fica acesa com carrasco_vencido.
##   5. As marcas da história vão para o save.
##   6. O desfecho (porta entreaberta + marca dalia_desfecho + fala nova) só acontece depois de sair de V2 e voltar.

const V1 := "res://scenes/world/vila/vila_01_portoes.tscn"
const V2 := "res://scenes/world/vila/vila_02_ruas.tscn"
const V4 := "res://scenes/world/vila/vila_04_porao.tscn"
const SAVE := "user://save.json"
const BACKUP := "user://save_dalia_test_backup.json"

var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _go(scene: String) -> void:
	change_scene_to_file(scene)
	await _wait(0.6)

func _close_open_dialog() -> void:
	await _wait(0.15)
	var box: Node = current_scene.get_node_or_null("DialogBox")
	if box != null:
		box.call("close")
	await _wait(0.3)

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)

	var gm: Node = root.get_node("GameManager")
	var inv: Node = root.get_node("Inventory")
	var sm: Node = root.get_node("SaveManager")
	gm.call("new_game")

	# 1. Etapa 1: Encontro na V2
	await _go(V2)
	var dalia: Node = current_scene.get_node_or_null("VozDaDalia")
	check(dalia != null, "V2 tem o nó VozDaDalia")
	if dalia == null:
		_finish(had_save, sm)
		return
	check(str(dalia.call("prompt_verb")) == "Escutar", "etapa 1: prompt diz Escutar")
	check(str(dalia.call("current_dialog_id")) == "vila_dalia", "etapa 1: fala inicial é vila_dalia")
	check(not bool(dalia.call("is_resolved")), "etapa 1: porta ainda não está entreaberta")
	dalia.call("listen")
	await _close_open_dialog()
	check(bool(gm.call("has_flag", "vila_dalia")), "etapa 1: marca vila_dalia gravada ao fechar a fala")

	# 2. Caixa 17 bloqueada antes da etapa 2
	await _go(V4)
	var box17: Node = current_scene.get_node_or_null("Caixa17")
	check(box17 != null, "V4 tem o nó Caixa17")
	if box17 != null:
		check(not bool(box17.call("can_take")), "antes da etapa 2: Caixa 17 é só cenário (não pode pegar)")
		check(not bool(box17.call("take")), "antes da etapa 2: take() retorna false")
	check(not bool(inv.call("owns", "cavalinho_de_madeira")), "antes da etapa 2: cavalinho não está no inventário")

	# 3. Etapa 2: precisa de carrasco_vencido
	await _go(V2)
	dalia = current_scene.get_node("VozDaDalia")
	check(str(dalia.call("current_dialog_id")) == "vila_dalia", "sem carrasco_vencido: continua na etapa 1")
	gm.call("set_flag", "carrasco_vencido")
	check(str(dalia.call("current_dialog_id")) == "vila_dalia_pedido", "com carrasco_vencido: abre etapa 2 (vila_dalia_pedido)")
	# Janela da casa da Dália fica acesa com carrasco_vencido
	var dalia_facade: Node = null
	for c in current_scene.get_node("DecorBack").get_children():
		if str(c.get("keep_lit_flag")) == "carrasco_vencido":
			dalia_facade = c
			break
	check(dalia_facade != null, "V2 tem a fachada da Dália com keep_lit_flag = carrasco_vencido")
	if dalia_facade != null:
		dalia_facade.call("trigger")
		await _wait(0.8)
		check(int(dalia_facade.call("lit_windows")) >= 1, "com carrasco_vencido: janela da Dália fica acesa")
	dalia.call("listen")
	await _close_open_dialog()
	check(bool(gm.call("has_flag", "vila_dalia_pedido")), "etapa 2: marca vila_dalia_pedido gravada")

	# 4. Etapa 3: Caixa 17 em V4 libera o Cavalinho de Madeira
	await _go(V4)
	box17 = current_scene.get_node("Caixa17")
	var box17_spr: Sprite2D = box17.get_node_or_null(box17.get("box_sprite")) as Sprite2D
	check(box17_spr != null and box17_spr.texture.resource_path.ends_with("caixa_17.png"), "etapa 3: antes de pegar, o cavalinho aparece em cima da caixa 17")
	check(bool(box17.call("can_take")), "etapa 3: Caixa 17 libera Pegar depois da etapa 2")
	check(bool(box17.call("take")), "etapa 3: take() pega o Cavalinho de Madeira")
	check(box17_spr != null and box17_spr.texture.resource_path.ends_with("caixa_17_vazia.png"), "etapa 3: depois de pegar, o cavalinho some de cima da caixa 17")
	check(bool(gm.call("has_flag", "dalia_cavalinho_pego")), "etapa 3: marca dalia_cavalinho_pego gravada")
	check(bool(inv.call("owns", "cavalinho_de_madeira")), "etapa 3: Cavalinho de Madeira entrou no inventário")
	check(not bool(box17.call("can_take")), "etapa 3: Caixa 17 não deixa pegar duas vezes")

	# 5. Etapa 4: Deixar na soleira na V2
	await _go(V2)
	dalia = current_scene.get_node("VozDaDalia")
	check(bool(dalia.call("can_leave_horse")), "etapa 4: porta reconhece o cavalinho")
	check(str(dalia.call("prompt_verb")) == "Deixar na soleira", "etapa 4: prompt muda para Deixar na soleira")
	dalia.call("listen")
	await _wait(0.6) # pausa da soleira (Timer) + abertura do diálogo
	check(bool(gm.call("has_flag", "dalia_soleira")), "etapa 4: marca dalia_soleira gravada")
	check(not bool(inv.call("owns", "cavalinho_de_madeira")), "etapa 4: Cavalinho de Madeira saiu do inventário (gone_flag)")
	await _close_open_dialog()
	check(not bool(gm.call("has_flag", "dalia_desfecho")), "etapa 4: desfecho NÃO dispara antes de sair da V2")
	check(not bool(dalia.call("is_resolved")), "etapa 4: porta continua fechada na mesma visita")

	# Conferir save antes do desfecho
	gm.call("save_progress")
	var saved_text := JSON.stringify(sm.call("load_game"))
	check(saved_text.contains("vila_dalia") and saved_text.contains("vila_dalia_pedido")
		and saved_text.contains("dalia_cavalinho_pego") and saved_text.contains("dalia_soleira"),
		"save guarda as marcas do arco da Dália")

	# 6. Etapa 5: Desfecho só depois de sair da V2 e voltar
	await _go(V1)
	await _go(V2)
	dalia = current_scene.get_node("VozDaDalia")
	check(bool(gm.call("has_flag", "dalia_desfecho")), "etapa 5: sair e voltar marca dalia_desfecho (laço)")
	check(bool(dalia.call("is_resolved")), "etapa 5: porta está entreaberta com luz e duas xícaras")
	check(str(dalia.call("prompt_verb")) == "Escutar", "etapa 5: prompt volta para Escutar")
	check(str(dalia.call("current_dialog_id")) == "vila_dalia_desfecho", "etapa 5: fala troca para vila_dalia_desfecho")
	dalia.call("listen")
	await _close_open_dialog()
	check(str(dalia.call("current_dialog_id")) == "vila_dalia_desfecho", "etapa 5: falas antigas saíram da roda")
	gm.call("save_progress")
	check(JSON.stringify(sm.call("load_game")).contains("dalia_desfecho"), "save guarda dalia_desfecho")

	_finish(had_save, sm)

func _finish(had_save: bool, sm: Node) -> void:
	sm.call("delete_save")
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
