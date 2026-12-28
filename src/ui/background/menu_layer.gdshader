shader_type canvas_item;
// A layer of the background of the menu. It moves in whole pixels of the art, so that it stays
// sharp, and turns from dark grays into its own colors.

uniform float light : hint_range(0.0, 1.0) = 0.0;
uniform float boost : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform vec3 dark_shadow : source_color = vec3(0.0706);
uniform vec3 dark_highlight : source_color = vec3(0.1804);

// In beats.
uniform float clock = 0.0;
// In pixels of the art.
uniform vec2 offset = vec2(0.0);
uniform bool wraps = false;
uniform float wave = 0.0;
uniform float wave_top = 0.0;
uniform float bend = 0.0;
uniform float gust_top = -1.0;
uniform float twinkle : hint_range(0.0, 1.0) = 0.0;

const float TWINKLE_CELL = 12.0;

float slide(vec2 pixel, float height) {
	float depth = (pixel.y - wave_top) / (height - wave_top);
	float water = sin(clock * 0.45 + floor(pixel.y / 2.0) * 0.9) * wave * (0.3 + depth);
	float grass = sin(clock * 1.2 + pixel.y * 0.03) * bend * (1.0 - pixel.y / height);
	return (depth >= 0.0 ? water : 0.0) + grass;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 pixel = floor(UV * size);
	vec2 from = pixel - round(offset + vec2(slide(pixel, size.y), 0.0));
	from = wraps ? mod(from, size) : clamp(from, vec2(0.0), size - 1.0);
	vec4 art = texelFetch(TEXTURE, ivec2(from), 0);

	float gust = sin((pixel.x + pixel.y * 1.6) / 46.0 - clock * 1.2 + sin(pixel.y / 9.0) * 0.8);
	if (gust_top >= 0.0 && pixel.y >= gust_top && gust > 0.86) {
		art.rgb = art.rgb * 1.1 + 0.02;
	}
	vec2 cell = floor(from / TWINKLE_CELL);
	float shine = 0.5 + 0.5 * cos(clock * 2.0 + cell.x * 1.9 + cell.y * 4.3);

	float luma = dot(art.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 dark = mix(dark_shadow, dark_highlight, clamp((luma - 0.05) / 0.87, 0.0, 1.0));
	vec3 color = mix(dark, art.rgb * (1.0 + boost), light);
	COLOR = vec4(color, art.a * opacity * mix(1.0, shine, twinkle));
}
