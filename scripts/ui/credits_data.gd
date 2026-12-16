extends RefCounted
class_name CreditsData

## Texto dos créditos (tela de créditos, `credits_screen.gd`). Edite aqui para mudar nomes ou incluir
## alguém. Cada linha é [tipo, texto]:
##   "secao"   título de grupo (dourado, maiúsculo)
##   "nome"    nome em destaque
##   "linha"   texto normal
##   "nota"    texto pequeno e apagado (licença, link)
##   "espaco"  respiro entre grupos (texto ignorado)
## Origem e licença de cada asset: docs/creditos.md (mantenha os dois iguais).

const LINES: Array = [
	["secao", "Criado por"],
	["nome", "Gabriel Rodrigues"],
	["espaco", ""],

	["secao", "Música"],
	["nome", "\"Ruinous Laments\""],
	["linha", "el-corleo"],
	["nota", "Licença CC-BY 3.0 — opengameart.org/content/ruinous-laments"],
	["nota", "Versão sem percussão, cortada em laço"],
	["espaco", ""],
	["nome", "\"Cathedral in the Forest\""],
	["linha", "congusbongus"],
	["nota", "CC0 — opengameart.org/content/cathedral-in-the-forest-ambient-loop"],
	["espaco", ""],
	["nome", "\"Laments of the War\""],
	["linha", "Cethiel"],
	["nota", "CC0 — opengameart.org/content/laments-of-the-war"],
	["espaco", ""],

	["secao", "Efeitos visuais"],
	["linha", "\"Thick Fog\" — LFA"],
	["linha", "\"Smoke Vapor Particles\" — Fupi"],
	["linha", "\"Particle Pack\" — Kenney"],
	["linha", "\"Fire FX - Burning Fire Animation\" — Mikodrak"],
	["nota", "CC0 — OpenGameArt e kenney.nl"],
	["espaco", ""],

	["secao", "Sons"],
	["linha", "JaggedStone — \"Loopable Dungeon Ambience\""],
	["linha", "Fantozzi e qubodup — \"Fantozzi's Footsteps\""],
	["linha", "rubberduck — pacotes de efeitos CC0"],
	["linha", "artisticdude — \"Swishes Sound Pack\""],
	["linha", "qubodup — \"37 hits/punches\""],
	["linha", "StarNinjas — espadas e impactos"],
	["nota", "CC0 — OpenGameArt"],
	["espaco", ""],

	["secao", "Fonte"],
	["linha", "Alegreya SC — The Alegreya Project Authors"],
	["nota", "SIL Open Font License 1.1"],
	["espaco", ""],

	["secao", "Ferramentas"],
	["linha", "Feito com Godot Engine"],
	["linha", "Código com auxílio de Claude (Anthropic)"],
	["espaco", ""],
]

## Fecho dos créditos (aparece sozinho no centro no fim da rolagem).
const THANKS := "Obrigado por jogar."
