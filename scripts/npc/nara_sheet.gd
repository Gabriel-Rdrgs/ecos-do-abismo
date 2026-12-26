# GERADO por tools/art/build_nara.py. Não edite à mão.
class_name NaraSheet

## Folha assets/sprites/npc/nara.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.
const CELL := Vector2(87, 122)
## Ponto da célula que fica no chão (meio da pedra/botas).
const ANCHOR := Vector2(43, 122)
## nome -> [linha, quadros]. Ordem: parado, notou, falando.
const ROWS := {"escutando": [0, 4], "ergue": [1, 3], "falando": [2, 4]}
const IDLE := "escutando"
const NOTICE := "ergue"
const TALK := "falando"
