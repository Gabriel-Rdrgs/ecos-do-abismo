extends Marker2D
class_name RoomEntry

## Ponto de chegada numa sala. Quem vem de outra sala por uma RoomExit aparece aqui:
## a RoomExit diz a cena e o entry_id; o GameManager.begin_level() procura esta entrada.
## Posicione na altura do centro do player (topo do chão - 28) e um pouco para DENTRO
## da sala, longe da RoomExit vizinha (senão o player sai de novo na hora).

const GROUP: StringName = &"room_entry"

## Nome desta entrada (ex.: "da_sala_b"). Tem que ser único dentro da sala.
@export var entry_id: StringName = &""
## Para onde o player olha ao chegar: 1 direita, -1 esquerda.
@export_enum("Esquerda:-1", "Direita:1") var facing: int = 1

func _ready() -> void:
	add_to_group(GROUP)
