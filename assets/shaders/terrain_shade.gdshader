shader_type canvas_item;

// Sombra do cenário das Ruínas (usada pelo RuinTerrainArt).
// Para cada pixel de pedra, mede a distância (em px) até o tile de ar mais perto
// (até 3 tiles de lado e embaixo, 4 em cima: o chão conta menos) e escurece conforme essa distância: a face fica clara e o miolo some.
// A máscara tem 1 texel por tile (vermelho = sólido). Fora dela: em cima é céu; dos lados e embaixo,
// rocha (senão o fundo do mapa ganhava uma face clara e o miolo virava uma listra escura).

uniform sampler2D mask : filter_nearest;
uniform vec2 mask_origin;     // célula (tile) do texel (0, 0)
uniform vec2 mask_size;       // tamanho da máscara em tiles
uniform float tile = 32.0;
uniform float shade_start = 34.0;  // px a partir da face sem sombra nenhuma
uniform float shade_ramp = 40.0;   // px até chegar no escuro máximo
uniform float shade_max = 0.78;
uniform vec3 shade_color : source_color = vec3(0.03, 0.035, 0.045);
// O chão (ar em cima) fica claro por mais tempo: a distância para cima conta menos.
uniform float floor_factor = 0.55;

varying vec2 world;

void vertex() {
	world = VERTEX;
}

bool solid(vec2 cell) {
	vec2 uv = (cell - mask_origin + 0.5) / mask_size;
	if (uv.y < 0.0) {
		return false; // acima da sala: céu
	}
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return true; // além das bordas e abaixo da sala: rocha (sem "face" clara no fundo do mapa)
	}
	return texture(mask, uv).r > 0.5;
}

void fragment() {
	vec2 cell = floor(world / tile);
	if (!solid(cell)) {
		discard;
	}
	float best = 5.0 * tile;
	for (int dy = -4; dy <= 3; dy++) {
		for (int dx = -3; dx <= 3; dx++) {
			vec2 n = cell + vec2(float(dx), float(dy));
			if (solid(n)) {
				continue;
			}
			vec2 lo = n * tile;
			vec2 d = max(max(lo - world, world - (lo + tile)), vec2(0.0));
			if (dy < 0) {
				d.y *= floor_factor;
			}
			best = min(best, length(d));
		}
	}
	float t = smoothstep(shade_start, shade_start + shade_ramp, best);
	COLOR = vec4(shade_color, t * shade_max);
}
