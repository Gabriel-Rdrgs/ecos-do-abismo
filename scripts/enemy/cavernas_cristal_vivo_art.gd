class_name CavernasCristalVivoArt
## GERADO por tools/levels/cavernas/processar_cristal_vivo.py: não edite à mão.
## Encaixe da arte do Cristal Vivo, em px da imagem (2 px por px do jogo; o jogo desenha a 0,5).

const DIR := "res://assets/sprites/enemy/cavernas_cristal_vivo_"
## Corpo: tamanho e x do buraco do núcleo; a base da imagem é o chão.
const BODY_SIZE := Vector2(1025, 678)
const BODY_HOLE_X := 497.9
## Núcleo: disco de 120 px no jogo, centrado na HurtBox do chefe.
const CORE_PX := 120
## Mão: célula da folha (2 colunas x linhas ['hover', 'warn', 'slam', 'stuck']) e a ponta dos dedos dentro da célula.
const HAND_CELL := Vector2(401, 341)
const HAND_TIP := Vector2(206.3, 316.7)
const HAND_ROWS := {"hover": 0, "warn": 1, "slam": 2, "stuck": 3}
