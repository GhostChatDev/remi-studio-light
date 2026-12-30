shader_type spatial;
render_mode cull_back, specular_disabled;
// toon.gdshader for a body of many pieces: which one a corner belongs to stands in its colour, and the colours in a table (toon.gd).
// Anime in 3D: flat tones, and a few white touches right beside the line, on the side that looks to the light. The line itself: line.gdshader, laid over it by toon.gd.
uniform vec3 bases[32];
uniform vec3 shades[32];
uniform vec3 lifts[32];
uniform vec3 flats[32] : source_color;      // what shines by itself: the engine turns these colours into what its renderer wants, light() wants the others linear
uniform vec3 rules[32];      // white touches, as round as a face, flat
varying vec3 spot;
varying flat vec3 base;
varying flat vec3 own;
varying flat vec3 shade;
varying flat vec3 lift;
varying flat vec3 rule;

void vertex() {
	spot = VERTEX;
	int i = clamp(int(COLOR.r * 255.0 + 0.5), 0, 31);
	base = bases[i];
	own = flats[i];
	shade = shades[i];
	lift = lifts[i];
	rule = rules[i];
}

void fragment() {
	float white = rule.x;
	ALBEDO = vec3(1.0);
	ROUGHNESS = 1.0;
	NORMAL = normalize(mix(NORMAL, normalize(vec3(NORMAL.x * 0.35, 0.45, 1.0)), rule.y));
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float side = dot(NORMAL, normalize(vec3(-0.55, 0.83, 0.0)));
	float broken = sin(dot(spot, vec3(5.0, 7.5, 4.0))) + 0.6 * sin(dot(spot, vec3(-3.0, 2.0, 7.0)) + 1.7);
	float bent = fwidth(rim);                       // on a flat side there is no edge to touch
	float touch = step(0.70, rim) * step(rim, 0.70 + clamp(bent * 2.2, 0.0, 0.16)) * step(0.5, side) * step(0.35, broken) * step(0.004, bent) * white;
	EMISSION = rule.z > 0.5 ? own : vec3(touch * 0.85);
	METALLIC = 0.0;
}

void light() {
	float white = rule.x;
	float lit = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float far = LIGHT_IS_DIRECTIONAL ? 1.0 : 0.0;
	vec3 tone = mix(shade, base, smoothstep(0.24, 0.27, lit));
	tone = mix(tone, lift, 0.45 * white * smoothstep(0.86, 0.88, lit));
	if (rule.z < 0.5) DIFFUSE_LIGHT += far > 0.5 ? tone * LIGHT_COLOR / PI * 1.0 : base * LIGHT_COLOR * lit * 0.4 / PI;
}
