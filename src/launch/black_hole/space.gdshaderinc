// Rings of light around the hole. Every layer that lets them through uses the same ones.
uniform sampler2D rings : filter_nearest, repeat_enable;
uniform float time;
// Distance to the hole of a wave of gravity. Far away, it is not seen.
uniform float wave = 9999.0;
uniform float power;
uniform float beat;
uniform float flare;

const vec2 HOLE = vec2(322.0, -46.0);
const vec2 ART = vec2(640.0, 360.0);

float bayer(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[q.y * 4 + q.x]) + 0.5) / 16.0;
}

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float top = mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x);
	float bottom = mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x);
	return mix(top, bottom, f.y);
}

vec3 get_sky(vec2 at) {
	vec2 d = at - HOLE;
	float r = length(d);
	float a = atan(d.y, d.x);
	r += sin(a * 7.0 + time * 0.9) * 1.6 + sin(r * 0.05 - time * 1.7) * (1.5 + power * 3.0);
	float ring = r - wave;
	r += exp(-ring * ring / 500.0) * 13.0 * sign(ring) * smoothstep(0.0, 9.0, abs(ring));
	a += sin(r * 0.021 - time * 0.5) * 0.025;
	// The closest ones turn faster. The change between two of them is hidden with dots.
	float k = r + (bayer(at) - 0.5) * 8.0;
	a += time * (k < 90.0 ? 0.62 : k < 125.0 ? 0.47 : k < 160.0 ? 0.36 : k < 200.0 ? 0.27 : 0.045);
	vec3 c = textureLod(rings, vec2(a / TAU, clamp(r, 1.0, 558.0) / 560.0), 0.0).rgb;
	float light = dot(c, vec3(0.3, 0.6, 0.1));
	c *= 1.0 + floor(beat * 4.0) / 4.0 * (light > 0.7 ? 0.14 : 0.32) * power;
	return c * (1.0 + floor(flare * 5.0) / 5.0 * (light > 0.35 ? 0.5 : -0.35));
}
