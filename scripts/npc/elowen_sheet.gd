# GERADO por tools/art/process_art.py (build_npc elowen). Não edite à mão.
class_name ElowenSheet

## Folha assets/sprites/npc/elowen.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.
const CELL := Vector2(74, 129)
## Ponto da célula que fica no chão, embaixo da cabeça (onde o nó do NPC está).
const ANCHOR := Vector2(32, 129)
## nome -> [linha, quadros]. Ordem: parado, notou, falando.
const ROWS := {"lendo": [0, 4], "fecha": [1, 3], "falando": [2, 4]}
const IDLE := "lendo"
const NOTICE := "fecha"
const TALK := "falando"
