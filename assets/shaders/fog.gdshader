shader_type canvas_item;
render_mode unshaded;
// Névoa das Ruínas. A textura do Sprite2D é um ruído "seamless" (NoiseTexture2D) ou uma
// névoa pintada que emenda na horizontal (ex.: assets/vfx/ambiente/nevoa_densa.png):
// duas cópias dele escorrem em velocidades diferentes e se misturam, e a névoa
// fica mais densa na parte de baixo da faixa. O Sprite2D precisa de texture_repeat = Enabled.

uniform vec4 tint : source_color = vec4(0.74, 0.78, 0.80, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.5;
// Quanto a névoa anda por segundo, em "larguras da textura" (0.01 = 1% por segundo).
uniform vec2 drift = vec2(0.01, 0.0);
// Faixa vertical (0 = topo do sprite, 1 = base): transparente acima de fade_top,
// densidade cheia a partir de fade_full.
uniform float fade_top : hint_range(0.0, 1.0) = 0.0;
uniform float fade_full : hint_range(0.0, 1.0) = 0.7;
// Corte do ruído: abaixo de `cut_low` some, acima de `cut_high` fica cheia. Para uma textura
// de névoa pronta (branca com transparência), use 0.05 / 0.9.
uniform float cut_low : hint_range(0.0, 1.0) = 0.35;
uniform float cut_high : hint_range(0.0, 1.0) = 0.75;
// Some de novo embaixo: a partir de `fade_bottom` a névoa vai sumindo até a base (1 = desligado).
uniform float fade_bottom : hint_range(0.0, 1.0) = 1.0;
// Manchas: com `patches` > 0, a névoa só aparece em N manchas na largura da textura, que andam
// com `patch_speed` (larguras por segundo). Use número inteiro, para emendar na repetição.
uniform float patches = 0.0;
uniform float patch_speed = 0.01;

varying vec4 node_color; // modulate do nó e dos pais: a névoa escurece junto com a sala

void vertex() {
	node_color = COLOR;
}

// Serve para ruído (cinza, opaco) e para névoa pintada (branca, com alpha): usa cor × alpha.
float sample_fog(sampler2D tex, vec2 uv) {
	vec4 c = texture(tex, uv);
	return c.r * c.a;
}

void fragment() {
	float a = sample_fog(TEXTURE, UV + TIME * drift);
	// escala inteira em x (2.0): continua emendando sem costura na repetição
	float b = sample_fog(TEXTURE, UV * vec2(2.0, 1.0) - TIME * drift * 1.6 + vec2(0.37, 0.0));
	float n = smoothstep(cut_low, cut_high, a * 0.6 + b * 0.4);
	float band = smoothstep(fade_top, fade_full, UV.y);
	if (fade_bottom < 1.0) {
		band *= 1.0 - smoothstep(fade_bottom, 1.0, UV.y);
	}
	if (patches > 0.0) {
		float wave = 0.5 + 0.5 * sin(6.2831853 * (UV.x * patches + TIME * patch_speed));
		band *= smoothstep(0.35, 0.9, wave);
	}
	COLOR = vec4(tint.rgb, tint.a * density * n * band) * node_color;
}
