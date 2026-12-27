shader_type canvas_item;
// Paints the grays of the art with the colors of a player. The ink stays the same.

uniform vec4 dark : source_color;
uniform vec4 middle : source_color;
uniform vec4 light : source_color;

void fragment() {
	float tone = COLOR.g;
	if (tone > 0.8) {
		COLOR.rgb = light.rgb;
	} else if (tone > 0.45) {
		COLOR.rgb = middle.rgb;
	} else if (tone > 0.2) {
		COLOR.rgb = dark.rgb;
	}
}
