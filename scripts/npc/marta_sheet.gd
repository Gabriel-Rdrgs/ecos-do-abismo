# GERADO por tools/art/process_art.py (build_marta). Não edite à mão.
class_name MartaSheet

## Folha assets/sprites/npc/marta.png: 6 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.
const COLS := 6
const CELL := Vector2(128, 140)
## Ponto da célula que fica no chão, entre os pés (onde o nó do NPC está).
const ANCHOR := Vector2(55, 140)
## nome -> [linha, quadros]. Ordem: parado, notou, falando.
const ROWS := {"martelando": [0, 6], "levanta": [1, 3], "falando": [2, 4]}
const IDLE := "martelando"
const NOTICE := "levanta"
const TALK := "falando"
