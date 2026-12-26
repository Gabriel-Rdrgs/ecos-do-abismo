# Folha do NPC Ivo (Pântano da Podridão, M5): 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.
class_name IvoSheet

const CELL := Vector2(154, 140)
## Ponto da célula que fica no chão, embaixo da escrivaninha (onde o nó do NPC está).
const ANCHOR := Vector2(77, 140)
## nome -> [linha, quadros]. Ordem: parado (lendo), notou, falando.
const ROWS := {"lendo": [0, 4], "nota": [1, 2], "falando": [2, 4]}
const IDLE := "lendo"
const NOTICE := "nota"
const TALK := "falando"
