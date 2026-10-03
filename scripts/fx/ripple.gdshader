shader_type canvas_item;

// A shockwave: a ring of distortion that spreads out from a hit, bending
// whatever the stage has drawn under it, with a little colour fringing on
// the ring. Laid over the stage (StageView.impact()). Reads the screen.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform vec2 focus = vec2(0.5, 0.6);
uniform float aspect = 2.6;
// How far the ring has spread (in units of the rect's height), how thick it
// is, and how hard it bends.
uniform float radius = 0.0;
uniform float thickness = 0.1;
uniform float amount = 0.03;

void fragment() {
	vec2 p = (UV - focus) * vec2(aspect, 1.0);
	float r = length(p);
	float ring = smoothstep(radius - thickness, radius, r) * (1.0 - smoothstep(radius, radius + thickness, r));
	vec2 direction = r > 0.0001 ? p / r : vec2(0.0);
	vec2 offset = direction / vec2(aspect, 1.0) * ring * amount;
	vec2 uv = SCREEN_UV - offset;
	COLOR = vec4(
		texture(screen_texture, uv - offset * 0.5).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv + offset * 0.5).b,
		1.0);
}
