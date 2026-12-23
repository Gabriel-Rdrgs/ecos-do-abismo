shader_type canvas_item;
// Vira a cabeça da estátua do colosso (estatua_colosso.png, 260 x 607) sem arte nova: dentro do capuz a pintura gira
// como se estivesse enrolada num cilindro; o contorno não muda e o pescoço vai perdendo o giro até os ombros.
uniform float turn : hint_range(-1.0, 1.0) = 0.0; // -1 = esquerda, 1 = direita
uniform float nod : hint_range(0.0, 1.0) = 0.0;   // baixa o olhar
uniform float center_x = 130.0;                   // eixo da cabeça (px da arte)
uniform float neck_top = 98.0;                    // daqui para baixo o giro vai sumindo...
uniform float neck_bottom = 146.0;                // ...até aqui
uniform float light_side = 0.0;                   // luz de um lado só (-1 = da esquerda, 1 = da direita, 0 = sem)

varying vec4 tint; // modulate + self_modulate do nó

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 p = UV * size;
	float half_w = mix(12.0, 50.0, smoothstep(0.0, 78.0, p.y));
	float keep = 1.0 - smoothstep(neck_top, neck_bottom, p.y);
	float r = (p.x - center_x) / half_w;
	if (abs(r) < 1.0 && keep > 0.0) {
		float a = asin(r) - turn * keep * 0.62;
		// não passa da beira do pano (senão pegaria o vazio de fora do capuz)
		float cloth = 34.0 * smoothstep(0.0, 60.0, p.y) + 12.0 * smoothstep(60.0, 100.0, p.y);
		cloth = max(cloth, abs(p.x - center_x) * (1.0 - keep));
		p.x = center_x + clamp(sin(clamp(a, -1.5708, 1.5708)) * half_w, -cloth, cloth);
		p.y -= nod * keep * 9.0 * (1.0 - r * r) * smoothstep(8.0, 50.0, p.y);
	}
	// o contorno é o da arte parada; onde a pintura girada não alcança, fica a original
	vec4 still = texture(TEXTURE, UV);
	vec4 turned = texture(TEXTURE, p / size);
	vec4 c = vec4(mix(still.rgb, turned.rgb, turned.a), still.a);
	// o lado de onde a cabeça se virou fica na sombra
	float side = clamp(r * -sign(turn), -1.0, 1.0);
	c.rgb *= 1.0 - keep * abs(turn) * 0.28 * smoothstep(-0.2, 1.0, side);
	float toward = 0.5 + (UV.x - 0.5) * light_side; // 1 = lado virado para a luz
	c.rgb *= mix(1.0, 0.15 + 1.75 * smoothstep(0.15, 1.0, toward), abs(light_side));
	COLOR = c * tint;
}
