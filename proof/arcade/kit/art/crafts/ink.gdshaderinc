// Storybook ink: warm paper, a pen line that swells and breaks, loose washes of colour that stop before the line, the light left white. art_base.gdshaderinc says what each function is for.

float ink_pen(float d, float wide, float slow, float fast) {          // d: px inside an outline; the line lies just inside
	float w = wide * mix(1.0, 0.15 + 1.9 * slow * slow + 0.5 * fast, art_line_swell);
	return (1.0 - smoothstep(w * 0.5 - 0.5, w * 0.5 + 0.7, abs(d - w * 0.4))) * smoothstep(0.35, 0.9, w);
}

#if defined(ART_PLACE) || defined(ART_SKY)
// Lines of shade. The hand turns with every patch of a palm's width (three angles, one of them the other way round), its lines stand closer or wider, each stops after a finger's length and thins out,
// and between two patches and over a quarter of the shade there is only the wash. much: 0 none to 0.5 black
float ink_hatch(vec2 at, float much, float lean) {
	float where = art_a(at * 0.62 + 31.0).a + lean;
	float one = step(0.47, where) + step(0.55, where);                         // 0, 1, 2: which patch
	float gap = min(abs(where - 0.47), abs(where - 0.55));
	float tilt = one < 0.5 ? -0.38 : (one < 1.5 ? 0.10 : 0.62);                  // from the 45 degrees of the picture of grain
	vec2 q = vec2(at.x * cos(tilt) - at.y * sin(tilt), at.x * sin(tilt) + at.y * cos(tilt));
	q.x = one > 0.5 && one < 1.5 ? -q.x : q.x;
	q *= one < 0.5 ? 1.15 : (one < 1.5 ? 0.80 : 1.0);
	vec2 along = vec2(q.x - q.y, q.x + q.y) * 0.7071;                            // x along a line, y across all of them
	float ends = art_a(vec2(along.x * 0.9, along.y * 3.3)).a;
	much -= 0.34 * smoothstep(0.50, 0.34, ends) + 0.10 * (0.5 - ends);
	much *= smoothstep(0.30, 0.42, art_a(at * 0.95 + 160.0).a);                   // here it stayed a wash
	return smoothstep(0.02, 0.15, much - art_b(q).r) * smoothstep(0.004, 0.018, gap);
}
#endif

#ifdef ART_PLACE
vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far) {
	vec4 a = art_a(at * 0.9);
	float slow = art_a(at * 3.1).a;
	vec2 kind = art_kind(uv);
	float seam = art_seam(p.rgb, uv);
	float lod = mix(1.3, 0.8, kind.x) + 1.2 * far;
	vec2 bend = (vec2(a.a, slow) - 0.5) * art_wander * mix(2.0, 1.2, kind.x) * px;
	float s = mix(p.a, art_cover(uv + bend, 2.3 * kind.y), art_has_soft);                // a pen draws round a heap of leaves, not round each of its holes
	float sl = mix(l, art_sun(uv + bend, lod), art_has_soft);
	float thin = (1.0 - smoothstep(0.30, 0.52, art_cover(uv, 1.6))) * art_has_soft;
	float d = ART_FAR(s, 0.5);
	float line = ink_pen(d, art_line_wide * (1.0 - 0.85 * far) * art_breath(slow), slow, a.r) * (1.0 - thin) * mix(1.0, smoothstep(0.35, 0.60, slow) * 0.8, kind.y);
	float form = ink_pen(ART_FAR(sl, 0.44), art_line_wide * (0.62 - 0.6 * far), art_a(at * 2.3 + 90.0).a, a.r) * smoothstep(2.0, 6.0, d) * smoothstep(0.42, 0.60, art_a(at * 1.7).a) * (1.0 - 0.85 * kind.y);
	// shade is drawn: the deeper, the thicker the lines, and none where the light is
	float deep = smoothstep(0.46, 0.08, sl);
	float hatch = ink_hatch(at, mix(-0.05, 0.50, deep), 0.0) * 0.72 * art_hatch * (1.0 - 1.5 * min(far, 0.6));
	float round_ = art_cover(uv, 2.4 - 0.6 * kind.x);                                            // what a coarser look does not see is no edge: the holes in leaves get no worms of ink
	line *= mix(1.0, smoothstep(0.06, 0.20, round_) * (1.0 - smoothstep(0.76, 0.88, round_)), art_has_soft * (1.0 - kind.x));
	line = max(line, max(form * 0.85, hatch * (1.0 - thin)));
	line = max(line, thin * p.a * mix(0.45, 0.62, kind.y));                                       // and a few single blades
	line = max(line, seam * (1.0 - thin) * (0.45 + 0.75 * slow) * (1.0 - 0.8 * far));
	// the colour stops before the line, and runs over it here and there
	float dry = d + (art_a(at * 1.4 + 200.0).a - 0.5) * 16.0 * smoothstep(0.0, 1.0, art_gap);
	float in_ = mix(smoothstep(art_gap - 0.8, art_gap + 1.6, dry), 1.0, max(thin, 0.55 * far));
	float pool = exp(-pow((dry - art_gap - 2.5) / 2.2, 2.0));                      // where a wash ends it dries a little darker
	float white = smoothstep(0.62, 0.86, sl + (a.a - 0.5) * 0.35) * (1.0 - thin);
	p.rgb = mix(p.rgb, art_calm(uv, 1.0, p.rgb), 0.75 * art_has_soft);
	l = mix(l, sl, 0.7);
	p.a = max(p.a, line * step(0.0, d + 1.0));
	return vec4(in_ * (1.0 - 0.80 * white) * mix(1.0, 0.72 + 0.55 * art_a(at * 0.7 + 50.0).a, 0.8), line, pool, thin);
}

vec3 ink_wash(vec3 raw, float l) {                                    // colour on paper: light goes through it and comes back
	vec3 t = art_strong(raw, art_colour);
	t = t / max(max(t.r, max(t.g, t.b)), 0.30);                            // only its colour ...
	t = mix(vec3(1.0), t, 0.80) * mix(0.62, 1.0, smoothstep(0.10, 0.55, art_gray(raw)));      // ... and a little of how dark it is
	return art_paper * t * mix(shade / max(max(shade.r, max(shade.g, shade.b)), 0.01) * 0.72 * max(key.g, 0.5), min(key, vec3(1.06)), smoothstep(0.25, 0.62, l));
}

vec3 art_lit(vec3 raw, float l, float haze) {
	return ink_wash(raw, l);
}

vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far) {
	vec3 page = art_paper * min(key, vec3(1.06));
	page = mix(page, haze_colour, far * 0.55);
	vec3 o = mix(page, c.rgb, clamp(k.x * art_wash * (1.0 - 0.25 * far), 0.0, 1.0));
	o *= 1.0 - 0.13 * k.z * k.x * vec3(0.8, 0.9, 0.7);
	vec3 pen = mix(art_line, o, clamp(far * 1.35, 0.0, 0.72));
	return vec4(mix(o, pen, clamp(k.y, 0.0, 1.0) * 0.94), c.a);
}

vec3 art_earth(vec3 c, vec2 at, float deep) {
	vec3 page = art_paper * min(key, vec3(1.06));
	vec4 a = art_a(at);
	float slow = art_a(at * 0.8).a;
	float stops = smoothstep(0.0, 60.0, 300.0 * slow + 60.0 - deep);          // the wash runs out below, the rest is hatched
	vec3 o = mix(page, c, art_wash * (0.68 + 0.25 * stops) * (0.8 + 0.3 * a.r));
	float dark = smoothstep(8.0, 60.0, deep) * (0.34 + 0.24 * smoothstep(80.0, 330.0, deep));
	vec2 lie = vec2(at.x, deep) * 0.9;                                                      // the hand follows the slope
	float h = ink_hatch(lie, dark * (0.55 + 0.6 * slow), 0.0);
	h = max(h, ink_hatch(vec2(-lie.x + 700.0, lie.y), smoothstep(190.0, 440.0, deep) * 0.36, 0.02));
	return mix(o, art_line, h * 0.66 * mix(0.6, 1.0, art_hatch));
}

vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank) {
	vec3 page = art_paper * min(key, vec3(1.06));
	float slow = art_a(vec2(at.x * 0.5, at.y * 3.0)).a;
	vec3 wash = page * mix(vec3(1.0), haze_colour / max(max(haze_colour.r, max(haze_colour.g, haze_colour.b)), 0.01), 0.4) * vec3(0.72, 0.90, 1.0) * mix(0.96, 0.66, smoothstep(0.0, 420.0, w.w));
	vec3 o = mix(page, wash, smoothstep(0.30, 0.52, slow + 0.10));
	o = mix(o, seen * mix(vec3(1.0), wash, 0.4), 0.42);
	float stroke = smoothstep(0.35, 0.9, w.x) * smoothstep(0.50, 0.66, art_b(vec2(at.x * 0.22, at.y * 2.4)).g);
	o = mix(o, art_line, stroke * 0.55 * mix(0.35, 1.0, smoothstep(0.0, 260.0, w.w)));
	vec4 hand = art_a(vec2(at.x * 0.9, 40.0));                                 // the far shore is drawn by hand too: it sways, swells and stops
	o = mix(o, art_line, (1.0 - smoothstep(0.5, 1.0 + 1.6 * hand.a, abs(w.w - 5.0 - (hand.a - 0.5) * 9.0 - hand.r))) * 0.7 * smoothstep(0.40, 0.48, art_a(vec2(at.x * 0.4, 90.0)).a));
	o = mix(o, art_line, smoothstep(0.45, 0.75, w.y) * 0.8);
	o = mix(o, page * 1.03, smoothstep(0.44, 0.56, w.z + (art_b(vec2(at.x * 0.45, at.y * 1.6)).g - 0.5) * 0.7) * 0.8);
	o = mix(o, page, (1.0 - smoothstep(5.0, 9.0, bank + (slow - 0.5) * 8.0)) * 0.55);
	return mix(o, art_line, ink_pen(bank, art_line_wide, art_a(at * 1.7).a, 0.5) * 0.85);                                    // the bank: a wash that stops, and the pen beside it
}

vec4 art_mirror(vec4 c, float house, vec2 at, float down) {
	if (house > 0.5) {
		return vec4(mix(c.rgb, haze_colour, 0.35), c.a * 0.75);
	}
	float light_ = smoothstep(0.35, 0.6, art_gray(c.rgb));
	return vec4(mix(art_line, art_paper * key, light_), c.a * mix(0.55, 1.3, light_) * step(0.10, c.a));
}
#endif

#ifdef ART_SKY
#define ART_CLOUDS 9.0
vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at) {
	float bright = clamp(art_gray(c) * 1.35, 0.0, 1.0);
	vec3 t = art_strong(c, art_colour);
	t = t / max(max(t.r, max(t.g, t.b)), 0.12);
	float night = 1.0 - smoothstep(0.24, 0.42, art_gray(c));
	vec3 page = art_paper * mix(vec3(1.0), mix(t * 0.95, vec3(1.0), 0.10), mix(0.10, 0.52, night));
	float slow = art_a(at * 0.62).a;
	float big = art_slow(at * 0.8);
	// a wash from above that runs out in tongues, round clouds of bare paper
	float w = smoothstep(-0.06, 0.10, 0.80 - y + (big - 0.5) * 0.9 + (slow - 0.5) * 0.35 - smoothstep(0.18, 0.45, cover) * 1.6);
	w = max(w, night * (1.0 - smoothstep(0.25, 0.55, cover) * 0.7));
	float rim = smoothstep(0.0, 0.5, w) * (1.0 - smoothstep(0.5, 1.0, w));
	vec3 o = mix(page, page * mix(vec3(1.0), t, 0.9) * mix(0.96, mix(0.72, 0.30, night), 1.0 - bright * 0.6), w * art_wash * (0.72 + 0.4 * slow));
	o *= 1.0 - 0.08 * rim;
	float under = smoothstep(0.52, 0.25, light) * smoothstep(0.4, 0.8, cover);
	o = mix(o, page * mix(t, vec3(0.80, 0.80, 0.88), 0.6), under * 0.45 * art_wash);
	// the pen: round the clouds, a few lines in their shade
	float pen = ink_pen(ART_FAR(cover, 0.50), art_line_wide * 0.72, slow, tone) * smoothstep(0.40, 0.62, art_a(at * 1.1 + 70.0).a) * smoothstep(0.010, 0.024, length(vec2(dFdx(cover), dFdy(cover)))) * (1.0 - smoothstep(0.85, 1.0, y));
	float h = ink_hatch(at, under * 0.36, 0.0) * art_hatch;
	o = mix(o, art_line, max(pen * 0.80, h * 0.35) * (1.0 - 0.35 * night));
	// sun and moon: a round_ of colour beside its circle of ink
	float free = 1.0 - smoothstep(0.2, 0.5, cover);
	float round_ = 1.0 - smoothstep(38.0, 41.0, length(px - px + vec2(r, 0.0)) + (slow - 0.5) * 8.0);
	float moon_ = 1.0 - smoothstep(0.30, 0.37, art_gray(art_sky_now));                       // by the colour of the hour: low over the land the sky is light at night too
	vec3 face = mix(art_paper * vec3(1.0, 0.80, 0.42), art_paper * 1.02, moon_);
	o = mix(o, face, round_ * free);
	o = mix(o, mix(art_line, art_paper, night), ink_pen(-abs(r - 46.0) + 1.5, art_line_wide * 0.8, slow, tone) * free * 0.9);
	// one star here and there comes with the wash of the night
	return o;
}
#endif

#ifdef ART_AIR
vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px) {
	float much = max(add.r, max(add.g, add.b));
	if (own.b > 0.75) {
		return vec4(art_paper, much * 0.55 * step(0.45, art_b(px * 0.8).r));                     // the sun in lines of bare paper
	}
	float ring = own.b < 0.10 ? 1.0 - smoothstep(0.75, 1.0, length(q) + (art_a(px).a - 0.5) * 0.5) : 1.0;
	if (own.b < 0.10) {                                                                          // the page gets warm round the lamp, and the lamp itself stays a drawn thing
		return vec4(mix(art_lamp, art_paper, smoothstep(0.35, 0.8, much)), clamp(much * 1.5 * art_shine, 0.0, 0.78) * ring * art_lantern(q));
	}
	return vec4(mix(mix(art_lamp, art_paper, smoothstep(0.35, 0.8, much)), art_line, art_bars(own, q) * 0.9), clamp(much * 1.5 * art_shine, 0.0, 0.92));
}

vec4 art_streak(vec3 add, vec2 q, float y) {                      // lamplight on water: short strokes of the wash
	float much = max(add.r, max(add.g, add.b));
	return vec4(art_lamp, smoothstep(0.10, 0.34, much) * 0.72);
}

vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own) {
	if (kind == 1) {
		return vec4(art_line, c.a * 0.75);
	}
	if (kind == 2) {
		float r = length(q);
		return vec4(mix(art_line, art_light, 1.0 - smoothstep(0.55, 0.75, r)), (1.0 - smoothstep(0.85, 1.0, r)) * (own.w < 0.9 ? 1.0 : 0.3));
	}
	return kind == 0 ? vec4(mix(art_heart, art_line, 0.4), c.a * 0.55) : c;
}

vec4 art_sign(vec4 c, float kind, vec2 q) {
	return art_rimmed(c, kind, art_paper * art_strong(c.rgb / max(max(c.r, max(c.g, c.b)), 0.2), art_colour), 0.35);
}
#endif

#ifdef ART_SMOKE
vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at) {
	if (kind > 0.75) {
		return vec4(art_paper * mix(vec3(1.0), haze_colour, 0.4), c.a * 1.1 * art_mist);
	}
	return kind > 0.25 ? vec4(art_paper, c.a) : vec4(mix(art_paper * mix(vec3(1.0), key, 0.7), haze_colour, 0.35), art_puff(c.a, at, q) * 0.90);
}
#endif

#ifdef ART_SKIN
vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own) {
	float fine = smoothstep(0.10, 0.30, distance(calm, raw));                               // eyes, mouth, seams: these stay as they were painted
	vec3 p = art_strong(mix(calm, raw, max(0.55, fine)), art_colour * 1.12);
	float gray = art_gray(p);
	vec3 t = p * mix(1.30, 1.0, smoothstep(0.3, 0.8, gray));
	float slow = art_a(at.xy * 620.0).a;
	float lit = smoothstep(-0.02, 0.10, l - 0.06 + (slow - 0.5) * 0.35 + h * 0.25);
	vec3 bright = art_paper * mix(vec3(1.0), t * 1.12, art_wash);
	vec3 o = mix(bright * mix(shade_colour, vec3(0.80, 0.76, 0.84), 0.45) * 0.86, bright * min(key_colour, vec3(1.0)), lit);
	o = mix(o, art_paper * mix(vec3(1.0), t, 0.18), smoothstep(0.74, 0.88, l + (slow - 0.5) * 0.3) * 0.62 * (1.0 - fine));              // the light is left white
	float deep = smoothstep(0.12, -0.55, l);
	float hatch = smoothstep(0.0, 0.18, deep * 0.50 - art_b(at.xy * vec2(1.0, -1.0) * 520.0).r) * art_hatch * step(0.12, gray);
	o = mix(o, art_line, hatch * 0.55 * (1.0 - fine));
	o = mix(o, art_line, smoothstep(0.24, 0.12, art_gray(raw)) * 0.94);
	return mix(o, art_paper * raw * 1.4 + 0.15, own.a);
}
#endif

#ifdef ART_LINE
float art_swell(vec3 at) {
	float s = 0.5 + 0.5 * sin(dot(at, vec3(29.0, 23.0, 17.0)) + art_beat * 2.1) * sin(dot(at, vec3(-11.0, 19.0, 7.0)) + 1.0 + art_beat);
	return art_line_figures * mix(1.0, 0.45 + 1.35 * s, art_line_swell);
}

vec3 art_line_of(vec3 c, vec3 raw) {
	return mix(art_line, c, 0.12);
}
#endif

#ifdef ART_SHOW
#define ART_INNER 0.47
#define ART_LEAN 1.9
vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face) {
	// a bold line round him, thicker than any line of the land, with a little bare paper outside of it here and there
	float slow = art_a(at * 1.6).a;
	float round_ = near * mix(0.80, 1.0, smoothstep(0.35, 0.5, slow)) * (1.0 - c.a) * art_rim;             // thin where the light comes from, heavy in his shade and under his feet
	c.rgb *= 0.95 + 0.10 * art_a(at).r;
	vec4 o = c + vec4(art_line * round_, round_);
	float night = 1.0 - smoothstep(0.26, 0.42, art_gray(art_sky_now));                    // on a dark wash the line alone is not enough: there the paper stayed bare outside of it
	float bare = max(most, smoothstep(0.35, 0.65, drop)) * (1.0 - o.a) * night;
	return o + vec4(art_paper * mix(vec3(1.0), key_colour, 0.5) * bare, bare);
}
#endif

#ifdef ART_BLOW
vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade) {
	if (uv.x > 1.5) {
		return vec4(art_blow_colour, c.a * 0.5);
	}
	float heavy = clamp((weight - 1.0) / 3.0, 0.0, 1.0);
	float hair = art_b(vec2(uv.x * 260.0, uv.y * 150.0 + 40.0)).g;
	float y = uv.y + 0.02 * sin(uv.x * 8.0);
	float body = smoothstep(0.50 - 0.18 * heavy, 0.78, y) * (1.0 - smoothstep(0.95, 0.995, y));      // full at the point, dry towards the hand
	float full = smoothstep(0.0, 0.16, body * (0.55 + 0.75 * uv.x) - (1.0 - hair) * 0.80);
	float wash = smoothstep(0.42, 0.50, y + (hair - 0.5) * 0.06) * (1.0 - smoothstep(0.80, 0.86, y)) * smoothstep(0.12, 0.3, uv.x);
	float life = art_life(uv, old, hair);
	vec3 o = mix(mix(art_heart, blade, 0.3), art_blow_colour, full);
	return vec4(o, max(full * 0.96, wash * 0.80) * life * mix(1.0, 0.75, dark));
}
#endif

#ifdef ART_BIT
vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at) {
	float hair = art_b(q * 70.0 + seed * 400.0).b;
	float r = length(q) + (hair - 0.5) * 0.45;
	if (kind == 0) {                                                                     // a splash of the pen, thick at the head
		float wide = smoothstep(-1.0, 0.5, q.x) * sqrt(max(1.0 - pow(max((q.x - 0.5) / 0.5, 0.0), 2.0), 0.0)) * (1.0 - age * 0.8);
		float a = 1.0 - smoothstep(wide * 0.75, wide * 0.75 + 0.12, abs(q.y));
		return vec4(mix(art_line, art_heart, step(0.55, seed)), a * step(0.03, wide));
	}
	if (kind == 1) {                                                                     // a curl of dust: an open line round a little wash
		float ring = 1.0 - smoothstep(0.05, 0.13, abs(r - 0.72));
		float open = smoothstep(-0.2, 0.2, sin(atan(q.y, q.x) + seed * 6.28) + 0.8 - age * 1.6);
		float a = max(ring * open, (1.0 - smoothstep(0.55, 0.72, r)) * 0.55 * (1.0 - age));
		return vec4(mix(mix(art_paper, art_dust, 0.6), art_line, ring * open), a * (1.0 - smoothstep(0.75, 1.0, age)));
	}
	float ray = pow(abs(cos(atan(q.y, q.x) * 4.0 + seed * 3.0)), 5.0);
	float star = 1.0 - smoothstep(0.0, 0.10, length(q) - mix(0.26, 0.95 - 0.25 * hair, ray));
	float hole = smoothstep(0.0, 0.10, length(q) - age * 0.9);
	float rim = smoothstep(-0.16, -0.04, length(q) - mix(0.26, 0.95 - 0.25 * hair, ray));
	return vec4(mix(art_paper, art_line, max(rim, 1.0 - smoothstep(0.0, 0.05, length(q) - age * 0.9 - 0.06))), star * hole);
}
#endif

#ifdef ART_SHEET
vec3 art_sheet(vec3 c, vec2 px, vec2 at) {
	vec4 a = art_a(px * 1.1);
	c *= mix(1.0, 0.93 + 0.12 * a.r, art_grain) * mix(1.0, 0.97 + 0.06 * a.g, art_grain);
	return c;
}
#endif

#ifdef ART_PAGE
vec4 art_page(vec2 px) {                                              // the wash stops before the edge of the page
	float in_ = art_from_edge(px);
	if (in_ > art_frame + 30.0) {
		return vec4(0.0);
	}
	vec4 a = art_a(px * 1.1);
	float edge = in_ + (art_a(px * 0.8).a - 0.5) * 40.0 + (a.r - 0.5) * 4.0;
	return vec4(art_paper * mix(vec3(1.0), art_key_now, 0.35) * (0.95 + 0.06 * a.r), 1.0 - smoothstep(art_frame - 1.0, art_frame + 3.0, edge));
}
#endif
