shader_type spatial;
render_mode cull_back, specular_disabled;
// Painted clay: the colour lies in the points, alpha 0 lights by itself. Soft light in two tones, cool shade, a bright edge toward the sky.
uniform vec3 shade : source_color = vec3(0.46, 0.42, 0.66);
uniform vec3 edge : source_color = vec3(1.0, 0.80, 0.55);
uniform float edge_strong = 0.55;
uniform float flash = 0.0;
varying float own;
void fragment() {
	own = 1.0 - COLOR.a;
	vec3 c = pow(COLOR.rgb, vec3(0.62)) * vec3(0.92, 0.90, 0.90);     // the points hold it darker than it was named
	ALBEDO = c;
	ROUGHNESS = 1.0;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * clamp(dot(NORMAL, normalize(vec3(-0.6, 0.7, -0.1))), 0.0, 1.0);
	EMISSION = c * own * 0.9 + c * edge * rim * edge_strong * 2.0 + vec3(flash);
}
void light() {
	float l = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		float lit = smoothstep(-0.10, 0.55, l) * 0.65 + smoothstep(0.05, 0.16, l) * 0.35;
		DIFFUSE_LIGHT += mix(shade * 0.62, LIGHT_COLOR / PI, lit * ATTENUATION);
	} else DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * clamp(l * 0.6 + 0.4, 0.0, 1.0) / PI;
}
