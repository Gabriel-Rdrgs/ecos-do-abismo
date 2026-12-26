extends EnemyBasicVisuals
class_name ValeSheetVisuals

## Base do visual dos inimigos do Vale que usam a IA do Oco com folha própria (tools/levels/vale/processar_arte.py):
## a filha só diz as animações (`_animations`) e o que é diferente nela.
## Nomes obrigatórios: walk, windup, attack, recover, hurt, stun, stun_loop, mercy_fall, mercy_getup, death.

## Quando o corpo começa a sumir depois da morte (s).
const FADE_DELAY := 1.4

func _animations() -> Dictionary:
	return {}

func setup(enemy: EnemyBasic) -> void:
	StunAnimation.replace_all(animation_player, _animations())
	super.setup(enemy)
	StunAnimation.replace_all(animation_player, _animations()) # o setup pôs os quadros do Oco nas da misericórdia
	_on_ai_state_changed(enemy.ai_state)

func _on_died() -> void:
	super._on_died()
	var tween := create_tween()
	tween.tween_interval(FADE_DELAY)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.6)
