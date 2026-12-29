shader_type canvas_item;
// A land of the map. It can be darker, gray while it is locked, and have a white edge.

const float LIMITS[16] = {
	0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0
};

/// How much of it can be seen. It appears by dots.
instance uniform float shown = 1.0;
instance uniform float locked = 0.0;
instance uniform float outlined = 0.0;
instance uniform float dimmed = 0.0;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	ivec2 cell = ivec2(mod(floor(UV / TEXTURE_PIXEL_SIZE), 4.0));
	if (shown <= (LIMITS[cell.y * 4 + cell.x] + 0.5) / 16.0) {
		discard;
	}
	if (color.a < 0.5) {
		float near = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a;
		near = max(near, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a);
		near = max(near, texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a);
		near = max(near, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a);
		if (outlined * near < 0.5) {
			discard;
		}
		COLOR = vec4(1.0);
	} else {
		float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
		vec3 dark = mix(color.rgb, vec3(gray), 0.52) * vec3(0.6, 0.62, 0.7);
		dark += vec3(0.024, 0.031, 0.078);
		color.rgb = mix(color.rgb, dark, locked);
		COLOR = vec4(color.rgb * mix(vec3(1.0), vec3(0.5, 0.5, 0.575), dimmed), 1.0);
	}
}
