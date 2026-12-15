extends Node
class_name AmbientWhispers

## Os "ecos" do cenário sussurrando: de tempos em tempos toca uma fala gravada (pasta da área),
## de um ponto aleatório à esquerda ou à direita da câmera, no bus "Ecos" (abafado e com eco longo).
## Criado pelo AudioManager; a pasta vem da tabela AMBIENCE (chave "whispers").
##
## Para trocar as falas: ponha os arquivos (.wav/.ogg) na pasta e apague os "provisorio_*".
## Nunca repete a mesma fala duas vezes seguidas. Para quando o jogo está pausado.

## Intervalo entre falas (s), sorteado a cada vez.
@export var min_gap: float = 9.0
@export var max_gap: float = 22.0
## Distância lateral (px) da câmera de onde a fala vem (sorteia lado e distância).
@export var min_side: float = 250.0
@export var max_side: float = 650.0
## Volume e tom sorteados (tom um pouco mais grave deixa a voz "de outro lugar").
@export var volume_range: Vector2 = Vector2(-8.0, -2.0)
@export var pitch_range: Vector2 = Vector2(0.86, 0.98)

var _streams: Array[AudioStream] = []
var _last := -1
var _timer: Timer
var _player: AudioStreamPlayer2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE # pausa = silêncio dos ecos
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_player = AudioStreamPlayer2D.new()
	_player.bus = &"Ecos"
	_player.max_distance = 2400.0
	_player.attenuation = 1.0
	add_child(_player)

## Carrega as falas da pasta e começa a sortear. Pasta vazia ("") = para.
func set_folder(folder: String) -> void:
	_streams.clear()
	_last = -1
	_timer.stop()
	if folder == "":
		return
	for file in ResourceLoader.list_directory(folder):
		if file.get_extension().to_lower() in ["wav", "ogg", "mp3"]:
			var stream := load(folder.path_join(file)) as AudioStream
			if stream != null:
				_streams.append(stream)
	if not _streams.is_empty():
		_timer.start(randf_range(min_gap * 0.5, max_gap * 0.5)) # a primeira vem mais cedo

func count() -> int:
	return _streams.size()

## Toca uma fala agora (também usado pelos testes).
func whisper() -> void:
	if _streams.is_empty():
		return
	var i := randi() % _streams.size()
	if _streams.size() > 1 and i == _last:
		i = (i + 1) % _streams.size()
	_last = i
	var center := Vector2.ZERO
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		center = camera.get_screen_center_position()
	var side := -1.0 if randf() < 0.5 else 1.0
	_player.global_position = center + Vector2(side * randf_range(min_side, max_side), randf_range(-160.0, 60.0))
	_player.stream = _streams[i]
	_player.volume_db = randf_range(volume_range.x, volume_range.y)
	_player.pitch_scale = randf_range(pitch_range.x, pitch_range.y)
	_player.play()

func is_whispering() -> bool:
	return _player.playing

func _on_timer_timeout() -> void:
	whisper()
	_timer.start(randf_range(min_gap, max_gap))
