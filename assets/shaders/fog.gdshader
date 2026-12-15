shader_type canvas_item;
// Névoa das Ruínas. A textura do Sprite2D é um ruído "seamless" (NoiseTexture2D):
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

void fragment() {
	float a = texture(TEXTURE, UV + TIME * drift).r;
	// escala inteira em x (2.0): continua emendando sem costura na repetição
	float b = texture(TEXTURE, UV * vec2(2.0, 1.0) - TIME * drift * 1.6 + vec2(0.37, 0.0)).r;
	float n = smoothstep(0.35, 0.75, a * 0.6 + b * 0.4);
	float band = smoothstep(fade_top, fade_full, UV.y);
	COLOR = vec4(tint.rgb, tint.a * density * n * band);
}
