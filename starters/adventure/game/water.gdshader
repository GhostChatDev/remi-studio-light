shader_type spatial;
render_mode unshaded, shadows_disabled;
// A drawn sea: one blue, thin white strokes that drift.
uniform vec3 deep : source_color = vec3(0.2, 0.6, 0.8);
uniform vec3 foam : source_color = vec3(1.0);
varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = spot.xz * 0.55;
	float a = sin(p.x * 1.3 + 0.8 * sin(p.y * 0.9 + TIME * 0.5)) + sin(p.y * 2.3 + 1.1 * sin(p.x * 0.7 - TIME * 0.4));
	float line = smoothstep(0.05, 0.035, abs(a - 0.9)) * step(0.2, sin(p.x * 0.6 + p.y * 0.35 + TIME * 0.2));
	float far = clamp(length(spot.xz - CAMERA_POSITION_WORLD.xz) / 90.0, 0.0, 1.0);
	ALBEDO = mix(mix(deep, foam, line * (1.0 - far)), foam, far * 0.55);
}
