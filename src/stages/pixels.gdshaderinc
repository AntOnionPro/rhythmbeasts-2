// Shows pixel art at any size of the window with all of its pixels equally big. The nearest
// filter alone makes some bigger than others when the scale is not a whole number.

// Corner between four pixels of the art, and how much of the last ones is seen.
void find_corner(vec2 at, out vec2 corner, out vec2 part) {
	corner = floor(at + 0.5);
	part = clamp((at - corner) / max(fwidth(at), vec2(0.0001)) + 0.5, 0.0, 1.0);
}

vec4 blend_corner(vec4 a, vec4 b, vec4 c, vec4 d, vec2 part) {
	// The alpha counts, so that the edges do not get dark.
	a.rgb *= a.a;
	b.rgb *= b.a;
	c.rgb *= c.a;
	d.rgb *= d.a;
	vec4 color = mix(mix(a, b, part.x), mix(c, d, part.x), part.y);
	color.rgb /= max(color.a, 0.0001);
	return color;
}
