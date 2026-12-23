extends RefCounted
class_name Lang

## Idioma do jogo. O português é o texto original (o que está nos .tres, nas cenas e nos scripts); as outras
## línguas ficam em `assets/i18n/<código>.po`, com o texto em português como chave.
## Texto inteiro num Label ou Button: o Godot traduz sozinho. Texto montado ("Nível %d", aspas em volta, maiúsculas,
## desenho com draw_string): passe cada pedaço por `Lang.t()` ANTES de montar.
## Falta traduzir algo? `python3 tools/i18n/textos.py`.

const PATH := "user://configuracoes.cfg" # o mesmo arquivo dos volumes (AudioSettings)
const PORTUGUESE := "pt_BR"
const ENGLISH := "en"
const NAMES: Dictionary = {PORTUGUESE: "Português", ENGLISH: "English"}

static func t(text: String) -> String:
	return text if text.is_empty() else str(TranslationServer.translate(text))

## Ao abrir o jogo: o idioma escolhido ou, na primeira vez, o do computador (português ou inglês).
## No editor e nos testes, o padrão é sempre o português.
static func load_and_apply() -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	var system := PORTUGUESE if OS.has_feature("editor") or OS.get_locale_language() == "pt" else ENGLISH
	var code := str(cfg.get_value("geral", "idioma", system))
	TranslationServer.set_locale(code if NAMES.has(code) else system)

static func current() -> String:
	return ENGLISH if TranslationServer.get_locale().begins_with("en") else PORTUGUESE

static func choose(code: String) -> void:
	TranslationServer.set_locale(code)
	var cfg := ConfigFile.new()
	cfg.load(PATH) # mantém os volumes
	cfg.set_value("geral", "idioma", code)
	cfg.save(PATH)

## A outra língua (o botão do título troca entre as duas).
static func other() -> String:
	return PORTUGUESE if current() == ENGLISH else ENGLISH
