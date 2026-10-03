shader_type canvas_item;

// The show's big moment: the room behind the contestants cuts to rays
// turning in two loud colours, a hot white glow on whoever it's about, and
// comic-print dots over it all, the way a variety show cuts to a sunburst.
// Drawn behind the figures (StageView.burst()); procedural, no textures.

uniform vec4 colour_a : source_color = vec4(1.0, 0.81, 0.23, 1.0);
uniform vec4 colour_b : source_color = vec4(1.0, 0.24, 0.55, 1.0);
// Where the rays come from, in UV, and the rect's width over its height,
// so the rays are round.
uniform vec2 focus = vec2(0.5, 0.6);
uniform float aspect = 2.6;
uniform float rays = 14.0;
// Turns per second.
uniform float spin = 0.12;
// How strong the halftone dots are, and their spacing in pixels.
uniform float dots = 0.35;
uniform float dot_size = 6.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = (UV - focus) * vec2(aspect, 1.0);
	float r = length(p);
	float turn = atan(p.y, p.x) / 6.28318 + TIME * spin;
	float stripe = step(0.5, fract(turn * rays));
	vec3 colour = mix(colour_a.rgb, colour_b.rgb, stripe);
	// A hot centre, the rays burning out into light.
	colour = mix(colour, vec3(1.0, 0.97, 0.86), smoothstep(0.42, 0.0, r));
	// Comic-print dots, growing toward the edges.
	vec2 local = fract(FRAGCOORD.xy / dot_size) - 0.5;
	float radius = 0.12 + 0.3 * smoothstep(0.1, 1.3, r);
	float dot_mask = 1.0 - smoothstep(radius - 0.08, radius, length(local));
	colour = mix(colour, colour * 0.7, dot_mask * dots);
	// The frame darkens at its far edges so it holds together.
	colour *= 1.0 - 0.3 * smoothstep(0.9, 1.7, r);
	COLOR = vec4(colour, strength);
}
