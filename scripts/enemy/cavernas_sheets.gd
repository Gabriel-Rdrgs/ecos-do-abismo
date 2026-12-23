class_name CavernasSheets
## GERADO por tools/levels/cavernas/processar_inimigos.py: não edite à mão.
## Folhas dos inimigos das Cavernas: célula (px da folha), linha de base (pés) e, por animação,
## [linha, quadros]. A folha tem 2 px por px do jogo.

const DATA := {
	"golem": {
		"texture": "res://assets/sprites/enemy/cavernas_golem_sheet.png",
		"cell": Vector2(204, 162),
		"base": 153,
		"rows": {"idle": [0, 2], "walk": [1, 4], "turn": [2, 3], "windup": [3, 2], "slam": [4, 2], "stuck": [5, 2], "shake": [6, 3], "hurt": [7, 2], "stun": [8, 4], "death": [9, 4]},
	},
	"golem_espelhado": {
		"texture": "res://assets/sprites/enemy/cavernas_golem_espelhado_sheet.png",
		"cell": Vector2(224, 214),
		"base": 201,
		"rows": {"idle": [0, 2], "walk": [1, 4], "turn": [2, 3], "windup": [3, 2], "stuck": [4, 2], "fileira": [5, 3], "shake": [6, 3], "hurt": [7, 2], "quebra": [8, 4], "stun": [9, 4]},
	},
	"eco_retido": {
		"texture": "res://assets/sprites/enemy/cavernas_eco_retido_sheet.png",
		"cell": Vector2(134, 143),
		"base": 140,
		"rows": {"float": [0, 4], "windup": [1, 2], "fade": [2, 3], "hurt": [3, 2], "stun": [4, 4], "death": [5, 4], "cut": [6, 3]},
	},
	"prisma": {
		"texture": "res://assets/sprites/enemy/cavernas_prisma_sheet.png",
		"cell": Vector2(102, 154),
		"base": 152,
		"rows": {"idle": [0, 2], "charge": [1, 4], "fire": [2, 2], "pulse": [3, 3], "hurt": [4, 2], "break": [5, 4]},
	},
	"lapidario": {
		"texture": "res://assets/sprites/enemy/cavernas_lapidario_sheet.png",
		"cell": Vector2(214, 193),
		"base": 189,
		"rows": {"idle": [0, 2], "walk": [1, 4], "cut_windup": [2, 2], "cut_a": [3, 3], "cut_b": [4, 3], "cut_final": [5, 3], "thrust_windup": [6, 2], "thrust": [7, 3], "exposed": [8, 2], "x_hold": [9, 3], "x_cut": [10, 3], "carve": [11, 3], "backstep": [12, 3], "hurt": [13, 2], "stun": [14, 4], "death": [15, 5]},
	},
}
