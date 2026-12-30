shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A cane of the grove: it always faces the camera without leaning, and the mist hides it far away.

uniform sampler2D canes : source_color, filter_nearest, repeat_disable;
uniform vec3 mist : source_color;
uniform vec3 shade : source_color;
uniform float mist_start = 420.0;
uniform float mist_end = 1050.0;
varying vec4 look;

void vertex() {
	look = INSTANCE_CUSTOM;
	vec3 side = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 front = cross(side, vec3(0.0, 1.0, 0.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side, 0.0), vec4(0.0, 1.0, 0.0, 0.0),
			vec4(front, 0.0), MODEL_MATRIX[3]);
	UV.x = (look.x + UV.x) / 4.0;
}

void fragment() {
	vec4 color = texture(canes, UV);
	if (color.a < 0.5) {
		discard;
	}
	float far = smoothstep(mist_start, mist_end, length(VERTEX));
	ALBEDO = mix(color.rgb * mix(shade, vec3(1.0), look.y), mist, far * 0.85);
}
