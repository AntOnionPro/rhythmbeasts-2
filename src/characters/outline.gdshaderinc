// A line of one color around a fighter, to find it better.

uniform vec4 outline : source_color = vec4(0.0);
// In pixels of the texture. Without it there is no line.
uniform float outline_width = 0.0;
// Columns and rows of the texture, to not see the other frames.
uniform vec2 frames = vec2(1.0);

const int DIRECTIONS = 12;

vec4 blend_outline(vec4 color, float found) {
	float line = found * outline.a;
	float alpha = color.a + line * (1.0 - color.a);
	vec3 mixed = color.rgb * color.a + outline.rgb * line * (1.0 - color.a);
	return vec4(mixed / max(alpha, 0.001), alpha);
}

vec2 get_outline_step(int i) {
	float angle = float(i) * TAU / float(DIRECTIONS);
	return vec2(cos(angle), sin(angle)) * outline_width * (i < DIRECTIONS ? 1.0 : 0.5);
}

// A macro, because the functions cannot receive TEXTURE.
#define ADD_OUTLINE(color) \
	if (outline_width > 0.0 && color.a < 0.99) { \
		float found = 0.0; \
		for (int i = 0; i < DIRECTIONS * 2; i++) { \
			vec2 near = UV + get_outline_step(i) * TEXTURE_PIXEL_SIZE; \
			if (floor(near * frames) == floor(UV * frames)) { \
				found = max(found, textureLod(TEXTURE, near, 0.0).a); \
			} \
		} \
		color = blend_outline(color, found); \
	}
