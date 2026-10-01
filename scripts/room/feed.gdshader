shader_type spatial;
render_mode unshaded;

// Another desk's monitor seen from across the room: no picture, just the
// glow of one, drifting and flickering so the desk looks busy.

uniform vec3 tint : source_color = vec3(0.2, 0.9, 1.0);
uniform float seed = 0.0;

void fragment() {
	float bands = 0.5 + 0.5 * sin(UV.y * 9.0 + TIME * (0.6 + seed * 0.2) + seed * 11.0);
	float blocks = step(0.55, fract(sin(floor(UV.x * 5.0) * 12.9898 + floor(UV.y * 4.0) * 78.233 + floor(TIME * 0.7 + seed) * 3.1) * 43758.5453));
	float flicker = 0.85 + 0.15 * sin(TIME * (7.0 + seed) + seed * 5.0);
	ALBEDO = tint * (0.16 + 0.22 * bands + 0.2 * blocks) * flicker;
}
