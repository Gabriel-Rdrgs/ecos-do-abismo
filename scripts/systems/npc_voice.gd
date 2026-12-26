extends AudioStreamPlayer
class_name NpcVoice

## A voz dos NPCs (audio_bible.md, seção 2.5): não é dublagem. A cada fala, um murmúrio curto numa língua
## inventada, com o timbre daquele NPC. Fala curta puxa os murmúrios curtos; fala longa, os longos; nunca o mesmo
## duas vezes seguidas. Passar a fala corta a voz com suavidade.
## Arquivos: assets/audio/voz/<voz>_<n>.wav (n a partir de 1). Sem arquivo, silêncio: NPC novo só precisa dos arquivos.
## Uso: é filho de quem mostra a fala (DialogBox, NpcMenu): `speak(voice_of(data), fala)`; solto: `NpcVoice.say(nó, voz, fala)`.

const FOLDER: String = "res://assets/audio/voz/%s_%d.wav"
const BUS: StringName = &"SFXSeco"
const VOLUME: float = -4.0
const PITCH_JITTER: float = 0.03
const CUT_TIME: float = 0.09
## Até quantas letras uma fala conta como curta.
const SHORT_LINE: int = 45
## Começo do id da conversa -> voz. O mais específico primeiro. (Os cristais já têm o som deles.)
const VOICES: Dictionary = {
	"liriel": "liriel", "elowen": "elowen", "calamo": "calamo",
	"marta": "marta", "nara_cristal": "", "nara": "nara", "ivo": "ivo",
	"vila_dalia": "dalia", "vila_vigia": "vigia", "vila_familia": "morador", "vila_confessionario": "morador",
}
## Nome na placa -> voz (menus, que não têm conversa).
const KEEPERS: Dictionary = {"Irmã Liriel": "liriel", "Sábia Elowen": "elowen", "Cálamo": "calamo", "Marta, a Afinadora": "marta", "Ivo": "ivo"}

## { voz: [sons, do mais curto ao mais longo] }
static var _clips: Dictionary = {}
static var _last: Dictionary = {}

var _cut: Tween

static func voice_of(data: DialogData) -> String:
	for prefix: String in VOICES:
		if data != null and data.id.begins_with(prefix):
			return VOICES[prefix]
	return ""

static func clips(voice: String) -> Array:
	if voice == "":
		return []
	if not _clips.has(voice):
		var list: Array[AudioStream] = []
		while ResourceLoader.exists(FOLDER % [voice, list.size() + 1]):
			list.append(load(FOLDER % [voice, list.size() + 1]) as AudioStream)
		list.sort_custom(func(a: AudioStream, b: AudioStream) -> bool: return a.get_length() < b.get_length())
		_clips[voice] = list
	return _clips[voice]

## Que murmúrio (índice em `count` sons, do curto ao longo) combina com a fala. -1 = silêncio ("..." ou sem voz).
static func pick(line: String, count: int, last: int = -1) -> int:
	if count == 0 or line.strip_edges().trim_prefix("\"").replace(".", "").strip_edges() == "":
		return -1
	var half := ceili(count / 2.0)
	var from := 0 if line.length() <= SHORT_LINE else count - half
	var options: Array[int] = []
	for i in range(from, from + half):
		if i != last:
			options.append(i)
	return from if options.is_empty() else options[randi() % options.size()]

static func say(parent: Node, voice: String, line: String) -> void:
	if clips(voice).is_empty():
		return
	var player := NpcVoice.new()
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.speak(voice, line)

func _init() -> void:
	name = "Voz"
	bus = BUS
	process_mode = Node.PROCESS_MODE_ALWAYS # a conversa pausa o jogo

func speak(voice: String, line: String) -> void:
	var list := clips(voice)
	var i := pick(line, list.size(), _last.get(voice, -1))
	if i < 0:
		hush()
		return
	if _cut != null:
		_cut.kill()
	_last[voice] = i
	stream = list[i]
	volume_db = VOLUME
	pitch_scale = 1.0 + randf_range(-PITCH_JITTER, PITCH_JITTER)
	play()

## Corta a voz sem estalo.
func hush() -> void:
	if not playing:
		return
	if _cut != null:
		_cut.kill()
	_cut = create_tween()
	_cut.tween_property(self, "volume_db", -60.0, CUT_TIME)
	_cut.tween_callback(stop)
