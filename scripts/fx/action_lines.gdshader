shader_type canvas_item;

// Manga action lines for a big hit: thin wedges that rush in toward whoever
// was hit and stop short of them, redrawn twelve times a second like
// hand-drawn frames. Laid over the stage (StageView.impact()).

uniform vec2 focus = vec2(0.5, 0.6);
uniform float aspect = 2.6;
// The clear space round the target, in units of the rect's height.
uniform float clear_radius = 0.25;
// Lines around the full circle.
uniform float density = 110.0;
uniform vec4 line_colour : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;

float hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void fragment() {
	vec2 p = (UV - focus) * vec2(aspect, 1.0);
	float r = length(p);
	float around = atan(p.y, p.x) / 6.28318 + 0.5;
	float frame = floor(TIME * 12.0) + seed;
	float slot = floor(around * density);
	float pick = hash(slot * 13.17 + frame * 7.31);
	// Only some slots have a line, and each is a different width; lines
	// taper as they near the target.
	float across = abs(fract(around * density) - 0.5);
	float width = (0.1 + 0.4 * pick) * smoothstep(0.0, 1.0, r);
	float line_mask = step(across, width * 0.5) * step(0.4, pick);
	float start = clear_radius * (0.85 + 0.5 * hash(slot + frame * 3.1));
	line_mask *= smoothstep(start, start + 0.15, r);
	COLOR = vec4(line_colour.rgb, line_mask * strength);
}
