extends Camera2D
class_name GameCamera
## Câmera que segue o player com suavização e "olha à frente" na direção em que ele está virado.
## Os limites (limit_left, limit_right, limit_top, limit_bottom) são definidos na cena de cada fase.
## Na morte, a câmera para onde está (o jogador vê a morte); no renascer, salta direto para o player.

@export var look_ahead_distance: float = 56.0 ## quanto a câmera adianta na direção do olhar (px)
@export var look_ahead_speed: float = 120.0 ## velocidade com que o adiantamento muda de lado (px/s)
@export var vertical_offset: float = -24.0 ## mira um pouco acima do centro do player
@export_group("Olhar para baixo")
## Segurando ↓/S parado no chão por `look_delay` s, a câmera desce `look_down_distance` px
## (para ver o que há embaixo antes de pular num buraco).
@export var look_down_distance: float = 130.0
@export var look_up_distance: float = 90.0
@export var look_delay: float = 0.4
@export var look_speed: float = 260.0
@export_group("Golpe de misericórdia")
## Aproximação da câmera durante a cena (× o zoom normal) e tempo para chegar/voltar.
@export var mercy_zoom: float = 1.18
@export var mercy_zoom_time: float = 0.25
@export_group("")

var _target: Player
var _look_ahead_goal: float = 0.0
## O adiantamento NÃO usa a propriedade `offset` da Camera2D: ela ignora os limites e mostraria fora
## da fase. Só o tremor (poucos px) usa o `offset`.
var _look_ahead: float = 0.0
## Olhar para cima/baixo: quanto tempo está segurando e o deslocamento atual.
var _look_hold: float = 0.0
var _look_vertical: float = 0.0
## Olhar pedido por uma zona da sala (ex.: embaixo do alçapão do Santuário, a câmera sobe para mostrá-lo).
## Negativo = para cima. Vale enquanto o jogador não estiver segurando ↑/↓.
var zone_look: float = 0.0
## Tremor (GameFeel.shake): força em px e tempo que falta.
var _shake_strength: float = 0.0
var _shake_time: float = 0.0
var _shake_total: float = 0.0
var _base_zoom: Vector2
var _zoom_tween: Tween
## Chegada a uma área (AreaTitleTrigger): inclinação da câmera para a paisagem.
var _view_shift: Vector2 = Vector2.ZERO
var _view_tween: Tween

var _vel_lead: Vector2 = Vector2.ZERO
var _punch_tween: Tween

func _ready() -> void:
	_base_zoom = zoom
	position_smoothing_enabled = true
	position_smoothing_speed = 7.5
	GameFeel.shake_requested.connect(_on_shake_requested)
	GameFeel.zoom_punch_requested.connect(_on_zoom_punch_requested)

func _on_zoom_punch_requested(amount: float, duration: float) -> void:
	# Não compete com zooms de cena/misericórdia
	if (_zoom_tween != null and _zoom_tween.is_running()) or absf(zoom.x - _base_zoom.x) > 0.02:
		return
	if _punch_tween != null:
		_punch_tween.kill()
	var peak := _base_zoom * (1.0 + clampf(amount, 0.0, 0.12))
	_punch_tween = create_tween()
	_punch_tween.tween_property(self, "zoom", peak, duration * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_punch_tween.tween_property(self, "zoom", _base_zoom, duration * 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Golpe de misericórdia: aproxima um pouco e volta no fim da cena.
func _on_mercy_started(_enemy: EnemyBase) -> void:
	_zoom_to(_base_zoom * mercy_zoom)

func _on_mercy_finished() -> void:
	_zoom_to(_base_zoom)

## Cena dentro da sala (ex.: o Guardião vira pedra): aproxima devagar; 1.0 volta ao normal.
func scene_zoom(factor: float, seconds: float = 2.2) -> void:
	_zoom_to(_base_zoom * factor, seconds)

## Paisagem: abre o zoom (`factor` < 1, até onde os limites da sala deixam) e se inclina `shift` px, devagar.
func open_view(factor: float, shift: Vector2, seconds: float) -> void:
	var screen := get_viewport_rect().size
	var room := Vector2(limit_right - limit_left, limit_bottom - limit_top)
	var smallest := maxf(screen.x / room.x, screen.y / room.y)
	_move_view(_base_zoom * maxf(factor, minf(smallest / _base_zoom.x, 1.0)), shift, seconds)

func close_view(seconds: float) -> void:
	_move_view(_base_zoom, Vector2.ZERO, seconds)

func _move_view(goal: Vector2, shift: Vector2, seconds: float) -> void:
	for t: Tween in [_zoom_tween, _view_tween, _punch_tween]:
		if t != null:
			t.kill()
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_property(self, "zoom", goal, seconds)
	_view_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_view_tween.tween_property(self, "_view_shift", shift, seconds)

func _zoom_to(goal: Vector2, seconds: float = mercy_zoom_time) -> void:
	if _punch_tween != null:
		_punch_tween.kill()
	if _zoom_tween != null:
		_zoom_tween.kill()
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(self, "zoom", goal, seconds)


func follow(player: Player) -> void:
	_target = player
	player.facing_changed.connect(_on_facing_changed)
	player.respawned.connect(_on_respawned)
	var mercy := player.get_node("Mercy") as PlayerMercy
	mercy.started.connect(_on_mercy_started)
	mercy.finished.connect(_on_mercy_finished)
	_on_facing_changed(player.facing_direction)
	_snap_to_target()


func _process(delta: float) -> void:
	offset = _shake_offset(delta) # o tremor continua mesmo com o player morto (e zera no fim)
	if _target == null or _target.is_dead:
		return # morto: a câmera fica parada onde ele morreu
	# Suavização exponencial estilo Ori: desacelera como seda sem parada seca
	var kx := 1.0 - exp(-4.8 * delta)
	var ky := 1.0 - exp(-6.2 * delta)
	_look_ahead = lerpf(_look_ahead, _look_ahead_goal, kx)
	_look_vertical = lerpf(_look_vertical, _vertical_look_goal(delta), ky)
	var desired_lead := Vector2(clampf(_target.velocity.x * 0.08, -28.0, 28.0), clampf(_target.velocity.y * 0.045, -18.0, 24.0))
	_vel_lead = _vel_lead.lerp(desired_lead, 1.0 - exp(-5.5 * delta))
	global_position = _target.global_position + Vector2(_look_ahead, vertical_offset + _look_vertical) + _vel_lead + _view_shift
	# o tremor vai no `offset` (acima): não passa pela suavização, senão viraria uma ondulação
	# lenta; são poucos pixels, então ignorar os limites ali não mostra nada fora da sala

## Parado no chão segurando ↓ (ou ↑): depois de um instante a câmera olha para lá.
func _vertical_look_goal(delta: float) -> float:
	var still := _target.is_on_floor() and absf(_target.velocity.x) < 1.0 and _target.state == Player.State.IDLE
	var axis := Input.get_axis("move_up", "move_down") if still else 0.0
	if axis == 0.0:
		_look_hold = 0.0
		return zone_look
	_look_hold += delta
	if _look_hold < look_delay:
		return 0.0
	return look_down_distance if axis > 0.0 else -look_up_distance

func _shake_offset(delta: float) -> Vector2:
	if _shake_time <= 0.0:
		return Vector2.ZERO
	_shake_time -= delta
	var k := clampf(_shake_time / _shake_total, 0.0, 1.0) # vai sumindo
	return Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength * k

func _on_shake_requested(strength: float, duration: float) -> void:
	if _shake_time > 0.0 and strength < _shake_strength * (_shake_time / _shake_total):
		return # um tremor mais forte já está rolando
	_shake_strength = strength
	_shake_time = duration
	_shake_total = maxf(duration, 0.01)


func _snap_to_target() -> void:
	_look_ahead = _look_ahead_goal
	global_position = _target.global_position + Vector2(_look_ahead, vertical_offset)
	reset_smoothing()


func _on_facing_changed(direction: int) -> void:
	_look_ahead_goal = look_ahead_distance * direction


func _on_respawned() -> void:
	_snap_to_target()
