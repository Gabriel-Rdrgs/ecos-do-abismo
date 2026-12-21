extends Node2D
class_name CavernasCrystalHand

## A mão de cristal do Cristal Vivo ("lento que bate rápido"). Filha do chefe (nó Mao).
## slam_sequence([seguir, seguir, ...]): para cada número, sobe, SEGUE o jogador por cima esse tempo,
## avisa `warn_time` s (brilho LARANJA: não aparável) e desce rápido; afunda no chão. Entre um golpe e
## outro da sequência fica presa `chain_stuck` s; depois do último, `stuck_time` s (golpes nela tiram
## postura do chefe: a HurtBox da mão avisa o chefe). Se descer sobre um pilar, quebra o pilar.
## Nós: Hitbox (Layer 32 / Mask 4), HurtBox (Layer 8 / Mask 2).

signal slammed(x: float)
signal finished

enum HandState { REST, FOLLOW, WARN, SLAM, STUCK, RETURN }

@export var hover_height: float = 230.0
@export var follow_speed: float = 230.0
@export var warn_time: float = 0.15
@export var slam_speed: float = 1500.0
@export var stuck_time: float = 1.2
@export var chain_stuck: float = 0.25
@export var return_speed: float = 420.0
@export var damage: int = 92
@export var width: float = 72.0

@onready var hitbox: Area2D = $Hitbox
@onready var hurt_box: HurtBox = $HurtBox

var boss: EnemyBase
var state: HandState = HandState.REST
var state_time: float = 0.0
var rest_position: Vector2
var floor_y: float
var _queue: Array[float] = []
var _timer: Timer
var _sheet: Texture2D

func setup(owner_boss: EnemyBase) -> void:
	boss = owner_boss
	floor_y = boss.global_position.y
	rest_position = global_position
	hitbox.monitoring = false
	hitbox.area_entered.connect(func(a: Area2D) -> void: boss.strike(a, damage, false))
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)

func is_busy() -> bool:
	return state != HandState.REST

func slam_sequence(follow_times: Array[float]) -> void:
	_queue = follow_times.duplicate()
	_next()

func _next() -> void:
	if _queue.is_empty():
		_go(HandState.RETURN)
		return
	_go(HandState.FOLLOW)
	_timer.start(_queue.pop_front())

func stop() -> void:
	_queue.clear()
	_timer.stop()
	hitbox.set_deferred("monitoring", false)
	_go(HandState.RETURN)

func _go(s: HandState) -> void:
	state = s
	state_time = 0.0
	queue_redraw()

func _on_timer() -> void:
	match state:
		HandState.FOLLOW:
			_go(HandState.WARN)
			_timer.start(warn_time)
			AudioManager.play(&"guardiao_windup", global_position)
		HandState.WARN:
			hitbox.monitoring = true
			_go(HandState.SLAM)
		HandState.STUCK:
			_next()

func _physics_process(delta: float) -> void:
	state_time += delta
	match state:
		HandState.FOLLOW:
			var target := GameManager.current_player()
			var goal_x := target.global_position.x if target != null else global_position.x
			global_position.x = move_toward(global_position.x, goal_x, follow_speed * delta)
			global_position.y = move_toward(global_position.y, floor_y - hover_height, return_speed * delta)
		HandState.SLAM:
			global_position.y = minf(global_position.y + slam_speed * delta, floor_y)
			if global_position.y >= floor_y:
				_land()
		HandState.RETURN:
			global_position = global_position.move_toward(rest_position, return_speed * delta)
			if global_position.distance_to(rest_position) < 1.0:
				_go(HandState.REST)
				finished.emit()
	queue_redraw()

func _land() -> void:
	hitbox.set_deferred("monitoring", false)
	GameFeel.shake(6.0, 0.25)
	AudioManager.play(&"guardiao_impact", global_position)
	for pillar: Node in get_tree().get_nodes_in_group(CavernasCrystalPillar.GROUP):
		var p := pillar as CavernasCrystalPillar
		if p != null and absf(p.global_position.x - global_position.x) < (p.size.x + width) / 2.0:
			p.shatter()
	slammed.emit(global_position.x)
	_go(HandState.STUCK)
	_timer.start(stuck_time if _queue.is_empty() else chain_stuck)

## Arte do dev (folha cavernas_cristal_vivo_mao_sheet.png, encaixe em CavernasCristalVivoArt): a ponta dos
## dedos fica na origem do nó. Seguindo: tira "hover" em laço. Aviso: "warn" (pontas LARANJA). Descendo:
## "slam" quadro 1; ao bater, "slam" quadro 2 (lascas) e depois "stuck" em laço.
func _draw() -> void:
	if _sheet == null:
		_sheet = load(CavernasCristalVivoArt.DIR + "mao_sheet.png")
	var row := "hover"
	var frame := int(state_time * 3.0) % 2
	match state:
		HandState.WARN:
			row = "warn"
			frame = mini(int(state_time / maxf(warn_time, 0.01) * 2.0), 1)
		HandState.SLAM:
			row = "slam"
			frame = 0
		HandState.STUCK:
			if state_time < 0.12:
				row = "slam"
				frame = 1
			else:
				row = "stuck"
				frame = int(state_time * 4.0) % 2
	var cell := CavernasCristalVivoArt.HAND_CELL
	var src := Rect2(Vector2(cell.x * frame, cell.y * CavernasCristalVivoArt.HAND_ROWS[row]), cell)
	var dest := Rect2(-CavernasCristalVivoArt.HAND_TIP * 0.5, cell * 0.5)
	draw_texture_rect_region(_sheet, dest, src)
	if state == HandState.FOLLOW or state == HandState.WARN:
		# aviso pintado no chão: onde a mão vai cair
		var warn_tex: Texture2D = preload("res://assets/sprites/enemy/cavernas_aviso_chao.png")
		var wy := floor_y - global_position.y
		var ww := width * 1.15
		var wh := 54.0 if state == HandState.FOLLOW else 86.0
		var alpha := 0.42 if state == HandState.FOLLOW else 0.78
		draw_texture_rect(warn_tex, Rect2(-ww * 0.5, wy - wh + 6.0, ww, wh), false, Color(1.0, 1.0, 1.0, alpha))
