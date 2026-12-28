shader_type canvas_item;
// Gives a single color to the lines of speed, that are almost black, to see them in the dark.

uniform vec3 line_color : source_color = vec3(1.0, 0.95, 0.82);

void fragment() {
	COLOR = vec4(line_color, texture(TEXTURE, UV).a * COLOR.a);
}
