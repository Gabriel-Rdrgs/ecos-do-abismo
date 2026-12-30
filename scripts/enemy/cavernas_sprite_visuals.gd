extends CavernasVisuals
class_name CavernasSpriteVisuals

## Base dos visuais dos inimigos das Cavernas que já têm arte: desenha um quadro da folha gerada por
## tools/levels/cavernas/processar_inimigos.py (índice em CavernasSheets). A folha tem 2 px por px do jogo,
## então o quadro é desenhado a 0,5, com os pés na origem do nó (o EnemyBase espelha o nó ao virar).
## Cada subclasse diz qual folha usar (sheet_id) e escolhe o quadro do estado da IA em _pick().
## Fluidez global: crossfade suave entre poses (POSE_FADE), respiração orgânica ancorada nos pés e
## inclinação dinâmica proporcional à velocidade horizontal.

const HURT_TIME := 0.22
## Tempo que o corpo some no fim da morte (o DeathTimer do EnemyBase tira o nó em 1,6 s).
const DEATH_FADE_START := 1.1
const DEATH_FADE_TIME := 0.4
## Troca de uma tira para outra: a pose antiga desvanece enquanto a nova entra.
const POSE_FADE := 0.10

var sheet_id: String = ""
var _texture: Texture2D
var _cell: Vector2
var _base: float
var _rows: Dictionary = {}
var _hurt_t: float = 99.0
var _dead_t: float = -1.0
var _stun_t: float = -1.0
var _last_hp: int = -1
## Deslocamento extra do desenho (ex.: o Eco Retido flutuando) e cor/alfa do quadro.
var draw_offset: Vector2 = Vector2.ZERO
var tint: Color = Color.WHITE

var _lean: float = 0.0
var _pose_anim: String = ""
var _pose_frame: int = 0
var _pose_offset: Vector2 = Vector2.ZERO
var _fade_anim: String = ""
var _fade_frame: int = 0
var _fade_offset: Vector2 = Vector2.ZERO
var _fade_left: float = 0.0

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	var data: Dictionary = CavernasSheets.DATA[sheet_id]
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
	_fade_left = maxf(_fade_left - delta, 0.0)
	if enemy != null:
		if enemy.is_dead:
			_dead_t = 0.0 if _dead_t < 0.0 else _dead_t + delta
			_lean = lerpf(_lean, 0.0, minf(delta * 10.0, 1.0))
		else:
			var forward_v := enemy.velocity.x * float(enemy.facing_direction)
			var target_lean := clampf(forward_v * 0.00045, -0.10, 0.12)
			_lean = lerpf(_lean, target_lean, minf(delta * 10.0, 1.0))
		if enemy.is_stunned:
			_stun_t = 0.0 if _stun_t < 0.0 else _stun_t + delta
		else:
			_stun_t = -1.0
	super._process(delta)

func _draw() -> void:
	if _texture == null:
		return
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
	_draw_pose(String(pick[0]), int(pick[1]), Color(tint, tint.a * alpha))
	_draw_effects()

func _draw_pose(anim: String, frame: int, color: Color) -> void:
	if _pose_anim != "" and anim != _pose_anim:
		_fade_anim = _pose_anim
		_fade_frame = _pose_frame
		_fade_offset = _pose_offset
		_fade_left = POSE_FADE
	_pose_anim = anim
	_pose_frame = frame
	_pose_offset = draw_offset
	if _fade_left > 0.0 and _fade_anim != "":
		var k := 1.0 - _fade_left / POSE_FADE
		k = k * k * (3.0 - 2.0 * k)
		var now_offset := draw_offset
		draw_offset = _fade_offset
		draw_frame(_fade_anim, _fade_frame, Color(color, color.a * (1.0 - k)))
		draw_offset = now_offset
		draw_frame(anim, frame, Color(color, color.a * k))
		return
	draw_frame(anim, frame, color)

## Animação e quadro do estado atual da IA: [nome, quadro]. Sobrescreva.
func _pick() -> Array:
	return [_rows.keys()[0], 0]

## Efeitos que a arte não cobre (arcos, contornos), desenhados por cima. Sobrescreva se precisar.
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
	var breath := sin(time * 2.4) * 0.015 if _dead_t < 0.0 else 0.0
	var sc := Vector2(1.0 - breath * 0.55, 1.0 + breath)
	if absf(_lean) > 0.002 or absf(breath) > 0.001:
		draw_set_transform(draw_offset, _lean, sc)
		draw_texture_rect_region(_texture, Rect2(Vector2(-_cell.x * 0.5, -_base) * 0.5, _cell * 0.5), src, color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var dest := Rect2(Vector2(-_cell.x * 0.5, -_base) * 0.5 + draw_offset, _cell * 0.5)
	draw_texture_rect_region(_texture, dest, src, color)
