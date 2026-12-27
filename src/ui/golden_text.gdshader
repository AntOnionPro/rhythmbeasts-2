shader_type canvas_item;
// Turns the grays of the font into bright gold, with a white light at the top.

vec3 gold(float gray) {
	if (gray < 0.10) return vec3(0.05, 0.03, 0.09);
	if (gray < 0.30) return vec3(0.56, 0.27, 0.12);
	if (gray < 0.55) return vec3(0.96, 0.62, 0.16);
	if (gray < 0.65) return vec3(1.00, 0.75, 0.25);
	if (gray < 0.77) return vec3(1.00, 0.85, 0.38);
	if (gray < 0.88) return vec3(1.00, 0.93, 0.58);
	if (gray < 0.96) return vec3(1.00, 0.98, 0.80);
	return vec3(1.00, 1.00, 0.97);
}

void fragment() {
	vec4 glyph = texture(TEXTURE, UV);
	COLOR = vec4(gold(glyph.r), glyph.a);
}
