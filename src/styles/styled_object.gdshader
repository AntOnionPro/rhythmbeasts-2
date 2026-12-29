shader_type canvas_item;
// A thing of a stage, or a whole picture, in every style. All of them have the same frames.
#include "res://src/styles/styles.gdshaderinc"

// Where it is inside the picture, and pixels of the art per unit of its size.
uniform vec2 origin = vec2(0.0);
uniform vec2 pixels_per_unit = vec2(1.0);

varying vec2 place;
varying vec4 tint;

void vertex() {
	place = origin + VERTEX * pixels_per_unit;
	tint = COLOR;
}

void fragment() {
	vec4 pixel = multiply_alpha(texture(TEXTURE, UV));
	vec4 water = multiply_alpha(texture(watercolor, UV));
	vec4 paper = multiply_alpha(texture(flat_art, UV));
	vec4 jelly = multiply_alpha(texture(jelly_art, UV));
	vec4 color = paint_styles(pixel, water, paper, jelly, place);
	COLOR = vec4(color.rgb / max(color.a, 0.001), color.a) * tint;
}
