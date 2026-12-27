shader_type canvas_item;
// Three claw marks that cross the screen. They grow until they cover it, or until they
// tear what covers it.

uniform vec2 area = vec2(1920.0, 1080.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform bool opens = false;
uniform vec4 dark : source_color = vec4(0.047, 0.035, 0.086, 1.0);
uniform vec4 edge : source_color = vec4(1.0, 0.353, 0.29, 1.0);
const float PIXEL = 6.0;
const float EDGE_WIDTH = 0.1;

void fragment() {
	vec2 point = (floor(UV * area / PIXEL) + 0.5) * PIXEL / area.y;
	float aspect = area.x / area.y;
	vec2 way = normalize(vec2(-0.55, 1.0));
	// How far it is along the claws and across them, from 0 to 1.
	float along = (dot(point, way) - way.x * aspect) / (way.y - way.x * aspect);
	float across = dot(point, vec2(way.y, -way.x)) / (way.y * aspect - way.x);
	float claw = floor(across * 3.0);
	float side = abs(fract(across * 3.0) - 0.5) * 2.0;
	float time = progress * 1.4 - claw * 0.2;
	float width = pow(clamp(time - along * 0.5, 0.0, 0.5) * 2.0, 1.4) * 1.1;
	bool inside = side < width;
	if (opens) {
		COLOR = inside ? vec4(0.0) : (width > 0.0 && side < width + EDGE_WIDTH ? edge : dark);
	} else {
		bool is_edge = width < 1.0 && side > width - EDGE_WIDTH;
		COLOR = inside ? (is_edge ? edge : dark) : vec4(0.0);
	}
}
