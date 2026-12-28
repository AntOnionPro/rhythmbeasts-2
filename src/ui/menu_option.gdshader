shader_type canvas_item;
// The font is drawn in grays: they stay for the options that are not available yet
// and become a turquoise palette for the ones that are.

uniform bool available = false;
// From blue to green, to tell apart the options of a list.
uniform float tint : hint_range(0.0, 1.0) = 0.0;
// Apart from the others, for the kinds of fight.
uniform bool red = false;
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

// The same steps of light, in green.
vec3 green(float gray) {
	if (gray < 0.10) return vec3(0.00, 0.00, 0.00);
	if (gray < 0.30) return vec3(0.02, 0.24, 0.24);
	if (gray < 0.55) return vec3(0.04, 0.60, 0.42);
	if (gray < 0.65) return vec3(0.10, 0.76, 0.48);
	if (gray < 0.77) return vec3(0.24, 0.88, 0.56);
	if (gray < 0.88) return vec3(0.48, 0.96, 0.66);
	if (gray < 0.96) return vec3(0.72, 1.00, 0.80);
	return vec3(0.95, 1.00, 0.95);
}

// The same steps of light, in red.
vec3 crimson(float gray) {
	if (gray < 0.10) return vec3(0.00, 0.00, 0.00);
	if (gray < 0.30) return vec3(0.36, 0.02, 0.08);
	if (gray < 0.55) return vec3(0.80, 0.07, 0.13);
	if (gray < 0.65) return vec3(0.96, 0.17, 0.18);
	if (gray < 0.77) return vec3(1.00, 0.32, 0.27);
	if (gray < 0.88) return vec3(1.00, 0.52, 0.42);
	if (gray < 0.96) return vec3(1.00, 0.76, 0.66);
	return vec3(1.00, 0.96, 0.93);
}

vec3 colored(float gray) {
	return red ? crimson(gray) : mix(turquoise(gray), green(gray), tint);
}

// To appear and fade away with the transparency of the option.
varying float opacity;

void vertex() {
	opacity = COLOR.a;
}

void fragment() {
	vec4 glyph = texture(TEXTURE, UV);
	COLOR = vec4(available ? colored(glyph.r) : vec3(glyph.r * brightness), glyph.a * opacity);
}
