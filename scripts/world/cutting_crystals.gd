@tool
extends Spikes
class_name CuttingCrystals

## Cristais cortantes das Cavernas (diretrizes HK, seção 8.2): os espinhos da área. Mesma regra dos Spikes (golpe
## comum da faixa, volta ao chão seguro, pogo, inimigo morre), com cristais vermelho-alaranjados: a cor de perigo
## não se confunde com os cristais teal do cenário. Arte do dev (P1): tools/levels/cavernas/processar_perigos.py.
## A tira se repete a cada 2 tiles: comece em coluna par e use largura par (a ponta não corta um cristal).

const CRYSTAL_STRIP: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_cortante_tira.png")

func _strip() -> Texture2D:
	return CRYSTAL_STRIP
