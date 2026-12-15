shader_type canvas_item;
render_mode blend_add;

// Fogo do Abismo: línguas de chama subindo do fundo de um retângulo (o buraco).
// UV: x atravessa o buraco, y = 0 em cima (pontas das chamas) e 1 embaixo (a base, mais quente).
// Sem imagem: duas camadas de ruído (noise_tex, emendável) sobem com o tempo e são cortadas por um
// degradê vertical. As cores vão do vermelho escuro (pontas) ao laranja e ao amarelo (base).
// blend_add: o fogo soma luz ao que está atrás (fica brilhante no escuro).

uniform sampler2D noise_tex : repeat_enable, filter_linear;
// Quantas "células" de ruído cabem na largura e na altura (largura do buraco / 64 px, por exemplo).
uniform vec2 tiles = vec2(3.0, 1.5);
uniform float speed = 0.45;
// Altura das chamas: 1 = podem chegar ao topo do retângulo.
uniform float reach = 1.0;
uniform float intensity = 1.6;
uniform vec4 color_tip : source_color = vec4(0.55, 0.06, 0.02, 1.0);
uniform vec4 color_mid : source_color = vec4(0.95, 0.32, 0.06, 1.0);
uniform vec4 color_core : source_color = vec4(1.0, 0.72, 0.3, 1.0);
// Some nas bordas esquerda/direita (para não cortar reto nas paredes do buraco).
uniform float edge_fade = 0.06;
// Some perto do topo do retângulo: as pontas das chamas apagam antes de chegar na borda
// (sem isso, a chama mais alta parecia "recortada por um quadrado").
uniform float top_fade = 0.4;

void fragment() {
	vec2 uv = UV;
	float t = TIME * speed;
	vec2 p = vec2(uv.x * tiles.x, uv.y * tiles.y);
	// duas camadas: uma grande e lenta, outra fina e rápida, que entorta a primeira (parece tremular)
	float warp = texture(noise_tex, p * 1.7 + vec2(0.0, t * 1.9)).r;
	float n = texture(noise_tex, p + vec2(warp * 0.35, t)).r;
	// altura da chama neste ponto: base forte embaixo, some em cima
	float h = 1.0 - uv.y;            // 0 na base, 1 no topo
	float shape = n * 1.45 - h / max(reach, 0.01) * 0.9;
	float flame = smoothstep(0.0, 0.45, shape);
	// cor pela "temperatura": mais quente perto da base e no meio das línguas
	float heat = clamp(shape * 1.6, 0.0, 1.0);
	vec3 col = mix(color_tip.rgb, color_mid.rgb, smoothstep(0.0, 0.5, heat));
	col = mix(col, color_core.rgb, smoothstep(0.55, 1.0, heat));
	float side = smoothstep(0.0, edge_fade, uv.x) * smoothstep(0.0, edge_fade, 1.0 - uv.x);
	float top = smoothstep(0.0, top_fade, uv.y);
	COLOR = vec4(col * flame * intensity * side * top, 1.0);
}
