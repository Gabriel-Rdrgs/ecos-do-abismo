extends Node2D
class_name WorldPrompt

## Placa de aviso no mundo ("[E] Abrir", "Não abre deste lado", "Trancado"...), igual à da porta de um
## lado só: pedra com aro, ícone da ação (ActionPrompt: troca sozinho entre teclado e controle) e texto.
## Montada 4x maior e reduzida (escala 0,25) para o texto ficar nítido com o zoom da câmera.
## Uso: `show_text("Abrir", true)` (com o ícone de `interact`) ou `show_text("Trancado", false)`; `hide()`.

@onready var key: Control = $Key
@onready var text: Label = $Text

func _ready() -> void:
	visible = false

func show_text(message: String, with_key: bool) -> void:
	key.visible = with_key
	text.offset_left = -260.0 if with_key else -320.0 # sem ícone, o texto usa a placa inteira
	text.text = message
	visible = true
