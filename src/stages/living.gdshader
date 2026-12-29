shader_type canvas_item;
// Moves the pixels of one kind of color, like lava or flowers, and leaves the others still.
#include "res://src/stages/living.gdshaderinc"

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	DRAW_LIVING(COLOR, UV * size, size)
	COLOR.rgb *= get_depth_shade(floor(UV.y * size.y + 0.5), size.y);
}
