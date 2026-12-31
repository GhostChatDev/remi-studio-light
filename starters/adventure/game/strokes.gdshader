shader_type canvas_item;
// Brush strokes over the finished picture: it is laid down again in three coats, broad ones first, small ones only where there is something small to paint.
// Each stroke has one colour, the one that lies under its middle, and goes along the edge that is there. They stand still for a moment, then are laid anew.
uniform sampler2D seen : hint_screen_texture, filter_linear;
uniform float size = 1.0;        // of the strokes
uniform float pace = 0.0;        // how often a second they are laid anew; 0: never

float luma(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
vec2 dice(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }

vec2 slope(vec2 at, vec2 px, float d) {
	return vec2(luma(textureLod(seen, at + vec2(d, 0.0) * px, 0.0).rgb) - luma(textureLod(seen, at - vec2(d, 0.0) * px, 0.0).rgb),
		luma(textureLod(seen, at + vec2(0.0, d) * px, 0.0).rgb) - luma(textureLod(seen, at - vec2(0.0, d) * px, 0.0).rgb));
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	float unit = size / px.y / 720.0;
	vec2 at = SCREEN_UV / px;
	vec3 was = textureLod(seen, SCREEN_UV, 0.0).rgb;
	vec3 c = was;
	float beat = floor(TIME * pace);
	for (int coat = 0; coat < 3; coat++) {
		float cell = unit * (coat == 0 ? 13.0 : coat == 1 ? 8.0 : 5.0);
		vec2 home = floor(at / cell);
		float top = -1.0;
		for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) {
			vec2 id = home + vec2(float(x), float(y));
			vec2 r = dice(id + float(coat) * 17.0 + beat * 3.1);
			vec2 mid = (id + 0.15 + 0.7 * r) * cell;
			vec2 s = slope(mid * px, px, 2.0 * unit);
			float edge = length(s);
			if (coat == 2 && edge < 0.05) continue;
			float a = edge > 0.02 ? atan(s.y, s.x) + 1.5708 : 0.5 + (r.x - 0.5) * 0.9;
			vec2 to = at - mid;
			vec2 q = vec2(dot(to, vec2(cos(a), sin(a))), dot(to, vec2(-sin(a), cos(a)))) / cell;
			float thin = mix(0.42, 0.24, smoothstep(0.02, 0.2, edge));
			float hair = 0.12 * sin(q.y * 38.0 + r.y * 40.0);
			if (length(q / vec2(1.05 + hair, thin)) < 1.0 && r.y > top) {
				top = r.y;
				vec3 paint = textureLod(seen, mid * px, 0.0).rgb;
				float far = length(paint - was);                          // a stroke never runs over an edge
				c = mix(c, paint * (1.0 + (r.x - 0.5) * 0.10 + hair * 0.18), 1.0 - smoothstep(0.16, 0.34, far));
			}
		}
	}
	COLOR = vec4(c, 1.0);
}
