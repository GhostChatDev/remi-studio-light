shader_type canvas_item;
render_mode unshaded;
// The hand that paints all signs of a painted game (WldInk): brush, pencil, dust, leaf, drop, paper, spark. No pictures, only noise.
// UV.x = kind * 64 + u, UV.y = seed * 4 + 2 + v. u: along the stroke in widths of the stroke, or 0..1 over a small thing; v: -1..1 across it.
// COLOR.a says how much paint is left: it dries and tears open grain by grain, it is never a veil that fades.

uniform vec3 dark = vec3(0.62, 0.60, 0.78);      // light in the shadow, as a part of the light in the sun: WldPlace.light_at
uniform vec2 way = vec2(-0.7, -0.7);             // to where the light comes from
uniform vec2 paper = vec2(336.0, 206.0);         // px, only for the sheet of the counter: WldTally says how large it is now

varying vec4 ink;
varying float veil;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cloud(vec2 p) {
	return noise(p) * 0.6 + noise(p * 2.3 + 7.1) * 0.28 + noise(p * 5.1 + 3.7) * 0.12;
}

// 1 where paint is still there: `grain` 0..1 is how much of it lay there
float stays(float left, float grain) {
	float need = (1.0 - left) * 1.25 - 0.14;
	return smoothstep(need, need + 0.14, grain);
}

void vertex() {
	ink = COLOR;
	veil = 1.0;
	if (ink.a > 1.0) {                           // WldInk.veiled: nothing dries, all of it gets thinner together
		veil = ink.a - 1.0;
		ink.a = 1.0;
	}
}

void fragment() {
	float kind = floor(UV.x / 64.0);
	float u = UV.x - kind * 64.0;
	float seed = floor(UV.y / 4.0);
	float v = UV.y - seed * 4.0 - 2.0;
	vec2 own = vec2(seed * 3.17, seed * 7.43);
	vec2 p = vec2(u * 2.0 - 1.0, v);
	float soft = fwidth(v) * 1.2 + 0.001;
	vec3 c = ink.rgb;
	float a = 0.0;
	float thick = 1.0 / max(length(vec2(dFdx(v), dFdy(v))), 0.0001);      // px from the middle of the stroke to its edge
	vec2 fine = vec2(u * 2.0, v) * thick;                                // px along and across it: the grain of paper and hairs is as fine for a large sign as for a small one
	if (kind < 0.5) {                            // a stroke of a brush: hairs along it, an uneven edge, and places where the brush ran dry
		float hair = noise(vec2(fine.x * 0.035, fine.y * 0.42) + own) * 0.65 + noise(vec2(fine.x * 0.13, fine.y * 0.85) + own) * 0.35;
		float dry = smoothstep(0.45, 0.85, noise(vec2(u * 0.42, 1.7) + own));
		float edge = abs(v) + (noise(vec2(u * 1.3, v * 0.7) + own) - 0.5) * 0.30 + (noise(fine * vec2(0.10, 0.30) + own) - 0.5) * 0.16;
		a = (1.0 - smoothstep(0.86 - soft, 0.86 + soft, edge)) * stays(ink.a, hair);
		a *= mix(1.0, smoothstep(0.16, 0.34, hair + (1.0 - abs(v)) * 0.25), dry);
		c *= 0.80 + 0.40 * hair;
	} else if (kind < 1.5) {                     // pencil or chalk: the grain of the paper shows, most at both edges
		float grain = noise(fine * 0.55 + own) * 0.60 + noise(fine * vec2(0.16, 0.34) + own) * 0.40;
		float edge = abs(v) + (noise(vec2(u * 2.4, v) + own) - 0.5) * 0.34;
		float press = 1.0 - smoothstep(0.20, 1.0, edge);
		a = smoothstep(0.40, 0.62, press * 0.72 + grain * 0.62) * smoothstep(0.0, 0.12, press) * stays(ink.a, grain);
		c = mix(c * 1.55 + 0.07, c, smoothstep(0.30, 0.80, press * 0.55 + grain * 0.62));
	} else if (kind < 2.5) {                     // dust: a small painted cloud, light above, its shade below
		float lumps = cloud(p * 2.1 + own);
		float body = 1.0 - length(p * vec2(1.0, 1.05)) + (lumps - 0.5) * 1.15;
		float need = 0.10 + (1.0 - ink.a) * 0.85;
		a = smoothstep(need, need + 0.30, body) * 0.78 * smoothstep(1.0, 0.86, max(abs(p.x), abs(p.y)));
		float up = dot(p, normalize(way)) * 0.75 + (cloud(p * 2.6 + own + 11.0) - 0.5) * 1.1;
		float lit = 0.25 + 0.40 * smoothstep(-0.34, -0.16, up) + 0.35 * smoothstep(0.10, 0.30, up);
		c *= mix(dark, vec3(1.0), lit);
	} else if (kind < 3.5) {                     // a leaf: pointed, a rib, one half in the light
		float half_ = 0.92 * pow(max(1.0 - p.x * p.x, 0.0), 0.8) * (0.82 + 0.18 * p.x);
		float bitten = (noise(p * 3.1 + own) - 0.5) * 0.26;
		a = (1.0 - smoothstep(-soft, soft, abs(v) + bitten * 0.6 - half_)) * stays(ink.a, cloud(p * 2.0 + own));
		c *= mix(dark, vec3(1.06), 0.35 + 0.65 * step(0.0, -v + 0.10 * sin(u * 5.0)));
		c *= 1.0 - 0.30 * (1.0 - smoothstep(0.03, 0.10, abs(v - 0.03)));
	} else if (kind < 4.5) {                     // a drop: round at the head, a tail behind it, one spot of light
		float half_ = sqrt(max(1.0 - pow(clamp((p.x - 0.42) / 0.58, 0.0, 1.0), 2.0), 0.0)) * smoothstep(-1.0, 0.42, p.x);
		a = (1.0 - smoothstep(half_ - 0.10 - soft, half_ - 0.10 + soft, abs(v))) * step(0.01, half_) * stays(ink.a, cloud(p * 2.0 + own));
		c = mix(c * mix(dark, vec3(1.0), 0.55), c, smoothstep(0.35, -0.35, v));
		c = mix(c, min(c * 1.5 + 0.18, vec3(1.0)), 1.0 - smoothstep(0.18, 0.30, length((p - vec2(0.45, -0.32)) * vec2(1.0, 0.9))));
	} else if (kind < 5.5) {                     // warm paper with a torn edge
		vec2 px = vec2(u, v * 0.5 + 0.5) * paper;
		vec2 in_ = min(px, paper - px);
		float torn = min(in_.x, in_.y) - 7.0 * cloud(px * 0.045 + own) - 3.0 * noise(px * 0.22 + own);
		a = smoothstep(0.4, 1.8, torn);
		float fibre = noise(px * 0.50 + own) * 0.30 + cloud(px * 0.022 + own) * 0.70;
		c *= 0.90 + 0.17 * fibre;
		c = mix(c * 1.16, c, smoothstep(2.0, 5.5, torn));          // the white of the torn edge
		c *= 1.0 - 0.13 * smoothstep(paper.y * 0.45, paper.y, px.y) * noise(px * 0.012 + own + 3.0);
		a *= ink.a;
	} else if (kind < 6.5) {                     // soft light round a spark
		float far = length(p);
		a = pow(max(1.0 - far, 0.0), 2.2) * ink.a;
	} else if (kind > 7.5) {                     // a wash under a sign: thin paint with a wandering edge
		float edge = abs(v) + (noise(vec2(u * 0.9, v * 0.6) + own) - 0.5) * 0.55 + (noise(fine * 0.10 + own) - 0.5) * 0.22;
		a = (1.0 - smoothstep(0.66, 0.90, edge)) * stays(ink.a, cloud(fine * 0.05 + own)) * 0.92;
		c *= 0.90 + 0.18 * noise(fine * vec2(0.04, 0.16) + own);
	} else {                                     // a spark or a dab of light: thin behind, full before, hot in the middle
		float half_ = 0.96 * smoothstep(-1.0, 0.45, p.x) * sqrt(max(1.0 - pow(clamp((p.x - 0.45) / 0.55, 0.0, 1.0), 2.0), 0.0));
		float hair = noise(vec2(u * 3.0, v * 5.0) + own) * 0.75 + noise(vec2(u * 11.0, v * 9.0) + own) * 0.25;
		float edge = abs(v) + (hair - 0.5) * 0.30;
		a = (1.0 - smoothstep(half_ - 0.05 - soft, half_ - 0.05 + soft, edge)) * step(0.02, half_) * stays(ink.a, hair);
		c = mix(c, min(c * 0.35 + vec3(0.72, 0.68, 0.56), vec3(1.0)), 1.0 - smoothstep(half_ * 0.34, half_ * 0.62, edge));
	}
	COLOR = vec4(c, clamp(a, 0.0, 1.0) * veil);
}
