extends RefCounted
class_name LastEchoes

## Os Últimos Ecos (diretrizes HK, seção 9.2): Vagantes que pararam no caminho. Cada um dá +10 de vida máxima
## (PlayerStats.HP_PER_ECHO) e deixa uma frase. Classe estática. Lugar novo: ponha o id aqui e no `echo_id`
## do LastEchoPickup (letra `h` nos mapas) ou do ShopItem.
## `sheet` (opcional): a figura dele em assets/sprites/world/ultimos_ecos/; sem ela, usa a "ajoelhado". Textos: docs/guia_de_escrita.md.

const ALL: Dictionary = {
	"ruinas_despertar": {
		"sheet": "ruinas",
		"who": "Quem subiu primeiro",
		"words": "Daqui se vê o caminho inteiro. Eu queria ter mostrado a alguém.",
	},
	"santuario_liriel": {
		"who": "Quem pediu uma vela",
		"words": "Não me lembrava do meu nome. Ela acendeu a vela mesmo assim.",
	},
	"vila_muralha": {
		"sheet": "vila",
		"who": "Quem bateu no portão",
		"words": "Contei os tijolos até alguém abrir. Cheguei a mil e recomecei.",
	},
	"cavernas_espelhos": {
		"sheet": "cavernas",
		"who": "Quem tentou o salto",
		"words": "Do outro lado parecia perto. Deixei a corda para quem viesse depois.",
	},
	"pantano_chamine": {
		"sheet": "ajoelhado",
		"who": "Quem subiu pelo vidro",
		"words": "Lá em cima o ar não cheira a mofo. Parei só para tomar fôlego.",
	},
	"pantano_cova": {
		"sheet": "ajoelhado",
		"who": "Quem esperou a névoa baixar",
		"words": "Esperei o ar limpar para descer. Ele não parou de soprar.",
	},
	"pantano_patio": {
		"sheet": "ajoelhado",
		"who": "Quem subiu depois do âmbar",
		"words": "O chão acabou antes de mim. Eu continuei mesmo assim.",
	},
}

const SHEET_PATH: String = "res://assets/sprites/world/ultimos_ecos/%s.png"

static func sheet(echo_id: String) -> Texture2D:
	return load(SHEET_PATH % (ALL.get(echo_id, {}) as Dictionary).get("sheet", "ajoelhado")) as Texture2D

static func who(echo_id: String) -> String:
	return str((ALL.get(echo_id, {}) as Dictionary).get("who", ""))

static func words(echo_id: String) -> String:
	return str((ALL.get(echo_id, {}) as Dictionary).get("words", ""))
