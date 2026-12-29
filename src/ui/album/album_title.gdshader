shader_type canvas_item;
// Gives the gray letters of the menu the colors of a row of the ramps, from dark to light.

uniform sampler2D ramps : source_color, filter_nearest;
instance uniform int row = 0;

void fragment() {
	float light = dot(COLOR.rgb, vec3(0.3, 0.6, 0.1));
	ivec2 size = textureSize(ramps, 0);
	int column = clamp(int(light * float(size.x)), 0, size.x - 1);
	COLOR.rgb = texelFetch(ramps, ivec2(column, row), 0).rgb;
}
