extends RefCounted
class_name LastEchoes

## Os Últimos Ecos (diretrizes HK, seção 9.2): Vagantes que pararam no caminho. Cada um dá +10 de vida máxima
## (PlayerStats.HP_PER_ECHO) e deixa uma frase. Classe estática. Lugar novo: ponha o id aqui e no `echo_id`
## do LastEchoPickup (letra `h` nos mapas) ou do ShopItem. Textos: docs/guia_de_escrita.md.

const ALL: Dictionary = {
	"ruinas_despertar": {
		"who": "Quem subiu primeiro",
		"words": "Daqui se vê o caminho inteiro. Eu queria ter mostrado a alguém.",
	},
	"santuario_liriel": {
		"who": "Quem pediu uma vela",
		"words": "Não me lembrava do meu nome. Ela acendeu a vela mesmo assim.",
	},
	"vila_muralha": {
		"who": "Quem bateu no portão",
		"words": "Contei os tijolos até alguém abrir. Cheguei a mil e recomecei.",
	},
	"cavernas_espelhos": {
		"who": "Quem tentou o salto",
		"words": "Do outro lado parecia perto. Deixei a corda para quem viesse depois.",
	},
}

static func who(echo_id: String) -> String:
	return str((ALL.get(echo_id, {}) as Dictionary).get("who", ""))

static func words(echo_id: String) -> String:
	return str((ALL.get(echo_id, {}) as Dictionary).get("words", ""))
