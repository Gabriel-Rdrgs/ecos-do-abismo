shader_type canvas_item;
// O escuro do despertar (scripts/world/awakening.gd): preto na tela toda, menos onde chega a luz da brasa.
// A luz cai aos poucos, sem borda; `ambient` é a claridade do lugar inteiro, que volta por último.
uniform vec2 center = vec2(576.0, 324.0); // na tela, em px
uniform vec2 size = vec2(1152.0, 648.0);
uniform float reach = 1.0; // alcance da luz, em px
uniform float ambient : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float d = length((UV * size - center) * vec2(0.85, 1.0));
	float light = exp(-pow(d / max(reach, 1.0), 1.5));
	COLOR = vec4(0.0, 0.0, 0.0, (1.0 - light) * (1.0 - ambient));
}
