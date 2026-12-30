shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
// The thin dark line round every part of a figure, in a dark tone of its own colour. It gets thin where light falls on it.

uniform sampler2D paint : filter_linear_mipmap, repeat_disable;
uniform float thick = 0.0058;                // body heights
uniform float under = 0.125;                 // body heights
uniform float floor_y = -9.0;                // the floor under him, body heights: no cloth is drawn below it (PntSolve.floor_at)
uniform vec3 key_way = vec3(0.45, 0.66, 0.78);

void vertex() {
	vec3 n = normalize(NORMAL);
	float lit = dot(n, normalize(key_way));
	VERTEX += n * thick * COLOR.r * 2.0 * mix(1.15, 0.55, smoothstep(0.1, 0.9, lit));
	float low = floor_y + 0.55 * max(VERTEX.z, 0.0) / 2.8;
	VERTEX.y = mix(VERTEX.y, max(VERTEX.y, low + 0.004), step(0.3, UV2.y));
	// a leg stays under its cloth: it goes a little further from the eye, which changes nothing but what hides what
	vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX += normalize(VERTEX - eye) * UV2.x * under + normalize(VERTEX - eye) * 0.02 * step(COLOR.r, 0.01);      // no line, then no edge of a lid either
}

void fragment() {
	vec3 c = texture(paint, UV).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, 1.35) * vec3(0.27, 0.22, 0.27) + vec3(0.03, 0.012, 0.03);
	c = mix(c, vec3(0.45, 0.25, 0.10), COLOR.a * 0.6);
	c = clamp(c, 0.0, 1.0);
	ALBEDO = c;
}
