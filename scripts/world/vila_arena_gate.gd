extends BossGate
class_name VilaArenaGate

## Portão da arena do Carrasco (Vila Cerrada, V4): como o BossGate, mas começa ABERTO (o player entra na
## arena por ele) e fecha quando o chefe acorda (sinal `awakened`). Abre de novo quando ele cai (BossGate).
## Se o player morre na luta, a sala recomeça do zero ao voltar: o portão volta a ficar aberto.

func _ready() -> void:
	super._ready()
	if boss != null and boss.has_signal(&"awakened"):
		_set_open(true)
		boss.connect(&"awakened", _set_open.bind(false))

func _set_open(open: bool) -> void:
	visible = not open
	($CollisionShape2D as CollisionShape2D).set_deferred("disabled", open)
	if not open:
		AudioManager.play(&"carrasco_impact", global_position)
		GameFeel.shake(3.0, 0.2)

func is_open() -> bool:
	return not visible
