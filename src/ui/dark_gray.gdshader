shader_type canvas_item;
// Turns everything behind into the dark grays that the main menu has before its lights.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dark_shadow : source_color = vec3(0.05);
uniform vec3 dark_highlight : source_color = vec3(0.22);

void fragment() {
	vec3 color = texture(screen, SCREEN_UV).rgb;
	float luma = dot(color, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(color, mix(dark_shadow, dark_highlight, luma), amount), 1.0);
}
