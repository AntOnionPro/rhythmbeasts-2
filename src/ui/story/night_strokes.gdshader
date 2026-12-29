shader_type canvas_item;
// Brush strokes of the sky. Each one goes along the current of the painting, grows and goes out,
// again and again. Everything about it comes from its number.

const vec2 AREA = vec2(680.0, 400.0);
const float EDGE = 20.0;
const float REACH = 700.0;
/// Pixels between two points of a stroke, how many it can go to each side and how many it goes.
const float STEP = 1.7;
const float SIDE = 17.0;
const float WAY = 25.0;
const int WALK = 12;
const vec3 RAMP[11] = {
	vec3(0.012, 0.016, 0.055), vec3(0.027, 0.047, 0.141), vec3(0.055, 0.102, 0.282),
	vec3(0.094, 0.204, 0.478), vec3(0.157, 0.337, 0.635), vec3(0.247, 0.486, 0.737),
	vec3(0.408, 0.643, 0.784), vec3(0.627, 0.784, 0.753), vec3(0.863, 0.863, 0.627),
	vec3(0.973, 0.878, 0.502), vec3(0.988, 0.784, 0.298)
};

/// Direction in the first two channels and light in the third one.
uniform sampler2D flow : filter_linear;
uniform sampler2D tint : filter_linear;
uniform sampler2D reach : filter_linear;
uniform float time = 0.0;
uniform float front = 0.0;
uniform float pulse = 0.0;

varying flat vec3 paint;

float pick(int id, int which) {
	uint value = uint(id) * 16u + uint(which);
	value = value * 747796405u + 2891336453u;
	value = ((value >> ((value >> 28u) + 4u)) ^ value) * 277803737u;
	return float(((value >> 22u) ^ value) >> 8u) / 16777216.0;
}

/// Around 0, most of the times between -1 and 1.
float vary(int id, int which) {
	return (pick(id, which) + pick(id, which + 1) + pick(id, which + 2) - 1.5) * 2.0;
}

vec3 look(vec2 place) {
	return textureLod(flow, (place + EDGE) / AREA, 0.0).rgb;
}

vec2 get_direction(vec2 place) {
	return normalize(look(place).rg - 128.0 / 255.0 + 0.0001);
}

vec2 walk(vec2 place, float steps) {
	float stride = steps * STEP / float(WALK);
	for (int i = 0; i < WALK; i++) {
		place += get_direction(place) * stride;
	}
	return place;
}

void vertex() {
	int id = INSTANCE_ID;
	vec2 start = vec2(pick(id, 0), pick(id, 1)) * AREA - EDGE;
	float age = fract(time * mix(0.13, 0.2, pick(id, 2)) + pick(id, 3));
	float size = sin(age * PI);
	float from = age * WAY - SIDE;
	vec2 place = walk(start, from + VERTEX.x * (2.0 + size * 7.0));
	vec2 direction = get_direction(place);
	float width = 1.0 + floor(size * (pick(id, 4) > 0.45 ? 2.4 : 1.6));

	float light = look(walk(start, from + 4.0)).b;
	light += vary(id, 5) * 0.035 * (0.5 + light * 1.6);
	light = clamp(light + 0.05 * pulse * clamp(light * 3.0, 0.0, 1.0), 0.0, 1.0);
	int tone = min(int(light * 10.0), 9);
	paint = mix(RAMP[tone], RAMP[tone + 1], light * 10.0 - float(tone));
	vec2 map = (start + EDGE) / AREA;
	vec3 hue = vec3(vary(id, 8), vary(id, 9), vary(id, 10)) * 5.0 / 255.0;
	paint += hue * (0.3 + light) + (textureLod(tint, map, 0.0).rgb - 128.0 / 255.0) * 0.5 * light;

	float away = textureLod(reach, map, 0.0).r * REACH - pick(id, 13) * 20.0;
	if (away >= front - 10.0) {
		width = 0.0;
	}
	VERTEX = place + vec2(-direction.y, direction.x) * VERTEX.y * width / 2.0;
}

void fragment() {
	COLOR = vec4(paint, 1.0);
}
