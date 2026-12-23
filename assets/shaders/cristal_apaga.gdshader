shader_type canvas_item;
// Cristal que se apaga (CristalFarewell): a luz sai e sobra o vidro cinza. `edge`: só o que está mais longe
// do que isto de `center` se apagou (o corpo do Cristal Vivo se apaga das pontas para o meio).
uniform float lit : hint_range(0.0, 1.0) = 1.0;
uniform float edge = 100000.0;
uniform vec2 center = vec2(0.0);
uniform float flash = 0.0; // o último brilho antes de apagar
uniform float gain = 1.0; // compensa o escuro que está por cima, enquanto aceso
uniform float off_level = 0.4; // quanto se vê do cristal apagado

varying vec4 tint;
varying vec2 at;

void vertex() {
	tint = COLOR;
	at = VERTEX;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * tint;
	float alive = lit * (1.0 - smoothstep(edge - 70.0, edge, distance(at, center)));
	float rim = alive * (1.0 - alive) * 4.0 * step(edge, 50000.0);
	float gray = dot(tex.rgb, vec3(0.3, 0.55, 0.15));
	vec3 dead = gray * vec3(0.66, 0.76, 0.84) * off_level;
	vec3 live = tex.rgb * gain * (1.0 + flash) + vec3(0.25, 0.5, 0.48) * flash * gray;
	COLOR = vec4(mix(dead, live, alive) + vec3(0.25, 0.6, 0.55) * rim * gray, tex.a);
}
