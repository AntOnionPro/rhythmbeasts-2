shader_type canvas_item;
// The wind moves the top of a tree by whole pixels. Its foot does not move.

/// Part of the sheet with this tree, in pixels: where it starts and its size.
instance uniform vec4 part = vec4(0.0, 0.0, 1.0, 1.0);
instance uniform float phase = 0.0;
instance uniform float strength = 1.6;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	float height = 1.0 - (pixel.y - part.y) / part.w;
	float time = floor(TIME * 8.0) / 8.0;
	float wind = sin(time * 1.1 + phase) + 0.5 * sin(time * 2.3 + phase * 1.7 + height * 3.0);
	float away = floor(wind * strength * smoothstep(0.25, 1.0, height) + 0.5);
	pixel.x += away;
	float inside = step(part.x, pixel.x) * step(pixel.x, part.x + part.z);
	COLOR = texture(TEXTURE, pixel * TEXTURE_PIXEL_SIZE) * tint * vec4(1.0, 1.0, 1.0, inside);
}
