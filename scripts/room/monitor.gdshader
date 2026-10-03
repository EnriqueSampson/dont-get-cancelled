shader_type spatial;
render_mode unshaded;

// A CRT's glass: the panel's picture bulged like a tube, with rounded
// corners, scanlines, a little colour fringing, grain, a slow bright band
// and a highlight on the glass. Kept mild enough that small text reads.

uniform sampler2D screen : source_color, filter_linear;
uniform float line_count = 140.0;
// Width over height of the screen, to keep the corners round.
uniform float aspect = 1.0;
uniform float curvature = 0.045;
uniform float line_strength = 0.14;
// 0 to 1: how much of the picture is static (a channel change).
uniform float noise = 0.0;
// 0 to 1: a worn set's mains hum, a dark band crawling up the picture.
uniform float hum = 0.0;
// 0 to 1: the tape losing tracking, as when someone dies on air: a torn
// band racing down the picture, the lines in it pulled sideways and split
// into colours, and the whole picture shivering.
uniform float tear = 0.0;

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 centred = UV * 2.0 - 1.0;
	// Bulge: the middle of each edge stays put and the corners pull in.
	vec2 bent = centred * (1.0 + curvature * dot(centred, centred)) / (1.0 + curvature);
	vec2 uv = bent * 0.5 + 0.5;
	vec2 box = vec2(aspect, 1.0);
	float radius = 0.11;
	float outside = length(max(abs(bent) * box - (box - radius), 0.0)) - radius;
	float glass = 1.0 - smoothstep(-0.012, 0.004, outside);

	float band = fract(TIME * 0.9);
	float torn = tear * (1.0 - smoothstep(0.0, 0.09, abs(uv.y - band)));
	uv.x += torn * 0.05 * sin(uv.y * 140.0 + TIME * 45.0) + tear * 0.003 * sin(TIME * 70.0 + uv.y * 25.0);
	float fringe = 0.0012 * dot(centred, centred) + torn * 0.012;
	vec3 colour = vec3(
		texture(screen, uv + vec2(fringe, 0.0)).r,
		texture(screen, uv).g,
		texture(screen, uv - vec2(fringe, 0.0)).b);
	colour *= 1.0 - line_strength * (0.5 + 0.5 * sin(uv.y * line_count * TAU));
	float roll = fract(uv.y - TIME * 0.11);
	colour *= 1.0 + 0.06 * smoothstep(0.0, 0.08, roll) * (1.0 - smoothstep(0.08, 0.22, roll));
	colour *= 0.985 + 0.015 * sin(TIME * 50.0);
	float crawl = fract(uv.y + TIME * 0.07);
	colour *= 1.0 - hum * 0.1 * smoothstep(0.0, 0.1, crawl) * (1.0 - smoothstep(0.1, 0.3, crawl));
	float grain = hash(floor(uv * vec2(aspect, 1.0) * line_count * 2.0) + fract(TIME) * 97.0);
	colour += (grain - 0.5) * 0.04;
	colour = mix(colour, vec3(grain), noise);
	colour *= 1.0 - 0.16 * dot(centred, centred);
	colour += 0.03 * smoothstep(0.7, 0.0, length(centred - vec2(-0.55, -0.6)));
	ALBEDO = max(colour, vec3(0.012, 0.014, 0.02)) * glass * 1.1;
}
