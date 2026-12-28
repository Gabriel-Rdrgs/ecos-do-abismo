extends Node
class_name PantanoBreath

## O Pântano respira (layout_pantano.md, 2.1): o fungo do Rei é o pulmão do brejo inteiro.
## Um relógio SÓ para a área (o ciclo não recomeça a cada porta): calmo 6 s, inspira 2 s, expira 4 s.
## O calmo era 9 s (dev, 23/12). Em 27/12 ficou 6 s: o maior trecho de névoa leva uns 5 s, então ainda dá
## para cruzar no calmo, mas sem folga. Quem não olha o fôlego encontra a névoa.
## Cada sala do Pântano tem um destes; as névoas (PantanoMist) e os esporos do ar (PantanoSpores) da sala
## escutam o sinal `phase_changed`. Com o Rei morto (marca `pantano_respiracao_parada`), para para sempre.

enum Phase { CALM, INHALE, EXHALE }

const CALM_TIME := 6.0
const INHALE_TIME := 2.0
const EXHALE_TIME := 4.0
const CYCLE := CALM_TIME + INHALE_TIME + EXHALE_TIME
## Marca do save: o Rei caiu e o Pântano não respira mais.
const STOP_FLAG := "pantano_respiracao_parada"

signal phase_changed(phase: Phase)

## Tempo do ciclo, comum a todas as salas (fica na classe, não no nó: sobrevive à troca de sala).
## Só anda com o jogo rodando (pausa e menus param o _process).
static var clock: float = 0.0

var phase: Phase = Phase.CALM
var stopped: bool = false

func _ready() -> void:
	add_to_group(&"pantano_breath")
	stopped = GameManager.has_flag(STOP_FLAG)
	phase = Phase.CALM if stopped else phase_at(clock)
	if stopped:
		_quiet_after_king.call_deferred()

func _process(delta: float) -> void:
	if stopped:
		return
	clock = fmod(clock + delta, CYCLE)
	var now := phase_at(clock)
	if now == phase:
		return
	phase = now
	phase_changed.emit(phase)
	if phase == Phase.INHALE:
		AudioManager.play(&"pantano_inspira", Vector2.INF, _breath_volume())
	elif phase == Phase.EXHALE:
		AudioManager.play(&"pantano_expira", Vector2.INF, _breath_volume())

## O mesmo fôlego, mais perto onde a névoa mora e mais longe no respiro e na Torre.
func _breath_volume() -> float:
	var scene := get_tree().current_scene
	var file := scene.scene_file_path.get_file() if scene != null else ""
	if file.contains("academia") or file.contains("margem"):
		return -7.0
	if file.contains("torre") or file.contains("canal") or file.contains("trono"):
		return -4.0 + _near_king()
	if file.contains("brejo"):
		return _near_king()
	return 0.0

## Na Torre e no Brejo o fôlego fica mais perto conforme o jogador chega à porta do Rei.
func _near_king() -> float:
	var player := GameManager.current_player()
	var scene := get_tree().current_scene
	if player == null or scene == null:
		return 0.0
	var file := scene.scene_file_path.get_file()
	var closeness := 0.0
	if file.contains("torre"):
		# a porta do Trono fica à esquerda, no salão de baixo
		closeness = clampf(1.0 - player.global_position.x / 700.0, 0.0, 1.0)
		if player.global_position.y < 400.0:
			closeness *= 0.35
	elif file.contains("brejo"):
		# o caminho do Rei segue à direita, para a Lagoa
		closeness = clampf((player.global_position.x - 900.0) / 1100.0, 0.0, 1.0)
	return closeness * 4.0

## Fase do ciclo no tempo t (0 ≤ t < CYCLE).
static func phase_at(t: float) -> Phase:
	if t < CALM_TIME:
		return Phase.CALM
	if t < CALM_TIME + INHALE_TIME:
		return Phase.INHALE
	return Phase.EXHALE

## Segundos desde o começo da fase atual.
func time_in_phase() -> float:
	match phase:
		Phase.INHALE:
			return clock - CALM_TIME
		Phase.EXHALE:
			return clock - CALM_TIME - INHALE_TIME
	return clock

## O Rei caiu: para de respirar (a névoa some e não volta). Quem chama é o Rei, na morte.
func stop() -> void:
	if stopped:
		return
	stopped = true
	GameManager.set_flag(STOP_FLAG)
	phase = Phase.CALM
	phase_changed.emit(phase)
	_quiet_after_king.call_deferred()

## Com o Rei morto, o leito do brejo baixa. O silêncio é o que muda na volta.
func _quiet_after_king() -> void:
	var scene := get_tree().current_scene
	var file := scene.scene_file_path.get_file() if scene != null else ""
	# a Margem e o Charco ficam mais quietos que o resto: o jogador ouve o que desligou
	var start := file.contains("margem") or file.contains("charco")
	AudioManager.set_bed_volume(-20.0 if start else -12.0)
	if start:
		_silence_margem_stone()

## O livro de pedra da Margem para de chiar depois do Rei. A lápide da entrada perde o pulso.
func _silence_margem_stone() -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.contains("margem"):
		return
	var stone := scene.get_node_or_null("Decor/Lapide_pantano_margem")
	if stone == null:
		return
	var rune := stone.get_node_or_null("Rune") as CanvasItem
	if rune != null:
		rune.modulate.a = 0.05

## O relógio da sala (o primeiro do grupo), ou null fora do Pântano.
static func of(node: Node) -> PantanoBreath:
	return node.get_tree().get_first_node_in_group(&"pantano_breath") as PantanoBreath
