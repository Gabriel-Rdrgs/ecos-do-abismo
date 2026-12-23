extends Resource
class_name CutsceneCue

## Um acontecimento dentro de um quadro de cutscene: num instante certo toca um som e, se for o caso,
## a câmera leva um tranco, a tela treme ou o ambiente se cala. É o que dá peso ao que o texto conta.

## Quando acontece (s depois do início do quadro).
@export var at: float = 0.0
## Som (id do AudioManager) e ajuste de volume (dB) em cima do volume da tabela.
@export var sound: StringName = &""
@export var volume: float = 0.0
## Repetir (ex.: o cinzel dos Colossos): quantas vezes e de quanto em quanto tempo (s).
@export var times: int = 1
@export var every: float = 1.0
## Tremor (px) e tranco da câmera (0.03 = aproxima 3% de uma vez e volta).
@export var shake: float = 0.0
@export var punch: float = 0.0
## Cala o som de fundo do quadro (o silêncio também conta a história).
@export var hush: bool = false
