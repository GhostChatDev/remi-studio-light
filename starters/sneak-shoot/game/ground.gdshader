shader_type spatial;
render_mode cull_back, specular_disabled;
// Red sand: patches, wind ripples, cracks, a beaten path, dark under the rocks. near.r: how far the next wall is, near.g: the path.
uniform sampler2D near : filter_linear, repeat_disable;
uniform vec2 size = vec2(32.0, 42.0);
uniform vec3 shade : source_color = vec3(0.46, 0.42, 0.66);
uniform vec3 sand : source_color = vec3(0.78, 0.50, 0.34);
uniform vec3 pale : source_color = vec3(0.90, 0.68, 0.48);
uniform vec3 dark : source_color = vec3(0.60, 0.34, 0.27);
varying vec3 spot;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = spot.xz; vec2 k = texture(near, p / size).rg;
	float big = n(p * 0.35) * 0.6 + n(p * 1.1) * 0.3 + n(p * 3.1) * 0.1;
	vec3 c = mix(sand, pale, smoothstep(0.46, 0.50, big) * 0.55);
	c = mix(c, dark, smoothstep(0.35, 0.31, big) * 0.45);
	c = mix(c, pale, smoothstep(0.45, 0.60, k.g + (n(p * 2.3) - 0.5) * 0.35) * 0.60);
	float wave = sin(p.y * 7.0 + p.x * 1.6 + n(p * 0.9) * 9.0);
	c *= 1.0 - 0.07 * smoothstep(0.55, 0.85, wave) * smoothstep(0.42, 0.52, big);
	vec2 q = p * 0.9 + n(p * 1.7) * 0.7; vec2 cell = floor(q); float a = 9.0, b = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) { vec2 o = cell + vec2(float(x), float(y)); float d = distance(q, o + vec2(h(o), h(o + 7.7))); if (d < a) { b = a; a = d; } else if (d < b) b = d; }
	c *= 1.0 - 0.28 * smoothstep(0.045, 0.015, b - a) * smoothstep(0.40, 0.33, big);
	float dot_ = h(floor(p * 13.0)); c *= dot_ > 0.985 ? 0.72 : dot_ < 0.012 ? 1.14 : 1.0;
	c *= mix(0.62, 1.0, smoothstep(0.30, 0.95, k.r));
	ALBEDO = c; ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += mix(shade * 0.55, LIGHT_COLOR / PI, ATTENUATION);
	else DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * clamp(dot(NORMAL, LIGHT) * 0.7 + 0.3, 0.0, 1.0) / PI;
}
