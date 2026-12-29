shader_type canvas_item;
// Turns the art from dark grays into its own colors.

uniform float light : hint_range(0.0, 1.0) = 0.0;
uniform float boost : hint_range(0.0, 1.0) = 0.0;
// The modulate color does not reach here.
uniform float shown : hint_range(0.0, 1.0) = 1.0;
uniform vec3 dark_shadow : source_color = vec3(0.07);
uniform vec3 dark_highlight : source_color = vec3(0.18);

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float luma = dot(art.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 dark = mix(dark_shadow, dark_highlight, clamp((luma - 0.05) / 0.87, 0.0, 1.0));
	COLOR = vec4(mix(dark, art.rgb * (1.0 + boost), light), art.a * shown);
}
