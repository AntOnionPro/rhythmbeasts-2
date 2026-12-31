shader_type canvas_item;
render_mode blend_disabled;
// The camera: gravity bends everything that is seen. [BlackHoleLens] does the same to place the
// fighters, so a change here has to be done there too.

// The floors that turn, that no hole hides.
uniform sampler2D front_art : filter_nearest;
// The word of the base. Where there are letters, the result has less alpha, so that the styles
// know it and keep them easy to read.
uniform sampler2D word_art : filter_nearest;
uniform float time;
uniform float wave = 9999.0;
uniform float power;
uniform float ripple = 1.0;
uniform float tilt;
uniform float zoom = 1.05;
uniform vec2 shift;
uniform float pull;
uniform float side;
uniform vec2 visitor = vec2(-900.0, 0.0);
uniform float visitor_size = 0.0;
uniform float visitor_bend = 0.0;

const vec2 HOLE = vec2(322.0, -46.0);
const vec2 ART = vec2(640.0, 360.0);
const float HOLE_SIZE = 226.0;

float hash(float at) {
	return fract(sin(floor(at) * 78.2) * 4375.5);
}

float dots(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[q.y * 4 + q.x]) + 0.5) / 16.0;
}

// The small hole over what is behind it. When it gets close to the big one, both join.
vec3 add_visitor(vec3 c, vec2 p) {
	vec2 away = p - visitor;
	float distance_ = max(length(away), 0.5);
	float rim = length(p - HOLE) - HOLE_SIZE;
	float neck = smoothstep(95.0, 30.0, distance_) * 11.0 / (max(rim, 0.0) + 11.0);
	float field = visitor_size / distance_ + neck * smoothstep(0.0, 20.0, visitor_size);
	if (rim < 0.0) {
		// Inside of the big one there is nothing left to see.
		return mix(c, vec3(0.02, 0.016, 0.05), smoothstep(0.12, 0.4, field));
	}
	if (field > 1.0) {
		return vec3(0.02, 0.016, 0.05);
	}
	if (field > 0.90) {
		return vec3(1.0, 0.99, 0.96);
	}
	// A disc of light that turns around it.
	float angle = atan(away.y, away.x);
	float turn = sin(angle * 2.0 - time * 5.0 + distance_ * 0.16) * 0.5 + 0.5;
	float light = smoothstep(0.42, 0.9, field) * (0.35 + 0.75 * turn);
	if (light > dots(floor(p)) + 0.05) {
		vec3 near = mix(vec3(1.0, 0.72, 0.85), vec3(1.0, 0.98, 0.86), smoothstep(0.6, 0.85, field));
		return turn > 0.55 ? near : vec3(0.39, 0.94, 0.82);
	}
	return field > 0.5 ? c * 0.72 : c;
}

void fragment() {
	vec2 p = floor(UV * ART) + 0.5 - ART / 2.0;
	p = mat2(vec2(cos(tilt), sin(tilt)), vec2(-sin(tilt), cos(tilt))) * p / zoom;
	p += shift + ART / 2.0;
	float outside = 0.0;
	if (pull > 0.001) {
		// Towards one side, everything becomes longer and thinner.
		float x = clamp(side > 0.0 ? p.x / ART.x : 1.0 - p.x / ART.x, 0.0, 1.0);
		float k = pull * pow(x, 5.5);
		float strand = hash(p.y * 0.5);
		// Close to the edge there are only threads.
		float bent = x - k * (0.10 + 0.08 * strand) - k * k * k * 0.25 * strand * strand;
		p.x = (side > 0.0 ? bent : 1.0 - bent) * ART.x;
		p.y = 158.0 + (p.y - 158.0) * (1.0 + 0.9 * k * x) + sin(x * 9.0 - time * 7.0) * 5.0 * k;
		outside = max(-p.y, p.y - 359.0);
		p.y = clamp(p.y, 0.0, 359.0);
	}
	vec2 seen = p;
	if (visitor_size > 0.0) {
		vec2 away = p - visitor;
		float far = max(length(away), visitor_size);
		p -= normalize(away + 0.001) * visitor_size * visitor_size * visitor_bend / far * exp(-far / 150.0);
		p = clamp(p, vec2(0.0), ART - 1.0);
	}
	vec2 d = p - HOLE;
	float r = length(d);
	float ring = r - wave;
	float push = sin(r * 0.04 - time * 2.0) * (0.7 + power * 1.1);
	push += exp(-ring * ring / 700.0) * 6.0 * sin(clamp(ring / 26.0, -1.57, 1.57) * 2.0);
	p -= d / r * push * ripple;
	vec3 c = textureLod(TEXTURE, (floor(p) + 0.5) / ART, 0.0).rgb;
	vec4 word = textureLod(word_art, (floor(p) + 0.5) / ART, 0.0);
	c = mix(c, word.rgb, word.a);
	// The front of the wave lights up in steps.
	float front = floor(exp(-ring * ring / 160.0) * 3.0 + 0.5) / 3.0;
	c += c * vec3(0.28, 0.42, 0.5) * front;
	if (visitor_size > 0.0) {
		c = add_visitor(c, seen);
	}
	vec4 floors = textureLod(front_art, (floor(p) + 0.5) / ART, 0.0);
	c = mix(c, floors.rgb, floors.a);
	if (outside > 0.0) {
		// Out of the art there is only the void, with some threads.
		float h = hash(UV.y * ART.y);
		vec3 deep = vec3(0.03, 0.02, 0.08);
		c = h > 0.93 ? vec3(0.39, 0.94, 0.82) : h > 0.8 ? vec3(0.42, 0.14, 0.55) : deep;
	}
	COLOR = vec4(c, 1.0 - 0.5 * max(floors.a, word.a));
}
