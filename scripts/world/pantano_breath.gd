extends Node
class_name PantanoBreath

## O Pântano respira (layout_pantano.md, 2.1): o fungo do Rei é o pulmão do brejo inteiro.
## Um relógio SÓ para a área (o ciclo não recomeça a cada porta): calmo 9 s, inspira 2 s, expira 4 s.
## Cada sala do Pântano tem um destes; as névoas (PantanoMist) e os esporos do ar (PantanoSpores) da sala
## escutam o sinal `phase_changed`. Com o Rei morto (marca `pantano_respiracao_parada`), para para sempre.

enum Phase { CALM, INHALE, EXHALE }

const CALM_TIME := 9.0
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
		AudioManager.play(&"pantano_inspira")
	elif phase == Phase.EXHALE:
		AudioManager.play(&"pantano_expira")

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

## O relógio da sala (o primeiro do grupo), ou null fora do Pântano.
static func of(node: Node) -> PantanoBreath:
	return node.get_tree().get_first_node_in_group(&"pantano_breath") as PantanoBreath
