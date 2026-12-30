shader_type canvas_item;
// The black hole in every style. It never stops moving, so there are no drawings of it: each
// style is painted from what the lens shows.
#include "res://src/styles/styles.gdshaderinc"

uniform sampler2D strokes : filter_linear, repeat_disable;

const vec3 FLAT_COLORS[12] = {vec3(0.055, 0.035, 0.13), vec3(0.17, 0.11, 0.42),
		vec3(0.13, 0.36, 0.76), vec3(0.10, 0.68, 0.76), vec3(0.42, 0.91, 0.76),
		vec3(1.0, 0.95, 0.80), vec3(1.0, 0.74, 0.66), vec3(0.98, 0.52, 0.72),
		vec3(0.80, 0.34, 0.80), vec3(0.47, 0.20, 0.66), vec3(0.30, 0.13, 0.42),
		vec3(0.44, 0.50, 0.55)};

vec3 get_stroke(vec2 place) {
	return textureLod(strokes, place / area, 0.0).rgb;
}

// From 0 to 1, where there are letters.
float get_letter(vec2 place) {
	return smoothstep(0.25, 0.75, (1.0 - textureLod(strokes, place / area, 0.0).a) * 2.0);
}

float get_light(vec3 color) {
	return dot(color, vec3(0.3, 0.55, 0.15));
}

// Cut papers: few colors, without shades.
vec3 paint_flat(vec2 place) {
	vec3 color = get_letter(place) > 0.5 ? get_stroke(place) * 1.25 : (get_stroke(place) * 2.0 + get_stroke(place + vec2(0.7, 0.4))
			+ get_stroke(place - vec2(0.7, 0.4)) + get_stroke(place + vec2(-0.4, 0.7))
			+ get_stroke(place + vec2(0.4, -0.7))) / 6.0;
	float first = 9.0;
	float second = 9.0;
	vec3 best = color;
	vec3 next = color;
	for (int i = 0; i < 12; i++) {
		float away = distance(color, FLAT_COLORS[i]);
		if (away < first) {
			second = first;
			next = best;
			first = away;
			best = FLAT_COLORS[i];
		} else if (away < second) {
			second = away;
			next = FLAT_COLORS[i];
		}
	}
	return mix(next, best, 0.5 + 0.5 * clamp((second - first) / 0.03, 0.0, 1.0));
}

// Washes over paper: lighter, with more paint on the edges and the grain of the paper.
vec3 paint_wash(vec2 place) {
	vec2 run = vec2(noise(place / 9.0), noise(place / 9.0 + 31.0)) - 0.5;
	run += (vec2(noise(place / 3.0 + 5.0), noise(place / 3.0 + 63.0)) - 0.5) * 0.5;
	vec2 at = place + run * 5.0;
	vec3 color = get_stroke(at);
	vec3 around = (get_stroke(at + vec2(4.0, 0.0)) + get_stroke(at - vec2(4.0, 0.0))
			+ get_stroke(at + vec2(0.0, 4.0)) + get_stroke(at - vec2(0.0, 4.0))) / 4.0;
	color = mix(color, around, 0.35);
	float edge = clamp((get_light(around) - get_light(color)) * 2.5, 0.0, 0.3);
	float pool = noise(place / 38.0) * 0.6 + noise(place / 13.0 + 8.0) * 0.4;
	vec3 paper = vec3(0.98, 0.96, 0.93);
	vec3 wash = mix(vec3(0.20, 0.17, 0.42), paper, pow(color, vec3(0.82)));
	wash = mix(wash, paper, 0.06 + 0.16 * pool);
	// The letters are painted later, with thick ink and their lines of light.
	float letter = get_letter(at);
	vec3 line = get_stroke(place + run * 1.5);
	vec3 ink = mix(vec3(0.17, 0.14, 0.36), vec3(0.30, 0.24, 0.52), pool);
	ink = mix(ink, mix(line, paper, 0.25), smoothstep(0.16, 0.42, get_light(line)));
	wash = mix(wash, ink, letter);
	edge *= 1.0 - letter;
	wash *= 1.0 - edge;
	float grain = random(floor(place * 2.0)) * 0.6 + noise(place * 1.3) * 0.4;
	return wash * (0.95 + 0.07 * grain);
}

// Soft and shiny, as if it was thick.
vec3 paint_gel(vec2 place) {
	vec3 color = get_stroke(place);
	vec2 slope = vec2(get_light(get_stroke(place + vec2(1.5, 0.0)) - get_stroke(place - vec2(1.5, 0.0))),
			get_light(get_stroke(place + vec2(0.0, 1.5)) - get_stroke(place - vec2(0.0, 1.5))));
	float grey = get_light(color);
	color = clamp(mix(vec3(grey), color, 1.35) * 1.08 + 0.05, 0.0, 1.0);
	float side = dot(slope, vec2(0.6, 0.8));
	color += vec3(0.9, 1.0, 1.0) * smoothstep(0.10, 0.30, side) * 0.55;
	return color * (1.0 - smoothstep(0.08, 0.35, -side) * 0.35);
}

void fragment() {
	vec2 place = UV * area;
	vec4 pixel = textureLod(TEXTURE, (floor(place) + 0.5) / area, 0.0);
	if (!has_trail && home == 0) {
		COLOR = pixel;
	} else {
		vec4 water = home == 1 || has_trail ? vec4(paint_wash(place), 1.0) : pixel;
		vec4 paper = home == 2 || has_trail ? vec4(paint_flat(place), 1.0) : pixel;
		vec4 jelly = home == 3 || has_trail ? vec4(paint_gel(place), 1.0) : pixel;
		COLOR = vec4(paint_styles(pixel, water, paper, jelly, place).rgb, 1.0);
	}
}
