extends Marker2D
class_name RoomEntry

## Ponto de chegada numa sala. Quem vem de outra sala por uma RoomExit aparece aqui:
## a RoomExit diz a cena e o entry_id; o GameManager.begin_level() procura esta entrada.
## O player aparece aqui e ENTRA ANDANDO para `facing` durante `walk_in_time` enquanto a
## tela clareia. Numa porta, ponha a entrada no corredor fora da tela, DEPOIS da RoomExit
## (mais longe da sala que ela), na altura do centro do player (topo do chão - 28).
## Entrando andando, ele atravessa a RoomExit sem disparar (está em transição).

const GROUP: StringName = &"room_entry"

## Nome desta entrada (ex.: "da_sala_b"). Tem que ser único dentro da sala.
@export var entry_id: StringName = &""
## Para onde o player olha ao chegar: 1 direita, -1 esquerda.
@export_enum("Esquerda:-1", "Direita:1") var facing: int = 1
## Quanto tempo anda sozinho ao chegar (0 = já aparece parado, com controle).
## A 180 px/s, 0,6 s são ~108 px.
@export var walk_in_time: float = 0.6
## Chegada vinda de BAIXO (poço no chão desta sala): o player sai do poço pulando para cima com esta
## velocidade (px/s) e anda para `facing` por `walk_in_time` no ar, pousando na beirada. 0 = não pula.
## Ponha a entrada dentro do poço, abaixo do chão e encostada no lado de `facing`.
@export var launch_speed: float = 0.0

func _ready() -> void:
	add_to_group(GROUP)
