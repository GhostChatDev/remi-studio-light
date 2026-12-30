shader_type canvas_item;
render_mode unshaded;
// A stroke of a giant pencil: three or four lines of graphite with the grain of the paper in them, round a heart of orange lacquer.
// UV.x: 0 where the blow began, 1 at the point; UV.y: 0 towards the hand, 1 at the point. UV.x of 2 to 3: the pencil itself once more, as a quick sketch.

uniform vec4 edge : source_color = vec4(0.23, 0.23, 0.27, 1.0);       // graphite
uniform vec4 blade : source_color = vec4(0.96, 0.54, 0.18, 1.0);      // its heart
uniform vec4 band : source_color = vec4(0.97, 0.76, 0.53, 1.0);       // the light side of the heart
uniform vec4 light : source_color = vec4(1.0, 0.95, 0.86, 1.0);
uniform float old : hint_range(0.0, 1.0) = 0.0;
uniform float dark : hint_range(0.0, 1.0) = 0.0;
uniform float weight = 2.0;

float spot(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float line(float y, float at, float wide) {
	return 1.0 - smoothstep(wide * 0.45, wide, abs(y - at));
}

void fragment() {
	vec2 px = FRAGCOORD.xy;
	float paper = spot(px * 0.55) * 0.6 + spot(px * 0.23 + 7.0) * 0.4;                     // the tooth of the paper: it stays where it is
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(UV.x, 0.0, 1.0);
	float shake = 0.014 * sin(UV.x * 9.0) + 0.008 * sin(UV.x * 23.0 + 1.0);
	float y = UV.y + shake;
	float press = smoothstep(0.0, 0.45, x);                                              // it is laid on lightly and pressed at the end
	float heart = line(y, 0.80, 0.085 + 0.095 * heavy * press) * smoothstep(0.10, 0.5, x);
	float lead = line(y, 0.955, 0.075 + 0.030 * heavy);
	lead = max(lead, line(y - 0.035 * sin(x * 3.0), 0.665, 0.045 + 0.024 * heavy) * 0.95 * smoothstep(0.15, 0.35, x));
	lead = max(lead, line(y + 0.05 * x, 0.50, 0.030 + 0.018 * heavy) * 0.80 * smoothstep(0.35, 0.55, x));
	lead = max(lead, line(y - 0.03 * x, 0.30, 0.014 + 0.012 * heavy) * 0.6 * heavy * smoothstep(0.5, 0.7, x));
	float hatch = smoothstep(0.72, 0.95, sin((x * 46.0 + y * 21.0)) * 0.5 + 0.5) * smoothstep(0.42, 0.60, y) * (1.0 - smoothstep(0.90, 0.95, y)) * heavy * smoothstep(0.55, 0.85, x);
	lead = max(lead, hatch * 0.65);
	float gone = clamp(old * 1.7 - x * 0.7, 0.0, 1.0);                                    // it crumbles from its old end
	float tooth = smoothstep(0.12 + gone * 0.75, 0.42 + gone * 0.75, paper + 0.35 * press * (1.0 - gone));
	vec3 c = mix(blade.rgb, band.rgb, smoothstep(0.78, 0.86, y) * 0.7) * light.rgb;
	c = mix(c, edge.rgb, lead);
	float a = max(heart * 0.94, lead) * tooth;
	a *= smoothstep(old * 1.15 - 0.15, old * 1.15 + 0.12, x + 0.02) * smoothstep(0.0, 0.10, x + 0.02) * (1.0 - smoothstep(0.985, 1.0, x));
	if (UV.x > 1.5) {
		float u = UV.x - 2.0;
		float sides = max(line(UV.y, 0.88, 0.10), line(UV.y, 0.14, 0.08));
		c = mix(blade.rgb * light.rgb, edge.rgb, sides);
		a = max(sides, smoothstep(0.55, 0.95, sin(u * 60.0 + UV.y * 9.0) * 0.5 + 0.5) * 0.55) * smoothstep(0.15 + old, 0.5 + old, paper) * (1.0 - old) * 0.8;
	}
	c = mix(c, c * vec3(0.62, 0.62, 0.80), dark);
	COLOR = vec4(c, a * COLOR.a);
}
