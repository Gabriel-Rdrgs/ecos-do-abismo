extends Node2D
class_name VilaCarrascoVisuals

## Visual do Carrasco: a folha vila_carrasco_sheet.png (arte K2–K20, docs/05_ai_handoffs/prompts_arte_vila.md;
## gerada por tools/levels/vila/process_enemy_art.py). Só escuta o VilaCarrasco; não decide nada de jogo.
## Cada estado toca uma sequência de quadros (quadro, duração); a última fica parada ou volta ao começo (laço).
## Desenhado virado para a direita (o nó Visual espelha com scale.x). Por baixo do sprite, em código: o brilho
## laranja dos avisos não aparáveis, a marca de atordoado e a corrente da fase 2 (com o machado na ponta).

const SHEET := preload("res://assets/sprites/enemy/vila_carrasco_sheet.png")
const AXE := preload("res://assets/sprites/enemy/vila_carrasco_machado.png")
const COLUMNS := 6
const ROWS := 21
const SCALE := 0.333
## Célula 430x325, pé na linha 320 da célula: offset = 325/2 - 320.
const OFFSET_Y := -157.5

## Linhas da folha (a ordem do CARRASCO no process_enemy_art.py).
enum Row {
	IDLE, WALK, TURN, CHOP_RAISE, CHOP_HOLD, CHOP, PULL, SWEEP_WINDUP, SWEEP, HURT,
	GRAB, GRAB_THROW, CHAIN_WINDUP, CHAIN_THROW, PHASE, STUN, MERCY_FALL, MERCY_GETUP, DEATH, ASH,
	CHAIN_PULL,
}

const ORANGE := Color(1.0, 0.55, 0.15)
const STUN_GOLD := Color(1.0, 0.9, 0.6)
const CHAIN := Color(0.42, 0.41, 0.4)
const CHAIN_DARK := Color(0.2, 0.19, 0.19)
## Até aqui a própria arte já mostra a corrente esticada, saindo da mão na altura do peito (quadros de
## arremesso e de puxar; px do jogo, virado para a direita). O resto, até o machado, é desenhado.
const ART_CHAIN_END := 66.0
const ART_CHAIN_Y := -62.0
## Ponta da corrente além disto: o machado está fora da mão (voando ou sendo puxado).
const AXE_OUT := 104.0

var _boss: VilaCarrasco
var _sprite: Sprite2D
var _axe: Sprite2D
var _time: float = 0.0
## Sequência tocando: [[quadro, duração], ...].
var _seq: Array = []
var _seq_i: int = 0
var _seq_left: float = 0.0
var _loop: bool = false
## Depois de uma sequência sem laço, a que vem (ex.: erguer o machado -> segurar tremendo).
var _next: Array = []
var _next_loop: bool = false


func setup(boss: VilaCarrasco) -> void:
	_boss = boss
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = SHEET
	_sprite.hframes = COLUMNS
	_sprite.vframes = ROWS
	_sprite.scale = Vector2(SCALE, SCALE)
	_sprite.offset = Vector2(0, OFFSET_Y)
	add_child(_sprite)
	_axe = Sprite2D.new()
	_axe.name = "MachadoNaCorrente"
	_axe.texture = AXE
	_axe.scale = Vector2(SCALE, SCALE)
	# centrado na ponta (a hitbox): a corrente prende no fim do cabo, a lâmina vai à frente
	_axe.visible = false
	add_child(_axe)
	boss.state_changed.connect(_on_state_changed)
	boss.health_changed.connect(_on_health_changed)
	boss.mercy_hit.connect(_on_mercy_hit)
	boss.getting_up.connect(_on_getting_up)
	boss.got_up.connect(_on_got_up)
	boss.died.connect(_on_died)
	_on_state_changed(boss.state)


## Quadros `frames` da linha `row`, cada um por `each` s.
func _frames(row: Row, frames: Array, each: float) -> Array:
	var seq: Array = []
	for f: int in frames:
		seq.append([row * COLUMNS + f, each])
	return seq


func _play(seq: Array, loop: bool = false, next: Array = [], next_loop: bool = true) -> void:
	_seq = seq
	_seq_i = 0
	_seq_left = seq[0][1]
	_loop = loop
	_next = next
	_next_loop = next_loop
	_sprite.frame = seq[0][0]


func _idle() -> Array:
	return _frames(Row.IDLE, [0, 1, 2, 3, 4, 3, 2, 1], 0.16)


func _on_state_changed(state: VilaCarrasco.State) -> void:
	var b := _boss
	match state:
		VilaCarrasco.State.DORMANT:
			_play(_idle(), true)
		VilaCarrasco.State.WALK:
			_play(_frames(Row.WALK, [0, 1, 2, 3, 4], 0.14), true)
		VilaCarrasco.State.TURN:
			_play(_frames(Row.TURN, [0, 1, 2], b.turn_time / 3.0))
		VilaCarrasco.State.CHOP_WINDUP:
			_play(_frames(Row.CHOP_RAISE, [0, 1, 2, 3], 0.08), false, _frames(Row.CHOP_HOLD, [0, 1], 0.12))
		VilaCarrasco.State.CHOP:
			_play(_frames(Row.CHOP, [0, 1], b.chop_active / 2.0))
		VilaCarrasco.State.CHOP_STUCK:
			# cravado (a janela de bater) e, no fim, arranca o machado do chão e volta ao ombro
			var stuck := b.chop_stuck
			_play(_frames(Row.CHOP, [2, 3], stuck * 0.3) + _frames(Row.PULL, [0, 1, 2], stuck * 0.4 / 3.0))
		VilaCarrasco.State.SWEEP_WINDUP:
			_play(_frames(Row.SWEEP_WINDUP, [0, 1], b.sweep_windup / 2.0))
		VilaCarrasco.State.SWEEP:
			_play(_frames(Row.SWEEP, [0, 1, 2], b.sweep_active / 3.0))
		VilaCarrasco.State.SWEEP_RECOVER:
			_play(_frames(Row.SWEEP, [3], b.sweep_recover * 0.6), false, _idle())
		VilaCarrasco.State.GRAB_WINDUP:
			_play(_frames(Row.GRAB, [0, 1, 2], b.grab_windup / 3.0))
		VilaCarrasco.State.GRAB:
			_play(_frames(Row.GRAB_THROW, [0, 1], b.grab_active / 2.0))
		VilaCarrasco.State.GRAB_RECOVER:
			_play(_frames(Row.GRAB_THROW, [2, 3], b.grab_recover / 2.0), false, _idle())
		VilaCarrasco.State.CHAIN_WINDUP:
			_play(_frames(Row.CHAIN_WINDUP, [0, 1, 2, 3], b.chain_windup / 4.0))
		VilaCarrasco.State.CHAIN_OUT, VilaCarrasco.State.CHAIN_BACK:
			_seq = [] # o quadro segue a ponta da corrente (_chain_frame)
		VilaCarrasco.State.CHAIN_RECOVER:
			_play(_frames(Row.CHAIN_PULL, [3], b.chain_recover * 0.5), false, _idle())
		VilaCarrasco.State.PARRIED:
			# o tranco do parry: a mesma tira do dano, mais lenta
			_play(_frames(Row.HURT, [0, 1, 2], b.parry_recoil_time / 3.0), false, _idle())
		VilaCarrasco.State.STAGGER:
			_play(_frames(Row.STUN, [0, 1, 2, 3, 2, 1], 0.18), true)
		VilaCarrasco.State.PHASE:
			_play(_frames(Row.PHASE, [0, 1, 2, 3, 4], b.phase_time / 5.0))
		VilaCarrasco.State.DEAD:
			pass # _on_died


## Levou dano andando: o tranco da tira de dano (golpes e avisos não são interrompidos: ele é um chefe).
func _on_health_changed(_current: int, _maximum: int) -> void:
	if _boss.is_dead or not _boss.state in [VilaCarrasco.State.WALK, VilaCarrasco.State.DORMANT]:
		return
	_play(_frames(Row.HURT, [0, 1, 2], 0.09), false, _frames(Row.WALK, [0, 1, 2, 3, 4], 0.14))


func _on_mercy_hit() -> void:
	if _boss.is_dead:
		return
	_play(_frames(Row.MERCY_FALL, [0, 1, 2, 3, 4], _boss.mercy_impact_time / 5.0))


func _on_getting_up() -> void:
	_play(_frames(Row.MERCY_GETUP, [0, 1, 2, 3], _boss.getup_time / 4.0))


func _on_got_up() -> void:
	_on_state_changed(_boss.state)


## Morre: cai de joelhos, tomba e vira cinzas (o machado fica no chão).
func _on_died() -> void:
	_play(_frames(Row.DEATH, [0, 1, 2, 3, 4], 0.22) + _frames(Row.ASH, [0, 1, 2, 3, 4], 0.3))


func _process(delta: float) -> void:
	if _boss == null:
		return
	_time += delta
	var on_chain := _boss.state in [VilaCarrasco.State.CHAIN_OUT, VilaCarrasco.State.CHAIN_BACK]
	if on_chain:
		_sprite.frame = _chain_frame()
	elif not _seq.is_empty():
		_advance(delta)
	_axe.visible = on_chain and _boss.chain_length > AXE_OUT
	if _axe.visible:
		_axe.position = Vector2(_boss.chain_length, -_boss.chain_height)
	queue_redraw()


func _advance(delta: float) -> void:
	_seq_left -= delta
	while _seq_left <= 0.0:
		if _seq_i + 1 < _seq.size():
			_seq_i += 1
		elif _loop:
			_seq_i = 0
		elif not _next.is_empty():
			_play(_next, _next_loop)
			return
		else:
			_seq_left = INF # fica no último quadro
			return
		_seq_left += _seq[_seq_i][1]
		_sprite.frame = _seq[_seq_i][0]


## Indo: braço à frente e o machado sai da mão. Voltando: puxa a corrente e pega o machado no fim.
func _chain_frame() -> int:
	var far := _boss.chain_length > AXE_OUT
	if _boss.state == VilaCarrasco.State.CHAIN_OUT:
		return Row.CHAIN_THROW * COLUMNS + (2 if far else (1 if _boss.chain_length > 20.0 else 0))
	if far:
		return Row.CHAIN_PULL * COLUMNS + (int(_time * 8.0) % 2) # mão sobre mão
	return Row.CHAIN_PULL * COLUMNS + (2 if _boss.chain_length > 20.0 else 3)


func _draw() -> void:
	if _boss == null or _boss.is_dead:
		return
	if _boss.state in VilaCarrasco.UNPARRYABLE_WINDUPS:
		var pulse := 0.35 + 0.25 * sin(_time * 18.0)
		draw_circle(Vector2(0, -56), 64.0, Color(ORANGE, pulse * 0.35))
	if _boss.is_stunned:
		draw_circle(Vector2(0, -116), 8.0 + 2.0 * sin(_time * 8.0), Color(STUN_GOLD, 0.7))
	if _axe.visible:
		var butt := Vector2(_boss.chain_length - AXE.get_width() * SCALE * 0.5 + 2.0, -_boss.chain_height)
		_draw_chain(Vector2(ART_CHAIN_END - 4.0, ART_CHAIN_Y), butt)


## Elos alternando claro/escuro, da ponta da corrente da arte até o machado.
func _draw_chain(from: Vector2, to: Vector2) -> void:
	var links := int(from.distance_to(to) / 7.0)
	for i in links:
		var p := from.lerp(to, float(i) / maxf(links, 1))
		draw_circle(p, 2.6 if i % 2 == 0 else 2.0, CHAIN if i % 2 == 0 else CHAIN_DARK)
