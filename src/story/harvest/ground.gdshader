shader_type spatial;
render_mode unshaded, shadows_disabled;
// The path runs along X. Beyond the drawing, its grass repeats.

uniform sampler2D ground : source_color, filter_nearest, repeat_enable;
uniform vec3 mist : source_color;
varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float away = abs(place.z);
	if (away > 80.0) {
		away = 80.0 + mod(away - 80.0, 170.0);
	}
	vec3 color = texture(ground, vec2(place.x / 256.0, 0.5 + sign(place.z) * away / 512.0)).rgb;
	ALBEDO = mix(color, mist, smoothstep(520.0, 1100.0, length(VERTEX)));
}
