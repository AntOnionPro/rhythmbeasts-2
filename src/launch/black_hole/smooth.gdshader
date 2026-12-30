shader_type canvas_item;
render_mode blend_disabled;
// Turns the pixel art into strokes: each place takes the calmest of the four corners around it.
// The dots of the dithering melt and the edges stay.

const int REACH = 3;

void fragment() {
	vec3 sum = vec3(0.0);
	float total = 0.0;
	for (int k = 0; k < 4; k++) {
		vec2 way = vec2(k % 2 == 0 ? 1.0 : -1.0, k < 2 ? 1.0 : -1.0);
		vec3 mean = vec3(0.0);
		vec3 square = vec3(0.0);
		for (int i = 0; i <= REACH; i++) {
			for (int j = 0; j <= REACH; j++) {
				vec3 c = textureLod(TEXTURE, UV + vec2(float(i), float(j)) * way * TEXTURE_PIXEL_SIZE, 0.0).rgb;
				mean += c;
				square += c * c;
			}
		}
		mean /= 16.0;
		vec3 spread = abs(square / 16.0 - mean * mean);
		float weight = 1.0 / pow(0.02 + spread.r + spread.g + spread.b, 4.0);
		sum += mean * weight;
		total += weight;
	}
	// The letters keep their thin lines. They are marked with less alpha.
	vec4 own = textureLod(TEXTURE, UV, 0.0);
	float letter = step(own.a, 0.9);
	COLOR = vec4(mix(sum / total, own.rgb, letter), 1.0 - 0.5 * letter);
}
