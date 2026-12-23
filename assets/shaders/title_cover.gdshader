shader_type canvas_item;

// Capa da tela inicial, viva. `map` (build_capas.py): R = profundidade (branco = perto), G = luz que respira,
// B = água (capa 0) ou névoa e céu (capa 1). `wake` 0 -> 1: a cidade do reflexo se acende / a luz enche o cálice.

uniform sampler2D map : filter_linear, repeat_disable;
uniform int cover = 0; // 0 = água, 1 = cálice
uniform vec2 offset = vec2(0.0); // deslize da câmera, em fração da tela
uniform float wake = 1.0;

varying vec4 tint; // a cor do nó: no fragment, COLOR já vem multiplicada pela textura

const float SHORE = 0.514; // linha da água
const vec2 FLAME = vec2(0.8105, 0.862);
const vec2 WATER_CLOAK = vec2(0.852, 0.515);
const vec2 CUP_CLOAK = vec2(0.476, 0.632);
const float ASPECT = 1.7778;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.5 + noise(p * 2.1 + 7.0) * 0.3 + noise(p * 4.3 + 19.0) * 0.2;
}

float spot(vec2 uv, vec2 at, vec2 r) {
	vec2 d = (uv - at) / r;
	return exp(-dot(d, d));
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 uv = vec2(0.5) + (UV - vec2(0.5)) / 1.025; // sobra para o deslize
	uv -= offset * (texture(map, uv).r - 0.35);
	vec3 m = texture(map, uv).rgb;
	vec2 at = uv;
	float t = TIME;

	if (cover == 0) {
		float k = max(uv.y - SHORE, 0.0);
		// a água: ondas longas que crescem para perto, e os anéis que saem da chama
		float wave = sin(uv.y * 210.0 / (1.0 + k * 5.0) - t * 1.3 + noise(uv * vec2(6.0, 14.0) + t * 0.15) * 5.0);
		at.x += m.b * wave * (0.0004 + k * 0.0030);
		vec2 d = (uv - FLAME - vec2(0.0, 0.012)) * vec2(ASPECT, 3.4);
		float r = length(d);
		float ring = sin(r * 95.0 - t * 2.6) * exp(-r * 7.0) * smoothstep(0.0, 0.05, r);
		at.y += m.b * ring * 0.0022;
		// a chama treme, mais no alto
		float fl = spot(uv, FLAME, vec2(0.016, 0.055));
		at.x += fl * sin(t * 6.0 + uv.y * 85.0) * 0.0016 * smoothstep(FLAME.y + 0.02, FLAME.y - 0.05, uv.y);
		// a capa, no vento
		at += spot(uv, WATER_CLOAK, vec2(0.022, 0.05)) * vec2(0.3, 1.0) * sin(t * 1.7 - uv.x * 130.0) * 0.0022;
	} else {
		at += spot(uv, CUP_CLOAK, vec2(0.016, 0.022)) * vec2(0.25, 1.0) * sin(t * 2.3 + uv.x * 210.0) * 0.0026;
		// dentro da taça a luz sobe devagar
		at += m.g * m.b * 0.0045 * (vec2(noise(uv * vec2(14.0, 10.0) + vec2(0.0, t * 0.35)), noise(uv * vec2(11.0, 9.0) + vec2(9.0, t * 0.28))) - 0.5);
	}

	vec3 c = texture(TEXTURE, clamp(at, vec2(0.001), vec2(0.999))).rgb;
	float grey = dot(c, vec3(0.3, 0.59, 0.11));

	if (cover == 0) {
		float flame = spot(uv, FLAME + vec2(0.0, 0.01), vec2(0.10, 0.12));
		// o mundo de baixo acorda da direita (o Colosso) para a esquerda
		float lit = smoothstep(0.0, 0.35, wake * 1.35 - (1.0 - uv.x) + 0.0);
		vec3 asleep = vec3(grey) * vec3(0.42, 0.50, 0.60);
		c = mix(c, asleep, m.b * (1.0 - flame) * (1.0 - lit));
		float gold = 0.92 + 0.10 * sin(t * 0.7 + uv.x * 5.0) + 0.16 * (noise(vec2(uv.x * 26.0, t * 2.2)) - 0.5);
		float teal = 0.92 + 0.30 * (noise(vec2(3.0, t * 4.0)) - 0.3);
		c *= mix(1.0, mix(gold, teal, step(0.5, flame)), clamp(m.g * 1.3 + flame * 0.5, 0.0, 1.0));
		// névoa: rente à água e no céu, em sentidos contrários
		float bank = exp(-pow((uv.y - SHORE + 0.03) / 0.075, 2.0));
		float fog = fbm(vec2(uv.x * 4.0 + t * 0.035, uv.y * 9.0)) * bank * 0.55 + fbm(vec2(uv.x * 2.2 - t * 0.02, uv.y * 3.0 + 5.0)) * smoothstep(SHORE, 0.1, uv.y) * 0.16;
		fog *= 1.0 - smoothstep(0.5, 0.8, m.r);
		c = mix(c, vec3(0.60, 0.67, 0.72), clamp(smoothstep(0.12, 0.62, fog) * 0.42, 0.0, 1.0));
	} else {
		// a luz enche a taça de baixo para cima, com a superfície ondulando
		float level = mix(0.70, -0.08, wake);
		float full = smoothstep(level - 0.02, level + 0.05, uv.y + 0.008 * sin(uv.x * 60.0 + t * 2.0));
		float inside = smoothstep(0.02, 0.25, m.g);
		vec3 empty = vec3(grey) * vec3(0.24, 0.27, 0.33);
		float reach = max(inside, smoothstep(0.42, 0.0, distance(uv * vec2(1.4, 1.0), vec2(0.7, 0.3))) * 0.6);
		c = mix(c, empty, reach * (1.0 - full));
		// a pedra só fica dourada quando a luz chega à altura dela
		float warm = clamp((c.r - c.b) * 7.0, 0.0, 1.0) * (1.0 - inside) * (1.0 - step(0.6, uv.y));
		c = mix(c, vec3(grey) * vec3(0.62, 0.67, 0.76), warm * (1.0 - full));
		float breath = 0.97 + 0.05 * sin(t * 0.8) + 0.12 * (fbm(uv * vec2(9.0, 6.0) + vec2(0.0, t * 0.22)) - 0.5);
		c *= mix(1.0, breath, inside * m.b);
		// o peito do Vagante pulsa
		float heart = spot(uv, vec2(0.5024, 0.6015), vec2(0.007, 0.0125));
		c += vec3(0.05, 0.42, 0.38) * heart * (0.25 + 0.55 * pow(0.5 + 0.5 * sin(t * 1.9), 3.0));
		// névoa do fundo, correndo atrás da ponte e na frente das bordas
		float deep = smoothstep(0.62, 1.0, uv.y);
		float fog = fbm(vec2(uv.x * 3.5 + t * 0.03, uv.y * 5.0 - t * 0.015)) * deep;
		float hole = 1.0 - 0.6 * exp(-pow((uv.x - 0.5) / 0.16, 2.0));
		c = mix(c, vec3(0.23, 0.27, 0.32), smoothstep(0.25, 0.8, fog) * 0.55 * hole);
	}
	COLOR = vec4(c, 1.0) * tint;
}
