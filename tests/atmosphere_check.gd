extends SceneTree

## Teste automático da ambientação das salas (fundo com parallax, névoa e partículas).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/atmosphere_check.gd
## Em cada uma das 9 salas das Ruínas confere que:
## - o fundo (`Backdrop`) é desenhado antes de tudo e a frente (`Foreground`) logo depois do player;
## - o céu e as três camadas de ruínas (longe, meio, perto) têm arte;
## - com a câmera no canto mais alto e no mais baixo da sala, as camadas de ruínas chegam até a
##   base da tela (nenhuma faixa vazia embaixo) e a névoa de trás também;
## - a camada de longe anda bem menos que o mundo (é o efeito parallax);
## - as partículas (cinza e fagulhas de eco) acompanham a câmera;
## - a arena do chefe tem menos névoa que as outras salas (fog_amount), sem mudar a das outras;
## - o abismo da sala 5 tem fogo: faixa de chamas (shader), chamas animadas tocando e brasas, e o fogo
##   sobe acima da borda de baixo da câmera (aparece na tela).
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const ROOMS := [
	"ruinas_00_leito.tscn", "ruinas_01_despertar.tscn", "ruinas_02_escadaria.tscn", "ruinas_03_limiar.tscn",
	"ruinas_04_salao.tscn", "ruinas_05_corredor.tscn", "ruinas_06_galeria.tscn",
	"ruinas_07_ancora_colosso.tscn", "ruinas_08_arena.tscn", "ruinas_09_visao.tscn",
]
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const SCREEN := Vector2(1152, 648)
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	for file: String in ROOMS:
		await _check_room(file)
	await _check_fog_amount()
	await _check_abyss_fire()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.copy_absolute(BACKUP, SAVE)
		DirAccess.remove_absolute(BACKUP)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Retângulo de um Sprite2D (centered = false) na tela, em pixels.
func screen_rect(sprite: Sprite2D) -> Rect2:
	var xf := sprite.get_global_transform_with_canvas()
	var size := sprite.texture.get_size() * xf.get_scale()
	return Rect2(xf.origin, size)

func _place_camera(cam: Camera2D, pos: Vector2) -> void:
	cam.global_position = pos
	cam.reset_smoothing()
	for i in 3:
		await process_frame

func _check_room(file: String) -> void:
	var room: Node = load(DIR + file).instantiate()
	root.add_child(room)
	current_scene = room
	for i in 3:
		await process_frame
	var tag := file.get_basename()
	var backdrop: Node = room.get_node_or_null("Backdrop")
	var front: Node = room.get_node_or_null("Foreground")
	var player: Node = room.get_node_or_null("Player")
	check(backdrop != null and backdrop.get_index() == 0, "%s: fundo é o primeiro a ser desenhado" % tag)
	check(front != null and player != null and front.get_index() == player.get_index() + 1,
		"%s: névoa da frente e partículas logo depois do player" % tag)
	if backdrop == null or front == null:
		room.queue_free()
		await process_frame
		return
	var cam: Camera2D = room.get_node("GameCamera")
	cam.set_process(false) # a câmera para de seguir o player; o teste a move
	var far: Sprite2D = backdrop.get_node("Far/Art")
	var layers: Array[Sprite2D] = [far, backdrop.get_node("Mid/Art"), backdrop.get_node("Near/Art")]
	var sky: TextureRect = backdrop.get_node("Sky/Clouds")
	check(sky.texture != null and layers.all(func(l: Sprite2D) -> bool: return l.texture != null),
		"%s: céu e as três camadas de ruínas têm arte" % tag)
	var fog: Sprite2D = backdrop.get_node("FogBack/Fog")
	var half := SCREEN * 0.5 / cam.zoom
	var x := (cam.limit_left + cam.limit_right) * 0.5
	var top := cam.limit_top + half.y
	var bottom := cam.limit_bottom - half.y
	var covered := true
	var fog_low := true
	for y: float in [top, bottom]:
		await _place_camera(cam, Vector2(x, y))
		for l: Sprite2D in layers:
			covered = covered and screen_rect(l).end.y >= SCREEN.y
		fog_low = fog_low and screen_rect(fog).end.y >= SCREEN.y
	check(covered, "%s: as camadas de ruínas chegam à base da tela no alto e no fundo da sala" % tag)
	check(fog_low, "%s: névoa de trás chega à base da tela" % tag)
	# parallax: a câmera anda 300 px no mundo; a camada de longe anda bem menos na tela
	var before := screen_rect(far).position.x
	await _place_camera(cam, Vector2(x + 300.0, top))
	var moved := before - screen_rect(far).position.x
	var world_moved := 300.0 * cam.zoom.x
	check(moved > 0.0 and moved < world_moved * 0.3,
		"%s: camada de longe anda %.0f px enquanto o mundo anda %.0f" % [tag, moved, world_moved])
	var motes: Node2D = front.get_node("Motes")
	check(motes.global_position.distance_to(cam.get_screen_center_position()) < 1.0,
		"%s: partículas acompanham a câmera" % tag)
	room.queue_free()
	await process_frame

## Densidade da névoa "na altura do player" (FogMid) numa sala.
func _mid_density(file: String) -> float:
	change_scene_to_file(DIR + file)
	await process_frame
	await process_frame
	var fog := current_scene.get_node("Foreground/FogMid/Fog") as Sprite2D
	return float((fog.material as ShaderMaterial).get_shader_parameter("density"))

func _check_fog_amount() -> void:
	var normal := await _mid_density("ruinas_04_salao.tscn")
	var arena := await _mid_density("ruinas_08_arena.tscn")
	var again := await _mid_density("ruinas_04_salao.tscn")
	check(arena < normal * 0.5, "arena do chefe com menos névoa (%.2f contra %.2f)" % [arena, normal])
	check(is_equal_approx(again, normal), "a névoa das outras salas não muda depois da arena (%.2f)" % again)

func _check_abyss_fire() -> void:
	change_scene_to_file(DIR + "ruinas_05_corredor.tscn")
	await process_frame
	await process_frame
	await process_frame
	var haze := current_scene.get_node_or_null("AbyssHaze")
	check(haze != null, "sala 5: o abismo tem a boca de fogo (AbyssHaze)")
	if haze == null:
		return
	var bands: Array = haze.find_children("Fogo*", "ColorRect", false, false)
	var lights: Array = haze.find_children("Luz*", "PointLight2D", false, false)
	var openings: int = (haze.get("_openings") as Array).size()
	check(openings > 0 and bands.size() == openings, "uma faixa de fogo por buraco (%d buracos, %d faixas)" % [openings, bands.size()])
	check(lights.size() == openings, "uma luz do fogo por buraco, pintando as paredes (%d)" % lights.size())
	check(haze.find_children("*", "AnimatedSprite2D", false, false).is_empty(),
		"sem as chamas em sprite de pixel art (o fogo é todo pintado pelo shader)")
	var cam: Camera2D = current_scene.get_node("GameCamera")
	var band: ColorRect = bands[0]
	check(band.global_position.y < cam.limit_bottom - 100, "o fogo sobe para dentro da tela (topo %.0f, câmera até %d)" % [band.global_position.y, cam.limit_bottom])
