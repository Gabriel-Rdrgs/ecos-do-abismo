shader_type canvas_item;

// Pedra gasta do Santuário: vai como material da arte do terreno (RuinTerrainArt, skin "santuario"),
// posto pelo build_santuario.gd. A pintura dos tiles é limpa e clara demais perto do fundo sombrio;
// aqui ela envelhece, em coordenadas do mundo (nunca repete por tile): tom de off-white velho, manchas
// de encardido grandes, sujeira miúda, escorridos que descem e um líquen cinza-esverdeado fraco.
// A sombra do miolo (terrain_shade) continua por cima, no nó Shade.

uniform vec3 age_tint : source_color = vec3(0.86, 0.87, 0.88);
uniform vec3 grime_color : source_color = vec3(0.66, 0.64, 0.62);
uniform vec3 lichen_color : source_color = vec3(0.62, 0.68, 0.62);
uniform float grime_amount = 0.55;
uniform float lichen_amount = 0.16;
uniform float streak_amount = 0.12;

varying vec2 world;

void vertex() {
	world = VERTEX;
}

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
		p *= 2.1;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	vec3 c = base.rgb * age_tint;
	float big = smoothstep(0.45, 0.78, fbm(world / 110.0));
	float small = fbm(world / 14.0 + 11.0);
	float grime = clamp(big * 0.8 + (small - 0.5) * 0.5, 0.0, 1.0) * grime_amount;
	// escorridos: faixas finas e compridas na vertical
	float streak = smoothstep(0.6, 0.9, noise(vec2(world.x / 7.0, world.y / 160.0))) * streak_amount;
	float lichen = smoothstep(0.6, 0.82, fbm(world / 70.0 + 5.3)) * lichen_amount;
	c = mix(c, c * grime_color, clamp(grime + streak, 0.0, 1.0));
	c = mix(c, lichen_color * dot(c, vec3(0.33)) * 1.6, lichen);
	COLOR = vec4(c, base.a);
}
