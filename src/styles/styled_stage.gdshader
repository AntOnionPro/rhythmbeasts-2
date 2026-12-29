shader_type canvas_item;
// A stage in every style. In pixel art it is the same as with living.gdshader.
#include "res://src/stages/living.gdshaderinc"
#include "res://src/styles/styles.gdshaderinc"

// The same mirror of the pixel art, without steps.
vec2 fold_smoothly(vec2 place, vec2 size) {
	place.x = abs(place.x);
	place.x = place.x > size.x ? 2.0 * size.x - place.x : place.x;
	if (place.y > size.y) {
		float row = mod(place.y - size.y, GROUND_ROWS * 2.0);
		place.y = size.y - min(row, GROUND_ROWS * 2.0 - row);
	}
	return clamp(place, vec2(0.5), size - 0.5);
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 place = UV * size;
	vec2 at = fold_smoothly(place, size) / size;
	// Its derivatives jump where it is folded.
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	vec4 water = textureGrad(watercolor, at, dx, dy);
	vec4 paper = textureGrad(flat_art, at, dx, dy);
	vec4 jelly = textureGrad(jelly_art, at, dx, dy);
	float light = 1.0 + glow;
	water.rgb *= is_alive(water.rgb) ? light : 1.0;
	paper.rgb *= is_alive(paper.rgb) ? light : 1.0;
	jelly.rgb *= is_alive(jelly.rgb) ? light : 1.0;
	vec4 pixel = vec4(0.0);
	if (home == 0 || has_trail) {
		DRAW_LIVING(pixel, place, size)
	}
	COLOR = paint_styles(pixel, water, paper, jelly, clamp(place, vec2(1.0), size - 1.0));
	COLOR.rgb *= get_depth_shade(floor(place.y + 0.5), size.y);
}
