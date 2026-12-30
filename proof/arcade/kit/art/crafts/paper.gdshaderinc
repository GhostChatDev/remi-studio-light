// Cut paper: plain coloured card in layers, each with a bright cut edge towards the light and a shadow on what lies behind it. art_base.gdshaderinc says what each function is for.

const vec2 PAPER_FALLS = vec2(0.70, 0.72);                      // the way a shadow falls

vec3 paper_card(vec3 c, vec2 at, float much) {                  // fibres, and a slow unevenness as card has it
	vec4 a = art_a(at);
	return c * (1.0 + ((a.g - 0.5) * 0.16 + (a.r - 0.5) * 0.05 + (a.a - 0.5) * 0.07) * much * art_grain);
}

vec2 paper_scissors(vec2 at) {                                  // -1 to 1: they go straight for 40 to 120 px, then they turn; so an edge is made of long cuts with a corner between two
	return textureLod(art_grain_a, at / 78.0 / ART_GRAIN_PX, 0.0).rg * 2.0 - 1.0;
}

float paper_night() {
	return 1.0 - smoothstep(0.24, 0.38, art_gray(art_sky_now));
}

#ifdef ART_PLACE
#define ART_FLAT 1.0
#if defined(ART_WLD_GRASS)
// One tuft is five leaves of card on one foot, each bent its own way: more than 0 inside. which: a number for each leaf; high: 0 at its foot, 1 at its tip.
float paper_leaves(vec2 uv, vec2 px, out float which, out float high) {
	float many = px.y / px.x;                                      // tufts side by side on the picture
	float cell = floor(uv.x * many);
	float x = fract(uv.x * many);
	float h = 0.96 - uv.y;
	float best = -1.0;
	which = 0.0;
	high = 0.0;
	for (int i = 0; i < 5; i++) {
		float a = art_hash(vec2(cell, float(i) + 3.0));
		float b = art_hash(vec2(cell + 9.0, float(i) + 7.0));
		float tall = 0.52 * mix(0.45, 1.0, a) * (1.0 - 0.16 * abs(float(i) - 2.0));
		float t = h / tall;
		float lean = (float(i) - 2.0) * 0.11 + (b - 0.5) * 0.30;
		float mid = 0.5 + (float(i) - 2.0) * 0.105 + (a - 0.5) * 0.08 + lean * t * t;
		float half_ = 0.052 * mix(0.6, 1.6, b) * pow(max(1.0 - t * t, 0.0), 0.75) * smoothstep(-0.10, 0.22, t);      // round at the tip, slim at the foot
		float d = t < 1.0 ? half_ - abs(x - mid) : -1.0;
		if (d > best) {
			best = d;
			which = float(i) + cell * 5.0;
			high = t;
		}
	}
	return best / max(px.y, 0.00001);
}
#endif

float paper_sheet(vec2 uv, float how, float tangle) {            // cut as one large piece: a hole that is smaller than the scissors is not there
	return max(art_cover(uv, how), (art_cover(uv, how + mix(1.4, 1.9, tangle)) - mix(0.20, 0.28, tangle)) * step(0.02, art_cover(uv, 0.4)));
}

vec3 paper_plain(vec2 uv, float how, vec3 usual) {               // the card of this place: one hue far and wide, and only so many shades of it as there are sheets in the box
	vec3 hue = art_calm(uv, how + 0.9, usual);
	float g = art_gray(art_calm(uv, how, usual)) * 7.0;
	float f = fract(g);
	float aa = clamp(fwidth(g), 0.02, 0.5);
	return hue / max(art_gray(hue), 0.03) * (floor(g) + 0.5 + smoothstep(1.0 - aa, 1.0, f)) / 7.0;
}

vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	vec2 way = vec2(sign(dFdx(uv.x)), 1.0) * px;
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
	vec2 q = uv + paper_scissors(at) * art_wander * mix(1.0, 0.45, kind.x) * px;
	float cut = mix(mix(1.8, 0.5, kind.x), 0.45, kind.y);                                                      // leaves are cut as one large piece, what is built keeps its corners
	float here = mix(p.a, paper_sheet(q, cut, kind.y), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.50, art_cover(uv, 1.7))) * art_has_soft;           // reeds and ropes: too thin for scissors, they stay as they are, a little thicker
	float card = max(smoothstep(-0.8, 0.8, ART_FAR(here, 0.46)), smoothstep(0.22, 0.60, p.a) * thin);
	float drop = art_cover(uv - PAPER_FALLS * art_shadow * way, 0.6 + art_shadow * 0.07) * art_has_soft;
	float shade_ = smoothstep(0.18, 0.80, drop) * (1.0 - card) * 0.50 * (1.0 - 0.45 * far);
	float cut_edge = (1.0 - max(smoothstep(0.40, 0.55, paper_sheet(q - PAPER_FALLS * 2.0 * way, cut, kind.y)), thin)) * card;
	// a second, lighter card where the light falls, and a third where it is brightest; each throws its shadow the same way
	float lod = mix(mix(2.5, 2.1, smoothstep(0.02, 0.10, far)), 1.5, kind.x);
	float limit = 0.50;
	float sl = mix(l, art_sun(q, lod), art_has_soft);
	float upper = smoothstep(-0.8, 0.8, ART_FAR(sl, limit));
	float over = smoothstep(limit - 0.05, limit + 0.05, art_sun(q - PAPER_FALLS * art_shadow * 0.55 * way, lod)) * (1.0 - upper) * art_has_soft;
	float edge_2 = upper * (1.0 - smoothstep(-0.8, 0.8, ART_FAR(art_sun(q - PAPER_FALLS * 1.6 * way, lod), limit))) * art_has_soft;
	float top = smoothstep(-0.8, 0.8, ART_FAR(sl, 0.72)) * (1.0 - kind.x);
	p.rgb = mix(p.rgb, paper_plain(q, mix(2.3, 1.8, kind.x), p.rgb), art_has_soft * (1.0 - 0.4 * thin));
	l = mix(upper * 0.78 + top * 0.22, step(0.5, sl) * 0.8, thin);
#if defined(ART_WLD_GRASS)
	float which;
	float high;
	float d = paper_leaves(uv, px, which, high);
	card = smoothstep(-0.7, 0.7, d);
	for (int i = 0; i < tide_count; i++) {                                                             // none of them stands in the water
		card *= 1.0 - step(tides[i].x, at.x) * step(at.x, tides[i].y) * step(tides[i].z - 5.0, at.y);
	}
	shade_ = 0.0;
	over = 0.25 * (1.0 - smoothstep(0.0, 0.35, high));
	cut_edge = card * (1.0 - smoothstep(0.9, 1.8, d)) * smoothstep(0.25, 0.60, high) * 0.6;
	edge_2 = 0.0;
	seam = 0.0;
	thin = 0.0;
	p.rgb = art_calm(uv, 3.0, p.rgb);
	l = mod(which, 3.0) < 0.5 ? 0.85 : (mod(which, 3.0) < 1.5 ? 0.30 : 0.55);
#endif
	float all = max(card, shade_);
	p.a = all;
	return vec4(card / max(all, 0.001), max(cut_edge, edge_2 * 0.7), max(over * 0.8, seam * 1.5 * kind.x * (1.0 - 0.7 * far)), thin);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	vec3 t = art_strong(raw, art_colour);
	vec3 low = t * mix(shade, vec3(art_gray(shade)), 0.35) * 1.04;
	return mix(low, t * min(key, vec3(1.15)) * 1.16 + 0.03, l * mix(1.0, 0.52, paper_night()));      // by night the light card is a card of the night
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 o = paper_card(c.rgb, at, 1.0 - 0.5 * far);
	o *= 1.0 - 0.36 * k.z;
	o = mix(o, min(o * 1.25 + art_light * key * 0.24, vec3(1.0)), k.y * art_edge * (1.0 - 0.4 * far));
	return vec4(mix(art_dark * shade, o, k.x), c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {                     // sheets of darker card, each a little further back
	float slow = art_a(at * vec2(0.55, 0.0) + 31.0).a - 0.5;
	float fast = art_a(at * vec2(1.6, 0.0) + 131.0).a - 0.5;
	float depth = deep + slow * 90.0 + fast * 26.0;
	float n = floor(depth / 92.0);
	float f = fract(depth / 92.0) * 92.0;
	vec3 flat_ = mix(vec3(art_gray(c)), c, 0.6);
	vec3 o = mix(art_dark, vec3(0.50, 0.36, 0.27) * art_colour, 0.72 - 0.15 * clamp(n, 0.0, 4.0)) * mix(shade, key, 0.55);
	o = mix(o, flat_, 0.16);
	o *= mix(0.62, 1.0, art_steps(smoothstep(0.02, 0.30, art_gray(c)), 3.0, 0.06));               // the damp earth of a bank is a darker sheet, not a cloud
	o *= 1.0 - 0.42 * exp(-f / 11.0) * step(0.5, n);                                       // the shadow of the sheet above
	o += art_light * 0.10 * smoothstep(88.5, 90.0, f) * art_edge;
	return paper_card(o, at + n * 71.0, 1.3);
}

float paper_wave(float n, float high, float x) {                      // how many px under the line the sheet n begins; they go to and fro against each other like on a stage
	float way = mod(n, 2.0) * 2.0 - 1.0;
	float q = x + way * 26.0 * sin(clock * 0.7 + n * 1.3) + n * 61.0;
	return n * high - (9.0 * abs(sin(q * 0.026)) + 2.0 * sin(q * 0.011)) * step(0.5, n);
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {      // waves of card, one behind the other, that go to and fro like on a stage
	float high = mix(46.0, 34.0 + w.w * 0.16, far);
	float n = floor(w.w / high) + 1.0;
	float f = w.w - paper_wave(n, high, at.x);
	for (int i = 0; i < 3 && f < 0.0; i++) {
		n -= 1.0;
		f = w.w - paper_wave(n, high, at.x);
	}
	float below = paper_wave(n + 1.0, high, at.x) - w.w;
	n = max(n, 0.0);
	vec3 blue = mix(haze_colour, vec3(0.20, 0.46, 0.58) * mix(shade, key, 0.6), clamp(0.40 + 0.12 * n, 0.0, 0.92) * mix(1.0, 0.8, far));
	blue *= mod(n, 2.0) < 0.5 ? 1.05 : 0.94;
	vec3 o = mix(blue, seen, 0.10);
	o *= 1.0 - 0.30 * exp(-max(below, 0.0) / 7.0);                                                  // the next sheet lies before it and throws its shadow up here
	o = mix(o, art_light * key, (1.0 - smoothstep(1.2, 2.6, f)) * 0.55 * art_edge);
	o = mix(o, art_light * key, smoothstep(0.35, 0.6, w.y) * 0.8);
	o *= 1.0 - 0.42 * exp(-max(bank, 0.0) / 10.0);                                                       // the bank lies on it and throws its shadow there
	return paper_card(o, at, 0.8);
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	if (house > 0.5) {
		return vec4(mix(c.rgb, haze_colour, 0.30), step(0.16, c.a) * 0.55);
	}
	float light_ = step(0.40, art_gray(c.rgb));
	return vec4(mix(c.rgb, art_light * key, light_ * 0.6), step(0.13, c.a) * mix(0.22, 0.55, light_));
}
#endif

#ifdef ART_SKY
#define ART_CLOUDS 11.0
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	// strips of card from dark above to light below
	float slow = paper_scissors(vec2(at.x * 0.42, floor(y * art_tones + 0.5) * 78.0 * 7.0)).x * 0.055;
	float yy = clamp(y + slow + 0.02 * sin(at.x * 0.006), 0.0, 1.0);
	float n = floor(yy * art_tones);
	float f = fract(yy * art_tones) * 130.0;
	float t = (n + 0.5) / art_tones;
	vec3 o = mix(mix(sky, middle, smoothstep(0.10, 0.65, t)), low, smoothstep(0.55, 0.95, t));
	o = art_strong(o, art_colour);
	o *= 1.0 - 0.15 * exp(-(130.0 - f) / 9.0);
	o += art_light * 0.09 * (1.0 - smoothstep(1.0, 3.0, f)) * step(0.5, n) * art_edge;
	// the sun: a disc before a star of card
	vec2 ray = normalize(px - sun + 1e-3);
	float star = 66.0 + 22.0 * (abs(fract(atan(ray.y, ray.x) * 2.2282) * 2.0 - 1.0) - 0.5) * 2.0;     // 14 points
	star = mix(star, 60.0, smoothstep(0.34, 0.24, art_gray(sky)));
	vec3 gold = mix(glow, art_heart, 0.18);
	o = mix(o, o * 0.70, (1.0 - smoothstep(star, star + 12.0, r)) * 0.8);
	o = mix(o, mix(gold, o, 0.35), 1.0 - smoothstep(star - 0.7, star + 0.7, r));
	o = mix(o, o * 0.75, (1.0 - smoothstep(44.0, 52.0, r)));
	o = mix(o, gold * 1.05, 1.0 - smoothstep(43.3, 44.7, r));
	// clouds: two cards, one behind the other
	float away = ART_FAR(cover, 0.46);
	o *= 1.0 - 0.28 * (1.0 - smoothstep(1.0, 15.0, -away));                        // its shadow, only beside a real edge: a wisp too thin to be cut throws none
	float card = smoothstep(-0.7, 0.7, away);
	float upper = smoothstep(-0.7, 0.7, ART_FAR(light, 0.50));
	vec3 body = mix(mix(cloud_shade, cloud, 0.35), mix(cloud, art_light, 0.35), upper);
	float edge_ = (1.0 - smoothstep(0.8, 2.2, away)) * upper;
	body = mix(body, min(body * 1.2 + 0.1, vec3(1.0)), edge_ * art_edge);
	o = mix(o, body, card);
	return paper_card(o, at, 0.8);
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {              // light is thin tissue in rings
	float much = max(add.r, max(add.g, add.b));
	if (own.b > 0.75) {
		return vec4(art_light, smoothstep(0.035, 0.05, much) * 0.13);
	}
	if (own.b < 0.10) {
		// one torn disc of tracing paper before the flame: brightest there, then steadily less, and its rim is uneven
		float r = length(q) + 0.10 * (art_a(px * 0.9).a - 0.5) + 0.05 * (art_a(px * 3.0).a - 0.5);
		float disc = (1.0 - smoothstep(0.66, 0.68, r)) * mix(0.62, 0.16, smoothstep(0.0, 0.62, r));
		disc = max(disc, 1.0 - smoothstep(6.0, 7.0, length(q) / max(fwidth(q.x), 0.0001)));
		return vec4(mix(art_lamp, art_light, 0.35 * (1.0 - smoothstep(0.0, 0.25, r))), disc * clamp(much * 14.0, 0.0, 1.0) * art_shine * clamp(own.g * 1.4, 0.0, 1.0));
	}
	return vec4(mix(mix(art_lamp, art_light, 0.25), art_dark, art_bars(own, q)), smoothstep(0.10, 0.30, much));
}

vec4 art_streak(vec3 add, vec2 q, float y) {                     // strips of tissue on the waves
	return vec4(art_lamp, smoothstep(0.14, 0.17, max(add.r, max(add.g, add.b))) * 0.62);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		float strip = 1.0 - smoothstep(0.75, 1.0, abs(q.x));
		return vec4(mix(c.rgb, art_light, 0.35 + 0.4 * own.w), strip * step(0.12, c.a + 0.10) * 0.85);
	}
	if (kind == 2) {
		return vec4(art_light, (1.0 - smoothstep(0.80, 0.98, length(q))) * (own.w < 0.9 ? 1.0 : 0.35));
	}
	return kind == 0 ? vec4(c.rgb, step(length(q), 0.6) * c.a) : c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	return vec4(c.rgb, smoothstep(0.35, 0.55, c.a) * min(c.a * 1.6, 1.0));
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	if (kind > 0.75) {
		return vec4(mix(haze_colour, art_light, 0.3), smoothstep(0.10, 0.12, c.a) * 0.35 * art_mist);
	}
	return kind < 0.25 ? vec4(mix(haze_colour, art_light * key, 0.55), art_puff(c.a, at, q) * 0.94) : vec4(mix(c.rgb, art_light * key, 0.4), c.a);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.12, 0.26, distance(calm, raw));
	vec3 p = art_strong(mix(calm, raw, fine), art_colour * 1.08);
	float upper = smoothstep(0.10, 0.125, l);                              // two sheets for each part of him, one in the light and one under it, and nothing between them
	vec3 low = p * mix(shade_colour, vec3(0.74, 0.70, 0.78), 0.5) * 0.94;
	vec3 o = mix(low, p * min(key_colour, vec3(1.05)) * 1.12, upper);
	float cut_ = smoothstep(0.40, 0.30, n.z) * smoothstep(0.05, 0.20, dot(n.xy, vec2(-0.6, 0.8)));      // and the bright edge where the scissors went, on the side of the light
	o = mix(o, min(o * 1.25 + art_light * 0.20, vec3(1.0)), cut_ * art_edge);
	vec4 a = art_a(at.xy * 330.0);
	o *= 1.0 + ((a.g - 0.5) * 0.17 + (a.r - 0.5) * 0.05) * art_grain * (1.0 - fine);
	return mix(o, raw * 1.25 + 0.1, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	return art_line_figures;
}

vec3 art_line_of(vec3 c, vec3 raw) {                                // where one piece of card ends on another: its cut edge, in its own colour
	return mix(raw * 0.30, art_dark, 0.40);
}
#endif

#ifdef ART_SHOW
#define ART_INNER 0.76
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	vec3 card = art_light * mix(vec3(1.0), key_colour, 0.35) * (0.96 + 0.10 * art_a(at).g);
	float border = near * (1.0 - c.a) * art_rim;
	vec4 o = c + vec4(card * border, border);
	float dark = max(drop * mix(0.58, 0.72, art_bright()), most * mix(0.78, 0.94, art_bright())) * (1.0 - o.a);                       // his shadow on the cards behind him, and a dark breath of it all round
	return o + vec4(art_dark * mix(1.0, 0.5, art_bright()) * dark, dark);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // a crescent of card with a tail of points
	if (uv.x > 1.5) {
		return vec4(art_light, 0.0);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(uv.x, 0.0, 1.0);
	float teeth = abs(fract(uv.y * (3.0 + 2.0 * heavy) + 0.2) * 2.0 - 1.0);
	float tail = 0.10 + old * 1.05 + 0.24 * teeth;
	float low = mix(0.86, 0.36 - 0.14 * heavy, smoothstep(tail, 1.0, x));                                  // narrow where it began
	float in_x = (x - tail) / max(fwidth(x), 0.0005);
	float in_y = min(uv.y - low, 0.985 - uv.y) / max(fwidth(uv.y), 0.0005);
	float in_ = min(in_x, in_y);
	float card = smoothstep(0.0, 1.4, in_) * (1.0 - smoothstep(0.97, 1.0, x));
	vec3 o = uv.y > mix(low, 1.0, 0.62) ? art_blow_colour : mix(art_heart, blade, 0.35);
	o = mix(art_light, o, smoothstep(2.6, 4.0, in_));
	o *= 1.0 + (art_b(px).a - 0.5) * 0.06;
	return vec4(o * mix(1.0, 0.78, dark), card);
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	if (kind == 0) {                                                                                     // a snip: a triangle that turns
		float a_ = seed * 6.28 + age * 7.0;
		vec2 p = mat2(vec2(cos(a_), sin(a_)), vec2(-sin(a_), cos(a_))) * vec2(q.x, q.y);
		float d = max(max(-p.y - 0.42, p.y * 0.5 + p.x * 0.87 - 0.42), p.y * 0.5 - p.x * 0.87 - 0.42);
		vec3 o = seed < 0.4 ? art_heart : (seed < 0.7 ? art_blow_colour : art_light);
		return vec4(mix(art_light, o, smoothstep(-0.06, -0.12, d)), (1.0 - smoothstep(0.0, 0.05, d)) * step(age, 0.9));
	}
	if (kind == 1) {                                                                                     // a round puff with a scalloped edge, two sheets
		float r = length(q) - 0.07 * abs(sin(atan(q.y, q.x) * 3.5 + seed * 6.0));
		float big = mix(0.62, 0.86, age);
		float a = 1.0 - smoothstep(big - 0.04, big, r);
		vec3 o = mix(art_dust, art_dust * 1.12 + 0.03, 1.0 - smoothstep(big * 0.62 - 0.03, big * 0.62, length(q + vec2(0.10, 0.14))));
		o = mix(o, art_light, smoothstep(big - 0.12, big - 0.08, r) * 0.7);
		return vec4(o, a * step(age, 0.55 + seed * 0.4));
	}
	float ang = atan(q.y, q.x) + seed * 6.28;
	float spike = abs(fract(ang * 1.4324) * 2.0 - 1.0);                                                        // 9 points
	float star = length(q) - mix(0.40, 0.94, spike);
	float inner = length(q) - mix(0.22, 0.60, spike);
	vec3 o = mix(art_light, art_heart, smoothstep(-0.05, -0.09, star));
	o = mix(o, art_light, 1.0 - smoothstep(-0.02, 0.02, inner));
	return vec4(o, (1.0 - smoothstep(-0.02, 0.02, star)) * step(age * 0.9, length(q)));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {                             // the box it all stands in: a little darker at its sides
	vec2 q = (px - vec2(960.0, 520.0)) / vec2(1240.0, 820.0);
	return c * mix(1.0, 0.80, smoothstep(0.35, 1.1, dot(q, q)));
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                       // with frame: a mount of light card, its window cut by hand
	vec2 q = px + textureLod(art_grain_a, px / 190.0 / ART_GRAIN_PX, 0.0).rg * 9.0;
	float in_ = art_from_edge(q);
	float card = 1.0 - smoothstep(art_frame - 0.7, art_frame + 0.7, in_);
	float fall = exp(-max(in_ - art_frame, 0.0) / 9.0) * 0.40 * step(0.5, art_frame);
	return vec4(mix(art_dark, art_paper * mix(vec3(1.0), art_key_now, 0.5), card), max(card, fall));
}
#endif
