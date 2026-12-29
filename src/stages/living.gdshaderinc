// Pixel art of a stage: the pixels of one kind of color, like lava or flowers, move, and the
// others are still. Past its sides it repeats.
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

// Under the art, the last rows of the ground repeat, up and down.
const float GROUND_ROWS = 15.0;
// Rows in which the ground gets as dark as it can.
const float DARK_ROWS = 90.0;

float fold_ground(float y, float height) {
	if (y < height) {
		return max(y, 0.0);
	}
	float row = mod(y - height, GROUND_ROWS * 2.0);
	return height - 1.0 - (row < GROUND_ROWS ? row : GROUND_ROWS * 2.0 - 1.0 - row);
}

// Returns the pixel of the art in one of the four places around a corner.
ivec2 get_near_pixel(vec2 corner, int i, vec2 size) {
	vec2 pixel = corner - vec2(float(1 - i % 2), float(1 - i / 2));
	return ivec2(vec2(fold(pixel.x, size.x), fold_ground(pixel.y, size.y)));
}

// Returns the one that is seen there if it is alive.
ivec2 get_moved_pixel(ivec2 pixel, vec2 size, float time) {
	vec2 at = vec2(pixel);
	float shift = round(sin(at.y * 0.45 + time * speed) * 1.3
			+ sin(at.y * 0.17 + at.x * 0.03 - time * speed * 0.6) * 1.3);
	return ivec2(int(clamp(at.x + shift, 0.0, size.x - 1.0)), pixel.y);
}

// Gives the color of the art in a place, in pixels, that can be out of it. A macro, because
// the functions cannot receive TEXTURE.
#define DRAW_LIVING(result, place, size) \
	{ \
		vec2 corner; \
		vec2 part; \
		find_corner(place, corner, part); \
		vec4 near[4]; \
		for (int i = 0; i < 4; i++) { \
			ivec2 pixel = get_near_pixel(corner, i, size); \
			near[i] = texelFetch(TEXTURE, pixel, 0); \
			if (is_alive(near[i].rgb)) { \
				vec4 moved = texelFetch(TEXTURE, get_moved_pixel(pixel, size, TIME), 0); \
				near[i] = is_alive(moved.rgb) ? moved : near[i]; \
				near[i].rgb *= 1.0 + glow; \
			} \
		} \
		result = blend_corner(near[0], near[1], near[2], near[3], part); \
	}

// The ground gets darker the deeper it is.
float get_depth_shade(float y, float height) {
	return 1.0 - 0.6 * clamp((y - height) / DARK_ROWS, 0.0, 1.0);
}
