shader_type canvas_item;
// Moves the water of the town. Red: how close the shore is. Green: it runs down. Blue: it falls.

uniform float rate = 8.0;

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

void fragment() {
	vec4 data = texture(TEXTURE, UV);
	if (data.a < 0.5) {
		discard;
	}
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float time = floor(TIME * rate) / rate;
	vec4 color = vec4(0.0);
	if (data.g > 0.5) {
		float speed = data.b > 0.5 ? 90.0 : 26.0;
		float size = data.b > 0.5 ? 20.0 : 11.0;
		float run = noise(vec2(p.x / 2.6, (p.y - time * speed) / size));
		color = vec4(0.72, 0.93, 0.98, step(0.66, run) * (data.b > 0.5 ? 0.9 : 0.55));
	} else {
		float bend = 4.0 * sin(p.x / 9.0 + time * 0.8 + noise(p / vec2(90.0, 50.0)) * 9.0);
		float line = abs(mod(p.y + bend + time * 2.0, 22.0) - 11.0);
		float where = noise((p + vec2(time * 5.0, 0.0)) / vec2(30.0, 14.0));
		color = vec4(0.42, 0.75, 0.88, step(line, 0.8) * step(0.6, where) * 0.8);
		float glint = hash(floor(p / vec2(3.0, 1.0)) + floor(time * 1.6) * 7.0);
		color = mix(color, vec4(0.9, 0.98, 1.0, 0.9), step(0.9985, glint));
	}
	// The foam comes and goes on the shore.
	float wave = 0.30 + 0.16 * sin(time * 1.7 + noise(p / 34.0) * 9.0);
	if (data.g < 0.5 && data.r > wave + 0.22 && noise(p / 3.0 + time * 0.6) > 0.35) {
		color = vec4(0.78, 0.94, 0.97, 0.75);
	}
	COLOR = color;
}
