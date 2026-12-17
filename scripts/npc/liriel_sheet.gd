# GERADO por tools/art/process_art.py (build_npc liriel). Não edite à mão.
class_name LirielSheet

## Folha assets/sprites/npc/liriel.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.
const CELL := Vector2(95, 138)
## Ponto da célula que fica no chão, embaixo da cabeça (onde o nó do NPC está).
const ANCHOR := Vector2(52, 138)
## nome -> [linha, quadros]. Ordem: parado, notou, falando.
const ROWS := {"rezando": [0, 4], "levanta": [1, 3], "falando": [2, 4]}
const IDLE := "rezando"
const NOTICE := "levanta"
const TALK := "falando"
