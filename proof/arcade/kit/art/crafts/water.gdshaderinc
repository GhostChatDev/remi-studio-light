// Watercolour: colour in water on white paper. It runs into the wet, dries darker at its rim, blooms, and the paper shines through. Almost no line. art_base.gdshaderinc says what each function is for.

vec3 water_glaze(vec3 page, vec3 c, float much) {                 // a film of colour: it takes light away, it never lays white on
	vec3 t = clamp(c, vec3(0.02), vec3(1.0));
	return page * pow(t, vec3(much));
}

vec3 water_bright(vec3 c, float much) {                            // the colour as it is thinned with water, not with black
	vec3 t = art_strong(c, much);
	float top = max(max(t.r, max(t.g, t.b)), 0.03);
	return t / top * mix(0.52, 1.0, smoothstep(0.05, 0.62, top));
}

float water_day() {                                                     // 0 at night, 1 by day: at night the colours are deeper but not louder
	return smoothstep(0.24, 0.40, art_gray(art_sky_now));
}

#ifdef ART_PLACE
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	vec4 a = art_a(at * 1.1);
	vec2 bend = (vec2(art_a(at * 1.5).a, art_a(at.yx * 1.5 + 77.0).a) - 0.5) * art_wander * 2.0 * px;
	bend += (a.rg - 0.5) * art_wander * 0.45 * px;
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
	bend *= mix(1.0, 0.55, kind.x);
	float lod = 0.4 + 2.2 * far + 0.2 * kind.y;
	float s = mix(p.a, art_cover(uv + bend, lod), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.52, art_cover(uv, 1.6))) * art_has_soft;
	float d = ART_FAR(s, 0.46);
	float soft = mix(0.9, 9.0, smoothstep(0.25, 0.9, far));                                  // far away the paper was still wet
	float cover = max(smoothstep(-soft, soft, d), p.a * thin);
	float rim = exp(-pow((d - 1.6 - 1.2 * a.a) / 1.7, 2.0)) * (1.0 - smoothstep(0.25, 0.7, far)) * (1.0 - thin);        // the pigment gathers where the water stopped
	rim += exp(-max(d, 0.0) / 9.0) * 0.30 * (1.0 - far);
	float sl = mix(l, art_sun(uv + bend, mix(1.4, 1.1, kind.x) + 1.2 * far), art_has_soft);
	float d2 = ART_FAR(sl, 0.40);
	float second = smoothstep(-1.4, 1.4, -d2);                                                     // a second wash in the shade, laid on when the first one was dry
	rim = max(rim, exp(-pow((-d2 - 2.0) / 2.0, 2.0)) * 0.55 * (1.0 - far) * step(3.0, d));
	rim = max(rim, seam * 1.1 * (1.0 - far));                                                       // joints and frames: the tip of the brush, once
	p.rgb = mix(p.rgb, art_calm(uv + bend * 1.5, mix(2.0, 1.0, kind.x) + 1.2 * far, p.rgb), art_has_soft * (1.0 - 0.5 * thin));
	l = mix(l, sl, 0.8);
	p.a = cover;
	return vec4(rim, second * (1.0 - thin * 0.6), thin, 0.0);
}

vec3 art_lit(vec3 raw, float l, float haze) {
	return water_bright(raw, art_colour * mix(0.75, 1.0, water_day())) * mix(mix(vec3(0.94), shade / max(max(shade.r, max(shade.g, shade.b)), 0.01), 0.62), min(key, vec3(1.0)), smoothstep(0.2, 0.7, l));      // a brown trunk stays a cool brown in the shade
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 page = art_paper * mix(min(key, vec3(1.05)), vec3(1.0), 0.25);
	vec4 a = art_a(at);
	float slow = a.a;
	float tooth = a.r;
	float bloom = art_b(at * 0.62).b;
	float sunny = smoothstep(0.60, 0.88, l + (slow - 0.5) * 0.3);
	// how much colour is in the water: clouds of it, blooms that push it aside, grains in the tooth of the paper
	float much = art_wash * mix(1.30, 0.42, sunny) * (0.62 + 0.80 * slow) * mix(1.0, 0.72 + 0.62 * bloom, art_edge);
	much *= 1.0 + (0.5 - tooth) * 0.55 * art_grain;
	much = mix(much, much * 0.72, smoothstep(0.3, 1.0, far));
	// at night the land lies in two clear tones: a pale wash behind, a deep one before, or everything is one gray
	float night = 1.0 - water_day();
	much *= mix(1.0, mix(1.42, 0.34, smoothstep(0.02, 0.30, far)), night);
	vec3 one = mix(c.rgb, water_bright(haze_colour * mix(vec3(1.0), c.rgb * 1.6, 0.35), mix(1.15, 1.0, night)), smoothstep(0.10, 0.75, far) * 0.92);
	vec3 o = water_glaze(page, one, much);
	vec3 cool = water_bright(shade, mix(0.75, 0.9, water_day()));
	o = water_glaze(o, mix(one, cool, 0.40), k.y * art_wash * mix(0.95, 0.40, far) * (0.7 + 0.6 * slow) * mix(1.0, mix(1.35, 0.30, smoothstep(0.02, 0.30, far)), night));
	o = water_glaze(o, one * mix(vec3(1.0), cool, 0.4), k.x * art_edge * 1.25);
	o = mix(o, art_strong(o, 0.60) + vec3(0.020, 0.030, 0.045), night * (1.0 - smoothstep(0.02, 0.20, far)));       // three glazes of blue are louder than any night
	return vec4(o, c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	vec3 page = art_paper * min(key, vec3(1.05));
	float slow = art_a(at * vec2(0.55, 0.8)).a;
	float bloom = art_b(at * 0.8).b;
	float tooth = art_a(at * 1.2).r;
	float a = art_a(at * vec2(0.42, 0.62) + 70.0).a;
	vec3 brown = mix(vec3(0.84, 0.58, 0.38), vec3(0.52, 0.42, 0.44), smoothstep(30.0, 330.0, deep + (slow - 0.5) * 200.0));
	brown = mix(brown, water_bright(c, 1.6), 0.45);
	float much = art_wash * (0.85 + 0.9 * smoothstep(0.0, 330.0, deep)) * (0.55 + 0.85 * slow) * (0.72 + 0.6 * bloom) * (1.0 + (0.5 - tooth) * 0.6 * art_grain);
	vec3 o = water_glaze(page, brown, much);
	float d = ART_FAR(a, 0.50);
	float in_ = smoothstep(-1.0, 1.0, d) * smoothstep(20.0, 90.0, deep);
	o = water_glaze(o, mix(brown, vec3(0.62, 0.54, 0.62), 0.45), in_ * (0.42 + 0.5 * exp(-max(d, 0.0) / 3.0) * art_edge));
	return o;
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	vec3 page = art_paper * min(key, vec3(1.05));
	float slow = art_a(vec2(at.x * 0.45 + clock * 3.0, at.y * 1.8)).a;
	float long_ = art_a(vec2(at.x * 0.30 - clock * 5.0, at.y * 3.6 + 90.0)).a;
	vec3 blue = water_bright(mix(haze_colour, art_sky_now, 0.62), mix(0.72, 1.05, water_day()));
	float deep = smoothstep(0.0, 380.0, w.w);
	vec3 o = water_glaze(page, blue, art_wash * mix(0.42, 1.35, deep) * mix(0.62, 1.0, water_day()) * (0.6 + 0.8 * slow));
	o = water_glaze(o, mix(vec3(1.0), clamp(seen / max(max(page.r, page.g), 0.1), 0.0, 1.0), 0.62), 1.0);                    // the mirror ran into the wet
	float d = ART_FAR(long_, 0.57 - 0.05 * deep);
	float stroke = smoothstep(-0.8, 0.8, d) * smoothstep(6.0, 40.0, w.w);
	o = water_glaze(o, blue, stroke * (0.38 + 0.55 * exp(-max(d, 0.0) / 2.5) * art_edge));
	o = mix(o, page * 1.02, max(smoothstep(0.60, 0.95, w.x) * 0.55, smoothstep(0.3, 0.7, w.y) * 0.85) * smoothstep(0.35, 0.6, art_a(at * 1.4).r + 0.15));
	// the way of the sun: strips of paper the wash went round, each by itself, longer and further apart towards the one who looks
	float rows = sqrt(max(w.w, 0.0)) * 0.62 + (long_ - 0.5) * 0.30;
	float n = floor(rows);
	float strip = smoothstep(0.10, 0.24, fract(rows)) * (1.0 - smoothstep(0.52, 0.66, fract(rows)));
	float reach = w.z + (art_a(vec2(at.x * 0.9 + n * 137.0, n * 61.0)).a - 0.5) * 1.1 + (art_hash(vec2(n, 3.0)) - 0.5) * 0.65;
	float ends = smoothstep(0.38, 0.46, reach);
	o = mix(o, page * mix(vec3(1.0), art_glow_now, 0.3), strip * ends * step(0.03, w.z) * 0.85);
	return water_glaze(o, mix(blue, shade, 0.5), 1.5 * exp(-max(bank, 0.0) / 2.2) + 0.5 * exp(-max(bank, 0.0) / 11.0));      // at the bank it dried dark
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	if (house > 0.5) {
		return vec4(water_bright(c.rgb, art_colour * 0.8), c.a * 0.55);
	}
	float light_ = smoothstep(0.35, 0.6, art_gray(c.rgb));
	return vec4(mix(water_bright(shade, 1.2), art_paper * key, light_), c.a * mix(0.5, 1.2, light_));
}
#endif

#ifdef ART_SKY
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float slow = art_a(at * 0.55).a;
	float big = art_slow(at * 0.9);
	float bloom = art_b(at * 0.62).b;
	float tooth = art_a(at * 1.2).r;
	vec3 page = art_paper;
	float night = 1.0 - smoothstep(0.24, 0.40, art_gray(sky));
	vec3 t = water_bright(mix(mix(sky, middle, smoothstep(0.05, 0.60, y)), low, smoothstep(0.50, 0.95, y)), art_colour * mix(1.10, 0.86, night));
	t = mix(t, mix(t, middle, 0.35), night);
	// the clouds are where the paper stayed dry
	float edge = cover + (slow - 0.5) * 0.30;
	float dry = smoothstep(0.16, 0.52, edge);
	float much = art_wash * mix(1.10, 0.62, smoothstep(0.0, 0.75, y)) * mix(1.0, 1.55, night) * (0.55 + 0.9 * big) * (0.80 + 0.45 * bloom) * (1.0 + (0.5 - tooth) * 0.45 * art_grain);
	much *= 1.0 + 0.9 * exp(-pow((edge - 0.17) / 0.045, 2.0)) * art_edge * smoothstep(0.25, 0.05, y - 0.55);
	vec3 o = water_glaze(page, t, much * (1.0 - dry * mix(0.94, 0.70, night)));
	float under = smoothstep(0.62, 0.22, light + (slow - 0.5) * 0.25) * dry;
	o = water_glaze(o, water_bright(cloud_shade, 1.6), under * 0.62 * art_wash * (0.7 + 0.5 * bloom));
	// the sun was lifted out with a cloth, and its colour ran
	vec3 warm = mix(water_bright(glow, 1.5), vec3(1.0, 0.80, 0.42), 1.0 - night);
	float open = 1.0 - smoothstep(0.25, 0.6, cover) * 0.8;
	o = mix(o, page * mix(vec3(1.0), warm, 0.5), exp(-r * r / 14000.0) * 0.85 * open);
	float rr = r + (slow - 0.5) * 12.0;
	float round_ = 1.0 - smoothstep(41.0, 44.0, rr);
	o = mix(o, page * mix(warm, vec3(1.0), 0.25 + 0.6 * night), round_ * open);
	o = water_glaze(o, warm, exp(-pow((rr - 42.0) / 2.4, 2.0)) * 0.8 * open * (1.0 - night * 0.5));
	float star = smoothstep(0.12, 0.35, art_gray(c) - art_gray(mix(sky, middle, y))) * night * (1.0 - smoothstep(0.05, 0.2, cover)) * smoothstep(90.0, 200.0, r);
	return mix(o, page, star * 0.9);
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	if (own.b > 0.75) {
		return vec4(art_paper, much * 0.42);
	}
	if (own.b < 0.10) {
		float r = length(q);
		r += (art_a(px).a - 0.5) * 0.30 * smoothstep(0.50, 0.85, r);                                       // only its rim ran into the wet
		float a = pow(1.0 - smoothstep(0.0, 1.0, r), 1.7) * 0.72;                                   // one drop of colour in the wet: strongest at the flame, then steadily less
		a = max(a * art_lantern(q), 1.0 - smoothstep(4.0, 8.0, length(q) / max(fwidth(q.x), 0.0001)));
		return vec4(mix(art_lamp, art_paper, 1.0 - smoothstep(2.0, 26.0, length(q) / max(fwidth(q.x), 0.0001))), a * clamp(much * 14.0, 0.0, 1.0) * clamp(own.g * 1.4, 0.0, 1.0) * art_shine);
	}
	return vec4(mix(mix(mix(art_lamp, art_heart, 0.4), art_paper, smoothstep(0.35, 0.8, much)), art_line, art_bars(own, q) * 0.85), clamp(much * 1.7, 0.0, 0.92));
}

vec4 art_streak(vec3 add, vec2 q, float y) {
	return vec4(art_lamp, smoothstep(0.05, 0.42, max(add.r, max(add.g, add.b))) * 0.62);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(mix(art_line, c.rgb, 0.4), c.a * 0.75);
	}
	if (kind == 2) {
		return vec4(art_paper, (1.0 - smoothstep(0.55, 1.0, length(q))) * (own.w < 0.9 ? 1.0 : 0.35));
	}
	return c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	return art_rimmed(c, kind, water_glaze(art_paper, water_bright(c.rgb, art_colour), 0.9), 0.55);
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	if (kind > 0.75) {
		return vec4(art_paper * mix(vec3(1.0), haze_colour, 0.45), c.a * 1.5 * art_mist);
	}
	return vec4(mix(c.rgb, art_paper * key, 0.45), c.a * (0.75 + 0.5 * art_b(at).b));
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.12, 0.28, distance(calm, raw));
	vec3 t = water_bright(mix(calm, raw, fine), art_colour * 0.76);                                    // mixed with water, not from the tube
	vec3 page = art_paper * min(key_colour, vec3(1.05));
	float slow = art_a(at.xy * 420.0).a;
	float bloom = art_b(at.xy * 300.0).b;
	float tooth = art_a(at.xy * 520.0).r;
	float ll = l + (slow - 0.5) * 0.35;
	float much = art_wash * mix(1.95, 1.0, smoothstep(0.05, 0.85, ll)) * (0.62 + 0.76 * bloom) * (1.0 + (0.5 - tooth) * 0.35 * art_grain);
	vec3 o = water_glaze(page, t, much);
	float second = smoothstep(0.10, -0.02, ll);
	float rim = exp(-pow((ll - 0.02) / 0.05, 2.0));
	o = water_glaze(o, mix(t, water_bright(shade_colour, 1.7), 0.5), second * 0.95 * art_wash + rim * 0.40 * art_edge);
	o = mix(o, page * mix(vec3(1.0), t, 0.25), smoothstep(0.78, 0.92, ll) * 0.62 * (1.0 - fine));
	o = mix(o, mix(art_line * 0.6, raw, 0.35), smoothstep(0.24, 0.12, art_gray(raw)) * 0.94);
	return mix(o, raw * 1.2 + 0.1, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	float s = 0.5 + 0.5 * sin(dot(at, vec3(25.0, 21.0, 15.0)));
	return art_line_figures * mix(1.0, 0.3 + 1.4 * s, art_line_swell);
}

vec3 art_line_of(vec3 c, vec3 raw) {                                 // no pen: the colour itself, dried dark
	return mix(water_bright(raw, 1.1) * 0.42, art_line, 0.35);
}
#endif

#ifdef ART_SHOW
#define ART_INNER mix(0.48, 0.74, art_bright())
#define ART_REACH mix(0.90, 1.0, 1.0 - water_day())
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	// his colour dried dark right at his edge, and outside of that the paper was left dry: a dark and a light band at every hour, so he comes off every wash. At night the dry strip is a little wider
	float slow = art_a(at * 1.4).a;
	float line = near * mix(0.80, 1.0, smoothstep(0.30, 0.60, slow)) * (1.0 - c.a);
	vec4 o = c + vec4(art_line * 0.72 * line, line);
	float dry = most * (1.0 - o.a) * art_rim;
	return o + vec4(art_paper * mix(vec3(1.0), min(key_colour, vec3(1.0)), 0.35) * dry, dry);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {      // one wet stroke: thin in the middle, dark where it dries
	if (uv.x > 1.5) {
		return vec4(art_blow_colour, c.a * 0.4);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float x = clamp(uv.x, 0.0, 1.0);
	float slow = art_a(vec2(uv.x * 420.0, uv.y * 90.0)).a;
	float bloom = art_b(vec2(uv.x * 300.0, uv.y * 80.0)).b;
	float low = mix(0.80, 0.40 - 0.16 * heavy, smoothstep(0.0, 0.9, x)) + (slow - 0.5) * 0.10;
	float in_ = min(uv.y - low, 0.985 - uv.y + (slow - 0.5) * 0.02);
	float body = smoothstep(0.0, 0.025, in_);
	float rim = exp(-pow((in_ - 0.03) / 0.022, 2.0));
	float life = art_life(uv, old, slow);
	vec3 o = mix(mix(art_heart, blade, 0.25), art_blow_colour, clamp(rim + smoothstep(0.80, 0.98, uv.y) * 0.75 + (0.5 - bloom) * 0.4, 0.0, 1.0));
	return vec4(o, body * clamp(0.66 + 0.45 * rim + 0.40 * (bloom - 0.3) + smoothstep(0.78, 0.98, uv.y) * 0.3, 0.0, 0.96) * life * mix(1.0, 0.75, dark));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	float slow = art_a(q * 60.0 + seed * 500.0).a - 0.5;
	float r = length(q) + slow * 0.30;
	if (kind == 0) {                                                                                 // a drop, with a tail while it flies
		float wide = smoothstep(-1.0, 0.45, q.x) * 0.72;
		float d = min(wide - abs(q.y), 0.72 - length(q - vec2(0.25, 0.0)));
		float a = smoothstep(0.0, 0.08, d);
		return vec4(mix(art_blow_colour, mix(art_heart, art_blow_colour, step(0.6, seed)), smoothstep(0.05, 0.22, d)), a * mix(0.95, 0.55, smoothstep(0.06, 0.3, d)) * (1.0 - age * 0.6));
	}
	if (kind == 1) {
		float a = 1.0 - smoothstep(0.55, 0.85, r);
		float rim = exp(-pow((r - 0.62) / 0.09, 2.0));
		return vec4(mix(art_dust, art_line, rim * 0.25), clamp(a * 0.50 + rim * 0.30, 0.0, 1.0) * (1.0 - age));
	}
	float ray = pow(abs(cos(atan(q.y, q.x) * 3.5 + seed * 3.0)), 3.0);
	float d = mix(0.30, 0.92, ray) * (0.55 + 0.45 * age) - r;                                            // a splash that spreads
	float a = smoothstep(0.0, 0.10, d);
	float rim = exp(-pow((d - 0.08) / 0.06, 2.0));
	return vec4(mix(mix(art_paper, art_heart, smoothstep(0.25, 0.0, d)), art_blow_colour, rim * 0.6), clamp(a * 0.72 + rim * 0.3, 0.0, 1.0) * (1.0 - age * age));
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {
	vec4 a = art_a(px * 0.9);
	c *= 1.0 + (a.r - 0.5) * 0.13 * art_grain;                                                             // the tooth of heavy paper
	return c;
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                                  // the paper was taped down: the wash ends in tongues and dried darker there
	float in_ = art_from_edge(px);
	if (in_ > art_frame + 60.0) {
		return vec4(0.0);
	}
	vec4 a = art_a(px * 0.9);
	float edge = in_ + (art_a(px * 0.55).a - 0.5) * 56.0 + (a.a - 0.5) * 14.0;
	vec3 page = art_paper * mix(vec3(1.0), art_key_now, 0.3) * (0.95 + 0.07 * a.r);
	float bare = 1.0 - smoothstep(art_frame - 2.0, art_frame + 5.0, edge);
	float rim = 0.20 * exp(-pow((edge - art_frame - 6.0) / 4.0, 2.0)) * art_edge;
	return vec4(mix(art_line, page, bare), max(bare, rim));
}
#endif
