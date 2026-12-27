extends PantanoSpriteVisuals
class_name PantanoPrimeiraVisuals

## A Primeira da Turma com a arte das tiras (pantano_primeira_sheet.png): manto limpo, livro preso ao braço como escudo
## e a régua de ferro. Anda reta ("walk"), guarda ("idle"). Avisos: a régua erguida com a borda acesa em TEAL
## (aparável); a página arrancada e o livro fechado na frente do corpo, acesos em LARANJA (não aparáveis).
## A regra: marcas de giz por cima da cabeça contam os golpes iguais (1, 2); na devolução, o livro brilha BRANCO.
## Sem o livro (abaixo da metade) a arte só tem a pose de pé com a régua nas duas mãos (último quadro de "drop_book"):
## ela vale para a guarda e o andar, com um balanço desajeitado. Origem = entre os pés, virada para a direita.

const S := PantanoPrimeira.AiState
## Ponta da régua erguida (aviso), o livro na frente do corpo e a mão que arranca a página.
const RULER_UP := Vector2(-32, -71)
const BOOK := Vector2(18, -40)
const PAGE_HAND := Vector2(22, -50)
const CHALK := Color(0.95, 0.94, 0.88)
const WHITE := Color(1.0, 1.0, 0.95)

var _prev: int = -1
var _flash_t: float = 99.0

func _init() -> void:
	sheet_id = "primeira"

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	(enemy as PantanoPrimeira).countered.connect(func(_k: StringName) -> void: _flash_t = 0.0)

func _on_state_changed(new_state: int) -> void:
	_prev = state
	super._on_state_changed(new_state)

func _process(delta: float) -> void:
	_flash_t += delta
	super._process(delta)

## A pose de pé sem o livro (régua nas duas mãos), com um balanço que não acerta o passo.
func _bookless(speed: float) -> Array:
	draw_offset = Vector2(0, -absf(sin(time * speed)) * 1.5)
	draw_rotation = sin(time * speed * 0.5) * 0.03
	return ["drop_book", 2, false]

func _pick() -> Array:
	var p := enemy as PantanoPrimeira
	match state:
		S.LOOK:
			draw_rotation = 0.12
			if not p.has_book:
				return _bookless(2.0)
			return ["idle", loop("idle", time, 2.0), true]
		S.PATROL, S.CHASE:
			var moving := absf(p.velocity.x) > 1.0
			if not p.has_book:
				return _bookless(9.0 if moving else 2.0)
			if moving:
				return ["walk", loop("walk", time, 7.0 if state == S.CHASE else 5.0), true]
			return ["idle", loop("idle", time, 3.0), true]
		S.RULER_WINDUP:
			return ["ruler_windup", spread("ruler_windup", state_time, p.ruler_windup), false]
		S.RULER_STRIKE:
			return ["ruler_strike", 0, false]
		S.PAGE_WINDUP:
			return ["page_throw", spread("page_throw", state_time, p.page_windup) * 0.5, false]
		S.PAGE_THROW:
			return ["page_throw", 2, false]
		S.CHARGE_WINDUP:
			return ["charge_windup", spread("charge_windup", state_time, p.charge_windup), false]
		S.CHARGE:
			return ["charge", loop("charge", state_time, 10.0), true]
		S.RECOVER:
			if _prev == S.RULER_STRIKE:
				return ["ruler_strike", 1, false]
			if _prev == S.PAGE_THROW:
				return ["page_throw", 2, false]
			if not p.has_book:
				return _bookless(2.0)
			return ["idle", loop("idle", time, 3.0), true]
		S.COUNTER:
			return ["counter", spread("counter", state_time, p.counter_time), false]
		S.DROP_BOOK:
			return ["drop_book", spread("drop_book", state_time, p.drop_book_time * 0.7), false]
		S.TRIP:
			return ["trip", spread("trip", state_time, 0.3), false]
	return ["idle", loop("idle", time, 3.0), true]

func _draw_effects() -> void:
	var p := enemy as PantanoPrimeira
	match state:
		S.RULER_WINDUP:
			var k := clampf(state_time / maxf(p.ruler_windup, 0.01), 0.0, 1.0)
			glow(RULER_UP, 10.0, TEAL, 0.6 + 1.6 * k)
		S.PAGE_WINDUP:
			glow(PAGE_HAND, 8.0, ORANGE, 0.8 + 1.2 * state_time / maxf(p.page_windup, 0.01))
		S.CHARGE_WINDUP, S.CHARGE:
			glow(BOOK, 14.0, ORANGE, 1.4 if state == S.CHARGE else 0.6 + 1.4 * state_time / maxf(p.charge_windup, 0.01))
	if _flash_t < 0.3:
		glow(BOOK, 22.0, WHITE, 2.4 * (1.0 - _flash_t / 0.3))
	# as marcas de giz: quantos golpes iguais já vieram (a próxima repetição ela pega)
	if p.has_book and p.streak > 0:
		for i in p.streak:
			var x := -5.0 + i * 6.0
			draw_line(Vector2(x, -86), Vector2(x + 1.5, -78), Color(0.1, 0.1, 0.1, 0.6), 3.0)
			draw_line(Vector2(x, -86), Vector2(x + 1.5, -78), CHALK, 1.6)

func can_flinch() -> bool:
	return state in [S.PATROL, S.CHASE, S.RECOVER]
