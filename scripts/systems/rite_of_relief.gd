extends RefCounted
class_name RiteOfRelief

## O Rito do Alívio da Irmã Liriel (roteiro_subtexto.md, 4.2; arco da Liriel, 3.8, etapa 2).
## Classe estática: o estado fica nas marcas da história (GameManager.story_flags, vão para o save).
##
## - A oferta abre com a cinza entregue (`liriel_cinza_entregue`) e a primeira área nova depois dela
##   (`AREA_FLAG`, posta por on_room_entered: qualquer área fora das Ruínas e do Santuário). A fala
##   "liriel_rito_oferta" vem pelas conversas por fase; depois dela, o menu da Liriel ganha "Rito do Alívio".
## - Aceitar (accept): marca `ACTIVE_FLAG`. Na próxima morte (on_death, chamado pelo GameManager):
##   o Eco não cai (sem sombra nova; uma sombra antiga continua onde está) e o preço é cobrado:
##   - as salas visitadas desde o último descanso (visitadas e ainda não passadas a limpo) somem do mapa;
##   - a próxima conversa de cada NPC amigo começa como se não conhecesse o jogador
##     (marca "esquecido_<npc>": NpcTalks.next() devolve "<npc>_esquecido" uma vez).
## - Dois usos com o arco da Liriel aberto (antes do desfecho): ela esquece a cinza (`FORGOT_ASH_FLAG`),
##   a conversa volta a ser a do encontro e o arco para. Ela continua oferecendo o rito.
## - O desfecho da Liriel (`ENDING_FLAG`, etapa 6, ainda sem área) retira o rito do jogo.
## Ninguém diz que é errado: nada de texto sobre o preço.

const NPC := "liriel"
const ASH_FLAG := "liriel_cinza_entregue"
const AREA_FLAG := "liriel_area_nova"
const OFFER_DIALOG := "liriel_rito_oferta"
const ACTIVE_FLAG := "rito_do_alivio_ativo"
const FORGOT_ASH_FLAG := "liriel_esqueceu_cinza"
const ENDING_FLAG := "liriel_desfecho"
## Marca de cada uso: "rito_do_alivio_uso_1", "_2"...
const USE_PREFIX := "rito_do_alivio_uso_"
## NPC esquecido: "esquecido_<npc>"; a conversa "<npc>_esquecido" desfaz.
const FORGOTTEN_PREFIX := "esquecido_"
## Usos com o arco aberto que fazem a Liriel esquecer a cinza.
const USES_TO_FORGET := 2
## NPCs amigos e a marca de que já conhecem o jogador.
const FRIENDS: Dictionary = {
	"liriel": "liriel_encontro",
	"elowen": "elowen_encontro",
	"calamo": "calamo_met",
	"marta": "marta_encontro",
}
## Áreas do começo (pastas de scenes/world/): entrar nelas não conta como área nova.
const OLD_AREAS: PackedStringArray = ["ruinas", "santuario"]
const WORLD_DIR := "res://scenes/world"

## Chamado pelo GameManager a cada sala nova (begin_level): com a cinza entregue, a primeira sala de
## uma área nova abre a oferta.
static func on_room_entered(scene_path: String) -> void:
	if GameManager.has_flag(AREA_FLAG) or not GameManager.has_flag(ASH_FLAG):
		return
	var area := area_of(scene_path)
	if area != "" and not OLD_AREAS.has(area):
		GameManager.set_flag(AREA_FLAG)

## Pasta da área de uma sala ("res://scenes/world/ruinas/x.tscn" -> "ruinas"); "" fora das áreas.
static func area_of(scene_path: String) -> String:
	var dir := scene_path.get_base_dir()
	if dir.get_base_dir() != WORLD_DIR:
		return ""
	return dir.get_file()

## O menu da Liriel mostra "Rito do Alívio"? (oferta ouvida, rito não aceito ainda, antes do desfecho)
static func can_offer() -> bool:
	return GameManager.has_flag(OFFER_DIALOG) and not GameManager.has_flag(ENDING_FLAG) \
		and not GameManager.has_flag(ACTIVE_FLAG)

static func is_active() -> bool:
	return GameManager.has_flag(ACTIVE_FLAG)

static func accept() -> void:
	if can_offer():
		GameManager.set_flag(ACTIVE_FLAG)

static func uses() -> int:
	var n := 0
	while GameManager.has_flag(USE_PREFIX + str(n + 1)):
		n += 1
	return n

## Na morte, com o rito ativo: consome o rito e cobra o preço. true = o Eco não cai (o GameManager
## não cria a sombra). false = morte comum.
static func on_death() -> bool:
	if not is_active():
		return false
	GameManager.clear_flag(ACTIVE_FLAG)
	var n := uses() + 1
	GameManager.set_flag(USE_PREFIX + str(n))
	_forget_path()
	for npc: String in FRIENDS:
		if GameManager.has_flag(FRIENDS[npc]):
			GameManager.set_flag(FORGOTTEN_PREFIX + npc)
	if n >= USES_TO_FORGET and GameManager.has_flag(ASH_FLAG) and not GameManager.has_flag(ENDING_FLAG):
		GameManager.set_flag(FORGOT_ASH_FLAG)
	return true

## As salas ainda não passadas a limpo (visitadas desde o último descanso) somem do mapa.
static func _forget_path() -> void:
	var kept: Array[String] = []
	for room: String in GameManager.visited_rooms:
		if GameManager.mapped_rooms.has(room):
			kept.append(room)
	GameManager.visited_rooms = kept

## A conversa de "esquecido" que o NPC deve dizer agora ("" = nenhuma).
static func forgotten_talk(npc_id: String) -> String:
	if GameManager.has_flag(FORGOTTEN_PREFIX + npc_id):
		return npc_id + "_esquecido"
	return ""

## A conversa de "esquecido" foi ouvida: o NPC volta a conhecer o jogador.
static func remembered(npc_id: String) -> void:
	GameManager.clear_flag(FORGOTTEN_PREFIX + npc_id)
