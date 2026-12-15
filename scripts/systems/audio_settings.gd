extends RefCounted
class_name AudioSettings
## Volumes escolhidos pelo jogador (menu de pausa > Som), guardados em `user://configuracoes.cfg`
## (fora do save do jogo: valem para todos os jogos salvos).
## Cada canal é um bus: 0 = mudo, 1 = volume cheio do bus. O AudioManager aplica ao iniciar.

const PATH := "user://configuracoes.cfg"
## Ordem em que aparecem no menu.
const CHANNELS: Array[StringName] = [&"geral", &"musica", &"efeitos", &"ambiente"]
const LABELS: Dictionary = { &"geral": "Geral", &"musica": "Música", &"efeitos": "Efeitos", &"ambiente": "Ambiente" }
const BUSES: Dictionary = { &"geral": &"Master", &"musica": &"Music", &"efeitos": &"Efeitos", &"ambiente": &"Ambience" }
## Volume do bus (dB) com o controle no máximo: o ambiente já é mixado um pouco abaixo.
const BASE_DB: Dictionary = { &"ambiente": -4.0 }
const DEFAULTS: Dictionary = { &"geral": 0.8, &"musica": 0.6, &"efeitos": 0.8, &"ambiente": 0.8 }

static var _values: Dictionary = {}

## Lê o arquivo (ou os padrões) e aplica nos buses.
static func load_and_apply() -> void:
	var cfg := ConfigFile.new()
	var ok := cfg.load(PATH) == OK
	for ch: StringName in CHANNELS:
		var v: float = cfg.get_value("volume", str(ch), DEFAULTS[ch]) if ok else DEFAULTS[ch]
		_values[ch] = clampf(v, 0.0, 1.0)
		_apply(ch)

static func get_volume(channel: StringName) -> float:
	return float(_values.get(channel, DEFAULTS[channel]))

static func set_volume(channel: StringName, value: float) -> void:
	_values[channel] = clampf(value, 0.0, 1.0)
	_apply(channel)

static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH) # mantém outras seções que o arquivo tiver
	for ch: StringName in CHANNELS:
		cfg.set_value("volume", str(ch), get_volume(ch))
	cfg.save(PATH)

static func _apply(channel: StringName) -> void:
	var bus := AudioServer.get_bus_index(BUSES[channel])
	if bus < 0:
		return
	var v := get_volume(channel)
	AudioServer.set_bus_mute(bus, v <= 0.001)
	AudioServer.set_bus_volume_db(bus, float(BASE_DB.get(channel, 0.0)) + linear_to_db(maxf(v, 0.001)))
