shader_type spatial;
render_mode cull_back, specular_disabled;
// A skin that was painted flat (tools/painted of the studio): light in two tones, the side to the sun warm, the other cool. The paint itself stays as it is.
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform vec3 warm : source_color = vec3(1.0, 0.95, 0.82);
uniform vec3 cool : source_color = vec3(0.62, 0.62, 0.86);

void fragment() {
	vec3 c = texture(skin, UV).rgb;
	ALBEDO = c;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float side = dot(NORMAL, normalize(vec3(-0.55, 0.83, 0.0)));
	EMISSION = c * smoothstep(0.62, 0.72, rim) * step(0.45, side) * 0.35;      // a soft touch of light beside the line
}

void light() {
	float lit = clamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, 0.0, 1.0) * mix(0.55, 1.0, ATTENUATION);
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? mix(cool * 0.78, warm * 1.06, smoothstep(0.47, 0.55, lit)) * LIGHT_COLOR / PI : LIGHT_COLOR * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * 0.4 / PI;
}
