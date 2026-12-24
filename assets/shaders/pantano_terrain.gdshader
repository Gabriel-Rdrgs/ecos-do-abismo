shader_type canvas_item;

// Terreno do Pântano da Podridão (skin "pantano" do RuinTerrainArt; gerado por tools/levels/pantano/processar_arte.py).
// Como o das Cavernas: o atlas das peças guarda DADOS, não cor:
//   R = distância até o ar (0..1 = 0..max_depth px do jogo), G/B = direção do ar (normal), A = forma.
// Cada pixel ganha a cor de uma faixa medida a partir da borda mais perto, alinhada ao MUNDO no outro sentido:
//   chão (ar em cima): musgo e turfa; teto (ar embaixo): turfa; paredes (ar do lado): o barranco com raízes;
//   longe de toda borda: o miolo escuro. O capim e as raízes que passam da borda são do PantanoFringe.
// O que não é o atlas (o tronco, a estante) passa direto, com a cor da própria textura.

uniform sampler2D tex_floor : source_color, repeat_enable, filter_linear;
uniform sampler2D tex_ceil : source_color, repeat_enable, filter_linear;
uniform sampler2D tex_wall : source_color, repeat_enable, filter_linear;
uniform sampler2D tex_core : source_color, repeat_enable, filter_linear;
uniform vec2 atlas_px = vec2(1536.0, 1024.0); // tamanho do atlas (para reconhecer quando é ele)
uniform float max_depth = 32.0;   // px do jogo que o R = 1 representa
uniform float px_per_texel = 0.5; // as texturas têm 2 texels por px do jogo
uniform float outline = 1.2;      // px da linha escura na borda
uniform vec3 outline_color : source_color = vec3(0.06, 0.05, 0.035);
uniform float core_tint = 0.9;
// Cada peça só "vê" o ar dentro dela: numa peça de borda a profundidade vai até 16 px e a peça de dentro já
// marca o máximo. Por isso as faixas somem no miolo antes dos 16 px (senão sobra uma linha na emenda das peças).
uniform float band_fade_start = 8.0;
uniform float band_fade_end = 15.5;

varying vec2 world;
varying vec4 tint; // modulate do nó

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tint = COLOR;
}

// Faixa medida a partir da borda: `along` corre pela borda (mundo), `depth` entra no terreno.
// Passou do fim da faixa: devolve alpha 0 (quem chama mistura com o miolo).
vec4 band(sampler2D t, float along, float depth, bool vertical) {
	vec2 size = vec2(textureSize(t, 0)) * px_per_texel;
	float len = vertical ? size.x : size.y;
	float run = vertical ? size.y : size.x;
	if (depth >= len) {
		return vec4(0.0);
	}
	vec2 uv = vertical ? vec2(depth / size.x, along / size.y) : vec2(along / size.x, depth / size.y);
	float fade = 1.0 - smoothstep(band_fade_start, min(band_fade_end, len), depth);
	return vec4(texture(t, uv).rgb, fade);
}

vec3 world_tex(sampler2D t, vec2 p) {
	vec2 size = vec2(textureSize(t, 0)) * px_per_texel;
	float row = floor(p.y / size.y);
	p.x += fract(sin(row * 12.9898) * 43758.5453) * size.x; // cada fileira anda um pouco: as cópias não se empilham
	return texture(t, p / size).rgb;
}

void fragment() {
	if (distance(vec2(textureSize(TEXTURE, 0)), atlas_px) < 0.5) {
		vec4 d = texture(TEXTURE, UV);
		float depth = d.r * max_depth;
		vec2 n = d.gb * 2.0 - 1.0; // aponta para o ar
		bool open = length(n) > 0.3;
		float up = open ? smoothstep(0.3, 0.7, -n.y) : 0.0;
		float down = open ? smoothstep(0.3, 0.7, n.y) : 0.0;
		float side = open ? smoothstep(0.35, 0.8, abs(n.x)) * (1.0 - up) * (1.0 - down) : 0.0;
		vec3 col = world_tex(tex_core, world) * core_tint;
		vec4 f = band(tex_floor, world.x, depth, false);
		vec4 c = band(tex_ceil, world.x, depth, false);
		vec4 w = band(tex_wall, world.y, depth, true);
		// o chão manda (é o que o jogador mais vê); depois as paredes e o teto
		col = mix(col, c.rgb, c.a * down);
		col = mix(col, w.rgb, w.a * side);
		col = mix(col, f.rgb, f.a * up);
		col = mix(outline_color, col, smoothstep(outline * 0.4, outline, depth));
		COLOR = vec4(col, d.a) * tint;
	}
}
