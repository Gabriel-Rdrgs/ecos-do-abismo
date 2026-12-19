extends Area2D
class_name VilaDaliaDoor

## Porta da Dália em V2 ("A xícara a mais", layout_vila.md seção 12).
## Usa NpcTalks/TalkPhase (data/talks/dalia.tres) para as fases de conversa e marcas da história para o arco:
##   1. Encontro: "Escutar" → vila_dalia (marca "vila_dalia")
##   2. Pedido (com "vila_dalia" + "carrasco_vencido"): "Escutar" → vila_dalia_pedido (libera a caixa 17 em V4)
##   3. Caixa 17 em V4: pega o Cavalinho de Madeira (marca "dalia_cavalinho_pego")
##   4. Soleira (com o cavalinho): "Deixar na soleira" → marca "dalia_soleira" (item sai do inventário),
##      pequena pausa (Timer), e fala vila_dalia_soleira
##   5. Desfecho (ao sair de V2 e voltar com "dalia_soleira"): marca "dalia_desfecho" (laço para os finais),
##      mostra a porta entreaberta com luz quente e duas xícaras em pé, e "Escutar" troca para vila_dalia_desfecho.

const TALKS_ID := "dalia"
const HORSE_FLAG := "dalia_cavalinho_pego"
const DOORSTEP_FLAG := "dalia_soleira"
const ENDING_FLAG := "dalia_desfecho"
const SOLEIRA_DIALOG := "vila_dalia_soleira"

const WARM_LIGHT := Color(1.0, 0.78, 0.42, 0.92)
const WARM_GLOW := Color(1.0, 0.72, 0.34, 0.22)
const CUP_BODY := Color(0.84, 0.78, 0.68)
const CUP_RIM := Color(0.32, 0.24, 0.18)

@export var doorstep_pause: float = 0.45
## Deslocamento horizontal (px) da porta pintada em relação ao centro da fachada (para não tampar a janela do meio).
@export var door_offset_x: float = 0.0
## Arte final da porta entreaberta com duas xícaras (opcional; sem ela, desenha a fresta de luz em código).
@export var open_art: Texture2D

@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null
var _box: DialogBox = null
var _talks: NpcTalks = null
var _pause_timer: Timer = null
var _waiting_doorstep: bool = false
var _last_dialog_id: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_talks = NpcTalks.find(TALKS_ID)
	_pause_timer = Timer.new()
	_pause_timer.name = "DoorstepPauseTimer"
	_pause_timer.one_shot = true
	_pause_timer.wait_time = doorstep_pause
	_pause_timer.timeout.connect(_on_doorstep_pause_finished)
	add_child(_pause_timer)
	# Desfecho só acontece depois de sair da V2 e voltar com o cavalinho já deixado na soleira.
	if GameManager.has_flag(DOORSTEP_FLAG) and not GameManager.has_flag(ENDING_FLAG):
		GameManager.set_flag(ENDING_FLAG)
		GameManager.save_progress()
	_refresh_visual()

func is_resolved() -> bool:
	return GameManager.has_flag(ENDING_FLAG)

func can_leave_horse() -> bool:
	return GameManager.has_flag(HORSE_FLAG) and not GameManager.has_flag(DOORSTEP_FLAG)

func prompt_verb() -> String:
	return "Deixar na soleira" if can_leave_horse() else "Escutar"

func current_dialog_id() -> String:
	if can_leave_horse():
		return SOLEIRA_DIALOG
	if GameManager.has_flag(DOORSTEP_FLAG) and not is_resolved():
		return SOLEIRA_DIALOG
	if _talks == null:
		return "vila_dalia"
	var id := _talks.next()
	return id if not id.is_empty() else "vila_dalia"

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or _waiting_doorstep or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		listen()

## Interage com a porta ("Escutar" ou "Deixar na soleira"; também usado pelos testes).
func listen() -> void:
	if _box != null or _waiting_doorstep:
		return
	if can_leave_horse():
		GameManager.set_flag(DOORSTEP_FLAG)
		GameManager.save_progress()
		prompt.hide()
		_waiting_doorstep = true
		_pause_timer.start(doorstep_pause)
		return
	var id := current_dialog_id()
	_open_dialog(id)

func _on_doorstep_pause_finished() -> void:
	_waiting_doorstep = false
	_open_dialog(SOLEIRA_DIALOG)

func _open_dialog(id: String) -> void:
	var data := DialogData.find(id)
	if data == null:
		return
	_last_dialog_id = id
	prompt.hide()
	_box = DialogBox.open(get_tree(), data)
	_box.closed.connect(_on_box_closed)

func _on_box_closed() -> void:
	_box = null
	if _talks != null and not _last_dialog_id.is_empty():
		_talks.heard(_last_dialog_id)
		GameManager.save_progress()
	_last_dialog_id = ""
	if _player != null:
		prompt.show_text(prompt_verb(), true)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _box == null and not _waiting_doorstep:
			prompt.show_text(prompt_verb(), true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()

func _refresh_visual() -> void:
	var sprite := get_node_or_null("PortaArte") as Sprite2D
	if sprite != null:
		if is_resolved() and open_art != null:
			sprite.texture = open_art
			sprite.visible = true
		else:
			sprite.visible = false
	if is_resolved() and get_node_or_null("LuzPortaAberta") == null:
		var light := PointLight2D.new()
		light.name = "LuzPortaAberta"
		light.set_script(load("res://scripts/world/santuario_warm_light.gd"))
		light.position = Vector2(door_offset_x - 4.0, -28.0)
		light.set("radius", 95.0)
		light.set("base_energy", 0.34)
		add_child(light)
	queue_redraw()

var _flicker: float = 0.0

func _process(delta: float) -> void:
	if is_resolved():
		_flicker += delta * 2.8
		queue_redraw()

func _draw() -> void:
	var ox := door_offset_x
	if not is_resolved():
		# Uma única xícara na soleira da porta fechada (a segunda aparece no desfecho)
		var cup := Rect2(ox - 13.0, -7.0, 6.0, 6.0)
		draw_rect(cup, CUP_BODY)
		draw_rect(Rect2(cup.position.x, cup.position.y, cup.size.x, 1.8), CUP_RIM)
		draw_arc(Vector2(cup.end.x, cup.position.y + 3.0), 1.8, -PI / 2.0, PI / 2.0, 6, CUP_BODY, 1.2)
		return
	var pulse := 1.0 + 0.14 * sin(_flicker)
	if open_art != null:
		# Halo quente discreto pulsando na fresta da arte pintada (porta_dalia_aberta.png)
		var glow := Rect2(ox - 12.0, -58.0, 18.0, 54.0)
		draw_rect(glow.grow(6.0), Color(WARM_GLOW.r, WARM_GLOW.g, WARM_GLOW.b, 0.14 * pulse))
		return
	# Fresta vertical de luz quente da porta entreaberta (provisório até chegar porta_dalia_aberta.png)
	var slit := Rect2(ox + 11.0, -60.0, 5.0, 56.0)
	draw_rect(slit.grow(9.0), Color(WARM_GLOW.r, WARM_GLOW.g, WARM_GLOW.b, WARM_GLOW.a * pulse))
	draw_rect(slit.grow(3.5), Color(WARM_LIGHT, 0.45 * pulse))
	draw_rect(slit, WARM_LIGHT)
	# Feixe leve caindo na soleira
	var spill := PackedVector2Array([
		Vector2(ox + 11.0, -4.0), Vector2(ox + 16.0, -4.0),
		Vector2(ox + 28.0, 2.0), Vector2(ox + 4.0, 2.0),
	])
	draw_colored_polygon(spill, Color(WARM_LIGHT, 0.28 * pulse))
	# Segunda xícara em pé na soleira, ao lado da primeira
	var cup := Rect2(ox + 20.0, -9.0, 7.0, 7.0)
	draw_rect(cup, CUP_BODY)
	draw_rect(Rect2(cup.position.x, cup.position.y, cup.size.x, 2.0), CUP_RIM)
	draw_arc(Vector2(cup.end.x, cup.position.y + 3.5), 2.2, -PI / 2.0, PI / 2.0, 6, CUP_BODY, 1.3)
