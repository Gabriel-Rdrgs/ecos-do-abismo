extends CavernasVisuals
class_name PantanoSpriteVisuals

## Base dos visuais dos inimigos do Pântano: desenha um quadro da folha gerada por
## tools/levels/pantano/processar_inimigos.py (índice em PantanoSheets). Igual à CavernasSpriteVisuals (mesmas
## regras de morte, atordoado e "levou golpe"), só que lendo as folhas do Pântano. A folha tem 2 px por px do
## jogo: o quadro é desenhado a 0,5, com os pés na origem do nó (o EnemyBase espelha o nó ao virar).
## Cada subclasse diz qual folha usar (sheet_id) e escolhe o quadro do estado da IA em _pick().
## Cores dos avisos (CavernasVisuals): TEAL = aparável, ORANGE = não aparável.

const HURT_TIME := 0.22
const DEATH_FADE_START := 1.1
const DEATH_FADE_TIME := 0.4
## Esporo do Pântano: amarelo-esverdeado (a borda laranja diz "não se apara").
const SPORE := Color(0.78, 0.82, 0.36)

var sheet_id: String = ""
var _texture: Texture2D
var _cell: Vector2
var _base: float
var _rows: Dictionary = {}
var _hurt_t: float = 99.0
var _dead_t: float = -1.0
var _stun_t: float = -1.0
var _last_hp: int = -1
## Deslocamento extra do desenho, giro (rad, em volta dos pés) e cor/alfa do quadro.
var draw_offset: Vector2 = Vector2.ZERO
var draw_rotation: float = 0.0
var tint: Color = Color.WHITE

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	var data: Dictionary = PantanoSheets.DATA[sheet_id]
	_texture = load(String(data["texture"])) as Texture2D
	_cell = data["cell"]
	_base = float(data["base"])
	_rows = data["rows"]
	enemy.health_changed.connect(_on_health_changed)

func _on_health_changed(current: int, _maximum: int) -> void:
	if _last_hp >= 0 and current < _last_hp:
		_hurt_t = 0.0
	_last_hp = current

func _process(delta: float) -> void:
	_hurt_t += delta
	if enemy != null:
		if enemy.is_dead:
			_dead_t = 0.0 if _dead_t < 0.0 else _dead_t + delta
		if enemy.is_stunned:
			_stun_t = 0.0 if _stun_t < 0.0 else _stun_t + delta
		else:
			_stun_t = -1.0
	super._process(delta)

func _draw() -> void:
	if _texture == null:
		return
	draw_offset = Vector2.ZERO
	draw_rotation = 0.0
	tint = Color.WHITE
	var alpha := 1.0
	var pick: Array
	if _dead_t >= 0.0:
		pick = [death_anim(), once(death_anim(), _dead_t, 6.0)]
		alpha = 1.0 - clampf((_dead_t - DEATH_FADE_START) / DEATH_FADE_TIME, 0.0, 1.0)
	elif _stun_t >= 0.0 and _rows.has("stun"):
		pick = ["stun", stun_frame(_stun_t)]
	elif _hurt_t < HURT_TIME and can_flinch() and _rows.has("hurt"):
		pick = ["hurt", once("hurt", _hurt_t, 2.0 / HURT_TIME)]
	else:
		pick = _pick()
	_draw_behind()
	draw_frame(String(pick[0]), int(pick[1]), Color(tint, tint.a * alpha))
	if _dead_t < 0.0:
		_draw_effects()

## Animação e quadro do estado atual da IA: [nome, quadro]. Sobrescreva.
func _pick() -> Array:
	return [_rows.keys()[0], 0]

## Desenhado ANTES do corpo (ex.: a língua do Sapo sai de trás da boca). Sobrescreva se precisar.
func _draw_behind() -> void:
	pass

## Efeitos que a arte não cobre (brilhos de aviso), desenhados por cima. Sobrescreva se precisar.
func _draw_effects() -> void:
	pass

## O inimigo pode mostrar "levou golpe" agora? (não interrompe golpes e avisos). Sobrescreva.
func can_flinch() -> bool:
	return true

func death_anim() -> String:
	return "death"

func frames(anim: String) -> int:
	return int(_rows[anim][1])

## Quadro de uma animação que toca uma vez e segura o último.
func once(anim: String, t: float, fps: float) -> int:
	return mini(int(t * fps), frames(anim) - 1)

## Quadro de uma animação em laço.
func loop(anim: String, t: float, fps: float) -> int:
	return int(t * fps) % frames(anim)

## Quadro de uma animação que dura `duration` segundos, do primeiro ao último quadro.
func spread(anim: String, t: float, duration: float) -> int:
	return clampi(int(t / maxf(duration, 0.01) * frames(anim)), 0, frames(anim) - 1)

## Atordoado: quadros 1–2 uma vez, 3–4 em laço.
func stun_frame(t: float) -> int:
	var fps := 8.0
	if t < 2.0 / fps:
		return int(t * fps)
	return 2 + int((t - 2.0 / fps) * 4.0) % 2

func draw_frame(anim: String, frame: int, color: Color = Color.WHITE) -> void:
	var row: int = int(_rows[anim][0])
	var src := Rect2(Vector2(_cell.x * frame, _cell.y * row), _cell)
	if draw_rotation != 0.0:
		draw_set_transform(draw_offset, draw_rotation, Vector2.ONE)
		draw_texture_rect_region(_texture, Rect2(Vector2(-_cell.x * 0.5, -_base) * 0.5, _cell * 0.5), src, color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var dest := Rect2(Vector2(-_cell.x * 0.5, -_base) * 0.5 + draw_offset, _cell * 0.5)
	draw_texture_rect_region(_texture, dest, src, color)

## Brilho redondo de aviso (vários círculos com alfa caindo).
func glow(center: Vector2, radius: float, color: Color, strength: float = 1.0) -> void:
	for i in 5:
		var k := 1.0 - i / 5.0
		draw_circle(center, radius * (0.35 + 0.65 * (i + 1) / 5.0), Color(color, color.a * 0.18 * k * strength))
