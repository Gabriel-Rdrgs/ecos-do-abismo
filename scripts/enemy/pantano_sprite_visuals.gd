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
## Troca de uma tira para outra: a pose antiga some enquanto a nova entra.
const POSE_FADE := 0.12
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
var _pose_anim: String = ""
var _pose_frame: float = 0.0
var _pose_loop: bool = false
var _pose_offset: Vector2 = Vector2.ZERO
var _pose_rot: float = 0.0
var _fade_anim: String = ""
var _fade_frame: float = 0.0
var _fade_loop: bool = false
var _fade_offset: Vector2 = Vector2.ZERO
var _fade_rot: float = 0.0
var _fade_left: float = 0.0
var _lean: float = 0.0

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
	_fade_left = maxf(_fade_left - delta, 0.0)
	if enemy != null:
		if enemy.is_dead:
			_dead_t = 0.0 if _dead_t < 0.0 else _dead_t + delta
			_lean = lerpf(_lean, 0.0, minf(delta * 10.0, 1.0))
		else:
			var forward_v := enemy.velocity.x * float(enemy.facing_direction)
			var target_lean := clampf(forward_v * 0.00042, -0.09, 0.11)
			_lean = lerpf(_lean, target_lean, minf(delta * 10.0, 1.0))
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
		pick = [death_anim(), once(death_anim(), _dead_t, 6.0), false]
		alpha = 1.0 - clampf((_dead_t - DEATH_FADE_START) / DEATH_FADE_TIME, 0.0, 1.0)
	elif _stun_t >= 0.0 and _rows.has("stun"):
		pick = ["stun", stun_frame(_stun_t), false]
	elif _hurt_t < HURT_TIME and can_flinch() and _rows.has("hurt"):
		pick = ["hurt", once("hurt", _hurt_t, 2.0 / HURT_TIME), false]
	else:
		pick = _pick()
	_draw_behind()
	var looping := pick.size() > 2 and bool(pick[2])
	_draw_pose(String(pick[0]), float(pick[1]), looping, Color(tint, tint.a * alpha))
	if _dead_t < 0.0:
		_draw_effects()

## Desenha a pose atual. Se a tira mudou, a pose anterior some em POSE_FADE segundos.
func _draw_pose(anim: String, frame: float, looping: bool, color: Color) -> void:
	if _pose_anim != "" and anim != _pose_anim:
		_fade_anim = _pose_anim
		_fade_frame = _pose_frame
		_fade_loop = _pose_loop
		_fade_offset = _pose_offset
		_fade_rot = _pose_rot
		_fade_left = POSE_FADE
	_pose_anim = anim
	_pose_frame = frame
	_pose_loop = looping
	_pose_offset = draw_offset
	_pose_rot = draw_rotation
	if _fade_left > 0.0 and _fade_anim != "":
		var k := 1.0 - _fade_left / POSE_FADE
		k = k * k * (3.0 - 2.0 * k)
		var now_offset := draw_offset
		var now_rot := draw_rotation
		draw_offset = _fade_offset
		draw_rotation = _fade_rot
		draw_frame(_fade_anim, _fade_frame, Color(color, color.a * (1.0 - k)), _fade_loop)
		draw_offset = now_offset
		draw_rotation = now_rot
		draw_frame(anim, frame, Color(color, color.a * k), looping)
		return
	draw_frame(anim, frame, color, looping)

## Animação e quadro do estado atual da IA: [nome, quadro, em laço]. Sobrescreva.
func _pick() -> Array:
	return [_rows.keys()[0], 0.0, false]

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

## Quadro de uma animação que toca uma vez e segura o último. O valor pode ter fração: o desenho mistura com o seguinte.
func once(anim: String, t: float, fps: float) -> float:
	return minf(t * fps, float(frames(anim) - 1))

## Quadro de uma animação em laço, com fração para misturar um quadro no outro.
func loop(anim: String, t: float, fps: float) -> float:
	var n := float(frames(anim))
	if n <= 0.0:
		return 0.0
	return fposmod(t * fps, n)

## Quadro de uma animação que dura `duration` segundos, do primeiro ao último quadro.
func spread(anim: String, t: float, duration: float) -> float:
	var last := float(frames(anim) - 1)
	return clampf(t / maxf(duration, 0.01) * last, 0.0, last)

## Atordoado: quadros 1–2 uma vez, 3–4 em laço.
func stun_frame(t: float) -> float:
	var fps := 8.0
	if t < 2.0 / fps:
		return t * fps
	return 2.0 + fposmod((t - 2.0 / fps) * 4.0, 2.0)

func draw_frame(anim: String, frame: float, color: Color = Color.WHITE, looping: bool = false) -> void:
	var n := frames(anim)
	if n <= 0:
		return
	var wrapped := fposmod(frame, float(n)) if looping else clampf(frame, 0.0, float(n - 1))
	var i0 := int(floor(wrapped))
	var frac := wrapped - float(i0)
	var i1 := i0 + 1
	if i1 >= n:
		i1 = 0 if looping else i0
	# Segura o quadro e mistura só no fim, para a pose continuar legível.
	var blend := 0.0
	if i1 != i0 and frac > 0.42:
		blend = (frac - 0.42) / 0.58
		blend = blend * blend * (3.0 - 2.0 * blend)
	_draw_cell(anim, i0, Color(color, color.a * (1.0 - blend)))
	if blend > 0.02:
		_draw_cell(anim, i1, Color(color, color.a * blend))

func _draw_cell(anim: String, frame: int, color: Color) -> void:
	var row: int = int(_rows[anim][0])
	var src := Rect2(Vector2(_cell.x * float(frame), _cell.y * float(row)), _cell)
	var rot := draw_rotation + (_lean if draw_rotation == 0.0 else 0.0)
	var breath := sin(time * 2.3) * 0.015 if _dead_t < 0.0 else 0.0
	var sc := Vector2(1.0 - breath * 0.55, 1.0 + breath)
	if absf(rot) > 0.002 or absf(breath) > 0.001:
		draw_set_transform(draw_offset, rot, sc)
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
