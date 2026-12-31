shader_type canvas_item;
// Neon of the letters. The red of the modulate color is how much it glows.

varying vec4 tint;

float dots(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[q.y * 4 + q.x]) + 0.5) / 16.0;
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float high = max(c.r, max(c.g, c.b));
	float low = min(c.r, min(c.g, c.b));
	// The white tube is the floor, so it never goes out.
	if (high > 0.42 && high - low > 0.12) {
		c.rgb = min(c.rgb * mix(0.45, 1.3, tint.r), vec3(1.0));
	}
	// The lit letters go out in dots, so that their colors never turn gray.
	float shown = step(dots(floor(UV / TEXTURE_PIXEL_SIZE)), tint.a);
	COLOR = vec4(c.rgb, c.a * shown);
}
