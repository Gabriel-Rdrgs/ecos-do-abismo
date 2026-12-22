extends RefCounted
class_name FallenMemories

## "Quem Eles Foram" (Fase 7A, docs/01_game_design/proposta_fase7.md): quem cada inimigo era. Classe estática.
## - 1ª vitória: ele entra na aba (marca `visto_<id>`), com figura, nome e área.
## - 1ª misericórdia: a lembrança aparece embaixo na tela e fica na aba, com a dica de luta (`lembranca_<id>`).
## - Chefes (`defeated`: a luta não se repete) e quem não tem postura: a lembrança vem na 1ª vitória.
## - Área completa: marca `lembrancas_<área>`, e a Elowen comenta (data/dialog/elowen_lembrancas_<área>.tres).
## Inimigo novo: entrada aqui, `memory_id` na cena dele e retrato em tools/art/build_fallen_portraits.py.

const ALL: Dictionary = {
	"oco": {
		"name": "Oco Cinzento", "area": "ruinas",
		"words": "Disseram para esperar aqui. Varri o chão todo dia, para quando voltassem.",
		"tip": "Apare o golpe dele: ele fica atordoado, aberto para a misericórdia.",
	},
	"mariposa": {
		"name": "Mariposa de Cinza", "area": "ruinas",
		"words": "Eu levava recados de uma torre a outra. Ainda sei o caminho de todos.",
		"tip": "O mergulho é em linha reta. Saia da linha e bata enquanto ela está tonta.",
	},
	"guardiao": {
		"name": "Guardião das Sombras", "area": "ruinas", "defeated": "guardiao_vencido",
		"words": "Atrás da porta havia alguém que prometi proteger. Com o tempo, protegi a porta.",
		"tip": "De longe, ele avança. Pule a lâmina e bata quando ela cravar no chão.",
	},
	"partido": {
		"name": "Vagante Partido", "area": "vila",
		"words": "Bati na porta de casa. Disseram que eu não morava mais ali.",
		"tip": "Ele segura o golpe para enganar. Espere a lâmina descer antes de aparar.",
	},
	"lanterneiro": {
		"name": "Lanterneiro Oco", "area": "vila",
		"words": "Esta lanterna ficava na nossa janela. Saí com ela para procurar quem faltava.",
		"tip": "Chegue perto entre um frasco e outro. Contra a parede, ele quase não se defende.",
	},
	"carrasco": {
		"name": "Carrasco", "area": "vila", "defeated": "carrasco_vencido",
		"words": "Eu trancava a Vila à noite. Conhecia cada família pelo som da chave.",
		"tip": "Não fique colado nele. Bata quando o machado prender no chão.",
	},
	"golem": {
		"name": "Golem de Cristal", "area": "cavernas",
		"words": "Carreguei pedra a vida inteira. Um dia não soube onde eu acabava e ela começava.",
		"tip": "Espere a maça prender no chão e entre com o golpe pesado.",
	},
	"eco_retido": {
		"name": "Eco Retido", "area": "cavernas",
		"words": "Eu repetia o golpe até alguém dizer que estava bom. Ninguém disse.",
		"tip": "O corte dele se repete no mesmo lugar. Apare o primeiro e o eco se desfaz.",
	},
	"prisma": {
		"name": "Prisma Vigia", "area": "cavernas", "on_victory": true,
		"words": "Meu trabalho era olhar. Anotei cada pessoa que entrou. Não anotei nenhuma saída.",
		"tip": "Ele devolve magia. O golpe pesado racha o cristal e corta a carga do feixe.",
	},
	"reflexo": {
		"name": "Reflexo", "area": "cavernas", "on_victory": true,
		"words": "Eu segurava a espada como você. Por um instante, achei que o nome também fosse meu.",
		"tip": "O terceiro golpe demora. Apare esse e o reflexo se estilhaça.",
	},
	"lapidario": {
		"name": "Lapidário", "area": "cavernas", "defeated": "lapidario_vencido",
		"words": "Ela já cortava melhor do que eu. Eu devia ter dito antes de cortar.",
		"tip": "Três cortes rápidos, uma pausa, o corte forte. Apare o último.",
	},
	"cristal_vivo": {
		"name": "Cristal Vivo", "area": "cavernas", "defeated": "cristal_vivo_vencido",
		"words": "Somos muitos aqui. Cada um lembra um pedaço da mesma canção.",
		"tip": "Apare o último golpe do reflexo: o núcleo se abre.",
	},
}
const AREAS: Dictionary = {
	"ruinas": "Ruínas Cinzentas",
	"vila": "Vila Cerrada",
	"cavernas": "Cavernas de Cristal",
}
const PORTRAIT_PATH: String = "res://assets/ui/quem_eles_foram/%s.png"
## Espera antes da frase de um chefe (s): deixa a morte dele acontecer primeiro.
const BOSS_DELAY: float = 2.0

## Já venceu um? (os chefes vencidos em saves antigos contam)
static func is_met(id: String) -> bool:
	return GameManager.has_flag("visto_" + id) or is_heard(id)

static func is_heard(id: String) -> bool:
	var defeated: String = _info(id).get("defeated", "")
	return GameManager.has_flag("lembranca_" + id) or (defeated != "" and GameManager.has_flag(defeated))

static func portrait(id: String) -> Texture2D:
	return load(PORTRAIT_PATH % id) as Texture2D

static func area_name(id: String) -> String:
	return AREAS.get(_info(id).get("area", ""), "")

## Um inimigo caiu (EnemyBase._die).
static func on_defeated(id: String) -> void:
	if not ALL.has(id):
		return
	GameManager.set_flag("visto_" + id)
	var info := _info(id)
	if info.has("defeated"):
		_hear(id, BOSS_DELAY)
	elif info.get("on_victory", false):
		_hear(id)

## Levou o golpe de misericórdia (EnemyBase._mercy_feedback). O chefe só fala quando cai.
static func on_mercy(id: String) -> void:
	if ALL.has(id) and not _info(id).has("defeated"):
		_hear(id)

static func _hear(id: String, delay: float = 0.0) -> void:
	if GameManager.has_flag("lembranca_" + id):
		return
	GameManager.set_flag("lembranca_" + id)
	_check_area(_info(id)["area"])
	var player := GameManager.current_player()
	if player != null and not player.is_dead:
		LastEchoWords.show_text(player, _info(id)["words"], _info(id)["name"], delay)

static func _check_area(area: String) -> void:
	for id: String in ALL:
		if ALL[id]["area"] == area and not is_heard(id):
			return
	GameManager.set_flag("lembrancas_" + area)

static func _info(id: String) -> Dictionary:
	return ALL.get(id, {})
