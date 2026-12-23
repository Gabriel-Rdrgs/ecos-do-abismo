extends Resource
class_name CutsceneLayer

## Uma camada de imagem de um quadro de cutscene (CutsceneShot). Um quadro simples tem uma camada
## (a pintura inteira); a visão usa várias (fundo, colossos, o Eco Perfeito, a luz das rachaduras).
##
## A arte final é procurada em `image` + ".png", ".jpg" ou ".webp": o dev só solta o arquivo na
## pasta, sem mexer aqui. Enquanto ela não existe, aparece `placeholder` (uma arte do jogo).

const EXTENSIONS: PackedStringArray = [".png", ".jpg", ".jpeg", ".webp"]

## Caminho da arte final SEM extensão. Ex.: "res://assets/cutscenes/intro/intro_02_colossos".
@export var image: String = ""
## Arte substituta enquanto a final não existe (pode ficar vazia: a camada não aparece).
@export var placeholder: Texture2D
## Cor/brilho multiplicado só na substituta (para ela combinar com o clima do quadro).
@export var placeholder_tint: Color = Color.WHITE
## Altura da substituta, em fração da altura da tela. 0 = cobre a tela toda (como a arte final).
@export var placeholder_height: float = 0.0
## Deslocamento da substituta, em fração da tela (ex.: (-0.3, 0) = um pouco à esquerda).
@export var placeholder_offset: Vector2 = Vector2.ZERO

## Soma como luz (o preto vira transparente). Bom para clarões e rachaduras de luz em fundo preto.
@export var additive: bool = false
## Quanto a câmera do quadro (zoom e deslize) mexe nesta camada: 1 = igual; >1 camada da frente
## (mexe mais, dá profundidade); <1 camada de fundo.
@export var depth: float = 1.0
## Tamanho próprio da camada no começo e no fim do quadro (ex.: o Eco Perfeito crescendo: 0.3 → 1.0).
@export var scale_from: float = 1.0
@export var scale_to: float = 1.0
## Desliza a camada durante o quadro, em fração da tela (ex.: os Colossos afundando: 0 → 0.06 em y).
@export var slide_from: Vector2 = Vector2.ZERO
@export var slide_to: Vector2 = Vector2.ZERO
## A camada aparece em `appear_at` segundos do quadro, surgindo em `fade_in` segundos.
@export var appear_at: float = 0.0
@export var fade_in: float = 0.0
## Some em `vanish_at` segundos do quadro (< 0 = fica até o fim), em `fade_out` segundos.
@export var vanish_at: float = -1.0
@export var fade_out: float = 0.0

@export_group("Peça animada")
## Peça solta (personagem, casa, objeto), e não uma pintura que cobre a tela: a arte final também usa
## `placeholder_height` e `placeholder_offset`, e não ganha o efeito de profundidade das pinturas.
@export var piece: bool = false
## Folha de quadros: quantas colunas e linhas a imagem tem, quais quadros tocar e a que velocidade.
## `frames` vazio = imagem parada. Sem laço, para no último. A altura da peça é a de UM quadro.
@export var hframes: int = 1
@export var vframes: int = 1
@export var frames: PackedInt32Array = PackedInt32Array()
@export var fps: float = 8.0
@export var frames_at: float = 0.0
@export var frames_loop: bool = true
@export var flip: bool = false
## O deslize anda em velocidade constante (quem caminha não acelera nem freia).
@export var slide_linear: bool = false
## O deslize começa em `slide_at` s e dura `slide_time` s (0 = o quadro inteiro).
@export var slide_at: float = 0.0
@export var slide_time: float = 0.0
## Vídeo (.ogv, feito por tools/cutscene/convert_video.sh) no lugar da imagem parada: começa em `appear_at` e para no
## último quadro. `placeholder` continua sendo a pintura de onde ele nasceu (dá a forma da peça).
@export var video: VideoStream
@export_group("")
## Cor da camada (a arte final e a substituta). Alfa < 1 deixa a camada transparente.
@export var color: Color = Color.WHITE
## Pulsar de brilho: amplitude (0 = parado) e velocidade inicial/final (vezes por segundo).
@export var pulse: float = 0.0
@export var pulse_speed_from: float = 0.5
@export var pulse_speed_to: float = 0.5

## A textura final, se o arquivo já existe no projeto.
func final_texture() -> Texture2D:
	if image.is_empty():
		return null
	for ext: String in EXTENSIONS:
		if ResourceLoader.exists(image + ext):
			return load(image + ext) as Texture2D
	return null

## O quadro da folha em `t` segundos do quadro da cutscene.
func frame_at(t: float) -> int:
	if frames.is_empty():
		return 0
	var i := maxi(int((t - frames_at) * fps), 0)
	return frames[i % frames.size()] if frames_loop else frames[mini(i, frames.size() - 1)]

## Nome do arquivo que falta (para o aviso de "arte substituta"), ou "" se já existe.
func missing_file() -> String:
	if image.is_empty() or final_texture() != null:
		return ""
	return image.get_file() + ".png"
