// Gouache by night: thick matt paint in a few bold tones, the edge of each broken by a hard dry brush, warm light against cold dark. art_base.gdshaderinc says what each function is for.

float gouache_hairs(vec2 at) {                                           // the marks of the brush: long, slanted
	return art_b(vec2(at.x * 0.86 + at.y * 0.42, at.y * 1.05 - at.x * 0.36)).g;
}

// A brush goes with the thing: down along posts and walls, in short dabs over leaves, slanted over the rest.
float gouache_along(vec2 at, vec2 kind, float far) {
	float down = art_b(vec2(at.y * 0.62, at.x * 1.15 + at.y * 0.05)).g;
	float dab = art_b(art_a(at * 0.55).a > 0.5 ? vec2(at.x * 1.5 + at.y * 1.1, at.y * 1.5 - at.x * 1.1) : vec2(at.x * 1.5 - at.y * 1.0, at.y * 1.5 + at.x * 1.0)).g;
	float flat_ = art_b(vec2(at.x * 0.60 + at.y * 0.10, at.y * 1.1)).g;
	return mix(mix(dab, down, kind.x), flat_, smoothstep(0.20, 0.45, far));
}

vec3 gouache_tone(vec3 t, float n, vec3 dark_, vec3 light_) {              // n: 0 dark, 1 middle, 2 light
	vec3 a = mix(t * 0.50, dark_ * (0.55 + art_gray(t)), 0.58);
	vec3 c = mix(t * 1.25 * light_, light_ * 0.95, 0.16);
	return n < 1.0 ? mix(a, t * mix(dark_, light_, 0.45) * 1.10, n) : mix(t * mix(dark_, light_, 0.45) * 1.10, c, n - 1.0);
}

#ifdef ART_PLACE
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
#if defined(ART_WLD_EDGE)
	float brush_ = art_b(vec2(at.x * 0.55, at.y * 1.2)).g;                          // along the way
#else
	float brush_ = gouache_along(at, kind, far);
#endif
	float slow = art_a(at * 1.5).a;
	vec2 bend = (vec2(slow, art_a(at.yx * 1.5 + 77.0).a) - 0.5) * art_wander * mix(2.0, 0.8, kind.x) * px;
	float s = mix(p.a, art_cover(uv + bend, 0.5 + 0.6 * far + 0.8 * kind.y), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.50, art_cover(uv, 1.7))) * art_has_soft;
	float d = ART_FAR(s, 0.46) + (brush_ - 0.5) * mix(4.5, 2.0, kind.x) * art_grain;
	p.a = max(smoothstep(-0.8, 0.8, d), p.a * thin);
	float sl = mix(l, art_sun(uv + bend, 1.0 + 0.9 * far), art_has_soft);
	sl += (brush_ - 0.5) * mix(0.26, 0.12, far) * art_grain;                      // the brush runs dry at the edge of a tone
	float n = smoothstep(-0.8, 0.8, ART_FAR(sl, 0.36)) + smoothstep(-0.8, 0.8, ART_FAR(sl, 0.60));
	n = max(n - 1.25 * smoothstep(0.30, 0.60, seam * (0.65 + 0.7 * brush_)) * (1.0 - far), 0.0);              // joints and frames: one stroke of the dark tone
	vec3 calm = art_calm(uv, mix(2.4, 1.0, kind.x), p.rgb);
	p.rgb = mix(p.rgb, calm, 0.88 * art_has_soft);
	l = clamp(n * 0.5, 0.0, 1.0);
	return vec4(n, brush_, thin, sl);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	return gouache_tone(art_strong(raw, art_colour), l * 2.0, shade, min(key, vec3(1.12)));
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 o = mix(c.rgb, haze_colour * mix(0.80, 1.10, l), clamp(far * 0.85 * art_haze, 0.0, 0.88));      // distance is a colour, mixed on the plate
	o = art_strong(o, 1.0 + 0.25 * far);
	// the last touch: a few strokes of nearly pure light
	float top = smoothstep(0.70, 0.86, k.w) * smoothstep(0.50, 0.62, k.y) * (1.0 - k.z) * (1.0 - 0.85 * art_kind(uv).y);                      // not on reeds: there it would be one pale patch
	o = mix(o, art_light * mix(key, vec3(1.0), 0.3), top * art_edge * 0.55 * (1.0 - far));
	return vec4(o * (1.0 + (k.y - 0.5) * 0.12 * art_grain), c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	float brush_ = art_b(at * vec2(0.42, 1.25)).g;
	float slow = art_a(at * vec2(0.45, 0.9)).a;
	float tone = slow + (brush_ - 0.5) * 0.30 - deep * 0.0011;
	float n = smoothstep(0.30, 0.33, tone) + smoothstep(0.52, 0.55, tone);
	n *= 0.35 + 0.65 * art_steps(smoothstep(0.02, 0.30, art_gray(c) + (brush_ - 0.5) * 0.10), 3.0, 0.10);                // the damp earth of a bank, laid on with the same brush
	vec3 t = mix(vec3(0.60, 0.34, 0.30), art_strong(c, 1.3) * 1.2, 0.30) * art_colour * 0.9;
	vec3 o = gouache_tone(t, n, shade * 0.72, key * 0.80);
	o = mix(o, art_dark * 1.1, smoothstep(120.0, 430.0, deep) * 0.72);
	return o * (1.0 + (brush_ - 0.5) * 0.14 * art_grain);
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	float brush_ = art_b(vec2(at.x * 0.50, at.y * 1.5)).g;
	vec3 deep = mix(art_sky_now, art_dark, 0.35);
	vec3 o = mix(mix(haze_colour, seen, 0.45), mix(deep, seen, 0.30), smoothstep(10.0, 260.0, w.w + (brush_ - 0.5) * 90.0));
	// short flat strokes, side by side
	float high = mix(16.0, 9.0 + w.w * 0.05, far);
	float n = floor(w.w / high);
	float x = at.x / (1.0 + w.w * 0.004) + n * 137.0 + clock * (6.0 + mod(n * 3.7, 5.0));
	float a = art_a(vec2(x * 0.55, n * 47.0)).a + (brush_ - 0.5) * 0.18;
	float row_ = smoothstep(0.10, 0.22, fract(w.w / high)) * (1.0 - smoothstep(0.62, 0.80, fract(w.w / high)));
	o = mix(o, art_strong(mix(art_low_now, haze_colour, 0.45), 1.15) * key, smoothstep(0.56, 0.59, a) * row_ * 0.75);
	o = mix(o, deep * 0.72, smoothstep(0.40, 0.37, a) * row_ * 0.55 * smoothstep(20.0, 120.0, w.w));
	o = mix(o, art_light * key, smoothstep(0.42, 0.55, w.y));
	o = mix(o, mix(art_glow_now, art_light, 0.3), smoothstep(0.30, 0.50, w.z + (brush_ - 0.5) * 0.4) * 0.92);
	o = mix(o, art_dark, (1.0 - smoothstep(5.0, 7.0, bank + (brush_ - 0.5) * 9.0)) * 0.62);
	return o * (1.0 + (brush_ - 0.5) * 0.10 * art_grain);
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	float brush_ = art_b(vec2(at.x * 0.50, at.y * 1.5)).g;
	if (house > 0.5) {
		return vec4(mix(art_strong(c.rgb, 1.2), haze_colour, 0.30), step(0.30, c.a + (brush_ - 0.5) * 0.35) * 0.65);
	}
	float light_ = step(0.40, art_gray(c.rgb));
	return vec4(mix(art_dark, art_strong(mix(art_low_now, haze_colour, 0.45), 1.15) * key, light_), step(0.17, c.a + (brush_ - 0.5) * 0.12) * mix(0.35, 0.75, light_));
}
#endif

#ifdef ART_SKY
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float brush_ = art_b(vec2(at.x * 0.55 + at.y * 0.30, at.y * 1.0 - at.x * 0.22)).g;
	float slow = art_slow(at * vec2(0.8, 1.4));
	// tones side by side, not one that runs: each a stroke wide
	float t = y + (slow - 0.5) * 0.24 + (brush_ - 0.5) * 0.10 * art_grain;
	t = art_steps(t, art_tones, 0.18);
	vec3 o = mix(mix(sky, middle, smoothstep(0.08, 0.60, t)), low, smoothstep(0.50, 0.98, t));
	o = art_strong(o, art_colour * 1.05);
	// rings of light round sun and moon
	float ring = r + (brush_ - 0.5) * 34.0 * art_grain;
	o = mix(o, glow, 0.20 * (1.0 - smoothstep(196.0, 204.0, ring)));
	o = mix(o, glow, 0.30 * (1.0 - smoothstep(108.0, 114.0, ring)));
	o = mix(o, mix(glow, art_light, 0.5), 1.0 - smoothstep(45.0, 47.0, r + (brush_ - 0.5) * 5.0));
	float star = smoothstep(0.10, 0.30, art_gray(c) - art_gray(mix(sky, middle, y))) * step(art_gray(sky), 0.34) * (1.0 - smoothstep(0.05, 0.2, cover)) * smoothstep(110.0, 220.0, r);
	o = mix(o, art_light, star);
	float card = smoothstep(0.42, 0.50, cover + (brush_ - 0.5) * 0.24 * art_grain);
	float ll = light + (brush_ - 0.5) * 0.26 * art_grain;
	vec3 body = mix(cloud_shade, mix(cloud_shade, cloud, 0.55), smoothstep(0.30, 0.34, ll));
	body = mix(body, mix(cloud, art_light, 0.25), smoothstep(0.56, 0.60, ll));
	o = mix(o, art_strong(body, art_colour), card);
	return o * (1.0 + (brush_ - 0.5) * 0.09 * art_grain);
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	float brush_ = gouache_hairs(px);
	if (own.b > 0.75) {
		return vec4(mix(art_lamp, art_light, 0.5), smoothstep(0.05, 0.11, much + (brush_ - 0.5) * 0.10) * 0.10);
	}
	if (own.b < 0.10) {
		float r = length(q) + (brush_ - 0.5) * 0.20 * art_grain;
		float a = pow(1.0 - art_steps(clamp(r, 0.0, 1.0), 9.0, 0.45), 1.8) * 0.66 * art_lantern(q);          // dabs of the brush that get thinner outwards, one shape, no rings
		a = max(a, 1.0 - smoothstep(6.0, 8.0, length(q) / max(fwidth(q.x), 0.0001) + (brush_ - 0.5) * 4.0));
		return vec4(mix(art_heart, art_lamp, 1.0 - smoothstep(0.1, 0.9, r)), a * clamp(much * 14.0, 0.0, 1.0) * clamp(own.g * 1.4, 0.0, 1.0) * art_shine);
	}
	float a = smoothstep(0.10, 0.18, much);
	return vec4(mix(mix(art_heart, art_lamp, smoothstep(0.32, 0.38, much)), art_light, smoothstep(0.62, 0.70, much)), a) * vec4(mix(vec3(1.0), art_dark, art_bars(own, q)), 1.0);
}

vec4 art_streak(vec3 add, vec2 q, float y) {
	float much = max(add.r, max(add.g, add.b));
	return vec4(mix(art_heart, art_lamp, step(0.36, much)), smoothstep(0.13, 0.17, much) * 0.85);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(mix(c.rgb, art_light, 0.45), c.a);
	}
	if (kind == 2) {
		return vec4(art_light, (1.0 - smoothstep(0.75, 0.95, length(q))) * (own.w < 0.9 ? 1.0 : 0.35));
	}
	return c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	return vec4(art_strong(c.rgb, 1.25), smoothstep(0.25, 0.60, c.a) * min(c.a * 1.5, 1.0));
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	float brush_ = gouache_hairs(at);
	if (kind > 0.75) {
		return vec4(art_strong(haze_colour * 1.12, 1.15), smoothstep(0.06, 0.16, c.a + (brush_ - 0.5) * 0.10) * 0.36 * art_mist);
	}
	return vec4(kind > 0.25 ? c.rgb : mix(haze_colour, art_light * key, 0.30 + 0.15 * brush_), kind > 0.25 ? c.a : art_puff(c.a + (brush_ - 0.5) * 0.04, at, q) * 0.92);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.12, 0.26, distance(calm, raw));
	vec3 t = art_strong(mix(calm, raw, fine), art_colour * 1.08);
	float brush_ = gouache_hairs(at.xy * vec2(1.0, -1.0) * 300.0);
	float ll = l + (brush_ - 0.5) * 0.20 * art_grain;
	float tone = smoothstep(-0.03, 0.01, ll) + smoothstep(0.42, 0.46, ll);
	vec3 o = gouache_tone(t, tone, shade_colour * 0.92, min(key_colour, vec3(1.12)));
	o = mix(o, art_light * mix(key_colour, vec3(1.0), 0.4), smoothstep(0.80, 0.84, ll) * 0.55 * art_edge * (1.0 - fine));
	o = mix(o, art_dark * 0.8, smoothstep(0.24, 0.12, art_gray(raw)) * 0.88);
	o *= 1.0 + (brush_ - 0.5) * 0.12 * art_grain * (1.0 - fine);
	return mix(o, raw * 1.25 + 0.1, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	return art_line_figures;
}

vec3 art_line_of(vec3 c, vec3 raw) {                                  // no line but a darker, colder paint at the edge
	return mix(art_dark, raw * 0.40, 0.45);
}
#endif

#ifdef ART_SHOW
#define ART_INNER 0.80
#define ART_SIDE 1.25
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	float brush_ = gouache_hairs(at);
	vec3 rim = mix(art_hero, art_foe_rim, art_foe);
	vec4 o = c;
	float open = smoothstep(0.02, 0.3, c.a) * (1.0 - side);
	o.rgb = mix(o.rgb, mix(rim, art_light, 0.45) * c.a, smoothstep(0.35, 0.65, open + (brush_ - 0.5) * 0.5) * art_rim);      // one bold stroke on the side of the light
	float dark = clamp(max(near, most * smoothstep(0.35, 0.55, brush_)), 0.0, 1.0) * (1.0 - c.a);                                                                 // and the ground repainted dark round him
	return o + vec4(art_dark * mix(1.0, 0.45, art_bright()) * dark, dark);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // three strokes of thick paint side by side, dry at the end
	if (uv.x > 1.5) {
		return vec4(art_blow_colour, 0.0);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(uv.x, 0.0, 1.0);
	float brush_ = art_b(vec2(uv.x * 130.0, uv.y * 210.0)).g;
	float low = mix(0.86, 0.38 - 0.16 * heavy, smoothstep(0.0, 0.8, x));
	float in_ = (uv.y - low) / (0.99 - low);
	float dry = mix(0.75, 0.0, smoothstep(0.0, 0.75, x)) + (1.0 - clamp(in_, 0.0, 1.0)) * 0.35;                                    // young at the end of the sweep: wet; at the start: dry
	float body = smoothstep(0.0, 0.04, in_) * (1.0 - smoothstep(0.96, 1.0, in_)) * smoothstep(dry - 0.10, dry + 0.05, brush_ + 0.12);
	float life = smoothstep(0.35, 0.5, art_life(uv, old, brush_));
	vec3 o = mix(mix(art_heart, art_dark, 0.35), art_heart, smoothstep(0.30, 0.36, in_ + (brush_ - 0.5) * 0.2));
	o = mix(o, mix(art_blow_colour, blade, 0.1), smoothstep(0.66, 0.72, in_ + (brush_ - 0.5) * 0.2));
	return vec4(o, body * life * mix(1.0, 0.85, dark));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	float brush_ = art_b(q * vec2(30.0, 90.0) + seed * 500.0).g;
	if (kind == 0) {                                                                                                                   // one touch of a flat brush
		float a = step(abs(q.x), 0.95) * step(abs(q.y), 0.42 * (1.0 - age * 0.7)) * smoothstep(0.35, 0.5, brush_ + 0.5 + q.x * 0.35 - age * 0.5);
		return vec4(seed < 0.55 ? art_heart : art_blow_colour, a);
	}
	if (kind == 1) {
		float r = length(q) + (brush_ - 0.5) * 0.35;
		return vec4(mix(art_dust * 0.72, art_dust, step(q.y, -0.05 + (brush_ - 0.5) * 0.4)), (1.0 - smoothstep(0.66, 0.74, r)) * step(age, 0.5 + 0.45 * seed) * 0.92);
	}
	float r = length(q);
	float ray = abs(fract((atan(q.y, q.x) + seed * 6.28) * 1.2732) * 2.0 - 1.0);                                                                 // 8 strokes
	float a = smoothstep(0.55, 0.65, ray + (brush_ - 0.5) * 0.3) * step(0.18 + age * 0.75, r) * step(r, 0.95);
	float ball = step(r + (brush_ - 0.5) * 0.12, 0.34 * (1.0 - age * 1.3));
	return vec4(mix(art_heart, art_blow_colour, max(ball, step(r, 0.6))), max(a, ball));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {                              // matt: nothing is quite black or white, strong colours a little stronger
	c = mix(vec3(0.035, 0.030, 0.055), vec3(0.985, 0.970, 0.945), clamp(c, vec3(0.0), vec3(1.0)));
	vec4 a = art_a(px * 1.2);
	c *= 1.0 + (a.r - 0.5) * 0.05 * art_grain;
	vec2 q = (px - vec2(960.0, 540.0)) / vec2(1250.0, 860.0);
	return c * mix(1.0, 0.78, smoothstep(0.35, 1.1, dot(q, q)));
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                                 // with frame: the paint stops in dry strokes
	float brush_ = art_b(px * vec2(0.55, 1.0)).g;
	float edge = art_from_edge(px) + (brush_ - 0.5) * 26.0 * step(0.5, art_frame);
	return vec4(art_paper, 1.0 - smoothstep(art_frame - 1.0, art_frame + 1.5, edge));
}
#endif
