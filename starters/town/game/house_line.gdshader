shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The thin line of line.gdshader round walls and roofs, open where the wall is (house.gdshader).
uniform vec3 colour : source_color = vec3(0.15, 0.086, 0.17);
uniform float px = 1.6;
uniform vec3 hero = vec3(0.0);
uniform float open = 0.0;

void vertex() {
	vec4 at = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 way = (PROJECTION_MATRIX * vec4(normalize(MODELVIEW_NORMAL_MATRIX * NORMAL), 0.0)).xy;
	at.xy += normalize(way + vec2(1e-5)) / VIEWPORT_SIZE * 2.0 * at.w * px * clamp(14.0 / at.w, 0.45, 1.0);
	at.z -= at.w * 0.0009;          // a hair behind the wall it lies on, or it would show through in dots
	POSITION = at;
}

void fragment() {
	if (IN_SHADOW_PASS) discard;      // ink throws no shadow
	if (open > 0.0) {
		vec3 at = (VIEW_MATRIX * vec4(hero, 1.0)).xyz;
		if (VERTEX.z > at.z + 0.7 && length(VERTEX.xy / -VERTEX.z - at.xy / -at.z) * -at.z < open) discard;
	}
	ALBEDO = colour;
}
