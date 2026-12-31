shader_type spatial;
render_mode cull_back, specular_disabled;
// Walls and roofs: the flat tones of toon.gdshader, and a hole through which one sees the hero when he is behind them (hero, open: house.gd).
uniform vec3 base = vec3(1.0);
uniform vec3 shade = vec3(0.6);
uniform float shines = 0.0;      // 1: a window, its colour whatever the light
uniform vec3 pane : source_color = vec3(0.0);
uniform vec3 hero = vec3(0.0);
uniform float open = 0.0;        // radius of the hole in metres

void fragment() {
	if (open > 0.0 && !IN_SHADOW_PASS) {
		vec3 at = (VIEW_MATRIX * vec4(hero, 1.0)).xyz;
		float beside = length(VERTEX.xy / -VERTEX.z - at.xy / -at.z) * -at.z;
		float grain = mod(floor(FRAGCOORD.x * 0.5) + floor(FRAGCOORD.y * 0.5), 2.0) * 0.5;
		if (VERTEX.z > at.z + 0.7 && beside < open * (1.0 - grain * 0.28)) discard;
	}
	ALBEDO = vec3(1.0);
	EMISSION = pane * shines;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}

void light() {
	float lit = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	if (shines < 0.5) DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? mix(shade, base, smoothstep(0.24, 0.27, lit)) * LIGHT_COLOR / PI : base * LIGHT_COLOR * lit * 0.4 / PI;
}
