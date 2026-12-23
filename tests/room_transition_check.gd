extends SceneTree

## Teste automático da transição entre salas (sem abrir o jogo).
## Como rodar (na raiz do projeto; troque "godot" pelo caminho do executável do Godot 4.8):
##     godot --headless --path . -s res://tests/room_transition_check.gd
## Imprime OK/FAIL por verificação e sai com código = número de falhas.
## O seu save é copiado antes e devolvido no fim (o teste grava saves de verdade).
## Os tipos (Player, Checkpoint...) não são usados de propósito: com -s o script é
## compilado antes dos autoloads existirem, e os scripts do jogo citam o GameManager.

const A := "res://scenes/world/test_rooms/test_room_a.tscn"
const B := "res://scenes/world/test_rooms/test_room_b.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func gm() -> Node:
	return root.get_node("GameManager")

func cur_player() -> Node:
	return current_scene.get_node("Player")

func _initialize() -> void:
	_run.call_deferred()

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("SaveManager").delete_save()
	await _checks()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _checks() -> void:
	gm().new_game()
	change_scene_to_file(A)
	await wait(0.3)
	check(current_scene.scene_file_path == A, "começa na sala A")
	var p = cur_player()
	check(p.global_position.distance_to(Vector2(100, 207)) < 2, "player no PlayerSpawn de A: %s" % p.global_position)
	check(gm().respawn_scene == A, "renascimento em A")
	check(p.is_on_floor(), "em pé no chão de tiles")
	# plataforma atravessável (tiles 14..18, linha 4: topo em y 139): cai em cima dela
	p.global_position = Vector2(512, 60)
	await wait(0.6)
	check(absf(p.global_position.y - 111.0) < 2.0 and p.is_on_floor(), "pousa na plataforma: %s" % p.global_position)
	p.global_position = Vector2(100, 207)
	await wait(0.2)

	# vida/mana/eco/lascas mudados antes de sair
	p.take_damage(50)
	p._set_mana(5)
	p.add_eco(120)
	p.amber.set_current_shards(1)
	var hp = p.current_hp
	await wait(0.7) # passa os i-frames/hurt
	# anda de verdade até a porta da direita (a saída fica fora da tela, x 928+)
	p.global_position = Vector2(740, 207)
	await wait(0.1)
	Input.action_press("move_right")
	var waited := 0.0
	while not gm()._is_traveling and waited < 3.0:
		await wait(0.02)
		waited += 0.02
	Input.action_release("move_right")
	check(gm()._is_traveling, "andar até a RoomExit começa a transição")
	var cam_right: float = current_scene.get_node("GameCamera").limit_right
	check(p.transition.is_active, "encostou na borda: anda sozinho para fora")
	await wait(0.16)
	check(p.velocity.x > 0.0, "continua andando para fora")
	check(p.global_position.x - 10.0 > cam_right, "já saiu da tela quando o escuro começa: x %.0f" % p.global_position.x)
	check(gm()._screen_fade.rect.color.a < 0.2, "o escuro só começa depois")
	waited = 0.0
	while (current_scene == null or current_scene.scene_file_path != B) and waited < 2.0:
		await process_frame
		waited += 0.005
	await process_frame
	check(current_scene.scene_file_path == B, "chegou na sala B")
	p = cur_player()
	check(p.transition.is_active and p.global_position.x < -64.0, "entra andando, ainda fora da tela: x %.0f" % p.global_position.x)
	await wait(1.0)
	check(not p.transition.is_active, "controle devolvido depois de entrar")
	check(p.global_position.x > -20.0 and p.global_position.x < 40.0, "parou logo depois da porta: x %.0f" % p.global_position.x)
	check(p.current_hp == hp, "vida mantida (%d == %d)" % [p.current_hp, hp])
	check(p.current_mana == 5, "mana mantida: %d" % p.current_mana)
	check(p.eco == 120, "eco mantido: %d" % p.eco)
	check(p.amber.current_shards == 1, "lascas mantidas: %d" % p.amber.current_shards)
	check(p.facing_direction == 1, "olhando para a direita")
	check(gm().respawn_scene == A, "renascimento continua em A")
	var fade = gm()._screen_fade
	check(fade.rect.color.a < 0.05, "tela clareou: %f" % fade.rect.color.a)

	# pega o Veio de Âmbar da sala B
	var vein = current_scene.get_node("AmberVein")
	p.global_position = vein.global_position
	await wait(0.6) # o âmbar voa até o player (sem pausar)
	check(p.amber.raw == 1, "veio coletado: Âmbar de Colosso na bolsa")
	check(gm().collected_items.has(B + "::AmberVein"), "chave com a cena: %s" % str(gm().collected_items))

	# morre na sala B
	p.global_position = Vector2(300, 207)
	await wait(0.2)
	p.kill()
	check(gm().has_lost_eco and gm().eco_lost_scene == B, "sombra de eco na sala B")
	var save = root.get_node("SaveManager").load_game()
	check(str(save.get("scene")) == A, "save aponta para a sala da Âncora (A)")
	# tela de morte (2,1 s) + carregar a sala da Âncora (a tela de carregamento entrou em 20/12)
	var t := 0.0
	while t < 6.0 and (current_scene == null or current_scene.scene_file_path != A or cur_player() == null):
		await wait(0.1)
		t += 0.1
	await wait(0.6)
	check(current_scene.scene_file_path == A, "renasceu na sala A (%.1f s)" % t)
	p = cur_player()
	check(p.global_position.distance_to(Vector2(100, 207)) < 4, "no ponto de renascimento: %s" % p.global_position)
	check(p.eco == 0 and p.current_hp == p.max_hp and not p.is_dead, "vivo, cheio e sem eco")
	check(p.amber.raw == 1 and p.amber.current_shards == p.amber.max_shards, "âmbar mantido na bolsa e lascas cheias: %d/%d" % [p.amber.current_shards, p.amber.max_shards])
	check(_find_shadow() == null, "sem sombra na sala A")

	# volta para B: veio não volta, sombra está lá
	gm().change_room(B, &"da_sala_a")
	await wait(1.6)
	check(current_scene.scene_file_path == B, "voltou para B")
	await wait(0.1)
	check(current_scene.get_node_or_null("AmberVein") == null, "veio coletado não volta")
	check(_find_shadow() != null, "sombra está na sala B")

	# volta para A e descansa
	gm().change_room(A, &"da_sala_b", -1)
	await wait(1.6)
	p = cur_player()
	check(absf(p.global_position.x - 784.0) < 12.0 and p.facing_direction == -1, "entrou pela direita andando para a esquerda: x %.0f" % p.global_position.x)
	var cp = current_scene.get_node("Checkpoint")
	gm().rest_at(p, cp.spawn_point.global_position, cp)
	check(gm().lit_checkpoints.has(A + "::Checkpoint"), "altar aceso com chave da cena")

	# continuar
	gm().continue_game()
	await wait(0.5)
	check(current_scene.scene_file_path == A, "continuar abre A")
	cp = current_scene.get_node("Checkpoint")
	check(cp.is_lit, "altar aceso ao continuar")
	check(cur_player().amber.raw == 1, "âmbar da bolsa no save")
	check(gm().has_lost_eco and gm().eco_lost_scene == B, "sombra continua em B no save")

	# saves antigos (sem cena nas chaves)
	var old := {"scene": A, "has_respawn_point": true, "respawn_position": [322, 207], "lit_checkpoints": ["Checkpoint"], "collected_items": [], "lost_eco": {"amount": 10, "position": [1, 2]}, "player": {"eco": 3}}
	gm()._reset_state()
	gm()._load_save_state(old)
	check(gm().lit_checkpoints == [A + "::Checkpoint"] and gm().eco_lost_scene == A, "save antigo convertido")


func _find_shadow() -> Node:
	for n in current_scene.get_children():
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("eco_shade.gd"):
			return n
	return null
