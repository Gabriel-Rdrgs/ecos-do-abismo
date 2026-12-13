extends Node2D
class_name EnemyBasicVisuals

## Visual do inimigo básico (Oco Cinzento): toca a animação de cada estado da IA.
## Só escuta sinais do EnemyBasic; não decide nada de jogo.
## Nós filhos: Sprite2D (folha oco_sheet.png) e AnimationPlayer.

## Cor do aviso de golpe (valores acima de 1 "acendem" o sprite).
@export var windup_tint: Color = Color(1.4, 1.0, 0.72, 1.0)
## Andar a 40 px/s toca a animação em velocidade 1; mais rápido acelera os passos.
@export var walk_reference_speed: float = 40.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _enemy: EnemyBasic

func setup(enemy: EnemyBasic) -> void:
	_enemy = enemy
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.died.connect(_on_died)
	animation_player.animation_finished.connect(_on_animation_finished)
	_on_ai_state_changed(enemy.ai_state)

func _process(_delta: float) -> void:
	if _enemy == null or _enemy.is_dead:
		return
	if animation_player.current_animation == "walk":
		# parado na borda: congela no quadro atual em vez de "andar no lugar"
		animation_player.speed_scale = clampf(absf(_enemy.velocity.x) / walk_reference_speed, 0.0, 2.2)
	else:
		animation_player.speed_scale = 1.0

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	modulate = Color(1, 1, 1, modulate.a)
	match state:
		EnemyBasic.AiState.PATROL, EnemyBasic.AiState.CHASE:
			animation_player.play("walk")
		EnemyBasic.AiState.WINDUP:
			modulate = windup_tint # aviso: acende antes de bater
			animation_player.play("windup")
		EnemyBasic.AiState.ATTACK:
			animation_player.play("attack")
		EnemyBasic.AiState.RECOVER:
			animation_player.play("recover")

## Durante o aviso e o golpe ele não reage ao dano (só pisca), para o aviso nunca sumir da tela.
func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0:
		return
	match _enemy.ai_state:
		EnemyBasic.AiState.WINDUP, EnemyBasic.AiState.ATTACK:
			pass
		_:
			animation_player.play("hurt")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"hurt" and not _enemy.is_dead:
		_on_ai_state_changed(_enemy.ai_state)

func _on_died() -> void:
	modulate = Color(1, 1, 1, 1)
	animation_player.speed_scale = 1.0
	animation_player.play("death")
