shader_type spatial;
render_mode unshaded, shadows_disabled;
// Something woven, or a fruit in it: `weave` 1 is a basket, 0 one plain painted thing.

uniform vec3 colour : source_color = vec3(0.72, 0.50, 0.26);
uniform float weave = 1.0;
uniform vec3 light = vec3(1.0, 0.94, 0.84);

varying vec3 n;

void vertex() {
	n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	float lit = smoothstep(-0.1, 0.55, dot(normalize(n), normalize(vec3(0.4, 0.7, 0.75))));
	vec2 q = UV * vec2(18.0, 9.0);
	float over = mod(floor(q.x) + floor(q.y), 2.0);
	float band = smoothstep(0.0, 0.25, fract(q.y)) * smoothstep(1.0, 0.75, fract(q.y));
	vec3 c = colour * mix(1.0, mix(0.62, 1.12, over) * mix(0.45, 1.0, band), weave);
	float edge = smoothstep(0.42, 0.24, dot(normalize(NORMAL), normalize(VIEW)));          // the dark line of a drawing
	ALBEDO = mix(c * vec3(0.52, 0.46, 0.66), c * light * 1.12, lit) * mix(1.0, 0.22, edge);
}
