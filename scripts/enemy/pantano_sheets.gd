class_name PantanoSheets
## GERADO por tools/levels/pantano/processar_inimigos.py: não edite à mão.
## Folhas dos inimigos do Pântano: célula (px da folha), linha de base (pés) e, por animação,
## [linha, quadros]. A folha tem 2 px por px do jogo.

const DATA := {
	"fungo": {
		"texture": "res://assets/sprites/enemy/pantano_fungo_sheet.png",
		"cell": Vector2(136, 104),
		"base": 100,
		"rows": {"idle": [0, 4], "windup": [1, 2], "spit": [2, 3], "close": [3, 2], "hurt": [4, 2], "stun": [5, 4], "death": [6, 4]},
	},
	"sapo": {
		"texture": "res://assets/sprites/enemy/pantano_sapo_sheet.png",
		"cell": Vector2(212, 126),
		"base": 119,
		"rows": {"idle": [0, 2], "crouch": [1, 2], "jump": [2, 3], "land": [3, 2], "sac": [4, 2], "tongue": [5, 3], "stuck": [6, 2], "offbalance": [7, 2], "hurt": [8, 2], "stun": [9, 4], "death": [10, 4]},
	},
	"aluno": {
		"texture": "res://assets/sprites/enemy/pantano_aluno_sheet.png",
		"cell": Vector2(156, 137),
		"base": 134,
		"rows": {"walk": [0, 4], "taps": [1, 3], "thrust": [2, 2], "reread": [3, 2], "page": [4, 3], "hurt": [5, 2], "stun": [6, 4], "death": [7, 4]},
	},
	"aluno_livre": {
		"texture": "res://assets/sprites/enemy/pantano_aluno_livre_sheet.png",
		"cell": Vector2(74, 136),
		"base": 132,
		"rows": {"walk": [0, 4], "study": [1, 4]},
	},
	"folhas": {
		"texture": "res://assets/sprites/enemy/pantano_folhas_sheet.png",
		"cell": Vector2(64, 58),
		"base": 29,
		"rows": {"sleep": [0, 2], "fly": [1, 3], "dive": [2, 3], "tear": [3, 3]},
	},
	"primeira": {
		"texture": "res://assets/sprites/enemy/pantano_primeira_sheet.png",
		"cell": Vector2(176, 152),
		"base": 148,
		"rows": {"idle": [0, 4], "walk": [1, 4], "ruler_windup": [2, 2], "ruler_strike": [3, 2], "page_throw": [4, 3], "charge_windup": [5, 2], "charge": [6, 2], "counter": [7, 3], "drop_book": [8, 3], "trip": [9, 2], "hurt": [10, 2], "stun": [11, 4], "death": [12, 4]},
	},
	"rei": {
		"texture": "res://assets/sprites/enemy/pantano_rei_sheet.png",
		"cell": Vector2(224, 224),
		"base": 218,
		"rows": {"stand_idle": [0, 4], "seated_idle": [1, 4], "swell": [2, 2], "rain": [3, 3], "teal": [4, 3], "inhale": [5, 2], "exhale": [6, 3], "root_call": [7, 2], "shake": [8, 3], "seated_stun": [9, 2], "rise": [10, 4], "walk": [11, 4], "scepter_raise": [12, 2], "scepter_strike": [13, 3], "stomp_windup": [14, 2], "stomp": [15, 3], "jump": [16, 4], "hurt": [17, 2], "stun": [18, 4], "death1": [19, 4], "death2": [20, 4]},
	},
}
