shader_type canvas_item;

// Terreno das Cavernas de Cristal (skin "cavernas" do RuinTerrainArt; gerado por
// tools/levels/cavernas/processar_terreno.py). O atlas das peças guarda DADOS, não cor:
//   R = distância até o ar (0..1 = 0..max_depth px do jogo), G/B = direção do ar (normal), A = forma.
// Aqui cada pixel ganha a cor das texturas da amostra T0, alinhadas ao MUNDO (atravessam os tiles):
//   chão (ar em cima): a faixa de terra marrom, começando na borda;
//   paredes e teto: a pedra cinza; o resto (e o miolo): a encosta em camadas.
// O que não é o atlas (prancha, viga, escora) passa direto, com a cor da própria textura.

uniform sampler2D tex_floor : source_color, repeat_enable, filter_linear;
uniform sampler2D tex_rock : source_color, repeat_enable, filter_linear;
uniform sampler2D tex_wall : source_color, repeat_enable, filter_linear;
uniform vec2 atlas_px = vec2(1536.0, 1024.0); // tamanho do atlas (para reconhecer quando é ele)
uniform float max_depth = 24.0;   // px do jogo que o R = 1 representa
uniform float px_per_texel = 0.5; // as texturas têm 2 texels por px do jogo
uniform float floor_band = 11.0;  // px de terra na borda de cima antes das camadas
uniform float outline = 1.1;      // px da linha escura na borda
uniform vec3 outline_color : source_color = vec3(0.07, 0.065, 0.07);
uniform float wall_tint = 0.8;
uniform float ceiling_dark = 0.7;
uniform float deep_dark = 0.72;

varying vec2 world;
varying vec4 tint; // modulate do nó (o COLOR do fragment já vem multiplicado pela textura)

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tint = COLOR;
}

vec3 world_tex(sampler2D t, vec2 p) {
	vec2 size = vec2(textureSize(t, 0)) * px_per_texel;
	// cada fileira da repetição anda um pouco para o lado: as cópias não ficam empilhadas
	float row = floor(p.y / size.y);
	p.x += fract(sin(row * 12.9898) * 43758.5453) * size.x;
	return texture(t, p / size).rgb;
}

void fragment() {
	if (distance(vec2(textureSize(TEXTURE, 0)), atlas_px) < 0.5) {
		vec4 d = texture(TEXTURE, UV);
		float depth = d.r * max_depth;
		vec2 n = d.gb * 2.0 - 1.0; // aponta para o ar
		float up = smoothstep(0.35, 0.75, -n.y);
		float down = smoothstep(0.35, 0.75, n.y);
		float side = smoothstep(0.5, 0.85, abs(n.x)) * (1.0 - up);
		vec3 rock = world_tex(tex_rock, world);
		vec3 wall = world_tex(tex_wall, world) * wall_tint;
		vec3 col = mix(rock, wall, max(side, down) * (1.0 - smoothstep(10.0, 18.0, depth)));
		col *= mix(1.0, ceiling_dark, down * (1.0 - smoothstep(6.0, 14.0, depth)));
		col *= mix(1.0, deep_dark, smoothstep(12.0, max_depth, depth)); // o miolo afunda no escuro, como na amostra
		// faixa de terra do chão: amostrada pela distância até a borda (a borda é a linha do chão da amostra)
		vec2 fsize = vec2(textureSize(tex_floor, 0)) * px_per_texel;
		vec3 ground = texture(tex_floor, vec2(world.x / fsize.x, clamp(depth / fsize.y, 0.0, 0.999))).rgb;
		float on_floor = up * (1.0 - smoothstep(floor_band, floor_band + 5.0, depth));
		col = mix(col, ground, on_floor);
		col = mix(outline_color, col, smoothstep(outline * 0.4, outline, depth));
		COLOR = vec4(col, d.a) * tint;
	}
}
