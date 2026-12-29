shader_type canvas_item;
// Dark paint under the strokes of the sky. Each beat of the heart takes it farther.

const float LIMITS[16] = {
	0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0
};
const vec2 AREA = vec2(640.0, 360.0);
/// The drawings have these pixels more on each side.
const float EDGE = 20.0;
const float REACH = 700.0;
const vec3 DARK = vec3(2.0, 3.0, 10.0) / 255.0;
const vec3 HEART = vec3(1.0, 0.84, 0.51);

uniform sampler2D ground : filter_nearest;
uniform sampler2D reach : filter_nearest;
uniform float front = 0.0;
/// Light of the first star, from 0 to 1.
uniform float heart = 0.0;

void fragment() {
	vec2 pixel = floor(UV * AREA);
	ivec2 cell = ivec2(mod(pixel, 4.0));
	float limit = (LIMITS[cell.y * 4 + cell.x] + 0.5) / 16.0;
	vec2 place = (pixel + EDGE + 0.5) / (AREA + EDGE * 2.0);
	float away = texture(reach, place).r * REACH;
	vec3 color = away < front - 18.0 + limit * 36.0 ? texture(ground, place).rgb : DARK;
	float size = 6.0 + 26.0 * (1.0 - heart);
	float light = clamp(1.0 - distance(pixel, AREA / 2.0) / size, 0.0, 1.0) * heart;
	COLOR = vec4(color + HEART * floor(light * 6.0 + limit) / 6.0, 1.0);
}
