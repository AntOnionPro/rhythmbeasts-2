shader_type canvas_item;
// A beast in the storm: only its outline until something lights it.

const vec3 DARK = vec3(13.0, 20.0, 34.0) / 255.0;
const vec3 NIGHT = vec3(0.8, 0.88, 1.02);
const vec3 WET = vec3(112.0, 136.0, 166.0) / 255.0;

uniform float light = 0.0;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	float bright = (color.r + color.g + color.b) / 3.0;
	color.rgb = mix(DARK + bright * 0.055, color.rgb * NIGHT, light);
	// The sky is seen on what faces up.
	if (texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a < 0.5) {
		color.rgb = mix(color.rgb, WET, 0.55);
	}
	COLOR = color;
}
