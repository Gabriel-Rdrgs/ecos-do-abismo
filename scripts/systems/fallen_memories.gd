extends RefCounted
class_name FallenMemories

## Vestígios (Fase 7A, docs/01_game_design/proposta_fase7.md): quem cada inimigo era. Classe estática.
## - 1ª vitória: ele entra na aba (marca `visto_<id>`), com figura, nome, área e o objetivo dele.
## - 1ª misericórdia: a lembrança aparece embaixo na tela e fica na aba, com a dica de luta (`lembranca_<id>`).
## - Objetivo cumprido: segunda lembrança (`words2`) e segunda dica (`tip2`).
## - Chefes e o Reflexo (`defeated`: a luta não se repete) e quem não tem postura: a 1ª lembrança vem na vitória.
## - Área completa (todas as 1ªs lembranças): marca `lembrancas_<área>`, e a Elowen comenta.
## Objetivos (`goal`): "defeat" e "parry" contam até `amount` (GameManager.enemy_counts, vai para o save);
## "hear" pede a lembrança de outros (`ids`); "flag", uma marca da história (`flag`). Os dois últimos servem a quem
## só se enfrenta uma vez: nunca ficam impossíveis.
## Inimigo novo: entrada aqui, `memory_id` na cena dele e retrato em tools/art/build_fallen_portraits.py.

const ALL: Dictionary = {
	"oco": {
		"name": "Oco Cinzento", "area": "ruinas",
		"words": "Disseram para esperar aqui. Varri o chão todo dia, para quando voltassem.",
		"tip": "Apare o golpe dele: ele fica atordoado, aberto para a misericórdia.",
		"goal": {"kind": "defeat", "amount": 30, "text": "Derrote 30 Ocos Cinzentos."},
		"words2": "Os recados pararam de chegar. Ninguém quis ser o primeiro a sair.",
		"tip2": "Perto de espinhos ou de um buraco, um golpe o empurra para a queda. O Eco vem do mesmo jeito.",
	},
	"mariposa": {
		"name": "Mariposa de Cinza", "area": "ruinas",
		"words": "Eu levava recados de uma torre a outra. Ainda sei o caminho de todos.",
		"tip": "O mergulho é em linha reta. Saia da linha e bata enquanto ela está tonta.",
		"goal": {"kind": "defeat", "amount": 25, "text": "Derrote 25 Mariposas de Cinza."},
		"words2": "O último recado ainda está comigo. Dizia para ninguém esperar.",
		"tip2": "O mergulho pode ser aparado. Se ela bater numa parede, fica tonta do mesmo jeito.",
	},
	"guardiao": {
		"name": "Guardião das Sombras", "area": "ruinas", "defeated": "guardiao_vencido",
		"words": "Atrás da porta havia alguém que prometi proteger. Com o tempo, protegi a porta.",
		"tip": "De longe, ele avança. Pule a lâmina e bata quando ela cravar no chão.",
		"goal": {"kind": "hear", "ids": ["oco", "mariposa"], "text": "Ouça a lembrança do Oco Cinzento e a da Mariposa de Cinza."},
		"words2": "Do outro lado pediram para abrir. Eu tinha prometido que não abriria.",
		"tip2": "Não fique em cima dele: depois de dois quiques, ele corta para o alto.",
	},
	"partido": {
		"name": "Vagante Partido", "area": "vila",
		"words": "Bati na porta de casa. Disseram que eu não morava mais ali.",
		"tip": "Ele segura o golpe para enganar. Espere a lâmina descer antes de aparar.",
		"goal": {"kind": "parry", "amount": 15, "text": "Apare 15 golpes de Vagantes Partidos."},
		"words2": "Levei anos juntando o que perdi. Quando voltei, a mesa estava posta para um a menos.",
		"tip2": "Depois do primeiro corte pode vir outro. Se leva dois golpes, ele recua num salto.",
	},
	"lanterneiro": {
		"name": "Lanterneiro Oco", "area": "vila",
		"words": "Esta lanterna ficava na nossa janela. Saí com ela para procurar quem faltava.",
		"tip": "Chegue perto entre um frasco e outro. Contra a parede, ele quase não se defende.",
		"goal": {"kind": "defeat", "amount": 15, "text": "Derrote 15 Lanterneiros Ocos."},
		"words2": "O Conclave mandou apagar as janelas. Naquela noite, a nossa foi a única acesa.",
		"tip2": "O frasco não se apara. Corra na direção dele: de perto, ele foge em vez de arremessar.",
	},
	"carrasco": {
		"name": "Carrasco", "area": "vila", "defeated": "carrasco_vencido",
		"words": "Eu trancava a Vila à noite. Conhecia cada família pelo som da chave.",
		"tip": "Não fique colado nele. Bata quando o machado prender no chão.",
		"goal": {"kind": "hear", "ids": ["partido", "lanterneiro"], "text": "Ouça a lembrança do Vagante Partido e a do Lanterneiro Oco."},
		"words2": "Disseram que era só por uma noite. Nunca me pediram as chaves de volta.",
		"tip2": "O machado por cima e a varredura podem ser aparados. O agarrão e a corrente, não.",
	},
	"vigilia": {
		"name": "Última Vigília", "area": "vila", "defeated": "vigilia_vencida",
		"words": "Combinamos apagar a lanterna quando o último voltasse. Ou contei errado, ou falta um.",
		"tip": "Quando a lanterna bater no chão, esteja do outro lado dele: o fogo só corre para a frente.",
		"goal": {"kind": "hear", "ids": ["carrasco"], "text": "Ouça a lembrança do Carrasco."},
		"words2": "Da ponte dava para ver a minha janela. Uma noite, achei que era a névoa.",
		"tip2": "Na metade da vida ele para e acende a lâmina. É a melhor hora de bater.",
	},
	"golem": {
		"name": "Golem de Cristal", "area": "cavernas",
		"words": "Carreguei pedra a vida inteira. Um dia não soube onde eu acabava e ela começava.",
		"tip": "Espere a maça prender no chão e entre com o golpe pesado.",
		"goal": {"kind": "defeat", "amount": 12, "text": "Derrote 12 Golens de Cristal."},
		"words2": "Os Oráculos diziam que a pedra guarda. Dei a ela os nomes dos meus filhos.",
		"tip2": "Ele demora a se virar. O golpe pesado pelas costas abala a postura em dobro.",
	},
	"golem_espelhado": {
		"name": "Golem Espelhado", "area": "cavernas", "defeated": "golem_espelhado_vencido",
		"words": "Cobriram a pedra com espelhos. Quem parava na minha frente só procurava a si.",
		"tip": "De frente, a magia volta. Dê a volta quando a maça prender no chão.",
		"goal": {"kind": "hear", "ids": ["golem"], "text": "Ouça a lembrança do Golem de Cristal."},
		"words2": "Uma criança parou e sorriu. Nunca soube se era para mim.",
		"tip2": "Na metade da vida as placas caem: a magia entra, mas ele se vira mais rápido.",
	},
	"eco_retido": {
		"name": "Eco Retido", "area": "cavernas",
		"words": "Eu repetia o golpe até alguém dizer que estava bom. Ninguém disse.",
		"tip": "O corte dele se repete no mesmo lugar. Apare o primeiro e o eco se desfaz.",
		"goal": {"kind": "parry", "amount": 15, "text": "Apare 15 golpes de Ecos Retidos."},
		"words2": "O mestre saiu da sala antes do fim. Se eu parar, ele não vai saber que acertei.",
		"tip2": "Depois de dois golpes ele some. Volta de frente para você, com a lâmina já erguida.",
	},
	"prisma": {
		"name": "Prisma Vigia", "area": "cavernas", "on_victory": true,
		"words": "Meu trabalho era olhar. Anotei cada pessoa que entrou. Não anotei nenhuma saída.",
		"tip": "Ele devolve magia. O golpe pesado racha o cristal e corta a carga do feixe.",
		"goal": {"kind": "defeat", "amount": 15, "text": "Derrote 15 Prismas Vigias."},
		"words2": "Pediram que eu não piscasse. Guardo o rosto de todos. O meu, não sei onde deixei.",
		"tip2": "De cima, o golpe para baixo tira o dano inteiro. Ao lado dele, não pare: ele solta um pulso.",
	},
	"reflexo": {
		"name": "Reflexo", "area": "cavernas", "on_victory": true, "defeated": "cristal_vivo_vencido",
		"words": "Eu segurava a espada como você. Por um instante, achei que o nome também fosse meu.",
		"tip": "O terceiro golpe demora. Apare esse e o reflexo se estilhaça.",
		"goal": {"kind": "hear", "ids": ["eco_retido", "prisma"], "text": "Ouça a lembrança do Eco Retido e a do Prisma Vigia."},
		"words2": "Quando você virou de costas, eu ainda estava no vidro.",
		"tip2": "Quebrado só com golpes, ele some e o núcleo continua fechado.",
	},
	"lapidario": {
		"name": "Lapidário", "area": "cavernas", "defeated": "lapidario_vencido",
		"words": "Ela já cortava melhor do que eu. Eu devia ter dito antes de cortar.",
		"tip": "Três cortes rápidos, uma pausa, o corte forte. Apare o último.",
		"goal": {"kind": "flag", "flag": "laminas_gemeas", "text": "Encontre as lâminas de quem aprendeu com ele."},
		"words2": "Deixei as lâminas com ela. Às vezes ainda estendo a mão para corrigir o corte.",
		"tip2": "O corte em X demora. Apare e ele fica atordoado na hora.",
	},
	"cristal_vivo": {
		"name": "Cristal Vivo", "area": "cavernas", "defeated": "cristal_vivo_vencido",
		"words": "Somos muitos aqui. Cada um lembra um pedaço da mesma canção.",
		"tip": "Apare o último golpe do reflexo: o núcleo se abre.",
		"goal": {"kind": "hear", "ids": ["golem", "eco_retido", "prisma", "lapidario"], "text": "Ouça as outras lembranças das Cavernas."},
		"words2": "Falta uma voz no coro. Deixamos o lugar dela vazio.",
		"tip2": "Bata na mão enquanto ela está presa no chão: isso abala a postura dele.",
	},
	"pantano_fungo": {
		"name": "Fungo Cuspidor", "area": "pantano",
		"words": "Comecei tirando só o que doía. Quando vi, os pés já não saíam do chão.",
		"tip": "Quando ele fecha o chapéu, golpes de frente tiram metade. Use o golpe pesado ou pogo por cima.",
		"goal": {"kind": "defeat", "amount": 15, "text": "Derrote 15 Fungos Cuspidores."},
		"words2": "Os colegas passavam e diziam que eu estava em paz. Eu só não conseguia mais andar.",
		"tip2": "Quando a névoa da área sobe no pé dele, ele cospe mais rápido.",
	},
	"pantano_sapo": {
		"name": "Sapo Saltador", "area": "pantano",
		"words": "Fome, lama morna e o gosto doce dos esporos. Nada além disso.",
		"tip": "A língua não se apara. Saia de perto quando o papo acender em laranja.",
		"goal": {"kind": "defeat", "amount": 15, "text": "Derrote 15 Sapos Saltadores."},
		"words2": "O chão respira e eu salto antes. Quem fica parado vira raiz.",
		"tip2": "Quando a língua erra e prende no chão, bater nela tira o dobro de postura. No ar, o pogo o desequilibra.",
	},
	"pantano_aluno": {
		"name": "Aluno Enlouquecido", "area": "pantano",
		"words": "Dois toques na margem, um traço reto. O mestre disse que assim a mão não treme.",
		"tip": "O compasso nunca muda: duas batidas no livro, depois a estocada. Apare a estocada para atordoá-lo na hora.",
		"goal": {"kind": "parry", "amount": 15, "text": "Apare 15 golpes de Alunos Enlouquecidos."},
		"words2": "Já virei esta página mil vezes. Ainda não sei qual palavra eu devia apagar.",
		"tip2": "Golpes leves não param a lição. O golpe pesado corta o compasso e tira o dobro de postura.",
	},
	"pantano_folhas": {
		"name": "Folhas Soltas", "area": "pantano", "on_victory": true,
		"words": "Arrancaram a gente do caderno porque doía reler. Mas o papel não esquece a tinta.",
		"tip": "Elas mergulham em fila. Um golpe largo pega duas, e aparar desfaz a folha na hora.",
		"goal": {"kind": "defeat", "amount": 18, "text": "Derrote 18 Folhas Soltas."},
		"words2": "Ficamos no chão esperando alguém juntar os pedaços. Ninguém abaixou.",
		"tip2": "Quando o Pântano expira, o papel pesa e elas voltam ao chão para dormir.",
	},
	"pantano_primeira": {
		"name": "A Primeira da Turma", "area": "pantano", "defeated": "primeira_da_turma_vencida",
		"words": "Tirei dez em tudo o que me pediram para esquecer. Só sobrou a régua.",
		"tip": "Não repita o mesmo tipo de golpe três vezes seguidas: ela devolve. Misture leve, pesado, para cima, pogo e magia.",
		"goal": {"kind": "hear", "ids": ["pantano_aluno", "pantano_folhas"], "text": "Ouça a lembrança do Aluno Enlouquecido e a das Folhas Soltas."},
		"words2": "No fim da prova perguntei o que vinha depois. A sala já estava vazia.",
		"tip2": "Abaixo da metade da vida ela larga o livro, perde o contra-ataque e tropeça depois do avanço.",
	},
	"pantano_libelula": {
		"name": "Libélula do Brejo", "area": "pantano",
		"words": "Asas de vidro molhado. O brejo me inchou, e eu só sei cair em cima do que se mexe.",
		"tip": "As asas param e a borda fica laranja: saia da linha. O mergulho não se apara. No ar, o golpe para cima acerta.",
		"goal": {"kind": "defeat", "amount": 9, "text": "Derrote 9 Libélulas do Brejo."},
		"words2": "Eu não fui aluno. Só bebi a água onde eles jogaram o que não queriam lembrar.",
		"tip2": "Depois do mergulho ela sobe devagar. É a hora de bater, antes que as asas voltem a zumbir.",
	},
	"pantano_rei": {
		"name": "Rei dos Esporos", "area": "pantano", "defeated": "rei_dos_esporos_vencido",
		"words": "Fui o primeiro a tirar de mim o que não queria lembrar. Os outros copiaram o reitor.",
		"tip": "No trono, devolva o esporo teal. De pé, apare o cetro no lampejo e pule a onda do pisão.",
		"goal": {"kind": "flag", "flag": "rei_dos_esporos_vencido", "text": "Vença o Rei dos Esporos."},
		"words2": "O brejo respirava comigo. Quando eu parei, a água também parou de subir.",
		"tip2": "A partir de dois terços ele anda pela arena. Abaixo de um terço, três raízes seguem o mesmo lampejo.",
	},
}
const AREAS: Dictionary = {
	"ruinas": "Ruínas Cinzentas",
	"vila": "Vila Cerrada",
	"cavernas": "Cavernas de Cristal",
	"pantano": "Pântano da Podridão",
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

## Quanto do objetivo já foi feito e quanto falta: x de y.
static func progress(id: String) -> Vector2i:
	var goal: Dictionary = _info(id).get("goal", {})
	match goal.get("kind", ""):
		"defeat", "parry":
			return Vector2i(int(GameManager.enemy_counts.get(id, 0)), goal["amount"])
		"hear":
			var ids: Array = goal["ids"]
			return Vector2i(ids.filter(is_heard).size(), ids.size())
		"flag":
			return Vector2i(int(GameManager.has_flag(goal["flag"])), 1)
	return Vector2i(0, 1)

static func is_goal_done(id: String) -> bool:
	var done := progress(id)
	return done.x >= done.y

## Um inimigo caiu (EnemyBase._die).
static func on_defeated(id: String) -> void:
	if not ALL.has(id):
		return
	GameManager.set_flag("visto_" + id)
	if _info(id).get("on_victory", false):
		_hear(id)
	elif _info(id).has("defeated"):
		_hear(id, BOSS_DELAY)
	_count(id, "defeat")

## Levou o golpe de misericórdia (EnemyBase._mercy_feedback). O chefe só fala quando cai.
static func on_mercy(id: String) -> void:
	if ALL.has(id) and not _info(id).has("defeated"):
		_hear(id)

## Teve um golpe aparado (EnemyBase.receive_parry).
static func on_parried(id: String) -> void:
	if ALL.has(id):
		_count(id, "parry")

## Conta para o objetivo; ao cumprir, a segunda lembrança aparece na tela.
static func _count(id: String, kind: String) -> void:
	if _info(id)["goal"]["kind"] != kind or is_goal_done(id):
		return
	GameManager.enemy_counts[id] = progress(id).x + 1
	if is_goal_done(id):
		_show(id, "words2")

static func _hear(id: String, delay: float = 0.0) -> void:
	if GameManager.has_flag("lembranca_" + id):
		return
	GameManager.set_flag("lembranca_" + id)
	_check_area(_info(id)["area"])
	_show(id, "words", delay)

static func _show(id: String, key: String, delay: float = 0.0) -> void:
	var player := GameManager.current_player()
	if player != null and not player.is_dead:
		LastEchoWords.show_text(player, _info(id)[key], _info(id)["name"], delay)

static func _check_area(area: String) -> void:
	for id: String in ALL:
		if ALL[id]["area"] == area and not is_heard(id):
			return
	GameManager.set_flag("lembrancas_" + area)

static func _info(id: String) -> Dictionary:
	return ALL.get(id, {})
