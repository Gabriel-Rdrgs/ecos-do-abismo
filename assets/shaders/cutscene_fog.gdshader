shader_type canvas_item;

// Névoa de cutscene: duas camadas de ruído passando em velocidades diferentes, mais densa embaixo.

uniform vec4 fog_color : source_color = vec4(0.6, 0.65, 0.7, 0.3);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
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

void fragment() {
	float a = fbm(UV * vec2(3.0, 4.0) + vec2(TIME * 0.05, 0.0));
	float b = fbm(UV * vec2(5.0, 7.0) + vec2(TIME * -0.03, TIME * 0.015) + 31.0);
	float density = smoothstep(0.38, 0.85, a * 0.6 + b * 0.4 + 0.12) * smoothstep(0.15, 0.95, UV.y);
	COLOR = vec4(fog_color.rgb, density * fog_color.a) * COLOR;
}
