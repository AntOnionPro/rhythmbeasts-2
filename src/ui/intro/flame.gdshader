shader_type canvas_item;
// Sways the flame of the logo by whole rows of pixels, still at the bottom, and makes it grow.

uniform float beat = 0.0;
uniform float grown : hint_range(0.0, 1.0) = 0.0;

const float SWAY = 2.3;

// To fade away with the logo.
varying float opacity;

void vertex() {
	opacity = COLOR.a;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 pixel = floor(UV * size);
	float height = (size.y - 1.0 - pixel.y) / (size.y - 1.0);
	pixel.x -= round(SWAY * pow(height, 1.5) * sin(TAU * (beat / 4.0 - height * 0.75)));
	bool is_inside = pixel.x >= 0.0 && pixel.x < size.x && height < grown;
	COLOR = is_inside ? texelFetch(TEXTURE, ivec2(pixel), 0) : vec4(0.0);
	COLOR.a *= opacity;
}
