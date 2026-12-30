shader_type spatial;
// Skin and cloth of a RigBody3: soft light in two steps, a warm shadow edge, a rim against the dark, a weave on cloth, a flash when hit.
render_mode cull_disabled, diffuse_burley;

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(0.75, 0.85, 1.0, 1.0);
uniform float rim : hint_range(0.0, 2.0) = 0.55;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 shadow_tint : source_color = vec4(0.30, 0.26, 0.38, 1.0);
uniform float steps : hint_range(0.0, 1.0) = 0.65;   // 0 = soft light, 1 = drawn light
uniform float shine : hint_range(0.0, 1.0) = 0.0;     // 1 = metal body

varying float glow;
varying float open_fold;

void vertex() {
	glow = UV.x;
	open_fold = UV.y;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) {
		n = -n;
	}
	NORMAL = n;
	vec3 c = COLOR.rgb * COLOR.rgb * 0.18 + COLOR.rgb * 0.70;
	c *= tint.rgb * mix(0.55, 1.0, open_fold);
	ALBEDO = mix(c, flash_color.rgb, flash);
	ROUGHNESS = mix(0.95, 0.35, shine);
	METALLIC = 0.0;
	SPECULAR = mix(0.15, 0.5, shine);
	float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.2);
	// light from behind and above draws the edge of the body, never its underside
	float above = clamp((mat3(INV_VIEW_MATRIX) * n).y * 0.6 + 0.55, 0.0, 1.0);
	EMISSION = rim_color.rgb * edge * rim * above * (0.25 + c) + c * glow * 2.2 + flash_color.rgb * flash * 0.8;
}

void light() {
	float raw = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float drawn = smoothstep(0.44, 0.56, raw) * 0.78 + smoothstep(0.74, 0.90, raw) * 0.22;
	float soft = raw * raw;
	float lit = mix(soft, drawn, steps) * ATTENUATION;
	vec3 shade = mix(shadow_tint.rgb, vec3(1.0), lit);
	DIFFUSE_LIGHT += shade * LIGHT_COLOR / PI * ATTENUATION;
	vec3 h = normalize(VIEW + LIGHT);
	float s = pow(max(dot(NORMAL, h), 0.0), mix(14.0, 70.0, shine));
	SPECULAR_LIGHT += LIGHT_COLOR * s * mix(0.015, 0.6, shine) * lit;
}
