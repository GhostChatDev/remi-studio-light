shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// One thin line round a body, as thin far away as near.
uniform vec3 colour : source_color = vec3(0.15, 0.086, 0.17);
uniform float px = 1.6;

void vertex() {
	vec4 at = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 way = (PROJECTION_MATRIX * vec4(normalize(MODELVIEW_NORMAL_MATRIX * NORMAL), 0.0)).xy;
	at.xy += normalize(way + vec2(1e-5)) / VIEWPORT_SIZE * 2.0 * at.w * px * clamp(9.0 / at.w, 0.45, 1.0);
	POSITION = at;
}

void fragment() {
	ALBEDO = colour;
}
