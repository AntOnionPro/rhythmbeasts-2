shader_type canvas_item;
// Shows only the part of the fall that has lava, from the top (0) to the floor (1).
#include "res://src/stages/pixels.gdshaderinc"

uniform float from = 0.0;
uniform float to = 1.0;

void fragment() {
	if (UV.y < from || UV.y > to) {
		discard;
	}
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 corner;
	vec2 part;
	find_corner(UV * size, corner, part);
	ivec2 last = ivec2(size) - 1;
	ivec2 a = clamp(ivec2(corner) - 1, ivec2(0), last);
	ivec2 b = clamp(ivec2(corner), ivec2(0), last);
	COLOR = blend_corner(texelFetch(TEXTURE, a, 0), texelFetch(TEXTURE, ivec2(b.x, a.y), 0),
			texelFetch(TEXTURE, ivec2(a.x, b.y), 0), texelFetch(TEXTURE, b, 0), part);
}
