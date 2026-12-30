// Woodblock print: a few inks side by side, each from a plate of its own, a carved line, the grain of the wood, and a colour that is wiped out softly towards an edge. art_base.gdshaderinc says what each function is for.

float block_wood(vec2 at) {                                              // the plate, running along the picture
	return art_a(at * vec2(0.55, 1.0)).b;
}

vec3 block_ink(vec3 c, vec2 at, float much) {                           // ink on damp paper: the wood shows, and here and there it did not take
	float w = block_wood(at);
	float bare = smoothstep(0.80, 0.97, art_a(at * 1.3 + 60.0).r * 0.55 + w * 0.5);
	vec3 o = c * (1.0 + (w - 0.5) * 0.13 * much * art_grain);
	return mix(o, art_paper, bare * 0.22 * much * art_grain);
}

#ifdef ART_PLACE
#define ART_FLAT 1.0
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	vec2 way = vec2(sign(dFdx(uv.x)), 1.0) * px;
	float slow = art_a(at * 1.8).a;
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
	vec2 bend = (vec2(slow, art_a(at.yx * 1.8 + 77.0).a) - 0.5) * art_wander * mix(2.0, 0.8, kind.x) * px;
	float lod = mix(0.8, 0.3, kind.x) + 0.7 * far + 0.1 * kind.y;
	float s = mix(p.a, art_cover(uv + bend, lod), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.50, art_cover(uv, 1.7))) * art_has_soft;
	float d = ART_FAR(s, 0.46);
	float w = art_line_wide * mix(1.0, 0.35 + 1.3 * slow, art_line_swell) * (1.0 - 0.75 * far);
	float cut = art_b(at * vec2(0.9, 1.1)).g;                                                       // the knife left corners
	float line = (1.0 - smoothstep(w - 0.6, w + 0.6, d + (cut - 0.5) * 1.6)) * smoothstep(0.5, 1.0, w) * (1.0 - thin);
	line = max(line, thin * smoothstep(0.30, 0.60, p.a) * (1.0 - 0.6 * far));
	// two plates of colour: the lit one is printed a little off its line. It is read softly, so a plate is a plate and no heap of flecks; what is built has a little more of it
	float how = mix(1.9, 1.7, kind.x) + 0.3 * far;
	float sl = mix(l, max(min(art_sun(uv + bend - art_off * way, how), art_sun(uv + bend - art_off * way, how + 1.3) + 0.16), art_sun(uv + bend - art_off * way, how + 1.3) - 0.16), art_has_soft);
	float cut_l = ART_FAR(sl, 0.47);
	float lit = mix(smoothstep(-0.8, 0.8, cut_l), smoothstep(0.35, 0.60, l), thin);
	float carved = (1.0 - smoothstep(0.5, 1.7, abs(cut_l + 1.5))) * smoothstep(0.40, 0.55, slow) * step(3.0, d) * (1.0 - 1.2 * far) * (1.0 - thin);
	line = max(line, clamp(carved, 0.0, 1.0) * 0.9 * (1.0 - 0.8 * kind.y));
	line = max(line, smoothstep(0.35, 0.65, seam * (0.7 + 0.6 * cut)) * (1.0 - thin) * (1.0 - far) * kind.x);
	// where the shade begins the knife went along with the light: a comb of short cuts that run out into it
	float comb = art_b(vec2(at.x + at.y * 0.25, at.y) * vec2(0.55, 1.35)).g;
	float into = smoothstep(-15.0, -1.0, cut_l) * (1.0 - smoothstep(-1.0, 0.0, cut_l));
	lit = max(lit, smoothstep(0.62, 0.70, comb * 0.62 + into * 0.45) * step(0.02, into) * 0.85 * (1.0 - thin) * (1.0 - kind.y) * (1.0 - smoothstep(0.25, 0.5, far)));
	float ink = smoothstep(-0.7, 0.7, ART_FAR(mix(p.a, art_cover(uv + bend - art_off * way, lod), art_has_soft), 0.46));
	p.rgb = mix(p.rgb, art_calm(uv, mix(3.0, 1.8, kind.x), p.rgb), art_has_soft * (1.0 - 0.5 * thin));
	l = lit;
	p.a = max(smoothstep(-0.7, 0.7, d), smoothstep(0.25, 0.6, p.a) * thin);
	return vec4(max(ink, thin), line, smoothstep(0.35, 1.0, uv.y) * step(uv.y, 1.0), thin);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	vec3 t = art_strong(raw, art_colour);
	float g = max(art_gray(t), 0.02);
	t = t / g * mix(0.22, 0.60, smoothstep(0.08, 0.60, g));                                        // plates have few tones
	vec3 dark_ = mix(t * 0.62, art_line * 1.25, 0.26) * mix(shade * 1.25, vec3(art_gray(shade) * 1.2), 0.35);
	vec3 light_ = mix(t * 1.12, art_paper, 0.20) * min(key, vec3(1.08));
	return mix(dark_, light_, l * mix(1.0, 0.55, 1.0 - smoothstep(0.24, 0.38, art_gray(art_sky_now))));      // by night the light plate was inked darker too
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 page = art_paper * min(key, vec3(1.05));
	// far things are one ink that is wiped out towards their foot
	vec3 one = mix(haze_colour * 0.70, art_sky_now, 0.28);
	vec3 o = mix(c.rgb, one, smoothstep(0.18, 0.72, far) * 0.90);
	o = mix(o, mix(page, haze_colour, 0.75), k.z * art_wash * mix(0.10, 0.92, smoothstep(0.1, 0.6, far)));
	o = block_ink(o, at, 1.0 - 0.5 * far);
	o = mix(page * 0.98, o, k.x);                                                                       // where the plate missed the line, paper
	o = mix(o, mix(art_line, one * 0.55, far), k.y);
	return vec4(o, c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	float slow = art_a(at * vec2(0.5, 1.0)).a;
	vec3 brown = mix(vec3(0.56, 0.36, 0.24) * art_colour * min(key, vec3(1.0)), mix(art_line, shade, 0.22), smoothstep(16.0, 330.0, deep) * 0.88);      // wiped from light above to dark below
	brown = mix(brown, art_strong(c, 1.2), 0.14);
	brown = mix(mix(brown, art_line, 0.62), brown, art_steps(smoothstep(0.02, 0.30, art_gray(c) + (slow - 0.5) * 0.05), 3.0, 0.05));      // the damp earth of a bank is one more plate
	float wood = block_wood(at * 0.62);
	float cut = 1.0 - smoothstep(0.05, 0.13, abs(wood - 0.36 - 0.10 * slow));                            // long cuts along the grain
	brown = mix(brown, brown * 0.62, cut * 0.65 * smoothstep(8.0, 50.0, deep) * (1.0 - smoothstep(180.0, 420.0, deep) * 0.7));
	return block_ink(brown, at, 1.2);
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	vec3 blue = mix(haze_colour, art_sky_now * mix(vec3(1.0), key, 0.4), 0.80);
	vec3 o = mix(mix(haze_colour, art_paper * key, 0.45), blue, smoothstep(0.0, 170.0, w.w + 120.0 * step(far, 0.5)));                // wiped out towards the far line
	o = mix(o, blue * 0.62, smoothstep(150.0, 470.0, w.w) * 0.75);
	o = mix(o, seen, 0.16);
	// waves are carved lines, one like the other
	float high = mix(26.0, 15.0 + w.w * 0.055, far);
	float n = floor(w.w / high);
	float x = at.x + n * 47.0 + 14.0 * sin(clock * 0.8 + n);
	float mid = 0.5 + 0.22 * sin(x * 0.055 / (1.0 + w.w * 0.002));
	float line = 1.0 - smoothstep(0.035, 0.10, abs(fract(w.w / high) - mid));
	line *= smoothstep(0.42, 0.52, art_a(vec2(at.x * 0.5 + n * 90.0 + clock * 6.0, n * 31.0)).a) * smoothstep(4.0, 30.0, w.w);
	o = mix(o, mix(art_paper * key, haze_colour, 0.25), line * 0.80);
	o = mix(o, art_paper * key, smoothstep(0.40, 0.55, w.y));
	o = mix(o, mix(mix(art_heart, art_paper, 0.55), art_paper * key, 1.0 - smoothstep(0.24, 0.36, art_gray(art_sky_now))), smoothstep(0.50, 0.54, w.z + (abs(fract(w.w / high + 0.3) - 0.5) - 0.25) * 0.9 + (art_a(vec2(at.x * 0.6 + n * 50.0, n * 23.0)).a - 0.5) * 0.7) * 0.8);        // the sun on the waves: cut strips, long and short
	o = block_ink(o, at, 0.9);
	return mix(mix(art_paper * key, o, smoothstep(3.6, 4.8, bank)), art_line, 1.0 - smoothstep(1.8, 3.0, bank));                    // a carved line along the bank, and beside it a breath of bare paper
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	if (house > 0.5) {
		return vec4(mix(mix(c.rgb, art_line, 0.35), haze_colour, 0.25), step(0.16, c.a) * 0.55);
	}
	float light_ = step(0.40, art_gray(c.rgb));
	return vec4(mix(art_line, mix(art_paper * key, haze_colour, 0.25), light_), step(0.14, c.a) * mix(0.35, 0.72, light_));
}
#endif

#ifdef ART_SKY
#define ART_CLOUDS 7.0
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float slow = art_slow(at * vec2(0.5, 1.0)) - 0.5;
	// wiped twice: the band of dark ink above, a warm one over the line of the land
	vec3 page = mix(art_paper, middle, 0.80);
	vec3 o = mix(sky, page, smoothstep(0.02, 0.46, y + slow * 0.07));
	o = mix(o, low, smoothstep(0.55, 1.0, y + slow * 0.06));
	float round_ = 1.0 - smoothstep(51.0, 52.6, r + (art_a(at).a - 0.5) * 2.0);
	float night = 1.0 - smoothstep(0.24, 0.36, art_gray(sky));
	o = mix(o, mix(art_heart, art_paper, night), round_);
	float star = smoothstep(0.12, 0.35, art_gray(c) - art_gray(mix(sky, middle, y))) * night * (1.0 - smoothstep(0.05, 0.2, cover)) * smoothstep(90.0, 200.0, r);
	o = mix(o, art_paper, star);
	// a cloud is bare paper with a carved line, its foot wiped with a second ink
	float away = ART_FAR(cover, 0.45);
	float card = smoothstep(-0.7, 0.7, away);
	float under = smoothstep(0.60, 0.25, light);
	vec3 body = mix(mix(cloud, art_paper, 0.35), cloud_shade, under * 0.75);
	o = mix(o, body, card);
	float w = art_line_wide * 0.62 * (0.5 + art_a(at * 1.5).a);
	float line = card * (1.0 - smoothstep(w - 0.6, w + 0.6, away));
	float in_ = (1.0 - smoothstep(0.4, 1.3, abs(ART_FAR(light, 0.50)))) * step(4.0, away) * smoothstep(0.50, 0.62, art_a(at * 1.2 + 40.0).a);
	o = mix(o, mix(art_line, sky, 0.45), max(line, in_ * 0.7) * 0.85 * (1.0 - smoothstep(0.70, 0.98, y)));
	return block_ink(o, at * vec2(1.0, 1.0), 1.0);
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	if (own.b > 0.75) {
		return vec4(art_paper, 0.0);
	}
	if (own.b < 0.10) {
		float flat_ = 1.0 - smoothstep(0.40, 0.42, length(q) + 0.018 * cos(atan(q.y, q.x) * 16.0));                // one plate of yellow with a cut edge, wiped out beyond it
		float a = max(flat_ * 0.55, pow(1.0 - smoothstep(0.30, 0.95, length(q)), 1.6) * 0.30);
		a = max(a * art_lantern(q), 1.0 - smoothstep(5.0, 6.0, length(q) / max(fwidth(q.x), 0.0001)));
		return vec4(art_lamp, a * clamp(much * 14.0, 0.0, 1.0) * clamp(own.g * 1.4, 0.0, 1.0) * art_shine);
	}
	float a = smoothstep(0.12, 0.20, much);
	return vec4(mix(mix(art_heart, art_lamp, smoothstep(0.35, 0.45, much)), art_line, art_bars(own, q)), a);
}

vec4 art_streak(vec3 add, vec2 q, float y) {
	return vec4(art_lamp, smoothstep(0.14, 0.17, max(add.r, max(add.g, add.b))) * 0.78);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(art_line, (1.0 - smoothstep(0.5, 0.9, abs(q.x))) * step(0.02, c.a) * 0.72);              // rain is cut into the plate of the line
	}
	if (kind == 2) {
		return vec4(art_paper, (1.0 - smoothstep(0.80, 0.95, length(q))) * (own.w < 0.9 ? 1.0 : 0.3));
	}
	return kind == 0 ? vec4(art_heart * 0.8, step(length(q), 0.7) * c.a) : c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	return vec4(mix(art_line, art_strong(c.rgb, 1.2), smoothstep(0.10, 0.28, art_gray(c.rgb))), smoothstep(0.35, 0.60, c.a) * min(c.a * 1.5, 1.0));
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	if (kind > 0.75) {
		return vec4(mix(haze_colour, art_paper * key, 0.5), c.a * 1.25 * art_mist);
	}
	return kind > 0.25 ? c : vec4(mix(haze_colour, art_paper * key, 0.45), art_puff(c.a, at, q) * 0.92);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.12, 0.26, distance(calm, raw));
	vec3 t = art_strong(mix(calm, raw, fine), art_colour * 1.05);
	float g = max(art_gray(t), 0.02);
	t *= mix((floor(g * 5.0) + 0.65) / 5.0 / g, 1.0, fine);                                          // a plate has one tone, it does not run out over a cheek
	float round_ = l + h * 0.10;
	float upper = smoothstep(0.085, 0.10, round_);
	vec3 bright = mix(t * 1.16, art_paper, 0.10) * min(key_colour, vec3(1.06));
	vec3 deep = mix(t * 0.56, art_line, 0.22) * mix(vec3(1.0), shade_colour * 1.3, 0.35);
	vec3 o = mix(deep, bright, upper);
	// in the shade the knife went along with the light: thin cuts that show the ink of the light, the deeper the fewer
	float cuts = art_b(at.xy * vec2(1.0, -1.0) * 430.0).r;
	o = mix(o, bright * 0.92, smoothstep(0.0, 0.10, mix(0.34, -0.10, smoothstep(0.06, -0.55, round_)) * art_hatch * 1.6 - cuts) * (1.0 - upper) * (1.0 - fine));
	float edge = (1.0 - smoothstep(0.015, 0.045, abs(round_ - 0.09))) * smoothstep(0.42, 0.52, art_a(at.xy * 420.0).a) * smoothstep(0.10, 0.2, g);
	o = mix(o, art_line, edge * 0.85 * (1.0 - fine));                                              // and one carved line where the light ends
	o = mix(o, art_line, smoothstep(0.19, 0.12, g));
	o *= 1.0 + (art_a(at.xy * vec2(170.0, 330.0)).b - 0.5) * 0.20 * art_grain * (1.0 - fine);
	return mix(o, raw * 1.2 + 0.1, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	float s = 0.5 + 0.5 * sin(dot(at, vec3(21.0, 17.0, 13.0)));
	return art_line_figures * mix(1.0, 0.55 + 1.0 * s, art_line_swell);
}

vec3 art_line_of(vec3 c, vec3 raw) {
	return art_line;
}
#endif

#ifdef ART_SHOW
#define ART_INNER 0.86
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	float free = near * (1.0 - c.a) * art_rim;                                  // the plates of the land were cut away round him
	vec4 o = c + vec4(art_paper * mix(vec3(1.0), key_colour, 0.7) * free, free);
	float line = max(most * 0.95, smoothstep(0.3, 0.7, drop) * 0.80) * (1.0 - o.a);          // and the line plate printed a little aside, so that he also comes off pale paper
	return o + vec4(art_line * 0.8 * line, line);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // a crescent of one ink with long carved lines in it
	if (uv.x > 1.5) {
		return vec4(art_blow_colour, 0.0);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(uv.x, 0.0, 1.0);
	float low = mix(0.93, 0.42 - 0.16 * heavy, smoothstep(0.0, 1.0, x));
	float in_ = (uv.y - low) / (0.995 - low);
	float aa = fwidth(in_) + 0.001;
	float body = smoothstep(0.0, aa, in_) * (1.0 - smoothstep(1.0 - aa, 1.0, in_));
	float cuts = art_b(vec2(uv.x * 90.0, uv.y * 330.0)).g;
	float line = smoothstep(0.56, 0.60, cuts + 0.10 * (1.0 - x) + old * 0.5) * smoothstep(1.0, 0.55, in_);
	float rim = max(1.0 - smoothstep(aa * 2.5, aa * 3.5, in_), smoothstep(1.0 - aa * 3.5, 1.0 - aa * 2.5, in_));
	float life = step(0.4, art_life(uv, old, cuts));
	vec3 o = mix(art_blow_colour, mix(art_heart, blade, 0.2), smoothstep(0.70, 0.72, in_));
	o = mix(o, art_line, rim);
	return vec4(o, body * (1.0 - line) * life * mix(1.0, 0.85, dark));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	if (kind == 0) {                                                                                       // a chip, cut with two strokes
		float wide = (1.0 - abs(q.x)) * 0.62;
		float d = wide - abs(q.y);
		return vec4(mix(art_line, seed < 0.6 ? art_heart : art_paper, smoothstep(0.10, 0.14, d)), smoothstep(0.0, 0.05, d) * step(age, 0.85));
	}
	if (kind == 1) {                                                                                       // a cloud of three rounds with a carved line
		vec2 p = q / mix(0.75, 1.0, age);
		float d = max(max(0.52 - length(p - vec2(-0.36, 0.14)), 0.60 - length(p - vec2(0.10, -0.12))), 0.42 - length(p - vec2(0.50, 0.20)));
		return vec4(mix(art_line, mix(art_dust, art_paper, 0.4), smoothstep(0.07, 0.10, d)), smoothstep(0.0, 0.03, d) * step(age, 0.6 + 0.35 * seed));
	}
	float r = length(q);
	float ang = atan(q.y, q.x) + seed * 6.28;
	float ray = abs(fract(ang * 2.2282) * 2.0 - 1.0);                                                          // 14 rays
	float a = smoothstep(0.52, 0.60, ray + 0.25 * (1.0 - r)) * step(0.28 + age * 0.6, r) * step(r, 0.98);
	float ball = step(r, 0.24 * (1.0 - age));
	return vec4(mix(art_heart, art_line, step(0.90, r) * 0.0 + ball * 0.0), max(a, ball));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {                               // damp paper, pressed into the wood, with its margin
	vec4 a = art_a(px * 1.3);
	c = c * (1.0 + (a.r - 0.5) * 0.10 * art_grain) + (a.g - 0.5) * 0.02 * art_grain;
	return c;
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                                // a straight margin, and the line that was cut round the whole block
	float in_ = art_from_edge(px);
	if (in_ > art_frame + 12.0) {
		return vec4(0.0);
	}
	float edge = in_ + (art_a(px * 1.1).a - 0.5) * 6.0;
	float line = (1.0 - smoothstep(1.5, 2.6, abs(edge - art_frame - 2.0))) * step(0.5, art_frame);
	vec3 page = art_paper * mix(vec3(1.0), art_key_now, 0.3) * (0.96 + 0.05 * art_a(px * 1.3).r);
	return vec4(mix(page, art_line, line), max(1.0 - smoothstep(art_frame - 1.0, art_frame + 1.0, edge), line));
}
#endif
