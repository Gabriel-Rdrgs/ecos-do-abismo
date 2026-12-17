extends RefCounted
class_name UiAnim

## Animações comuns de entrada e saída das telas (pausa, inventário, mapa, loja, menu de NPC, conversa...).
## Mesmo estilo em todas: o painel aparece subindo um pouco (fade + deslize), os itens de uma lista entram
## um depois do outro (cascata) e, ao sair, o painel some descendo um pouco, mais rápido que a entrada.
## Os Tweens são do próprio Control: rodam com o jogo pausado quando a tela é PROCESS_MODE_ALWAYS.
## Uso: UiAnim.enter(painel); UiAnim.cascade(botoes, 0.1); UiAnim.leave(painel, queue_free)

const IN_TIME := 0.25
const OUT_TIME := 0.15
const RISE := 20.0
const STAGGER := 0.05
const ITEM_TIME := 0.2
const _HOME := &"ui_anim_home"
const _TWEEN := &"ui_anim_tween"

## Aparece subindo `rise` px até a posição de origem.
static func enter(control: Control, rise: float = RISE, delay: float = 0.0, time: float = IN_TIME) -> Tween:
	var home := _home(control)
	_kill(control)
	control.modulate.a = 0.0
	control.position.y = home + rise
	var tween := control.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "modulate:a", 1.0, time * 0.8).set_delay(delay)
	tween.tween_property(control, "position:y", home, time).set_delay(delay)
	control.set_meta(_TWEEN, tween)
	return tween

## Some descendo um pouco; no fim volta à posição de origem (escondido) e chama `then`.
static func leave(control: Control, then: Callable = Callable(), time: float = OUT_TIME) -> Tween:
	var home := _home(control)
	_kill(control)
	var tween := control.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(control, "modulate:a", 0.0, time)
	tween.tween_property(control, "position:y", home + RISE * 0.5, time)
	tween.chain().tween_callback(func() -> void: control.position.y = home)
	if then.is_valid():
		tween.tween_callback(then)
	control.set_meta(_TWEEN, tween)
	return tween

## Só a transparência (fundos escuros, troca de aba).
static func fade_in(item: CanvasItem, time: float = IN_TIME, delay: float = 0.0) -> Tween:
	item.modulate.a = 0.0
	var tween := item.create_tween()
	tween.tween_property(item, "modulate:a", 1.0, time).set_delay(delay)
	return tween

## Itens de uma lista aparecem um depois do outro (só transparência: dentro de containers a posição
## é do container).
static func cascade(items: Array, delay: float = 0.0, stagger: float = STAGGER) -> void:
	var visible_items := items.filter(func(item: Variant) -> bool: return item is CanvasItem and (item as CanvasItem).visible)
	for i in visible_items.size():
		fade_in(visible_items[i] as CanvasItem, ITEM_TIME, delay + i * stagger)

static func _home(control: Control) -> float:
	if not control.has_meta(_HOME):
		control.set_meta(_HOME, control.position.y)
	return float(control.get_meta(_HOME))

static func _kill(control: Control) -> void:
	var old: Variant = control.get_meta(_TWEEN) if control.has_meta(_TWEEN) else null # get_meta(k, null) ainda dá erro
	if old is Tween and (old as Tween).is_valid():
		(old as Tween).kill()
