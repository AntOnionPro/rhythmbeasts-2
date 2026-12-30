shader_type canvas_item;

#include "res://src/launch/black_hole/space.gdshaderinc"

void fragment() {
	COLOR = vec4(get_sky(floor(UV * ART) + 0.5), 1.0);
}
