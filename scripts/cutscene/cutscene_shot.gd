extends Resource
class_name CutsceneShot

## Um quadro de cutscene: camadas de imagem + movimento de câmera + texto + efeitos.
## O tempo do quadro conta do instante em que ele começa a entrar.

## Como este quadro entra no lugar do anterior.
enum Transition {
	BLACK, ## o anterior some no preto, este surge do preto
	CROSS, ## um se dissolve no outro
	WHITE, ## clarão branco no meio da troca
}

@export var layers: Array[CutsceneLayer] = []
## Tempo mínimo do quadro (s). Se o texto pede mais tempo para ser lido, o quadro espera.
@export var duration: float = 7.0

@export_group("Texto")
## Quebras de linha são mantidas. Vazio = quadro sem texto.
@export_multiline var text: String = ""
## Texto grande no meio da tela (frases finais), em vez de legenda embaixo.
@export var text_centered: bool = false
## Quando a primeira linha aparece (s depois do início do quadro).
@export var text_at: float = 1.0
## Instante de cada linha (s), para casar a frase com um som ou clarão. Vazio = cada linha espera a
## anterior ser lida.
@export var line_times: PackedFloat32Array = []

@export_group("Câmera")
## Zoom no começo e no fim (1 = a imagem cobre a tela).
@export var zoom_from: float = 1.0
@export var zoom_to: float = 1.08
## Deslize no começo e no fim, em pixels da tela (1152 x 648).
@export var pan_from: Vector2 = Vector2.ZERO
@export var pan_to: Vector2 = Vector2.ZERO

## Profundidade: quanto o que está perto se mexe mais que o fundo (px). Usa o mapa de profundidade da
## pintura (assets/cutscenes/profundidade/); sem mapa, não faz nada.
@export var parallax: float = 26.0

@export_group("Efeitos")
## Névoa que passa devagar sobre a pintura (o alfa é a força; 0 = sem névoa).
@export var fog: Color = Color(0.6, 0.65, 0.7, 0.0)
## Partículas: "" (nenhuma), "motes_fall", "motes_rise", "converge", "embers", "ash", "sparks", "dust".
@export var particles: StringName = &""
@export var transition: Transition = Transition.CROSS
@export var transition_time: float = 1.4
## Cor do quadro inteiro no começo e no fim (troca de clima: teal → laranja, por exemplo).
@export var tint_from: Color = Color.WHITE
@export var tint_to: Color = Color.WHITE
## Clarão em `flash_at` s (negativo = sem clarão), com tremor de `shake` px.
@export var flash_at: float = -1.0
@export var flash_color: Color = Color(1.0, 0.97, 0.9)
@export var shake: float = 0.0

@export_group("Som")
## Fundo em laço do lugar (chave de CutscenePlayer.AMBIENCES). Vazio = silêncio.
@export var ambience: StringName = &""
@export var ambience_volume: float = 0.0
## Sons e trancos no meio do quadro, cada um no seu instante.
@export var cues: Array[CutsceneCue] = []
## Som (id do AudioManager) quando o quadro começa e no clarão.
@export var sound: StringName = &""
@export var flash_sound: StringName = &""
