shader_type canvas_item;
// Folds the flat map of the Earth into a ball that turns, with its light and its air.

const float LIMITS[16] = {
	0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0
};
const float TILT = 0.36;

uniform sampler2D ground : source_color, filter_nearest;
uniform sampler2D clouds : source_color, filter_nearest;
uniform vec2 area = vec2(640.0, 360.0);
uniform vec2 center = vec2(320.0, 180.0);
uniform float radius = 100.0;
uniform float turn = 0.0;

vec4 look(sampler2D map, float latitude, float longitude) {
	ivec2 size = textureSize(map, 0);
	float along = fract((longitude + TAU) / TAU);
	ivec2 cell = ivec2(vec2(along, latitude / PI + 0.5) * vec2(size));
	return texelFetch(map, clamp(cell, ivec2(0), size - 1), 0);
}

void fragment() {
	vec2 pixel = floor(UV * area);
	ivec2 cell = ivec2(mod(pixel, 4.0));
	float limit = (LIMITS[cell.y * 4 + cell.x] + 0.5) / 16.0;
	vec2 p = (pixel - center + 0.5) / radius;
	float q = dot(p, p);
	float side = p.x * 0.7 + p.y * 0.5;
	if (q >= 1.0) {
		float air = (1.0 - (sqrt(q) - 1.0) / 0.14) * (0.62 - 0.5 * side);
		air -= limit * 0.14;
		if (q >= 1.0 + 0.34 * min(1.0, 60.0 / radius + 0.35) || air <= 0.12) {
			discard;
		}
		COLOR = vec4(24.0, 60.0, 128.0, 255.0) / 255.0;
		if (air > 0.6) {
			COLOR = vec4(130.0, 200.0, 248.0, 255.0) / 255.0;
		} else if (air > 0.34) {
			COLOR = vec4(52.0, 120.0, 200.0, 255.0) / 255.0;
		}
	} else {
		float z = sqrt(1.0 - q);
		float y = p.y * cos(TILT) - z * sin(TILT);
		float latitude = asin(clamp(y, -1.0, 1.0));
		float longitude = atan(p.x, p.y * sin(TILT) + z * cos(TILT));
		vec3 color = look(ground, latitude, longitude + turn).rgb;
		// The clouds go a bit faster and leave their shadow behind.
		if (look(clouds, latitude, longitude + turn * 1.12 + 0.025).a > 0.5) {
			color *= 0.72;
		}
		vec4 cloud = look(clouds, latitude, longitude + turn * 1.12);
		color = cloud.a > 0.5 ? cloud.rgb : color;
		float light = clamp((-p.x * 0.62 - p.y * 0.42 + z * 0.7) * 1.25 + 0.12, 0.0, 1.08);
		light = clamp(floor(light * 7.0 + limit) / 7.0, 0.05, 1.08);
		float edge = clamp((q - 0.72) / 0.28, 0.0, 1.0) * clamp(0.75 - side, 0.0, 1.0);
		edge = floor(edge * 5.0 + limit) / 5.0;
		COLOR = vec4(color * light + edge * vec3(40.0, 90.0, 130.0) / 255.0, 1.0);
	}
}
