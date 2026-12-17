extends AudioStreamPlayer
class_name SantuarioAmbientLoop

## Um laço de ambiente só desta sala (ex.: os pássaros distantes da Praça do Santuário, que tem céu aberto).
## Entra devagar ao abrir a sala e some junto com ela. O som de fundo da área (vento) é do AudioManager.
## O arquivo é copiado com o laço ligado (o .import fica como está).

@export_file("*.ogg") var file := ""
## Volume final (dB) e quanto tempo leva para chegar nele.
@export var target_db := -16.0
@export var fade_in := 3.0

func _ready() -> void:
	bus = &"Ambience"
	var ogg := load(file) as AudioStreamOggVorbis if file != "" else null
	if ogg == null:
		return
	ogg = ogg.duplicate() as AudioStreamOggVorbis
	ogg.loop = true
	stream = ogg
	volume_db = -60.0
	play(randf() * ogg.get_length())
	create_tween().tween_property(self, "volume_db", target_db, fade_in)
