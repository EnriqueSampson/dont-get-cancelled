shader_type canvas_item;

// A shockwave: a ring of light that spreads out from a hit, with a magenta
// and a cyan edge, like a broadcast graphic's flash. Laid over the stage
// (StageView.impact()).
//
// It used to bend what the stage had drawn under it by reading the screen
// (hint_screen_texture). On older Intel Macs in GL Compatibility mode that
// left every picture drawn after it white, so it draws the ring instead.

uniform vec2 focus = vec2(0.5, 0.6);
uniform float aspect = 2.6;
// How far the ring has spread (in units of the rect's height), how thick it
// is, and how strong (0.04 is full strength; it fades to 0 as it spreads).
uniform float radius = 0.0;
uniform float thickness = 0.1;
uniform float amount = 0.03;

float ring(float r, float at) {
	return smoothstep(at - thickness, at, r) * (1.0 - smoothstep(at, at + thickness, r));
}

void fragment() {
	vec2 p = (UV - focus) * vec2(aspect, 1.0);
	float r = length(p);
	float strength = clamp(amount / 0.04, 0.0, 1.0);
	float core = ring(r, radius);
	float outer = ring(r, radius + thickness * 0.6);
	float inner = ring(r, radius - thickness * 0.6);
	vec3 colour = vec3(1.0, 0.97, 0.9) * core + vec3(1.0, 0.24, 0.55) * outer + vec3(0.2, 0.88, 1.0) * inner;
	float alpha = clamp(core + outer * 0.7 + inner * 0.7, 0.0, 1.0) * strength * 0.75;
	COLOR = vec4(colour / max(0.001, core + outer + inner), alpha);
}
