shader_type canvas_item;
render_mode unshaded;
// A few strokes of a dry brush in the colours of the blade: red of the picture is light and dark, green how much paint, blue which colour.
// UV.x: 0 where the blow began, 1 at the blade; UV.y: 0 towards the hand, 1 at the point. UV.x of 2 to 3: the blade itself once more.

uniform vec4 edge : source_color = vec4(0.85, 0.80, 0.65, 1.0);
uniform vec4 blade : source_color = vec4(0.65, 0.48, 0.30, 1.0);
uniform vec4 band : source_color = vec4(0.18, 0.50, 0.52, 1.0);
uniform vec4 light : source_color = vec4(1.0, 0.95, 0.86, 1.0);
uniform float old : hint_range(0.0, 1.0) = 0.0;       // 0 fresh, 1 gone: it tears open from its old end
uniform float dark : hint_range(0.0, 1.0) = 0.0;      // the part behind her lies in shade
uniform float weight = 2.0;                           // 1 light: two or three lines; 4: broad, with gaps

float line(float y, float at, float wide) {
	return 1.0 - smoothstep(wide * 0.55, wide, abs(y - at));
}

void fragment() {
	vec4 s = texture(TEXTURE, vec2(min(UV.x, 1.0) * 0.86, UV.y));
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float y = UV.y + 0.02 * sin(UV.x * 7.0);
	// how much of the breadth the brush touches: separate hairs, or one broad stroke whose middle is dry
	float lines = max(line(y, 0.93, 0.075 + 0.05 * heavy), max(line(y, 0.66, 0.05 + 0.11 * heavy) * 0.85, line(y, 0.34, 0.03 + 0.12 * heavy) * (0.55 + 0.25 * heavy)));
	float dry = smoothstep(0.62 - 0.26 * heavy, 0.95 - 0.30 * heavy, s.g + (s.r - 0.5) * 0.9);
	float cover = max(lines, dry * heavy * 0.95);
	vec3 c = mix(edge.rgb, mix(blade.rgb, edge.rgb, 0.35 + 0.65 * smoothstep(0.55, 0.92, y)), 0.35 + 0.65 * heavy);
	c = mix(c, band.rgb, line(y, 0.34, 0.05) * 0.85);
	c = mix(c * vec3(0.74, 0.68, 0.80), min(c * light.rgb * 1.18 + 0.05, vec3(1.0)), smoothstep(0.30, 0.66, s.r));
	c = mix(c, c * vec3(0.55, 0.55, 0.78), dark);
	// the old end is torn, the young end goes over into the blade
	float torn = smoothstep(old * 0.95 + 0.05, old * 0.95 + 0.30, s.g + 0.10 * heavy);
	float a = cover * torn * smoothstep(old * 1.25 - 0.18, old * 1.25 + 0.14, UV.x) * smoothstep(0.0, 0.40, UV.x + 0.03) * (1.0 - smoothstep(0.84, 1.0, UV.x));
	a *= 0.92 - 0.35 * old;
	if (UV.x > 1.5) {
		vec4 q = texture(TEXTURE, vec2(0.30 + UV.y * 0.45, 0.1 + (UV.x - 2.0) * 0.8));      // hairs across it, the way it flies
		c = mix(blade.rgb * 0.86, edge.rgb * light.rgb, smoothstep(0.62, 0.92, UV.y));
		c = mix(c, c * vec3(0.55, 0.55, 0.78), dark);
		a = smoothstep(0.05 + old, 0.75 + old, q.g * 0.5 + UV.y * 0.75) * (1.0 - old);
	}
	COLOR = vec4(c, a * COLOR.a);
}
