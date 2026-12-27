extends RefCounted
class_name SoundtrackData

## Faixas da tela "Extras → Trilha sonora" (`extras_screen.gd`), na ordem da lista.
## Cada faixa: título, onde toca no jogo, arquivo .ogg (tocado inteiro, sem laço) e capa (quadrada).
## As músicas de área e de chefe usam a versão inteira de `assets/audio/music/extras/` (o jogo toca cortes em laço).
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
		"title": "Iron Toll in the Twilight",
		"where": "Tela inicial",
		"file": "res://assets/audio/music/extras/titulo.ogg",
		"cover": "res://assets/ui/extras/capas/iron_toll_in_the_twilight.png",
	},
	{
		"title": "Kingdom of Stilled Stone",
		"where": "Abertura (Houve um tempo em que nada se perdia…)",
		"file": "res://assets/audio/music/extras/abertura.ogg",
		"cover": "res://assets/ui/extras/capas/kingdom_of_stilled_stone.png",
	},
	{
		"title": "Letters to a Buried King",
		"where": "Visão das Ruínas (sala 9, ao pegar o Dash)",
		"file": "res://assets/audio/music/extras/visao_ruinas.ogg",
		"cover": "res://assets/ui/extras/capas/letters_to_a_buried_king.png",
	},
	{
		"title": "When Stone Meets Glass",
		"where": "Visão das Cavernas (depois do Cristal Vivo)",
		"file": "res://assets/audio/music/extras/when_stone_meets_glass.ogg",
		"cover": "res://assets/ui/extras/capas/when_stone_meets_glass.png",
	},
	{
		"title": "Beneath the Still Stone",
		"where": "Estudo para a Visão das Cavernas (só aqui nos Extras)",
		"file": "res://assets/audio/music/extras/visao_cavernas.ogg",
		"cover": "res://assets/ui/extras/capas/beneath_the_still_stone.png",
	},
	{
		"title": "Where Giants Slept",
		"where": "Ruínas (área)",
		"file": "res://assets/audio/music/extras/ruinas.ogg",
		"cover": "res://assets/ui/extras/capas/where_giants_slept.png",
	},
	{
		"title": "Beneath the Stone Hearth",
		"where": "Santuário das Almas (área)",
		"file": "res://assets/audio/music/extras/santuario.ogg",
		"cover": "res://assets/ui/extras/capas/beneath_the_stone_hearth.png",
	},
	{
		"title": "A Well of Silent Glass",
		"where": "Cavernas de Cristal",
		"file": "res://assets/audio/music/extras/cavernas_poco_de_vidro.ogg",
		"cover": "res://assets/ui/extras/capas/a_well_of_silent_glass.png",
	},
	{
		"title": "Oath of the Stone Guard",
		"where": "O Guardião (chefe das Ruínas)",
		"file": "res://assets/audio/music/extras/guardiao.ogg",
		"cover": "res://assets/ui/extras/capas/oath_of_the_stone_guard.png",
	},
	{
		"title": "Clash of Clockwork Steel",
		"where": "O Lapidário (chefe das Cavernas)",
		"file": "res://assets/audio/music/extras/lapidario.ogg",
		"cover": "res://assets/ui/extras/capas/clash_of_clockwork_steel.png",
	},
	{
		"title": "Liturgy of the Pierced Light",
		"where": "O Cristal Vivo (chefe das Cavernas)",
		"file": "res://assets/audio/music/extras/cristal_vivo.ogg",
		"cover": "res://assets/ui/extras/capas/liturgy_of_the_pierced_light.png",
	},
	{
		"title": "The Chainbound King",
		"where": "O Carrasco (Porão do Coletor, Vila Cerrada)",
		"file": "res://assets/audio/music/extras/carrasco.ogg",
		"cover": "res://assets/ui/extras/capas/the_chainbound_king.png",
	},
	{
		"title": "Beneath the Dripping Bough",
		"where": "O Pântano",
		"file": "res://assets/audio/music/extras/pantano.ogg",
		"cover": "res://assets/ui/extras/capas/beneath_the_dripping_bough.png",
	},
	{
		"title": "Weeping Beneath the Vault",
		"where": "O Rei dos Esporos (chefe do Pântano)",
		"file": "res://assets/audio/music/extras/rei_esporos.ogg",
		"cover": "res://assets/ui/extras/capas/beneath_the_dripping_bough.png", # provisória: a faixa ainda não tem capa
	},
	{
		"title": "Beneath Withered Crowns",
		"where": "O Vale dos Colossos",
		"file": "res://assets/audio/music/extras/vale.ogg",
		"cover": "res://assets/ui/extras/capas/beneath_withered_crowns.png", # provisória: o vídeo não tinha capa
	},
]

static func count() -> int:
	return TRACKS.size()

static func track(index: int) -> Dictionary:
	return TRACKS[index]
