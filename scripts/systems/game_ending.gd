extends RefCounted
class_name GameEnding

## "Este jogador já viu o fim do jogo?" Vale para todos os saves (não mora em nenhum slot: apagar um save não apaga isto).
## Quem escuta: a tela inicial, que troca a capa da água pela do cálice (decisão do dev, 23/12).
## Quem chama `mark_seen()`: a cena final do jogo, quando existir. O fim da DEMONSTRAÇÃO não chama.

const PATH := "user://fim.cfg"

## O fim acabou de ser visto nesta sessão: a próxima tela inicial mostra o cálice se enchendo.
static var just_seen := false

static func was_seen() -> bool:
	var cfg := ConfigFile.new()
	return cfg.load(PATH) == OK and bool(cfg.get_value("fim", "visto", false))

static func mark_seen() -> void:
	just_seen = true
	var cfg := ConfigFile.new()
	cfg.set_value("fim", "visto", true)
	var err := cfg.save(PATH)
	if err != OK:
		push_warning("[GameEnding] Não consegui gravar o fim do jogo: %s" % error_string(err))
