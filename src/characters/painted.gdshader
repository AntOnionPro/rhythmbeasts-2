shader_type canvas_item;
// The same as flash.gdshader for a fighter that is not pixel art. It has too many colors to
// change them one by one, so each one moves with the ones that are closer to it.
#include "res://src/characters/outline.gdshaderinc"

const int MAX_COLORS = 12;

uniform vec4 flash : source_color = vec4(0.0);
uniform bool alternate = false;
uniform vec4 from_colors[MAX_COLORS] : source_color;
uniform vec4 to_colors[MAX_COLORS] : source_color;
uniform int color_count = 0;

void fragment() {
	if (alternate && color_count > 0) {
		vec3 change = vec3(0.0);
		float total = 0.0;
		for (int i = 0; i < color_count; i++) {
			vec3 away = COLOR.rgb - from_colors[i].rgb;
			float weight = 1.0 / pow(dot(away, away) + 0.002, 2.0);
			change += (to_colors[i].rgb - from_colors[i].rgb) * weight;
			total += weight;
		}
		COLOR.rgb = clamp(COLOR.rgb + change / total, 0.0, 1.0);
	}
	COLOR.rgb = mix(COLOR.rgb, flash.rgb, flash.a);
	ADD_OUTLINE(COLOR)
}
