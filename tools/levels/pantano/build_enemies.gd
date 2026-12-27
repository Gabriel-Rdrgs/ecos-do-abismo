extends SceneTree

## Gera as cenas dos inimigos do Pântano da Podridão (scenes/enemy/pantano_*.tscn) a partir daqui, para que a
## estrutura (camadas, áreas, timers) fique num lugar só e legível. Rode de novo depois de mudar algo aqui:
##     godot --headless --path . -s res://tools/levels/pantano/build_enemies.gd
## Depois, gere as salas de novo (build_pantano.gd): o gerador põe os inimigos onde o mapa marca.
## Camadas (CLAUDE.md): corpo Layer 0 / Mask 16; HurtBox Layer 8 / Mask 2; ataques Layer 32 / Mask 4;
## Detecção Mask 1; raios Mask 16. Comportamento e números: os scripts em scripts/enemy/pantano_*.gd;
## vida, postura e Eco: docs/01_game_design/inimigos_pantano.md (tabela do começo).

const OUT := "res://scenes/enemy/"
const F2 := 1 # DifficultyTiers.Tier.F2
const WEAK := 0
const COMMON := 1
const STRONG := 2
var HURT_BOX: Script
var POSTURE: Script
var POSTURE_BAR: Script

func _initialize() -> void:
	_build.call_deferred()

func _build() -> void:
	HURT_BOX = load("res://scripts/systems/hurt_box.gd")
	POSTURE = load("res://scripts/systems/posture_component.gd")
	POSTURE_BAR = load("res://scripts/ui/posture_bar.gd")
	_fungo()
	_sapo()
	_aluno()
	_folhas()
	_primeira()
	_rei()
	quit()

# ---------------------------------------------------------------- peças
func _rect(size: Vector2, pos: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	cs.position = pos
	return cs

func _area(root: Node, area_name: String, layer: int, mask: int, size: Vector2, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.name = area_name
	a.collision_layer = layer
	a.collision_mask = mask
	a.monitorable = layer != 0
	var cs := _rect(size, pos)
	cs.name = "CollisionShape2D"
	a.add_child(cs)
	root.add_child(a)
	return a

func _timer(root: Node, timer_name: String, wait: float) -> void:
	var t := Timer.new()
	t.name = timer_name
	t.one_shot = true
	t.wait_time = wait
	root.add_child(t)

func _ray(root: Node, ray_name: String, pos: Vector2, target: Vector2) -> void:
	var r := RayCast2D.new()
	r.name = ray_name
	r.position = pos
	r.target_position = target
	r.collision_mask = 16
	root.add_child(r)

## Corpo + Visual + HurtBox + timers da base (EnemyBase), na faixa F2.
func _base(root_name: String, id: String, body: Vector2, hurt: Vector2, hp: int, eco: int,
		threat: int = COMMON) -> CharacterBody2D:
	var root := CharacterBody2D.new()
	root.name = root_name
	root.collision_layer = 0
	root.collision_mask = 16
	root.set_script(load("res://scripts/enemy/pantano_%s.gd" % id))
	root.set("tier", F2)
	root.set("threat", threat)
	root.set("max_hp", hp)
	root.set("eco_reward", eco)
	root.set("death_sound", StringName("pantano_%s_death" % id))
	root.set("memory_id", "pantano_" + id)
	var vis := Node2D.new()
	vis.name = "Visual"
	vis.set_script(load("res://scripts/enemy/pantano_%s_visuals.gd" % id))
	root.add_child(vis)
	var cs := _rect(body, Vector2(0, -body.y / 2.0))
	cs.name = "CollisionShape2D"
	root.add_child(cs)
	var hb := Area2D.new()
	hb.name = "HurtBox"
	hb.collision_layer = 8
	hb.collision_mask = 2
	hb.monitoring = false
	hb.set_script(HURT_BOX)
	var hcs := _rect(hurt, Vector2(0, -hurt.y / 2.0))
	hcs.name = "CollisionShape2D"
	hb.add_child(hcs)
	root.add_child(hb)
	_timer(root, "HitFlashTimer", 0.1)
	_timer(root, "KnockbackTimer", 0.15)
	_timer(root, "DeathTimer", 1.6)
	_timer(root, "StateTimer", 1.0)
	return root

func _posture(root: Node, max_posture: float, stun_time: float, bar_y: float) -> void:
	var p := Node.new()
	p.name = "Posture"
	p.set_script(POSTURE)
	p.set("max_posture", max_posture)
	p.set("stun_time", stun_time)
	root.add_child(p)
	var bar := Node2D.new()
	bar.name = "PostureBar"
	bar.position = Vector2(0, bar_y)
	bar.set_script(POSTURE_BAR)
	root.add_child(bar)

func _save(root: Node, file: String) -> void:
	_own(root, root)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, OUT + file)
	print("%s %s" % ["OK  " if err == OK else "ERRO", file])
	root.free()

func _own(node: Node, root: Node) -> void:
	for c in node.get_children():
		c.owner = root
		_own(c, root)

# ---------------------------------------------------------------- inimigos
## Fungo Cuspidor: raiz parada; HurtBox larga (o chapéu). Vê a 10 tiles (a DetectionArea é larga; o raio Sight
## confere a parede no meio). 90 / 30 / 40.
func _fungo() -> void:
	var r := _base("PantanoFungo", "fungo", Vector2(22, 40), Vector2(40, 48), 90, 40)
	r.set("knockback_speed", 0.0)
	_area(r, "DetectionArea", 0, 1, Vector2(660, 260), Vector2(0, -60))
	_ray(r, "Sight", Vector2(0, -24), Vector2(100, 0))
	_timer(r, "SpitTimer", 1.0)
	_posture(r, 30.0, 1.6, -58.0)
	_save(r, "pantano_fungo.tscn")

## Sapo Saltador: largo e baixo. LandHitbox embaixo do corpo (só liga na descida do salto); a língua (ataque) e a
## língua presa (HurtBox extra) mudam de tamanho no código: as formas são locais de cada cópia. 130 / 45 / 55.
func _sapo() -> void:
	var r := _base("PantanoSapo", "sapo", Vector2(40, 30), Vector2(50, 36), 130, 55)
	_area(r, "DetectionArea", 0, 1, Vector2(520, 220), Vector2(0, -70))
	_area(r, "LandHitbox", 32, 4, Vector2(46, 16), Vector2(0, -8))
	var tongue := _area(r, "TongueHitbox", 32, 4, Vector2(8, 12), Vector2(24, -16))
	tongue.get_node("CollisionShape2D").shape.resource_local_to_scene = true
	var th := _area(r, "TongueHurtBox", 8, 2, Vector2(8, 14), Vector2(24, -6))
	th.monitoring = false
	th.set_script(HURT_BOX)
	th.get_node("CollisionShape2D").shape.resource_local_to_scene = true
	_posture(r, 45.0, 1.6, -48.0)
	_save(r, "pantano_sapo.tscn")

## Aluno Enlouquecido: alto e magro; estocada de 2 tiles na frente. Raios de parede e de beirada (não cai).
## 220 / 50 / 60. A vida subiu no playtest de 27/12; o dano continua o da F2.
func _aluno() -> void:
	var r := _base("PantanoAluno", "aluno", Vector2(20, 58), Vector2(26, 64), 220, 60)
	_area(r, "DetectionArea", 0, 1, Vector2(400, 160), Vector2(0, -50))
	_area(r, "AttackHitbox", 32, 4, Vector2(56, 22), Vector2(36, -38))
	_ray(r, "WallRay", Vector2(0, -20), Vector2(20, 0))
	_ray(r, "LedgeRay", Vector2(16, -2), Vector2(0, 40))
	_posture(r, 50.0, 1.6, -76.0)
	_save(r, "pantano_aluno.tscn")

## Folhas Soltas: o grupo (pantano_folhas.tscn, o que o mapa põe) com três folhas filhas lado a lado e a WakeArea
## (~5 tiles para cada lado). Cada folha: corpo fino (dorme no chão; voa sem gravidade), sem postura. 25 / — / 8.
func _folhas() -> void:
	var g := Node2D.new()
	g.name = "PantanoFolhas"
	g.set_script(load("res://scripts/enemy/pantano_folhas.gd"))
	_area(g, "WakeArea", 0, 1, Vector2(380, 140), Vector2(0, -60))
	for i in 3:
		var r := _base("Folha%d" % (i + 1), "folha", Vector2(18, 6), Vector2(26, 18), 25, 8, WEAK)
		r.position = Vector2((i - 1) * 34.0, 0)
		r.set("gravity", 0.0)
		r.set("knockback_speed", 0.0)
		r.set("death_sound", &"pantano_folhas_rasga")
		r.set("memory_id", "pantano_folhas")
		r.get_node("HurtBox/CollisionShape2D").position = Vector2(0, -8)
		r.get_node("CollisionShape2D").position = Vector2(0, -3)
		_area(r, "AttackHitbox", 32, 4, Vector2(24, 16), Vector2(0, -6))
		g.add_child(r)
	_save(g, "pantano_folhas.tscn")

## A Primeira da Turma (elite): alta e reta. A régua desce na frente (2 tiles); o avanço empurra com o livro, colado
## ao corpo. Vê a galeria inteira (a altura da DetectionArea não chega à biblioteca de baixo). 520 / 110 / 300.
func _primeira() -> void:
	var r := _base("PantanoPrimeira", "primeira", Vector2(20, 62), Vector2(28, 68), 520, 300, STRONG)
	r.set("knockback_speed", 80.0)
	_area(r, "DetectionArea", 0, 1, Vector2(640, 200), Vector2(0, -60))
	_area(r, "RulerHitbox", 32, 4, Vector2(62, 56), Vector2(38, -36))
	_area(r, "ChargeHitbox", 32, 4, Vector2(30, 56), Vector2(18, -30))
	_ray(r, "WallRay", Vector2(0, -20), Vector2(22, 0))
	_ray(r, "LedgeRay", Vector2(18, -2), Vector2(0, 40))
	_posture(r, 110.0, 2.0, -88.0)
	_save(r, "pantano_primeira.tscn")

## Rei dos Esporos (chefe da M8): 1300 / 150 / 700, F2 STRONG.
## Sentado no trono na Fase 1; arranca as raízes e levanta na Fase 2 (50% da vida).
func _rei() -> void:
	var r := _base("PantanoRei", "rei", Vector2(56, 92), Vector2(72, 100), 1300, 700, STRONG)
	r.set("knockback_speed", 0.0)
	_area(r, "DetectionArea", 0, 1, Vector2(1500, 420), Vector2(720, -100))
	_area(r, "ScepterHitbox", 32, 4, Vector2(96, 62), Vector2(60, -44))
	_area(r, "ShakeHitbox", 32, 4, Vector2(140, 104), Vector2(0, -52))
	_area(r, "StompHitbox", 32, 4, Vector2(84, 36), Vector2(0, -18))
	_posture(r, 150.0, 2.2, -118.0)
	var bar := CanvasLayer.new()
	bar.name = "HealthBar"
	bar.set_script(load("res://scripts/ui/boss_health_bar.gd"))
	bar.set("boss_name", "Rei dos Esporos")
	r.add_child(bar)
	_save(r, "pantano_rei.tscn")
