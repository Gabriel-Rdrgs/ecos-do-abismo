extends RefCounted
class_name CreditsData

## Texto dos créditos (tela de créditos, `credits_screen.gd`). Edite aqui para mudar nomes ou incluir
## alguém. Cada linha é [tipo, texto]:
##   "secao"   título de grupo (dourado, maiúsculo)
##   "nome"    nome em destaque
##   "linha"   texto normal
##   "nota"    texto pequeno e apagado (licença, link)
##   "espaco"  respiro entre grupos (texto ignorado)
## Origem e licença de cada asset: CREDITS.md (mantenha os dois iguais).

const LINES: Array = [
	["secao", "Direção"],
	["nome", "Gabriel Rodrigues"],
	["espaco", ""],

	["secao", "Criação e design do jogo"],
	["linha", "Gabriel Rodrigues"],
	["espaco", ""],

	["secao", "Arte"],
	["linha", "Desenhos de referência — Gabriel Rodrigues"],
	["linha", "Sprites, animações e cenários gerados com Google Gemini"],
	["linha", "Cenas em vídeo geradas com Google Flow"],
	["espaco", ""],

	["secao", "Música"],
	["linha", "Melodias — Gabriel Rodrigues"],
	["linha", "Trilha sonora gerada com Google Gemini"],
	["espaco", ""],
	["nome", "\"Medieval: The Bard's Tale\""],
	["linha", "RandomMind"],
	["nota", "Vila Cerrada. CC0 — opengameart.org/content/medieval-the-bards-tale"],
	["espaco", ""],

	["secao", "Sons e vozes"],
	["linha", "Efeitos e vozes gerados com ElevenLabs (elevenlabs.io)"],
	["espaco", ""],
	["linha", "JaggedStone — \"Loopable Dungeon Ambience\""],
	["linha", "SketchMan3 — \"wind whoosh loop\""],
	["linha", "PagDev — \"Fireplace Sound loop\""],
	["linha", "isaiah658 — \"Ambient Bird Sounds\""],
	["linha", "Fantozzi e qubodup — \"Fantozzi's Footsteps\""],
	["linha", "rubberduck — pacotes de efeitos CC0"],
	["linha", "artisticdude — \"Swishes Sound Pack\""],
	["linha", "qubodup — \"37 hits/punches\""],
	["linha", "StarNinjas — espadas, impactos e criaturas"],
	["linha", "Kenney, lentikula, CoMiGo e outros — \"150 Combat Sound Effects\""],
	["nota", "CC0 — OpenGameArt"],
	["espaco", ""],

	["secao", "Efeitos visuais"],
	["linha", "\"Thick Fog\" — LFA"],
	["linha", "\"Smoke Vapor Particles\" — Fupi"],
	["linha", "\"Particle Pack\" — Kenney"],
	["nota", "CC0 — OpenGameArt e kenney.nl"],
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
