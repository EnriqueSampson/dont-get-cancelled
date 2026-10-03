shader_type canvas_item;

// The control room, graded: grain, a dark vignette and a little colour
// fringing toward the edges, like old studio video. Two moods on top: dread,
// a dark red pulse at the edges like a heartbeat, while a roll that could
// kill hangs; and cold, the colour draining out of the room after a death
// on air. Laid over the 3D room under every page (ControlRoom). Reads the
// screen.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float grain = 0.045;
uniform float vignette = 0.38;
uniform float fringe = 0.004;
uniform float dread : hint_range(0.0, 1.0) = 0.0;
uniform float cold : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centred = SCREEN_UV - 0.5;
	float edge = dot(centred, centred) * 2.0;
	vec2 shift = centred * fringe * edge;
	vec3 colour = vec3(
		texture(screen_texture, SCREEN_UV + shift).r,
		texture(screen_texture, SCREEN_UV).g,
		texture(screen_texture, SCREEN_UV - shift).b);
	float grey = dot(colour, vec3(0.299, 0.587, 0.114));
	colour = mix(colour, vec3(grey) * vec3(0.86, 0.95, 1.08), cold * 0.85);
	colour *= 1.0 - vignette * smoothstep(0.15, 0.5, edge);
	// Lub-dub: two quick beats, then a rest.
	float beat = pow(max(sin(TIME * 7.0), 0.0), 6.0) * step(0.5, fract(TIME * 0.9));
	float pulse = dread * (0.3 + 0.4 * beat) * smoothstep(0.12, 0.55, edge);
	colour = mix(colour, vec3(0.3, 0.0, 0.02), pulse);
	float noise = fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 97.3, vec2(12.9898, 78.233))) * 43758.5453);
	colour += (noise - 0.5) * grain;
	COLOR = vec4(colour, 1.0);
}
