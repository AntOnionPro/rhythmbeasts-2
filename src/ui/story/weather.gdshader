shader_type canvas_item;
// Rain or snow that falls only over its land.

uniform sampler2D land : filter_nearest;
/// In pixels of the art.
uniform vec2 fallen = vec2(0.0);
uniform float strength = 1.0;
uniform float dimmed = 0.0;

void fragment() {
	vec4 drop = texture(TEXTURE, fract(UV - fallen * TEXTURE_PIXEL_SIZE));
	float is_seen = step(0.5, drop.a) * step(0.5, texture(land, UV).a);
	COLOR = vec4(drop.rgb * mix(1.0, 0.5, dimmed), is_seen * strength);
}
