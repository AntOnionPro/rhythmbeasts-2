shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The end of the grove, all around.

uniform sampler2D grove : source_color, filter_nearest, repeat_enable;
uniform float turns = 7.0;
uniform float shift = 0.0;
uniform float height = 440.0;
varying float up;

void vertex() {
	up = VERTEX.y / height + 0.5;
}

void fragment() {
	ALBEDO = texture(grove, vec2(UV.x * turns + shift, 1.0 - clamp(up, 0.002, 0.998))).rgb;
}
