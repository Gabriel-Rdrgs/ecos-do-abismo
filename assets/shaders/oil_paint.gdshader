shader_type canvas_item;

// Filtro de pintura a óleo (Kuwahara 4 quadrantes + trama sutil de tela/impasto)
// aplicado sobre todo o palco das cutscenes e visões no CutscenePlayer (abaixo das legendas).

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float brush_radius : hint_range(1.0, 4.0) = 2.0;
uniform float oil_blend : hint_range(0.0, 1.0) = 0.82;
uniform float canvas_strength : hint_range(0.0, 0.15) = 0.045;
uniform float impasto_strength : hint_range(0.0, 0.25) = 0.09;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * brush_radius;
	vec3 orig = texture(screen_texture, SCREEN_UV).rgb;

	// Kuwahara 4 quadrantes (3x3 por quadrante): cria manchas de pincel a óleo preservando contornos.
	vec3 m0 = vec3(0.0); vec3 s0 = vec3(0.0);
	vec3 m1 = vec3(0.0); vec3 s1 = vec3(0.0);
	vec3 m2 = vec3(0.0); vec3 s2 = vec3(0.0);
	vec3 m3 = vec3(0.0); vec3 s3 = vec3(0.0);

	for (int y = -2; y <= 0; y++) {
		for (int x = -2; x <= 0; x++) {
			vec3 c = texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
			m0 += c; s0 += c * c;
		}
	}
	for (int y = -2; y <= 0; y++) {
		for (int x = 0; x <= 2; x++) {
			vec3 c = texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
			m1 += c; s1 += c * c;
		}
	}
	for (int y = 0; y <= 2; y++) {
		for (int x = -2; x <= 0; x++) {
			vec3 c = texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
			m2 += c; s2 += c * c;
		}
	}
	for (int y = 0; y <= 2; y++) {
		for (int x = 0; x <= 2; x++) {
			vec3 c = texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
			m3 += c; s3 += c * c;
		}
	}

	const float n = 9.0;
	m0 /= n; s0 = abs(s0 / n - m0 * m0);
	m1 /= n; s1 = abs(s1 / n - m1 * m1);
	m2 /= n; s2 = abs(s2 / n - m2 * m2);
	m3 /= n; s3 = abs(s3 / n - m3 * m3);

	float v0 = s0.r + s0.g + s0.b;
	float v1 = s1.r + s1.g + s1.b;
	float v2 = s2.r + s2.g + s2.b;
	float v3 = s3.r + s3.g + s3.b;

	vec3 paint = m0;
	float min_v = v0;
	if (v1 < min_v) { min_v = v1; paint = m1; }
	if (v2 < min_v) { min_v = v2; paint = m2; }
	if (v3 < min_v) { paint = m3; }

	vec3 col = mix(orig, paint, oil_blend);

	// Relevo sutil de tinta espessa (impasto) pelas diferenças de luminância entre quadrantes.
	float l_tl = dot(m0, vec3(0.299, 0.587, 0.114));
	float l_br = dot(m3, vec3(0.299, 0.587, 0.114));
	float ridge = clamp((l_tl - l_br) * 2.2, -0.35, 0.35);
	col += vec3(ridge * impasto_strength);

	// Trama delicada de tela de linho.
	vec2 pos = SCREEN_UV / SCREEN_PIXEL_SIZE;
	float weave = sin(pos.x * 1.45) * sin(pos.y * 1.45);
	float stroke = sin((pos.x * 0.35 + pos.y * 0.22) + weave * 0.6);
	col *= 1.0 + (weave * 0.5 + stroke * 0.5) * canvas_strength;

	// Leve profundidade pictórica (saturação orgânica sem estourar).
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, 1.08);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
