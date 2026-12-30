shader_type spatial;
render_mode unshaded, shadows_disabled;
// The drawn sea of water.gdshader, and it mirrors: `mirror` is the picture of a second camera under the surface (air.gd). Small waves push it about.
uniform sampler2D mirror : source_color, filter_linear, repeat_disable;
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
	float off = length(spot.xz - CAMERA_POSITION_WORLD.xz);
	float far = clamp(off / 90.0, 0.0, 1.0);
	vec2 push = vec2(sin(spot.z * 3.1 + TIME * 1.3 + sin(spot.x * 1.7)), sin(spot.x * 2.3 - TIME * 1.1 + sin(spot.z * 4.3))) * vec2(0.006, 0.010) * clamp(12.0 / off, 0.1, 1.0);
	vec3 seen = texture(mirror, clamp(vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + push, 0.002, 0.998)).rgb;
	float flat_way = 1.0 - clamp(normalize(CAMERA_POSITION_WORLD - spot).y, 0.0, 1.0);      // flat over the water one sees the mirror, straight down the deep
	vec3 body = mix(deep, seen, 0.15 + 0.6 * pow(flat_way, 2.0));
	ALBEDO = mix(mix(body, foam, line * (1.0 - far)), foam, far * 0.35);
}
