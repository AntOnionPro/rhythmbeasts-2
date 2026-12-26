shader_type canvas_item;
// The font is drawn in grays: they stay for the options that are not available yet
// and become a turquoise palette for the ones that are.

uniform bool available = false;
uniform float brightness : hint_range(0.0, 1.0) = 1.0;

vec3 turquoise(float gray) {
	if (gray < 0.10) return vec3(0.00, 0.00, 0.00);
	if (gray < 0.30) return vec3(0.03, 0.16, 0.42);
	if (gray < 0.55) return vec3(0.07, 0.42, 0.95);
	if (gray < 0.65) return vec3(0.10, 0.60, 1.00);
	if (gray < 0.77) return vec3(0.15, 0.78, 0.98);
	if (gray < 0.88) return vec3(0.35, 0.93, 0.93);
	if (gray < 0.96) return vec3(0.60, 1.00, 0.90);
	return vec3(0.94, 1.00, 0.97);
}

void fragment() {
	vec4 glyph = texture(TEXTURE, UV);
	COLOR = vec4(available ? turquoise(glyph.r) : vec3(glyph.r * brightness), glyph.a);
}
