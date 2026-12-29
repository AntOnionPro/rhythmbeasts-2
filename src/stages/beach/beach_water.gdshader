shader_type canvas_item;
// Water in front of who is in it, over the one that is already in the art. It fades
// over the wet sand, so that it also covers the whole body of who is on the slope, and its foam
// goes up and down the shore.

const int POINTS = 10;

uniform vec2 size = vec2(360.0, 66.0);
// The floor of the stage, from the corner of this one, in pixels of the art.
uniform vec2 bed[POINTS];
uniform vec4 shallow : source_color = vec4(0.18, 0.72, 0.95, 0.26);
uniform vec4 deep : source_color = vec4(0.05, 0.25, 0.75, 0.56);
uniform vec4 foam : source_color = vec4(0.94, 1.0, 1.0, 0.9);
uniform float is_pixel_art = 1.0;
// Pixels under the line of the sand in which the water starts to fade and ends.
const float WET_START = 9.0;
const float WET_END = 19.0;

float get_corner_bed(float x) {
	for (int i = 1; i < POINTS; i++) {
		if (x <= bed[i].x) {
			return mix(bed[i - 1].y, bed[i].y, (x - bed[i - 1].x) / (bed[i].x - bed[i - 1].x));
		}
	}
	return 0.0;
}

// Without corners, as it is drawn.
float get_bed(float x) {
	return (get_corner_bed(x - 9.0) + get_corner_bed(x) * 2.0 + get_corner_bed(x + 9.0)) / 4.0;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5);
}

void fragment() {
	vec2 at = UV * size;
	at = mix(at, floor(at) + 0.5, is_pixel_art);
	float tide = 1.6 * sin(TIME * 0.9);
	float wave = 5.0 + tide + 1.1 * sin(at.x * 0.11 + TIME * 2.1) + 0.8 * sin(at.x * 0.23 - TIME * 1.4);
	wave = mix(wave, floor(wave), is_pixel_art);
	float depth = at.y - wave;
	// How much water there is under its surface here.
	float room = get_bed(at.x) - wave;
	float buried = at.y - get_bed(at.x);
	if (depth < 0.0 || buried > WET_END) {
		discard;
	}
	vec4 color = mix(shallow, deep, clamp(depth / size.y, 0.0, 1.0));
	float light = sin(at.x * 0.09 + at.y * 0.05 + TIME * 0.7) * sin(at.x * 0.031 - TIME * 0.4);
	color.rgb += 0.12 * step(0.55, light);
	float grain = (hash(floor(at)) - 0.5) * 5.0;
	color.a *= smoothstep(-14.0, 6.0, room);
	color.a *= 1.0 - smoothstep(WET_START, WET_END, buried + grain);
	// Bubbles of foam, more of them the shallower it is.
	float shore = 1.0 - smoothstep(1.0, 13.0, room);
	vec2 cell = floor(vec2(at.x + tide * 2.0, at.y) / 2.0);
	float has_foam = step(1.0 - shore * 0.75, hash(cell + floor(TIME * 1.5)));
	has_foam *= step(buried, 3.0) * step(-3.0, room);
	color = mix(color, foam, has_foam * step(depth, 5.0));
	COLOR = depth < 1.6 && room > 0.0 ? foam : color;
}
