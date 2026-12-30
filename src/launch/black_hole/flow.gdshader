shader_type canvas_item;
// Ink and mist: each row moves in its own way, always by whole pixels.

uniform float time;
uniform float drift;
uniform float sway = 2.0;
uniform float rise = 0.0;
uniform float pull;
uniform float side;

const vec2 ART = vec2(640.0, 360.0);

void fragment() {
	vec2 p = floor(UV * ART) + 0.5;
	p.x += round(sin(p.y * 0.035 + time * 1.1) * sway + sin(p.y * 0.11 - time * 0.8) * sway * 0.5);
	p.x += floor(time * drift);
	float strand = fract(sin(floor(p.y * 0.5) * 91.7) * 4375.5);
	p.x -= round(side * pull * (6.0 + 34.0 * strand));
	p.y = clamp(p.y + round(sin(p.x * 0.03 + time * 0.9) * rise), 0.0, 359.0);
	// The mist repeats itself, and the ink does not.
	float x = drift == 0.0 ? clamp(p.x, 0.0, 639.0) : mod(p.x, 640.0);
	COLOR = texelFetch(TEXTURE, ivec2(int(x), int(p.y)), 0);
}
