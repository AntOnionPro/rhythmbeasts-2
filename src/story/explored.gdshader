shader_type canvas_item;
// A map where what has not been seen is almost black.

const float LIMITS[16] = {
	0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0
};

uniform sampler2D explored : filter_linear, hint_default_black;
/// Everything is unknown, whatever was explored.
uniform bool is_locked = false;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	ivec2 cell = ivec2(mod(floor(UV / TEXTURE_PIXEL_SIZE), 4.0));
	float limit = (LIMITS[cell.y * 4 + cell.x] + 0.5) / 16.0;
	float seen = is_locked ? 0.0 : texture(explored, UV).r;
	float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
	vec3 dark = vec3(0.045, 0.045, 0.06) + gray * vec3(0.13, 0.13, 0.15);
	COLOR = vec4(mix(dark, color.rgb, step(limit * 0.6 + 0.2, seen)), color.a);
}
