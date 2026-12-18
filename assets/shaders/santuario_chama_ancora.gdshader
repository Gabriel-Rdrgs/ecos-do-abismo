shader_type canvas_item;
render_mode blend_mix, unshaded;

// Chama da Âncora principal do Santuário (SantuarioAnchorFlame). Fogo feito no código, sem sprite:
// ruído (fbm) sobe e entorta uma gota que afina para cima. Base dourada gasta (o altar), corpo teal
// (o eco), miolo quase branco. Mistura normal (não aditiva): o céu do Santuário é claro, e um fogo
// somado a ele sumiria. smoothstep sempre com edge0 < edge1 (invertido é indefinido no OpenGL). A textura do Sprite2D só dá o retângulo e o UV (0..1).

uniform vec4 core_color : source_color = vec4(0.82, 1.0, 0.95, 1.0);
uniform vec4 mid_color : source_color = vec4(0.16, 0.72, 0.7, 1.0);
uniform vec4 edge_color : source_color = vec4(0.78, 0.52, 0.2, 1.0);
uniform float speed = 1.5;
uniform float intensity = 1.0;
uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	float h = 1.0 - UV.y; // 0 embaixo, 1 em cima
	float t = TIME * speed + seed;
	float n = fbm(vec2(UV.x * 3.0, h * 4.0 - t * 1.7));
	float n2 = fbm(vec2(UV.x * 6.0 + 3.1, h * 7.0 - t * 2.6));
	float x = (UV.x - 0.5) + (n - 0.5) * 0.5 * h + (n2 - 0.5) * 0.16 * h;
	float width = mix(0.46, 0.03, pow(h, 0.62)) * (0.92 + 0.16 * n2);
	float body = 1.0 - smoothstep(width * 0.3, width, abs(x));
	float fade_top = 1.0 - smoothstep(0.42, 1.0, h + (n2 - 0.5) * 0.32);
	float fade_bottom = smoothstep(0.0, 0.1, h);
	float flame = body * fade_top * fade_bottom;
	float core = (1.0 - smoothstep(0.0, width * 0.55, abs(x))) * (1.0 - smoothstep(0.15, 0.7, h)) * fade_bottom;
	vec3 col = mix(edge_color.rgb, mid_color.rgb, smoothstep(0.02, 0.35, h + 0.15 * n));
	col = mix(col, core_color.rgb, core);
	float a = clamp(flame * 1.05 + core * 0.55, 0.0, 1.0) * intensity;
	COLOR = vec4(col, a);
}
