extends StaticBody2D
class_name CavernasDarkness

## Escuro total das Cavernas (trava da Lamparina). Sem a Lamparina é uma parede de névoa abissal
## viva e impenetrável: o Vagante não entra (sólido, Layer 16, como o cenário) e vê um aviso discreto
## na borda. Com a habilidade "lamparina" a parede some e fica só uma penumbra leve.
## O retângulo (`size`, px) começa em `position` (canto de cima à esquerda).

const LAMP: StringName = &"lamparina"

const MIST_SHADER := """
shader_type canvas_item;

uniform float darkness_alpha : hint_range(0.0, 1.0) = 0.96;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * noise(p);
		p *= 2.05;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * 0.35;
	float n1 = fbm(vec2(uv.x * 4.5 - t * 0.45, uv.y * 3.8 + t * 0.2));
	float n2 = fbm(vec2(uv.x * 9.0 + t * 0.3, uv.y * 7.5 - t * 0.35));
	float wisp = n1 * 0.65 + n2 * 0.35;

	// Entrada orgânica na esquerda: línguas de névoa escura avançam/recuam sem linha reta dura
	float edge_x = smoothstep(0.02, 0.28 + (wisp - 0.5) * 0.16, uv.x);
	// Suaviza levemente topo e base para encaixar no teto e na passarela sem corte seco
	float edge_top = smoothstep(0.0, 0.10 + wisp * 0.06, uv.y);
	float edge_bot = smoothstep(0.0, 0.08 + wisp * 0.05, 1.0 - uv.y);
	float mask = edge_x * edge_top * edge_bot;

	// Cor azul-abissal muito escura com nuance de névoa fria na borda
	vec3 deep_col = vec3(0.015, 0.022, 0.035);
	vec3 mist_rim = vec3(0.06, 0.11, 0.14);
	float rim_band = smoothstep(0.02, 0.18, uv.x) * (1.0 - smoothstep(0.18, 0.42, uv.x));
	vec3 col = mix(deep_col, mist_rim, rim_band * wisp * 0.75);

	COLOR = vec4(col, clamp(mask * darkness_alpha * (0.86 + 0.24 * wisp), 0.0, darkness_alpha));
}
"""

@export var size: Vector2 = Vector2(64, 64)

var _open := false
var _mist_rect: ColorRect = null
var _mat: ShaderMaterial = null
var _prompt: WorldPrompt = null

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	z_index = 4
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = size / 2.0
	add_child(shape)

	_build_visual()
	_build_hint_area()

	var player := GameManager.current_player()
	if player != null and player.abilities.has(LAMP):
		open()

func _build_visual() -> void:
	var pad_left := 88.0
	var pad_top := 136.0
	var pad_bot := 24.0
	_mist_rect = ColorRect.new()
	_mist_rect.name = "Mist"
	_mist_rect.position = Vector2(-pad_left, -pad_top)
	_mist_rect.size = Vector2(size.x + pad_left + 32.0, size.y + pad_top + pad_bot)
	_mist_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = MIST_SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("darkness_alpha", 0.96)
	_mist_rect.material = _mat
	add_child(_mist_rect)

func _build_hint_area() -> void:
	var area := Area2D.new()
	area.name = "HintArea"
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	area.monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(64.0, size.y)
	cs.shape = r
	cs.position = Vector2(-24.0, size.y * 0.5)
	area.add_child(cs)
	area.body_entered.connect(_on_hint_entered)
	area.body_exited.connect(_on_hint_exited)
	add_child(area)

	_prompt = (preload("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(-36.0, size.y - 64.0)
	add_child(_prompt)

func _on_hint_entered(body: Node2D) -> void:
	if _open or not (body is Player):
		return
	if _prompt != null:
		_prompt.show_text("Escuro impenetrável — falta luz", false)

func _on_hint_exited(body: Node2D) -> void:
	if body is Player and _prompt != null:
		_prompt.hide()

## A Lamparina chegou: a névoa abre (a parede some).
func open() -> void:
	_open = true
	for c in get_children():
		if c is CollisionShape2D:
			(c as CollisionShape2D).set_deferred("disabled", true)
	if _mat != null:
		_mat.set_shader_parameter("darkness_alpha", 0.28)
	if _prompt != null:
		_prompt.hide()
