shader_type canvas_item;
// A curtain of water in front of what it hides.

uniform vec2 size = vec2(68.0, 80.0);
varying vec4 tint;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.0);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 part = smoothstep(0.0, 1.0, fract(p));
	float top = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x);
	float bottom = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x);
	return mix(top, bottom, part.y);
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 p = floor(UV * size);
	float time = floor(TIME * 12.0) / 12.0;
	float edge = 3.0 + noise(vec2(p.y / 6.0, time * 2.0)) * 5.0;
	float run = noise(vec2(p.x / 2.4, (p.y - time * 96.0) / 22.0));
	float wide = noise(vec2(p.x / 7.0, (p.y - time * 60.0) / 40.0));
	float light = floor((run * 0.7 + wide * 0.4) * 5.0) / 5.0;
	vec3 color = mix(vec3(0.20, 0.50, 0.75), vec3(0.93, 0.99, 1.0), light);
	float is_water = step(edge, p.x) * step(edge, size.x - p.x);
	// Foam where it lands.
	float foam = step(size.y - 9.0 - noise(vec2(p.x / 4.0, time * 5.0)) * 8.0, p.y);
	color = mix(color, vec3(0.96, 1.0, 1.0), foam);
	COLOR = vec4(color, is_water * mix(0.92, 0.85, foam)) * tint;
}
