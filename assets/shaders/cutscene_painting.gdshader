shader_type canvas_item;

// Pintura de cutscene com profundidade: o mapa (branco = perto) decide quanto cada parte se mexe com a
// câmera. `offset` = deslize da câmera (fração da tela); `dolly` = a câmera entrando na cena.

uniform sampler2D depth_map : filter_linear, repeat_disable;
uniform vec2 offset = vec2(0.0);
uniform float dolly = 0.0;

varying vec4 tint; // a cor do nó (modulate)

void vertex() {
	tint = COLOR;
}

void fragment() {
	float d = texture(depth_map, UV).r;
	vec2 uv = vec2(0.5) + (UV - vec2(0.5)) / (1.0 + dolly * d);
	uv -= offset * (d - 0.5);
	// tremular quase invisível (ar, névoa, luz): só ao longe, para as figuras não ondularem
	float far = 1.0 - d;
	uv += far * 0.0007 * vec2(sin(UV.y * 23.0 + TIME * 0.9), cos(UV.x * 19.0 + TIME * 0.7));
	COLOR = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999))) * tint;
}
