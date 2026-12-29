shader_type canvas_item;
// What is partly transparent appears by dots instead, in pixels of the art.

const float LIMITS[16] = {
	0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0
};

varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	ivec2 cell = ivec2(mod(floor(place), 4.0));
	if (COLOR.a <= (LIMITS[cell.y * 4 + cell.x] + 0.5) / 16.0) {
		discard;
	}
	COLOR.a = 1.0;
}
