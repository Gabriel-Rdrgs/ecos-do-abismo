extends RefCounted
class_name SoundtrackData

## Faixas da tela "Extras → Trilha sonora" (`extras_screen.gd`), na ordem da lista.
## Cada faixa: título, onde toca no jogo, arquivo .ogg (tocado inteiro, sem laço) e capa (quadrada).
## Para trocar uma capa: salve outro PNG quadrado em `assets/ui/extras/capas/` e mude o caminho aqui.
## Originais das faixas geradas por IA (mp3 + vídeo com a capa): `assets/source/audio_ia/musica/`.
const TRACKS: Array[Dictionary] = [
	{
		"title": "Longing in the Nave",
		"where": "Tema do Eco (ainda só nos Extras)",
		"file": "res://assets/audio/music/longing_in_the_nave.ogg",
		"cover": "res://assets/ui/extras/capas/longing_in_the_nave.png",
	},
	{
		"title": "A Well of Silent Glass",
		"where": "Cavernas de Cristal",
		"file": "res://assets/audio/music/cavernas_poco_de_vidro.ogg",
		"cover": "res://assets/ui/extras/capas/a_well_of_silent_glass.png",
	},
]

static func count() -> int:
	return TRACKS.size()

static func track(index: int) -> Dictionary:
	return TRACKS[index]
