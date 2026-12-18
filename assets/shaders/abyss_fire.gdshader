shader_type canvas_item;
render_mode blend_mix, unshaded;

// Fogo do Abismo: um leito de brasas no fundo do buraco e línguas de chama pintadas subindo dele,
// com fumaça escura acima. Mesmo traço da chama da Âncora do Santuário (formas de gota que se
// entortam pelo ruído, poucas cores, bordas macias), para casar com a arte pintada do jogo.
// UV: x atravessa o buraco, y = 0 em cima (fumaça) e 1 embaixo (a base, mais quente).
// Três camadas de línguas deslocadas meia língua umas das outras: alturas sorteadas por língua que
// respiram com o tempo, então nenhuma fileira fica igual.
// Regra: todo smoothstep com edge0 < edge1 (o contrário é indefinido no GLSL).

uniform sampler2D noise_tex : repeat_enable, filter_linear;
// Tamanho do retângulo em px (a largura das línguas não muda com o buraco).
uniform vec2 size_px = vec2(200.0, 260.0);
// Largura de uma língua de chama (px).
uniform float tongue_px = 78.0;
// Parte de baixo do retângulo onde as chamas vivem (o resto, em cima, é fumaça).
uniform float fire_part = 0.68;
uniform float speed = 0.55;
uniform vec4 color_edge : source_color = vec4(0.42, 0.07, 0.03, 1.0);
uniform vec4 color_mid : source_color = vec4(0.88, 0.3, 0.07, 1.0);
uniform vec4 color_core : source_color = vec4(1.0, 0.7, 0.32, 1.0);
uniform vec4 color_smoke : source_color = vec4(0.07, 0.045, 0.045, 1.0);
uniform float smoke_amount = 0.55;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float noise_at(vec2 p) {
	return texture(noise_tex, p).r;
}

// Uma camada de línguas: devolve vec2(corpo 0..1, calor 0..1).
vec2 tongues(vec2 uv, float layer, float t) {
	float fx = uv.x * size_px.x / tongue_px + layer * 0.5 + layer * 0.17;
	float id = floor(fx) + layer * 31.0;
	float lx = fract(fx) - 0.5;
	float r = hash(id);
	// altura desta língua (fração da parte de fogo), respirando devagar
	float tall = mix(0.5, 1.0, r) * (0.82 + 0.18 * sin(t * (1.6 + r * 1.4) + r * 6.28));
	float base_y = 1.0 - uv.y;                       // 0 embaixo, 1 em cima
	float h = base_y / (fire_part * tall);           // 0 na base da língua, 1 na ponta
	if (h > 1.05) {
		return vec2(0.0);
	}
	vec2 np = vec2(uv.x * size_px.x / 420.0 + layer * 0.37, uv.y * size_px.y / 520.0 + t * 0.5);
	float n = noise_at(np);
	float n2 = noise_at(np * 2.0 + vec2(0.31, t * 0.6));
	// a ponta se entorta mais que a base (como na chama da Âncora)
	float x = lx + (n - 0.5) * 0.7 * h + (n2 - 0.5) * 0.18 * h;
	float width = mix(0.6, 0.06, pow(clamp(h, 0.0, 1.0), 0.85)) * (0.9 + 0.2 * n2);
	float body = 1.0 - smoothstep(width * 0.6, width, abs(x));
	body *= 1.0 - smoothstep(0.78, 1.02, h);
	// calor: alto no eixo da língua, cai para as bordas e para a ponta
	float axis = 1.0 - smoothstep(0.0, width * 0.85, abs(x));
	float heat = body * axis * (1.0 - smoothstep(0.15, 1.0, h));
	// a ponta fica mais transparente (some no ar em vez de terminar recortada)
	body *= 1.0 - 0.45 * smoothstep(0.55, 1.0, h);
	return vec2(body, heat);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * speed;
	vec2 a = tongues(uv, 0.0, t);
	vec2 b = tongues(uv, 1.0, t * 1.13 + 3.0);
	vec2 c = tongues(uv, 2.0, t * 0.87 + 7.0);
	float body = max(a.x, max(b.x * 0.9, c.x * 0.8));
	float heat = max(a.y, max(b.y, c.y));
	// leito de brasas: o fundo inteiro arde, com manchas que mudam devagar
	float bed_n = noise_at(vec2(uv.x * size_px.x / 90.0, t * 0.35));
	float bed = smoothstep(0.84 - bed_n * 0.08, 0.97, uv.y);
	body = max(body, bed);
	heat = max(heat, bed * (0.55 + 0.45 * bed_n));
	vec3 col = mix(color_edge.rgb, color_mid.rgb, smoothstep(0.05, 0.45, heat + body * 0.25));
	col = mix(col, color_core.rgb, smoothstep(0.4, 0.85, heat));
	// fumaça: manchas escuras subindo acima das chamas, mais densas logo sobre elas
	float s1 = noise_at(vec2(uv.x * size_px.x / 220.0, uv.y * size_px.y / 200.0 + t * 0.45));
	float s2 = noise_at(vec2(uv.x * size_px.x / 110.0 + 0.5, uv.y * size_px.y / 90.0 + t * 0.7));
	float smoke = smoothstep(0.45, 0.8, s1 * 0.7 + s2 * 0.4);
	smoke *= smoothstep(0.0, 0.35, uv.y) * (1.0 - smoothstep(0.55, 0.95, uv.y));
	smoke *= smoke_amount;
	// bordas do buraco: some perto das paredes (sem corte reto)
	float side = smoothstep(0.0, 0.05, uv.x) * smoothstep(0.0, 0.05, 1.0 - uv.x);
	float fa = clamp(max(body, heat * 1.3), 0.0, 1.0) * side;
	float sa = smoke * (1.0 - fa) * side;
	vec3 outc = (col * fa + color_smoke.rgb * sa) / max(fa + sa, 0.001);
	COLOR = vec4(outc, fa + sa);
}
