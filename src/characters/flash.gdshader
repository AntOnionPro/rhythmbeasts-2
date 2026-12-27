shader_type canvas_item;
// Covers the art with a color for a moment, and changes the colors of the second player.

uniform vec4 flash : source_color = vec4(0.0);
uniform bool alternate = false;

const int COUNT = 26;
// First the colors of the wolf and then the ones of the pig.
const vec3 FROM[COUNT] = {
	vec3(144.0, 150.0, 165.0), vec3(116.0, 104.0, 138.0), vec3(180.0, 186.0, 200.0),
	vec3(111.0, 116.0, 137.0), vec3(196.0, 183.0, 214.0), vec3(87.0, 76.0, 112.0),
	vec3(76.0, 64.0, 104.0), vec3(143.0, 118.0, 163.0), vec3(230.0, 32.0, 106.0),
	vec3(168.0, 18.0, 94.0), vec3(255.0, 138.0, 74.0), vec3(238.0, 241.0, 247.0),
	vec3(120.0, 107.0, 136.0), vec3(179.0, 160.0, 191.0),
	vec3(94.0, 33.0, 64.0), vec3(168.0, 70.0, 106.0), vec3(208.0, 111.0, 140.0),
	vec3(236.0, 151.0, 164.0), vec3(249.0, 184.0, 182.0), vec3(255.0, 216.0, 205.0),
	vec3(143.0, 58.0, 94.0), vec3(176.0, 88.0, 120.0), vec3(204.0, 120.0, 144.0),
	vec3(217.0, 141.0, 156.0), vec3(230.0, 160.0, 168.0), vec3(160.0, 58.0, 92.0)
};
const vec3 TO[COUNT] = {
	vec3(74.0, 116.0, 184.0), vec3(54.0, 80.0, 146.0), vec3(120.0, 164.0, 220.0),
	vec3(54.0, 86.0, 150.0), vec3(172.0, 192.0, 234.0), vec3(42.0, 60.0, 116.0),
	vec3(34.0, 40.0, 86.0), vec3(84.0, 110.0, 176.0), vec3(255.0, 200.0, 60.0),
	vec3(204.0, 132.0, 28.0), vec3(255.0, 244.0, 176.0), vec3(238.0, 244.0, 255.0),
	vec3(56.0, 84.0, 150.0), vec3(140.0, 166.0, 218.0),
	vec3(42.0, 26.0, 46.0), vec3(90.0, 53.0, 72.0), vec3(124.0, 76.0, 84.0),
	vec3(156.0, 106.0, 98.0), vec3(192.0, 142.0, 120.0), vec3(234.0, 208.0, 172.0),
	vec3(70.0, 40.0, 60.0), vec3(98.0, 62.0, 76.0), vec3(124.0, 82.0, 84.0),
	vec3(142.0, 98.0, 92.0), vec3(164.0, 118.0, 104.0), vec3(58.0, 28.0, 52.0)
};

void fragment() {
	if (alternate) {
		for (int i = 0; i < COUNT; i++) {
			if (distance(COLOR.rgb * 255.0, FROM[i]) < 2.0) {
				COLOR.rgb = TO[i] / 255.0;
				break;
			}
		}
	}
	COLOR.rgb = mix(COLOR.rgb, flash.rgb, flash.a);
}
