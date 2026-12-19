extends SceneTree

## Gera as cenas dos inimigos das Cavernas de Cristal (scenes/enemy/cavernas_*.tscn) a partir daqui,
## para que a estrutura (camadas, áreas, timers) fique num lugar só e legível. Rode de novo depois de
## mudar algo aqui:
##     godot --headless --path . -s res://tools/levels/cavernas/build_enemies.gd
## Camadas (CLAUDE.md): corpo Layer 0 / Mask 16; HurtBox Layer 8 / Mask 2; ataques Layer 32 / Mask 4;
## Detecção Mask 1; raios Mask 16. Comportamento e números: os scripts em scripts/enemy/cavernas_*.gd.

const OUT := "res://scenes/enemy/"
var HURT_BOX: Script
var POSTURE: Script
var POSTURE_BAR: Script

func _initialize() -> void:
	_build.call_deferred()

func _build() -> void:
	HURT_BOX = load("res://scripts/systems/hurt_box.gd")
	POSTURE = load("res://scripts/systems/posture_component.gd")
	POSTURE_BAR = load("res://scripts/ui/posture_bar.gd")
	_golem()
	_eco_retido()
	_prisma()
	_lapidario()
	_reflexo()
	_cristal_vivo()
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

## Corpo + Visual + HurtBox + timers da base (EnemyBase).
func _base(root_name: String, script_path: String, visual_path: String, body: Vector2, hurt: Vector2) -> CharacterBody2D:
	var root := CharacterBody2D.new()
	root.name = root_name
	root.collision_layer = 0
	root.collision_mask = 16
	root.set_script(load(script_path))
	var vis := Node2D.new()
	vis.name = "Visual"
	vis.set_script(load(visual_path))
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
## Golem: largo e baixo (2 tiles de largura), maça na frente.
func _golem() -> void:
	var r := _base("CavernasGolem", "res://scripts/enemy/cavernas_golem.gd",
		"res://scripts/enemy/cavernas_golem_visuals.gd", Vector2(48, 50), Vector2(54, 56))
	r.set("max_hp", 320)
	r.set("eco_reward", 90)
	r.set("knockback_speed", 0.0)
	_area(r, "DetectionArea", 0, 1, Vector2(420, 100), Vector2(0, -30))
	_area(r, "AttackHitbox", 32, 4, Vector2(44, 40), Vector2(44, -20))
	_area(r, "ShakeHitbox", 32, 4, Vector2(80, 44), Vector2(0, -74))
	_ray(r, "WallRay", Vector2(0, -16), Vector2(32, 0))
	_ray(r, "LedgeRay", Vector2(28, -2), Vector2(0, 40))
	_posture(r, 110.0, 1.6, -70.0)
	r.set("parry_posture_ratio", 0.25)
	_save(r, "cavernas_golem.tscn")

## Eco Retido: vulto que flutua; atravessa o jogador (corpo sem Layer), não atravessa parede.
func _eco_retido() -> void:
	var r := _base("CavernasEcoRetido", "res://scripts/enemy/cavernas_eco_retido.gd",
		"res://scripts/enemy/cavernas_eco_retido_visuals.gd", Vector2(22, 48), Vector2(26, 54))
	r.set("max_hp", 140)
	r.set("eco_reward", 60)
	r.set("gravity", 0.0)
	r.set("mercy_kind", &"oco")
	r.set("parry_posture_ratio", 0.5)
	_area(r, "DetectionArea", 0, 1, Vector2(380, 160), Vector2(0, -40))
	_area(r, "AttackHitbox", 32, 4, Vector2(44, 38), Vector2(32, -26))
	_timer(r, "FadeTimer", 4.0)
	_posture(r, 45.0, 1.5, -66.0)
	_save(r, "cavernas_eco_retido.tscn")

## Prisma: não anda; Mirror (devolve magia) um pouco maior que a HurtBox; feixe e pulso.
func _prisma() -> void:
	var r := _base("CavernasPrisma", "res://scripts/enemy/cavernas_prisma.gd",
		"res://scripts/enemy/cavernas_prisma_visuals.gd", Vector2(24, 60), Vector2(26, 66))
	r.set("max_hp", 120)
	r.set("eco_reward", 50)
	r.set("knockback_speed", 0.0)
	var mirror := _area(r, "Mirror", 0, 2, Vector2(46, 86), Vector2(0, -38))
	mirror.monitorable = false
	mirror.set_script(load("res://scripts/enemy/cavernas_mirror.gd"))
	var beam := Node2D.new()
	beam.name = "Beam"
	beam.set_script(load("res://scripts/enemy/cavernas_beam.gd"))
	r.add_child(beam)
	# pulso: faixa na altura do prisma (quem quica por cima não é atingido)
	_area(r, "PulseArea", 32, 4, Vector2(150, 56), Vector2(0, -28))
	_save(r, "cavernas_prisma.tscn")

## Lapidário (mini-chefe): alto e magro; acorda quando o jogador desce para a arena (DetectionArea
## larga e baixa: o degrau da entrada fica de fora). Barra de chefe e música própria.
func _lapidario() -> void:
	var r := _base("CavernasLapidario", "res://scripts/enemy/cavernas_lapidario.gd",
		"res://scripts/enemy/cavernas_lapidario_visuals.gd", Vector2(22, 70), Vector2(28, 80))
	r.set("max_hp", 920)
	r.set("eco_reward", 450)
	r.set("knockback_speed", 0.0)
	r.set("fade_on_death", true)
	_area(r, "DetectionArea", 0, 1, Vector2(1500, 300), Vector2(0, -150))
	_area(r, "AttackHitbox", 32, 4, Vector2(84, 56), Vector2(46, -32))
	var p := Node.new()
	p.name = "Posture"
	p.set_script(POSTURE)
	p.set("max_posture", 130.0)
	p.set("stun_time", 2.0)
	r.add_child(p)
	_boss_ui(r, "Lapidário", &"")
	_save(r, "cavernas_lapidario.tscn")

## Barra de chefe (BossHealthBar) e música (CavernasBossMusic; phase2 vazio = uma faixa só).
func _boss_ui(r: Node, boss_name: String, phase2: StringName) -> void:
	var bar := CanvasLayer.new()
	bar.name = "HealthBar"
	bar.set_script(load("res://scripts/ui/boss_health_bar.gd"))
	bar.set("boss_name", boss_name)
	r.add_child(bar)
	var music := Node.new()
	music.name = "Music"
	music.set_script(load("res://scripts/enemy/cavernas_boss_music.gd"))
	music.set("phase2", phase2)
	r.add_child(music)

## Reflexo do Vagante (solto pelo Cristal Vivo): silhueta do player em cristal; morre fácil.
func _reflexo() -> void:
	var r := _base("CavernasReflexo", "res://scripts/enemy/cavernas_reflexo.gd",
		"res://scripts/enemy/cavernas_reflexo_visuals.gd", Vector2(20, 50), Vector2(24, 56))
	r.set("max_hp", 110)
	r.set("eco_reward", 0)
	r.set("knockback_speed", 0.0)
	_area(r, "AttackHitbox", 32, 4, Vector2(44, 40), Vector2(28, -28))
	_save(r, "cavernas_reflexo.tscn")

## Cristal Vivo (chefe): o corpo é fundo (sem colisão com o player); a HurtBox é o núcleo (o script a
## sobe e desce); o Mirror segue o núcleo; a Mão é filha (posição de descanso à direita, no alto).
func _cristal_vivo() -> void:
	var r := _base("CavernasCristalVivo", "res://scripts/enemy/cavernas_cristal_vivo.gd",
		"res://scripts/enemy/cavernas_cristal_vivo_visuals.gd", Vector2(40, 20), Vector2(64, 64))
	r.set("max_hp", 1800)
	r.set("eco_reward", 900)
	r.set("knockback_speed", 0.0)
	r.set("fade_on_death", true)
	r.set("mercy_reach_y", 120.0)
	(r.get_node("Visual") as Node2D).z_index = -1
	(r.get_node("HurtBox/CollisionShape2D") as CollisionShape2D).position = Vector2.ZERO
	(r.get_node("HurtBox") as Node2D).position = Vector2(0, -120)
	(r.get_node("DeathTimer") as Timer).wait_time = 3.0
	_area(r, "DetectionArea", 0, 1, Vector2(1700, 500), Vector2(0, -250))
	var mirror := _area(r, "Mirror", 0, 2, Vector2(90, 90), Vector2.ZERO)
	mirror.position = Vector2(0, -120)
	mirror.monitorable = false
	mirror.set_script(load("res://scripts/enemy/cavernas_mirror.gd"))
	var beam := Node2D.new()
	beam.name = "Beam"
	beam.set_script(load("res://scripts/enemy/cavernas_beam.gd"))
	beam.set("width", 14.0)
	r.add_child(beam)
	var hand := Node2D.new()
	hand.name = "Mao"
	hand.position = Vector2(150, -240)
	hand.set_script(load("res://scripts/enemy/cavernas_crystal_hand.gd"))
	r.add_child(hand)
	_area(hand, "Hitbox", 32, 4, Vector2(76, 40), Vector2(0, -20))
	var hb := Area2D.new()
	hb.name = "HurtBox"
	hb.collision_layer = 8
	hb.collision_mask = 2
	hb.monitoring = false
	hb.set_script(HURT_BOX)
	var hcs := _rect(Vector2(76, 86), Vector2(0, -43))
	hcs.name = "CollisionShape2D"
	hb.add_child(hcs)
	hand.add_child(hb)
	var p := Node.new()
	p.name = "Posture"
	p.set_script(POSTURE)
	p.set("max_posture", 180.0)
	p.set("stun_time", 3.0)
	r.add_child(p)
	_boss_ui(r, "Cristal Vivo", &"guardiao_2")
	_save(r, "cavernas_cristal_vivo.tscn")
