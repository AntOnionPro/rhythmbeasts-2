// Mixes the drawings of each style. The trail says where each one was painted, with a color
// channel for each: red for the pixel art, green for the watercolor and blue for the flat one.
// The jelly is white, that is, what all the channels share.

uniform sampler2D watercolor : filter_linear_mipmap, repeat_disable;
uniform sampler2D flat_art : filter_linear_mipmap, repeat_disable;
uniform sampler2D jelly_art : filter_linear_mipmap, repeat_disable;
uniform sampler2D trail : filter_linear, repeat_disable;
uniform bool has_trail = false;
// Style of the drawing where nothing was painted, as in ArtStyle.Kind.
uniform int home = 0;
// Size of the whole picture, in pixels of its art.
uniform vec2 area = vec2(640.0, 360.0);

const vec2 PAPER_SIZE = vec2(9.0, 6.5);

float random(vec2 at) {
	return fract(sin(dot(at, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 i = floor(at);
	vec2 f = fract(at);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(random(i), random(i + vec2(1.0, 0.0)), f.x),
			mix(random(i + vec2(0.0, 1.0)), random(i + vec2(1.0, 1.0)), f.x), f.y);
}

// The last value is the one of the jelly.
vec4 get_trail(vec2 place) {
	vec3 painted = textureLod(trail, place / area, 0.0).rgb;
	float shared = min(painted.r, min(painted.g, painted.b));
	return vec4(painted - shared, shared);
}

// Looks also around, so that there are no loose threads between two trails.
vec4 get_wide_trail(vec2 place) {
	return (get_trail(place) * 2.0 + get_trail(place + vec2(8.0, 0.0))
			+ get_trail(place - vec2(8.0, 0.0)) + get_trail(place + vec2(0.0, 8.0))
			+ get_trail(place - vec2(0.0, 8.0))) / 6.0;
}

// The squares appear one by one.
vec4 paint_pixels(vec4 under, vec4 over, vec2 place) {
	vec2 square = floor(place / 2.0);
	ivec2 cell = ivec2(mod(square, 4.0));
	const float order[16] = {0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
			3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0};
	float amount = get_trail(square * 2.0 + 1.0).r;
	return mix(under, over, step(0.18 + 0.6 * order[cell.y * 4 + cell.x] / 16.0, amount));
}

// The water runs without any order and leaves more paint on its edge.
vec4 paint_water(vec4 under, vec4 over, vec2 place) {
	vec2 run = vec2(noise(place / 21.0), noise(place / 21.0 + 40.0)) - 0.5;
	run += (vec2(noise(place / 7.0 + 9.0), noise(place / 7.0 + 70.0)) - 0.5) * 0.45;
	float amount = get_wide_trail(place + run * 44.0).g + (noise(place / 3.0) - 0.5) * 0.12;
	over.rgb *= mix(vec3(1.0), vec3(0.36, 0.44, 0.78), (1.0 - smoothstep(0.42, 0.62, amount)) * 0.8);
	return mix(under, over, smoothstep(0.40, 0.44, amount));
}

vec3 get_paper_color(float n) {
	const vec3 colors[7] = {vec3(0.95, 0.50, 0.70), vec3(1.0, 0.72, 0.82), vec3(1.0, 0.97, 0.86),
			vec3(0.98, 0.80, 0.24), vec3(0.73, 0.67, 0.90), vec3(0.38, 0.82, 0.95),
			vec3(0.95, 0.41, 0.48)};
	return colors[int(n * 6.99)];
}

// Crooked papers fall in their place. While they arrive they have a single color.
vec4 paint_confetti(vec4 under, vec4 over, vec2 place) {
	vec2 at = place / PAPER_SIZE;
	vec2 cell = floor(at);
	vec2 paper = cell;
	float closest = 1e9;
	for (int i = 0; i < 9; i++) {
		vec2 other = cell + vec2(float(i % 3 - 1), float(i / 3 - 1));
		vec2 away = at - other - 0.2 - 0.6 * vec2(random(other), random(other + 17.0));
		float angle = (random(other + 5.0) - 0.5) * 1.5;
		float c = cos(angle);
		float s = sin(angle);
		away = abs(vec2(away.x * c + away.y * s, away.y * c - away.x * s));
		float distance_to_it = max(away.x, away.y);
		if (distance_to_it < closest) {
			closest = distance_to_it;
			paper = other;
		}
	}
	float amount = get_trail((paper + 0.5) * PAPER_SIZE).b;
	float needed = 0.14 + 0.52 * random(paper + 31.0);
	vec4 plain = vec4(get_paper_color(random(paper + 3.0)), 1.0) * max(under.a, over.a);
	vec4 arrived = mix(plain, over, smoothstep(needed + 0.10, needed + 0.16, amount));
	return mix(under, arrived, step(needed, amount));
}

float get_jelly(vec2 place) {
	vec2 run = vec2(noise(place / 26.0 + TIME * 0.35), noise(place / 26.0 + 50.0 - TIME * 0.3));
	return get_wide_trail(place + (run - 0.5) * 40.0).a;
}

// It comes as a thick drop: a deep edge, with a light on one side and its color on the other.
vec4 paint_jelly(vec4 under, vec4 over, vec2 place) {
	float amount = get_jelly(place);
	if (amount < 0.34) {
		return under;
	}
	vec2 slope = vec2(get_jelly(place + vec2(2.0, 0.0)) - get_jelly(place - vec2(2.0, 0.0)),
			get_jelly(place + vec2(0.0, 2.0)) - get_jelly(place - vec2(0.0, 2.0)));
	slope /= max(length(slope), 0.001);
	float edge = 1.0 - smoothstep(0.40, 0.72, amount);
	over.rgb *= mix(vec3(1.0), vec3(0.64, 0.75, 0.87), edge);
	float side = dot(slope, vec2(0.643, 0.766));
	float shine = smoothstep(0.44, 0.47, amount) * (1.0 - smoothstep(0.51, 0.54, amount))
			* smoothstep(0.35, 0.75, side) * 0.85;
	float tint = smoothstep(0.37, 0.40, amount) * (1.0 - smoothstep(0.46, 0.50, amount))
			* smoothstep(0.2, 0.8, -side) * 0.7;
	over.rgb = mix(over.rgb, vec3(over.a), shine);
	over.rgb = mix(over.rgb, vec3(0.45, 1.0, 0.92) * over.a, tint);
	return mix(under, over, smoothstep(0.34, 0.36, amount));
}

// The colors have to be multiplied by their alpha.
vec4 paint_styles(vec4 pixel, vec4 water, vec4 paper, vec4 jelly, vec2 place) {
	vec4 color = home == 0 ? pixel : (home == 1 ? water : (home == 2 ? paper : jelly));
	if (!has_trail) {
		return color;
	}
	if (home != 1) {
		color = paint_water(color, water, place);
	}
	if (home != 2 && get_wide_trail(place).b > 0.01) {
		color = paint_confetti(color, paper, place);
	}
	if (home != 3) {
		color = paint_jelly(color, jelly, place);
	}
	if (home != 0) {
		color = paint_pixels(color, pixel, place);
	}
	return color;
}

vec4 multiply_alpha(vec4 color) {
	return vec4(color.rgb * color.a, color.a);
}
