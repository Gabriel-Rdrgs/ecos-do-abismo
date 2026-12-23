extends Area2D
class_name KillZone

## Fundo de abismo. Decisão de 14/12: o abismo NÃO mata — tira vida (como os espinhos) e devolve
## o player ao último chão seguro (PlayerHazard). Com pouca vida, a queda ainda mata.
## Para uma armadilha letal de verdade (ex.: fim de um chefe), ligue `lethal`.
## Layer 0 / Mask 1 + 8: detecta o corpo do player e a HurtBox dos inimigos (que morrem na hora).

@export var lethal: bool = false
## Dano fixo da queda à mão; 0 = o mesmo dos espinhos: um golpe comum da faixa da sala (diretrizes HK 8.1).
@export var hazard_damage: int = 0

## Desenha a névoa e as brasas nos buracos que dão aqui (AbyssHaze). Desligue para um abismo sem aviso.
@export var show_haze: bool = true
## Fogo do Abismo na boca do buraco (Ruínas). Desligado: só a névoa escura (vales, como o da Ponte da Vila).
@export var fire: bool = true

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# garante a Layer 8 mesmo em salas salvas antes desta regra (mask antiga = 1)
	set_collision_mask_value(4, true)
	area_entered.connect(_on_area_entered)
	if show_haze:
		_add_haze.call_deferred()

func _add_haze() -> void:
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if terrain == null or shape == null or not shape.shape is RectangleShape2D:
		return
	var size := (shape.shape as RectangleShape2D).size * shape.global_scale
	var center := shape.global_position
	var haze := AbyssHaze.new()
	haze.name = "AbyssHaze"
	haze.fire = fire
	get_parent().add_child(haze)
	# logo atrás do terreno: o fogo e a névoa aparecem só no vão, nunca por cima do chão ou das paredes
	get_parent().move_child(haze, terrain.get_index())
	haze.setup(terrain, center.y - size.y / 2.0, center.y + size.y / 2.0, center.x - size.x / 2.0, center.x + size.x / 2.0)

func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	if lethal:
		player.kill()
	else:
		player.hazard.hit(CombatCalculator.calculate_hazard_damage(hit_damage()))

## Dano de uma queda: o fixo, ou o golpe comum da faixa da sala.
func hit_damage() -> int:
	if hazard_damage > 0:
		return hazard_damage
	var scene := get_tree().current_scene
	return CombatCalculator.hazard_tier_damage(DifficultyTiers.tier_of_scene(scene.scene_file_path if scene != null else ""))

## HurtBox de inimigo encostou no abismo: morre (a não ser que seja imune, como o chefe).
func _on_area_entered(area: Area2D) -> void:
	HazardKill.try_kill(area)
