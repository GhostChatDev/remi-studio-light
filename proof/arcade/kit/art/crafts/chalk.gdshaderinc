// Chalk and charcoal on dark paper: the shade is the paper itself, tones are rubbed on with the flat of the chalk, and bright strokes stand only where the light is. art_base.gdshaderinc says what each function is for.

// How much chalk stays on the tooth of the paper: much 0 to 1. The rubbed part is even, the drawn part catches only the hills.
#define ART_STICK(c) chalk_colour(c, 1.1)
float chalk_on(float much, float tooth, float rubbed) {
	float drawn = smoothstep(-0.04, 0.34, much * 1.12 - (1.0 - tooth) * 0.95);
	return mix(drawn, much, rubbed);
}

vec3 chalk_colour(vec3 raw, float much) {                              // a stick of chalk of that colour: light, a little gray
	vec3 t = art_strong(raw, much);
	float top = max(max(t.r, max(t.g, t.b)), 0.04);
	return mix(t / top, art_light, 0.20 * smoothstep(0.1, 0.5, top)) * mix(0.62, 0.95, smoothstep(0.10, 0.50, top));
}

#ifdef ART_PLACE
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	float slow = art_a(at * 2.6).a;
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
	vec2 bend = (vec2(slow, art_a(at.yx * 2.6 + 77.0).a) - 0.5) * art_wander * mix(2.0, 0.9, kind.x) * px;
	float s = mix(p.a, art_cover(uv + bend, 0.5 + 1.2 * far + 1.8 * kind.y), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.52, art_cover(uv, 1.6))) * art_has_soft;
	float d = ART_FAR(s, 0.48);
	float tooth = art_b(at * 0.92).a;
	// the line stands on the side of the light, and is pressed harder there
	vec2 way = vec2(sign(dFdx(uv.x)) * (art_from < 0.0 ? -1.0 : 1.0), -1.0) * px;
	float open = 1.0 - smoothstep(0.30, 0.70, art_cover(uv + way * 6.0, 0.8));
	float w = art_line_wide * mix(1.0, 0.4 + 1.3 * slow, art_line_swell) * mix(0.42, 1.25, open) * (1.0 - 0.55 * far) * art_breath(slow);
	float line = (1.0 - smoothstep(w * 0.45, w * 0.95, abs(d - w * 0.45))) * mix(0.42, 1.0, open) * (1.0 - thin) * mix(1.0, 0.75 * smoothstep(0.40, 0.65, slow), kind.y);
	line = max(line, thin * p.a * mix(0.75, 0.40, kind.y));
	float sl = mix(l, art_sun(uv + bend, 1.2 + 1.0 * far), art_has_soft);
	float d2 = ART_FAR(sl, 0.52);
	line = max(line, (1.0 - smoothstep(0.6, 2.2, abs(d2))) * 0.45 * smoothstep(0.45, 0.6, slow) * (1.0 - far) * step(4.0, d) * (1.0 - 0.8 * kind.y));
	p.rgb = mix(p.rgb, art_calm(uv, mix(1.8, 1.0, kind.x), p.rgb), 0.8 * art_has_soft);
	l = mix(l, sl, 0.75) * (1.0 - 0.75 * seam);                                                      // a joint is where the chalk did not go
	p.a = max(smoothstep(-0.9, 0.9, d), p.a * thin);
	return vec4(line, tooth, thin, 0.0);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	return raw;
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 stick = chalk_colour(p.rgb, art_colour) * min(key, vec3(1.05));
	float bright = clamp(art_gray(p.rgb) * 1.7, 0.25, 1.0);
	float strokes = art_b(vec2(at.x * 0.62 + at.y * 0.62, at.y * 0.95 - at.x * 0.62)).g;                         // the way the hand went
	float much = smoothstep(0.24, 0.92, l) * bright * art_wash * (0.72 + 0.62 * strokes) + 0.05;
	much *= mix(1.0, 0.62, far);
	float on = chalk_on(clamp(much, 0.0, 1.0), k.y, mix(0.42, 0.80, far));
	vec3 page = art_paper * mix(1.0, 0.72, 1.0 - far);                                                                // near things are blacker: charcoal under the chalk
	page = mix(page, mix(art_paper, haze_colour, 0.42) * 0.95, far * 0.70);
	vec3 o = mix(page, mix(stick, haze_colour * 1.05, far * 0.62), on * mix(0.88, 0.50, far));
	float line = chalk_on(clamp(k.x, 0.0, 1.0), k.y, 0.18);
	o = mix(o, mix(mix(stick, art_light, 0.62), haze_colour * 1.1, far * 0.70), line * mix(0.95, 0.50, far));
	return vec4(o, c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	float tooth = art_b(at * 0.92).a;
	float strokes = art_b(vec2(at.x * 0.5 - at.y * 0.35, at.y * 1.1 + at.x * 0.15) * 0.9).g;
	float slow = art_a(at * vec2(0.5, 0.9)).a;
	float much = (1.0 - smoothstep(0.0, 150.0, deep)) * 0.42 * (0.5 + strokes) + smoothstep(0.50, 0.72, slow) * 0.26 * strokes * (1.0 - smoothstep(200.0, 420.0, deep));
	vec3 stick = chalk_colour(mix(vec3(0.72, 0.50, 0.36), c, 0.4), art_colour) * min(key, vec3(1.0));
	return mix(art_paper * mix(0.80, 0.48, smoothstep(0.0, 330.0, deep)), stick, chalk_on(much, tooth, 0.35) * 0.85);
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	float tooth = art_b(at * 0.92).a;
	vec3 stick = chalk_colour(mix(haze_colour, art_sky_now, 0.35), art_colour * 1.1) * min(key, vec3(1.0));
	vec3 o = mix(mix(art_paper * 0.86, haze_colour * 0.42, 0.45), art_paper * 0.70, smoothstep(0.0, 400.0, w.w));
	o = mix(o, seen, 0.40);
	float x = art_a(vec2(at.x * 0.42 + clock * 5.0, at.y * 4.6)).a;                                                          // long flat strokes of the side of the chalk
	float much = smoothstep(0.52, 0.70, x) * mix(0.62, 0.40, smoothstep(0.0, 380.0, w.w)) + exp(-w.w / 30.0) * 0.42 * step(0.05, far);
	o = mix(o, stick, chalk_on(clamp(much, 0.0, 1.0), tooth, 0.30) * 0.80);
	o = mix(o, art_light, chalk_on(clamp(smoothstep(0.3, 0.7, w.y) + 0.62 * smoothstep(0.2, 1.0, w.z) * smoothstep(0.46, 0.60, art_a(vec2(at.x * 0.5, at.y * 5.0)).a) + smoothstep(0.7, 1.0, w.x) * 0.35, 0.0, 1.0), tooth, 0.15) * 0.92);
	return mix(o, stick, chalk_on(exp(-max(bank, 0.0) / 5.0) * 0.8, tooth, 0.1) * 0.8);
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	float tooth = art_b(at * 0.92).a;
	if (house > 0.5) {
		return vec4(mix(chalk_colour(c.rgb, art_colour) * 0.7, art_paper, 0.45), chalk_on(c.a * 0.8, tooth, 0.5) * 0.7);
	}
	return vec4(art_light * mix(key, vec3(1.0), 0.3), chalk_on(c.a * 1.6 * smoothstep(0.35, 0.6, art_gray(c.rgb)), tooth, 0.15) * 0.7);
}
#endif

#ifdef ART_SKY
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float tooth = art_b(at * 0.92).a;
	float strokes = art_b(vec2(at.x * 0.45 + at.y * 0.36, at.y * 0.9 - at.x * 0.30)).g;
	float slow = art_slow(at * vec2(0.8, 1.3));
	float night = 1.0 - smoothstep(0.24, 0.42, art_gray(sky));
	vec3 t = mix(mix(sky, middle, smoothstep(0.05, 0.62, y)), low, smoothstep(0.45, 0.95, y));
	vec3 stick = chalk_colour(t, art_colour * 1.1) * mix(1.0, 0.80, night);
	float much = mix(0.34, 0.68, smoothstep(0.0, 0.95, y)) * mix(1.0, 0.62, night) * (0.45 + 0.75 * slow) * (0.86 + 0.26 * strokes) * art_wash;
	much += 0.62 * exp(-r / 150.0);
	vec3 o = mix(art_paper, stick, chalk_on(clamp(much, 0.0, 1.0), tooth, 0.86) * 0.86);                                       // the sky is rubbed smooth with the hand: it lies behind everything and keeps quiet
	// clouds: the paper stays where they lie, and the light on them is drawn
	float card = smoothstep(0.30, 0.62, cover);
	float lit = smoothstep(0.42, 0.85, light + (strokes - 0.5) * 0.35);
	o = mix(o, mix(art_paper, cloud_shade, 0.30), card * 0.72);
	o = mix(o, mix(chalk_colour(cloud, 1.1), art_light, 0.4), chalk_on(card * lit * 0.92, tooth, 0.32) * 0.92);
	float edge = 1.0 - smoothstep(0.8, 2.6, abs(ART_FAR(cover, 0.44)));
	o = mix(o, art_light, chalk_on(edge * 0.55 * smoothstep(0.35, 0.65, light) * (1.0 - smoothstep(0.65, 0.95, y)), tooth, 0.1));
	// the disc: pressed hard, with a few strokes round it
	vec3 bright = mix(chalk_colour(glow, 1.3), art_light, 0.45);
	float rr = r + (tone - 0.5) * 10.0;
	o = mix(o, bright, chalk_on(1.0 - smoothstep(42.0, 47.0, rr), tooth, 0.62));
	o = mix(o, bright, chalk_on(0.62 * exp(-pow((rr - 66.0) / 5.0, 2.0)) * smoothstep(0.4, 0.6, strokes), tooth, 0.0));
	float star = smoothstep(0.10, 0.30, art_gray(c) - art_gray(mix(sky, middle, y))) * night * (1.0 - smoothstep(0.05, 0.2, cover)) * smoothstep(110.0, 220.0, r);
	return mix(o, art_light, star * 0.9);
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	float tooth = art_b(px * 0.92).a;
	if (own.b > 0.75) {
		return vec4(chalk_colour(add + 0.01, 1.0), chalk_on(clamp(much * 1.9, 0.0, 1.0), tooth, 0.35) * 0.42);
	}
	if (own.b < 0.10) {
		float r = length(q);
		float a = pow(max(1.0 - r, 0.0), 1.5) * art_lantern(q);
		return vec4(mix(art_lamp, art_light, exp(-r * r * 40.0) * 0.7), chalk_on(clamp(a, 0.0, 1.0), tooth, 0.42) * 0.80 * clamp(much * 16.0, 0.0, 1.0) * clamp(own.g * 1.4, 0.0, 1.0) * art_shine);
	}
	return vec4(mix(mix(art_heart, art_light, smoothstep(0.3, 0.8, much)), art_dark, art_bars(own, q) * 0.9), chalk_on(clamp(much * 1.7, 0.0, 1.0), tooth, 0.35));
}

vec4 art_streak(vec3 add, vec2 q, float y) {
	return vec4(art_lamp, chalk_on(clamp(max(add.r, max(add.g, add.b)) * 1.5, 0.0, 1.0), art_b(vec2(q.x * 40.0, y) * 0.92).a, 0.3) * 0.8);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(mix(c.rgb, art_light, 0.6), clamp(c.a * 1.2, 0.0, 1.0));
	}
	if (kind == 2) {
		return vec4(art_light, (1.0 - smoothstep(0.55, 1.0, length(q))) * (own.w < 0.9 ? 1.0 : 0.3));
	}
	return kind == 0 ? vec4(chalk_colour(c.rgb, 1.0), c.a) : c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	float g = art_gray(c.rgb);
	return vec4(mix(art_paper * 0.6, chalk_colour(c.rgb, 1.2), smoothstep(0.10, 0.45, g)), c.a);
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	float tooth = art_b(at * 0.92).a;
	if (kind > 0.75) {
		return vec4(mix(haze_colour, art_light, 0.15), chalk_on(clamp(c.a * 2.2, 0.0, 1.0), tooth, 0.55) * 0.52 * art_mist);
	}
	return vec4(mix(haze_colour, art_light, 0.45), kind > 0.25 ? c.a : chalk_on(art_puff(c.a, at, q) * 0.62, tooth, 0.25) * 0.8);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.12, 0.26, distance(calm, raw));
	vec3 t = mix(calm, raw, fine);
	vec3 stick = chalk_colour(t, art_colour * 1.35) * min(key_colour, vec3(1.05));
	vec2 q = at.xy * vec2(1.0, -1.0) * 520.0;
	float tooth = art_b(q).a;
	float strokes = art_b(vec2(q.x * 0.8 + q.y * 0.6, q.y * 0.9 - q.x * 0.6)).g;
	float bright = mix(0.55, 1.0, smoothstep(0.08, 0.5, art_gray(t)));
	float sun_ = smoothstep(-0.20, 0.50, l + h * 0.2);
	float much = (0.26 + 0.80 * sun_) * bright * (0.70 + 0.60 * strokes);                 // rubbed full where the light is, and on the side of the shade only the tooth of the dark paper took the stick
	much = mix(much, max(much, 0.72), fine);
	vec3 page = mix(art_paper * 0.58, t * 0.5, mix(0.24, 0.42, sun_));
	vec3 o = mix(page, stick, chalk_on(clamp(much, 0.0, 1.0), tooth, mix(0.24, 0.62, max(sun_, fine))) * 0.94);
	o = mix(o, mix(stick, art_light, 0.75), chalk_on(smoothstep(0.62, 0.95, l) * 0.9, tooth, 0.1) * (1.0 - fine) * 0.60);
	o = mix(o, mix(art_paper * 0.4, t, 0.3), smoothstep(0.24, 0.12, art_gray(raw)) * 0.95);
	o = mix(o, stick, fine * 0.35 * smoothstep(0.3, 0.6, art_gray(t)));
	return mix(o, raw * 1.25 + 0.1, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	float s = 0.5 + 0.5 * sin(dot(at, vec3(23.0, 19.0, 15.0)) + art_beat * 1.7);
	return art_line_figures * mix(1.0, 0.5 + 1.1 * s, art_line_swell);
}

vec3 art_line_of(vec3 c, vec3 raw) {                                  // charcoal
	return art_paper * 0.30;
}
#endif

#ifdef ART_SHOW
#define ART_INNER 0.78
#define ART_SIDE 0.42
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	float tooth = art_b(at * 0.92).a;
	vec3 stick = mix(mix(art_hero, art_foe_rim, art_foe), art_light, 0.72);
	vec4 o = c;
	float open = smoothstep(0.02, 0.3, c.a) * (1.0 - side);
	o.rgb = mix(o.rgb, stick * c.a, chalk_on(clamp(open * 1.1, 0.0, 1.0), tooth, 0.30) * art_rim);
	float around = near * (1.0 - c.a);
	float line = chalk_on(around * (0.86 + 0.14 * smoothstep(0.35, 0.55, art_a(at * 1.6).a)), tooth, 0.42) * art_rim;
	o += vec4(stick * line, line);
	return o;
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // the side of the chalk, drawn once round, hard at the point
	if (uv.x > 1.5) {
		return vec4(art_blow_colour, c.a * 0.45);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(uv.x, 0.0, 1.0);
	float tooth = art_b(px * 0.9).a;
	float hair = art_b(vec2(uv.x * 70.0, uv.y * 260.0)).g;
	float low = mix(0.84, 0.30 - 0.18 * heavy, smoothstep(0.0, 0.9, x));
	float in_ = clamp((uv.y - low) / (0.99 - low), 0.0, 1.0);
	float much = in_ * in_ * (0.45 + 0.75 * hair) + smoothstep(0.80, 0.95, in_) * 0.55;
	much *= art_life(uv, old, hair) * (1.0 - smoothstep(0.985, 1.0, uv.y));
	vec3 o = mix(art_heart, art_blow_colour, smoothstep(0.55, 0.85, in_));
	return vec4(o, chalk_on(clamp(much, 0.0, 1.0), tooth, 0.12 + 0.25 * old) * mix(1.0, 0.8, dark));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	float tooth = art_b(q * 46.0 + seed * 500.0).a;
	if (kind == 0) {                                                                                                               // a short stroke
		float a = (1.0 - smoothstep(0.16, 0.42, abs(q.y))) * (1.0 - smoothstep(0.75, 1.0, abs(q.x)));
		return vec4(mix(art_blow_colour, art_heart, step(0.55, seed)), chalk_on(a * (1.0 - age * 0.7), tooth, 0.2));
	}
	if (kind == 1) {                                                                                                               // dust of the chalk, blown away
		float r = length(q);
		return vec4(art_dust, chalk_on((1.0 - smoothstep(0.2, 0.95, r)) * 0.75 * (1.0 - age), tooth, 0.35));
	}
	float r = length(q);
	float ray = abs(fract((atan(q.y, q.x) + seed * 6.28) * 1.7507) * 2.0 - 1.0);                                                         // 11 strokes
	float a = smoothstep(0.45, 0.85, ray) * smoothstep(0.10 + age * 0.7, 0.25 + age * 0.7, r) * (1.0 - smoothstep(0.80, 1.0, r));
	a = max(a, (1.0 - smoothstep(0.10, 0.40, r)) * (1.0 - age));
	return vec4(mix(art_blow_colour, art_heart, smoothstep(0.4, 0.8, r)), chalk_on(a, tooth, 0.2));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {                              // the sheet itself, and the smudge of a hand at its edge
	vec4 a = art_a(px * 1.0);
	c += (a.g - 0.5) * 0.045 * art_grain + (a.r - 0.5) * 0.035 * art_grain;
	return c;
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                                 // the sheet itself, and where the hand stopped
	float in_ = art_from_edge(px);
	if (in_ > art_frame + 85.0) {
		return vec4(0.0);
	}
	float edge = in_ + (art_a(px * 0.8).a - 0.5) * 90.0;
	float drawn = smoothstep(0.0, 0.35, smoothstep(art_frame - 26.0, art_frame + 34.0, edge) * 1.35 - art_b(px * 0.92).a);
	return vec4(art_paper * (0.92 + 0.14 * art_a(px).r), 1.0 - drawn);
}
#endif
