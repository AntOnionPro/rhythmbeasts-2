shader_type canvas_item;
// Moves the pixels of one kind of color, like lava or flowers, and leaves the others still.
#include "res://src/stages/pixels.gdshaderinc"

// What the color needs: more than the limit when multiplied by the weights.
uniform vec3 weights = vec3(1.0, 0.0, -1.0);
uniform float limit = 0.6;
uniform float speed = 1.3;
uniform float glow = 0.0;

bool is_alive(vec3 color) {
	return dot(color, weights) > limit;
}

// Past the sides, the art repeats as in a mirror.
float fold(float x, float width) {
	x = x < 0.0 ? -1.0 - x : x;
	return x < width ? x : 2.0 * width - 1.0 - x;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 corner;
	vec2 part;
	find_corner(UV * size, corner, part);
	vec4 near[4];
	for (int i = 0; i < 4; i++) {
		vec2 pixel = corner - vec2(float(1 - i % 2), float(1 - i / 2));
		pixel = vec2(fold(pixel.x, size.x), clamp(pixel.y, 0.0, size.y - 1.0));
		vec4 color = texelFetch(TEXTURE, ivec2(pixel), 0);
		if (is_alive(color.rgb)) {
			float shift = round(sin(pixel.y * 0.45 + TIME * speed) * 1.3
					+ sin(pixel.y * 0.17 + pixel.x * 0.03 - TIME * speed * 0.6) * 1.3);
			float x = clamp(pixel.x + shift, 0.0, size.x - 1.0);
			vec4 moved = texelFetch(TEXTURE, ivec2(int(x), int(pixel.y)), 0);
			if (is_alive(moved.rgb)) {
				color = moved;
			}
			color.rgb *= 1.0 + glow;
		}
		near[i] = color;
	}
	COLOR = blend_corner(near[0], near[1], near[2], near[3], part);
}
