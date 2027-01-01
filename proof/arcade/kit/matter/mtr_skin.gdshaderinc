// The arm that is matter, for a body with depth (mtr_arm.gdshader) and for a flat picture of one (mtr_flat.gdshader): one painted sheet laid round it, the light of its roundness, the creeping border.

uniform sampler2D skin : repeat_enable, filter_linear_mipmap;      // rgb as painted; a: how high it stands (the border runs along it)
uniform float share = 0.0;                  // 0 skin and sleeve, 1 all matter: where the border stands is MtrRules.border()
uniform float border = 1.95;                // u from which on it is matter: 0 elbow, 1 wrist
uniform float jag = 0.55;                   // parts of a forearm by which the border is uneven
uniform float runs = 0.0;                   // how far the pattern has run to the fingers, in sheets
uniform float moving = 0.0;                 // 1: two sheets run through each other, or one would see a tape going by
uniform vec3 key = vec3(-0.42, 0.72, 0.55); // where the light comes from: right, up, to us
uniform float form = 0.6;
uniform float gloss = 0.5;
uniform vec3 rim = vec3(0.1, 0.2, 0.4);
uniform float rim_much = 0.4;
uniform vec3 pale = vec3(1.0);              // its lightest tone: the glint, and
uniform float edge = 1.0;                   // the bright seam along the border
uniform vec3 room = vec3(1.0);              // the light of the place, what shines by itself already taken out

const float LONG_ = 1.9;                    // the sheet is so many forearms long

vec4 sheet_at(vec2 uv, vec2 dx, vec2 dy) {
	vec4 a = textureGrad(skin, uv - vec2(runs, 0.0), dx, dy);
	if (moving > 0.5) {
		vec4 b = textureGrad(skin, uv * vec2(1.0, 1.0) + vec2(0.37 - runs * 0.5, 0.31), dx, dy);
		a = mix(a, b, smoothstep(-0.25, 0.25, b.a - a.a));
	}
	return a;
}

// u along the arm, round_ once round it (0 to 1); n: how it looks, right, up, to us. w below 0: still skin.
vec4 matter(float u, float round_, vec2 dx, vec2 dy, vec3 n) {
	vec2 uv = vec2(u / LONG_, round_);
	vec4 s = sheet_at(uv, dx / vec2(LONG_, 1.0), dy / vec2(LONG_, 1.0));
	float past = u + (textureGrad(skin, uv, dx, dy).a - 0.5) * jag - border;      // the border does not run with the pattern
	vec3 l = normalize(key);
	float side = 1.0 - clamp(n.z, 0.0, 1.0);
	vec3 c = s.rgb * mix(1.0, mix(0.42, 1.16, smoothstep(-0.55, 0.75, dot(n, l))), form);
	c = mix(c, rim, rim_much * smoothstep(0.42, 0.92, side));
	c = mix(c, pale, gloss * 0.85 * smoothstep(0.945, 0.985, dot(n, normalize(l + vec3(0.0, 0.0, 1.0))) + 0.05 * (s.a - 0.5)));
	c = mix(c, pale, edge * 0.9 * (1.0 - smoothstep(0.0, 0.07, past)));
	return vec4(c * room, past);
}
