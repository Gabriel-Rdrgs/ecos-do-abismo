shader_type canvas_item;
// O Guardião virando pedra: `level` 0 = armadura, 1 = estátua. A pedra sobe dos pés ao elmo com uma beirada de eco.

uniform float level : hint_range(0.0, 1.0) = 0.0;
/// Onde ficam os pés e o alto da figura na textura (UV.y).
uniform float feet = 0.885;
uniform float top = 0.13;
uniform vec3 stone : source_color = vec3(0.46, 0.50, 0.52);
uniform vec4 edge : source_color = vec4(0.45, 1.0, 0.95, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.7, 289.3))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	float h = (feet - UV.y) / (feet - top) + (noise(px * 0.11) - 0.5) * 0.12;
	float front = level * 1.2 - 0.08;
	float turned = smoothstep(0.0, 0.03, front - h);
	float lum = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	// o eco (teal) que corria nas rachaduras vira rachadura escura
	float echo_glow = clamp((min(c.g, c.b) - c.r) * 3.0, 0.0, 1.0);
	float grain = noise(px * 0.55) * 0.16 + noise(px * 0.09) * 0.22;
	vec3 rock = stone * (0.10 + lum * 1.75 + grain - 0.16) * (1.0 - 0.55 * echo_glow);
	float line = smoothstep(0.05, 0.0, abs(front - h)) * step(0.001, level) * step(level, 0.999);
	COLOR.rgb = mix(c.rgb, rock, turned) + edge.rgb * line * 0.55;
	COLOR.a = c.a;
}
