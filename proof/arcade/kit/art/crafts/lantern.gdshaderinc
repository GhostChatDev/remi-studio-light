// Lantern night: dark shapes before glowing air, mist in tiers, a thin rim of light, few colours. art_base.gdshaderinc says what each function is for.

float lantern_lum(vec3 c) {
	return max(art_gray(c), 0.0);
}

#ifdef ART_PLACE
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	float s = mix(p.a, art_cover(uv, 0.0), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.52, art_cover(uv, 1.6))) * art_has_soft;
	vec2 way = vec2(sign(dFdx(uv.x)) * (art_from < 0.0 ? -1.0 : 1.0), -1.0) * px;
	float out_ = 1.0 - art_cover(uv + way * 7.0, 0.8);                                     // open air on the side of the light
	float rim = smoothstep(0.42, 0.95, out_) * (1.0 - 0.75 * thin) * art_has_soft;
	float sl = mix(l, art_sun(uv, 1.0), art_has_soft);
	p.rgb = mix(p.rgb, art_calm(uv, 1.6, p.rgb), 0.8 * art_has_soft);
	float foot = smoothstep(0.55, 1.05, uv.y) * step(uv.y, 1.05);                                // mist lies at the foot of a layer
	return vec4(rim, foot, smoothstep(0.50, 0.80, sl), thin);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	return art_strong(raw, art_colour) * mix(shade, key, l);
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 deep = art_dark * mix(vec3(1.0), shade * 1.6, 0.6);
	vec3 own = c.rgb;
	vec3 o = mix(deep, own * 0.55 + deep * 0.5, art_own * (0.35 + 0.65 * k.z));                     // a memory of its colour where the light lies
	float air = clamp(pow(far, 0.72) * 1.02 * art_haze, 0.0, 0.93);
#if !defined(ART_WLD_EDGE)
	air = max(air, 0.36 * art_haze * smoothstep(0.02, 0.05, far + art_kind(uv).y * 0.05) * (1.0 - art_front));              // the mist begins right behind the people: a dark figure always has something lighter behind him
#endif
	o = mix(o, haze_colour, air);
	o = mix(o, haze_colour * 1.05, k.y * art_mist * mix(0.16, 0.62, far) * (0.75 + 0.5 * art_slow(at * vec2(0.5, 1.4) + vec2(clock * 5.0, 0.0))));
	vec3 light_ = mix(art_rim_now, art_light, 0.25) * mix(0.9, 1.15, far);
	o = mix(o, mix(light_, haze_colour * 1.12, far * 0.7), k.x * art_edge * 0.80 * (1.0 - smoothstep(0.015, 0.05, far)) * (0.55 + 0.45 * art_a(at).a));
	return vec4(o * (0.985 + 0.03 * art_a(at).r), c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	vec3 o = mix(art_dark * 1.25 * mix(vec3(1.0), shade * 1.6, 0.6), art_dark * 0.42, smoothstep(6.0, 210.0, deep));
	o += c * 0.16 * art_own * (1.0 - smoothstep(0.0, 120.0, deep));
	float tier = art_a(at * vec2(0.55, 1.5)).a + deep * 0.0012;                                  // tiers of stone, each a breath lighter on top
	o += haze_colour * 0.075 * mix(1.0, 0.3, smoothstep(30.0, 90.0, deep)) * smoothstep(0.42, 0.50, tier) * (1.0 - smoothstep(0.50, 0.66, tier)) * smoothstep(20.0, 80.0, deep);
	return o * (0.97 + 0.06 * art_a(at).a);
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	float g = lantern_lum(seen);
	vec3 o = mix(seen, haze_colour * (0.55 + 0.75 * g), 0.45);
	o = mix(o, art_dark * 1.1, smoothstep(0.0, 380.0, w.w) * 0.42);
	o += art_rim_now * smoothstep(0.55, 0.95, w.x) * 0.13;
	o = mix(o, mix(art_rim_now, art_light, 0.4), smoothstep(0.35, 0.8, w.y) * 0.7);
	o = mix(o, mix(art_rim_now, art_light, 0.5), smoothstep(0.35, 0.75, w.z) * 0.85);
	o = mix(o, haze_colour * 1.08, exp(-w.w / 26.0) * 0.55 * art_mist * step(0.05, far));               // mist on the far line of the water
	o = mix(o, art_dark, 0.55 * exp(-max(bank, 0.0) / 9.0));
	o = mix(o, haze_colour * 1.15, exp(-pow((bank - 5.0) / 1.6, 2.0)) * 0.5);                             // a thread of light where it touches the bank
	return o;
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	return house > 0.5 ? vec4(mix(art_dark, haze_colour, 0.25), c.a * 0.7) : vec4(mix(haze_colour, art_rim_now, 0.3), c.a * step(0.3, art_gray(c.rgb)) * 0.6);
}
#endif

#ifdef ART_SKY
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float slow = art_slow(at * vec2(0.35, 1.3));
	float t = clamp(y * 1.05 + (slow - 0.5) * 0.10, 0.0, 1.0);
	vec3 o = mix(mix(sky, middle, smoothstep(0.02, 0.62, t)), low, smoothstep(0.40, 0.98, t));
	// a great lantern behind it all: rings of light, each softer than the last
	float halo = exp(-r / 62.0) * 0.55 + exp(-r / 230.0) * 0.52 + exp(-r / 620.0) * 0.30;
	o = mix(o, glow, clamp(halo * art_shine, 0.0, 0.94));
	// clouds are long tiers of mist, dark below and lit on their upper edge
	float bank = smoothstep(0.30, 0.75, cover);
	o = mix(o, mix(cloud_shade, o, 0.40), bank * 0.62);
	float lit_ = smoothstep(0.10, 0.45, cover) * (1.0 - smoothstep(0.45, 0.85, cover)) * smoothstep(0.35, 0.7, light);
	o = mix(o, mix(cloud, glow, exp(-r / 420.0)), lit_ * 0.50);
	float round_ = 1.0 - smoothstep(43.0, 45.5, r);
	o = mix(o, mix(glow, art_light, 0.55), round_ * (1.0 - 0.6 * bank));
	float star = smoothstep(0.10, 0.4, art_gray(c) - art_gray(mix(sky, middle, y))) * step(art_gray(sky), 0.26) * (1.0 - smoothstep(0.05, 0.2, cover)) * smoothstep(120.0, 420.0, r);
	o = mix(o, art_light, star * 0.8);
	return o + (art_hash(px) - 0.5) * 0.008;                                             // no steps in the long run of the colour
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	if (own.b > 0.75) {
		return vec4(mix(add / max(much, 0.001), art_light, 0.3), much * 0.55);
	}
	if (own.b < 0.10) {
		float r = length(q);
		float flame = 1.0 - smoothstep(4.0, 9.0, r / max(fwidth(q.x), 0.0001));
		float a = max(flame, mix(0.45, 1.0, art_lantern(q))) * (pow(max(1.0 - r, 0.0), 2.2) * 0.95);
		return vec4(mix(art_lamp, art_light, max(flame, exp(-r * r * 60.0) * 0.4)), clamp(a * clamp(much * 60.0, 0.0, 1.0) * clamp(own.g * 1.5, 0.0, 1.0) * art_shine, 0.0, 0.95));
	}
	return vec4(mix(mix(art_lamp, art_light, smoothstep(0.3, 0.9, much)), art_dark, art_bars(own, q)), clamp(much * 1.6, 0.0, 1.0));
}

vec4 art_streak(vec3 add, vec2 q, float y) {
	float much = max(add.r, max(add.g, add.b));
	return vec4(mix(art_lamp, art_light, much * 0.4), clamp(much * 1.2, 0.0, 0.85));
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(mix(c.rgb, art_light, 0.4), c.a * 0.8);
	}
	if (kind == 0) {
		return vec4(art_dark, c.a);
	}
	return c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	float g = max(art_gray(c.rgb), max(c.r, max(c.g, c.b)) * 0.80);                 // a red number is not a dark one
	return vec4(mix(art_dark, mix(c.rgb, art_lamp, 0.35) * 1.3, smoothstep(0.25, 0.7, g)), c.a);
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	if (kind > 0.75) {
		return vec4(haze_colour * 1.10, clamp(c.a * 1.9 * art_mist, 0.0, 0.85));
	}
	return kind > 0.25 ? c : vec4(mix(haze_colour, art_dark, 0.25), smoothstep(0.03, 0.22, c.a) * 0.62);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float g = art_gray(raw);
	float keep = smoothstep(0.16, 0.45, max(raw.r, max(raw.g, raw.b)) - min(raw.r, min(raw.g, raw.b)));      // strong and light colours stay a little
	keep = max(keep, smoothstep(0.45, 0.80, g));
	vec3 body = art_dark * 1.15 + mix(vec3(g), raw, 1.0) * mix(0.18, 0.70, keep) * art_own * mix(0.60, 1.60, smoothstep(-0.2, 0.7, l));
	float lit = smoothstep(0.60, 0.78, l);
	body = mix(body, art_strong(raw, 1.2) * 0.80 + rim_colour * 0.06, lit * 1.0 * art_own);
	float eye = smoothstep(0.34, 0.60, g) * smoothstep(0.14, 0.30, distance(calm, raw));                       // small and bright: an eye, a tooth, a buckle
	body = mix(body, mix(raw * 1.25, art_light, 0.35), max(eye, own.a));
	return body;
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	return art_line_figures;
}

vec3 art_line_of(vec3 c, vec3 raw) {
	return art_dark * 0.75;
}
#endif

#ifdef ART_SHOW
#define ART_AURA
#define ART_INNER 0.36
#define ART_SIDE 0.45
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	vec3 own = mix(art_hero, art_foe_rim, art_foe);
	float day = smoothstep(0.50, 0.70, art_gray(art_low_now));                                   // before bright air his colours are lost: there the light on his edge is nearly white, and only round him
	vec3 bright = mix(own, art_light, mix(0.68, 0.97, day));
	float to_light = mix(0.62, 1.0, 1.0 - side);                                                  // full where the lamp or the moon is, less than half on his far side
	float open = smoothstep(0.02, 0.3, c.a) * (1.0 - side);
	vec4 o = c;
	o.rgb = mix(o.rgb, bright * c.a, open * mix(0.90, 0.45, day) * art_rim);
	float glow_ = smoothstep(mix(0.06, 0.10, day), mix(0.42, 0.17, day), most) * mix(0.80, 1.0, day);                          // a soft breath that falls to nothing over five px ...
	float air = max(near * mix(1.0, 0.95, day), glow_) * mix(to_light, 1.0, 0.85 * day) * (1.0 - c.a);                     // ... round a sharp thread of two
	return o + vec4(mix(own, art_light, mix(0.68, 0.97, day)) * air, air);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // a line of light and the glow it leaves
	if (uv.x > 1.5) {
		return vec4(art_heart, c.a * 0.55);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float life = art_life(uv, old, 0.5);
	float in_ = 1.0 - uv.y;                                                                       // 0 at the point of the weapon
	float core = exp(-pow((in_ - 0.045) / (0.018 + 0.016 * heavy), 2.0));
	float glow_ = exp(-max(in_ - 0.03, 0.0) / (0.10 + 0.10 * heavy)) * smoothstep(0.0, 0.03, in_);
	vec3 o = mix(art_heart, art_blow_colour, core);
	return vec4(o, clamp(core + glow_ * 0.62, 0.0, 1.0) * life * mix(1.0, 0.8, dark) * smoothstep(0.0, 0.35, uv.x));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	float r = length(q);
	if (kind == 0) {
		float a = exp(-q.y * q.y * 40.0) * smoothstep(-1.0, 0.7, q.x) * (1.0 - smoothstep(0.75, 0.95, q.x));
		return vec4(mix(art_heart, art_blow_colour, smoothstep(0.5, 1.0, a)), a * (1.0 - age * age));
	}
	if (kind == 1) {
		return vec4(mix(art_dust, art_light, 0.1), exp(-r * r * 3.5) * smoothstep(1.0, 0.7, r) * 0.55 * (1.0 - age));
	}
	float ray = pow(abs(cos(atan(q.y, q.x) * 2.0 + seed)), 24.0);
	float a = exp(-r * r * mix(26.0, 5.0, ray)) + exp(-pow((r - 0.25 - age * 0.6) / 0.05, 2.0)) * 0.6;
	return vec4(mix(art_heart, art_blow_colour, clamp(a, 0.0, 1.0)), clamp(a * 1.2, 0.0, 1.0) * (1.0 - age * age) * smoothstep(1.0, 0.8, r));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {
	vec2 q = (px - vec2(960.0, 560.0)) / vec2(1160.0, 760.0);
	c = mix(c, art_dark * 0.6, smoothstep(0.42, 1.25, dot(q, q)) * 0.55);
	return c * (1.0 + (art_a(px).r - 0.5) * 0.05 * art_grain);
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                                       // with frame: the dark window one looks through
	float in_ = art_from_edge(px);
	return vec4(art_dark * 0.6, 1.0 - smoothstep(art_frame - 4.0, art_frame + 10.0, in_));
}
#endif
