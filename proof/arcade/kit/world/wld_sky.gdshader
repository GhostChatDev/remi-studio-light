shader_type canvas_item;
// The sky: one gray picture with three bands (light on the clouds, their cover, the brush), coloured by the hour. The same sums: tools/pictures/wld_sky.py, coloured().

uniform sampler2D bands : filter_linear, repeat_enable;
uniform sampler2D evening : filter_linear, repeat_enable;      // the clouds of evening and night, when the place has some of its own
uniform float two = 0.0;
uniform float turn = 0.0;                   // 0 the clouds of the day, 1 those of the evening
uniform vec2 size = vec2(2294.0, 717.0);
uniform vec2 scroll = vec2(0.0);
uniform vec2 view = vec2(1920.0, 1080.0);
uniform vec3 sky; uniform vec3 middle; uniform vec3 low; uniform vec3 glow; uniform vec3 cloud; uniform vec3 cloud_shade;
uniform vec2 sun = vec2(600.0, 500.0);      // px on the picture
uniform float disc = 34.0;
uniform float moon = 0.0;
uniform float face_of_moon = 0.0;           // which disc is drawn: they change places while both are under the horizon
uniform float stars = 0.0;
uniform float clock = 0.0;
uniform float side = 1.0;
uniform float cover_up = 0.0;               // 1: bad weather, the sky closes
varying vec2 px;
const vec3 GRAY = vec3(0.30, 0.59, 0.11);
const float STEP = 0.07;                    // the same number: tools/pictures/wld_sky.py

void vertex() {
	px = VERTEX;
}

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

void fragment() {
	vec2 at = (px + scroll) / size;
	float y = clamp(at.y, 0.002, 0.998);
	vec2 uv = vec2(at.x * side, y);
	float light = texture(bands, vec2(uv.x, y / 3.0)).r;
	float cover = texture(bands, vec2(uv.x, (1.0 + y) / 3.0)).r;
	if (two > 0.5 && turn > 0.001) {
		float light_2 = texture(evening, vec2(uv.x, y / 3.0)).r;
		float cover_2 = texture(evening, vec2(uv.x, (1.0 + y) / 3.0)).r;
		float gone = cover * (1.0 - smoothstep(0.0, 0.62, turn));           // the old ones melt away first, then the new ones grow
		float come = cover_2 * smoothstep(0.38, 1.0, turn);
		light = mix(light, light_2, come / max(come + gone, 0.001));
		cover = max(gone, come);
	}
	float tone = texture(bands, vec2(uv.x, (2.0 + y) / 3.0)).r;
	tone = (tone + texture(bands, vec2(uv.x + 0.006, (2.0 + y) / 3.0 + 0.002)).r + texture(bands, vec2(uv.x - 0.004, (2.0 + y) / 3.0 - 0.003)).r) / 3.0;      // no single stroke stands out
	float t = clamp(y + (tone - 0.5) * 0.16, 0.0, 1.0);
	vec3 c = mix(mix(sky, middle, smoothstep(0.10, 0.72, t)), low, smoothstep(0.55, 1.0, t));
	vec2 to = (px - sun) / size.y;
	float d = length(to * vec2(1.0, 1.25));
	float shine = 0.80 * exp(-d * d / 0.010) + 0.42 * exp(-d * d / 0.176) + 0.16 * exp(-d * d / 0.81);
	shine *= mix(1.0, 0.55, moon) * (1.0 - cover_up * 0.8);
	c = 1.0 - (1.0 - c) * (1.0 - clamp(shine * (0.92 + 0.3 * (tone - 0.5)), 0.0, 0.88) * glow);
	if (stars > 0.01) {
		vec2 cell = floor(px / 26.0);
		float h = hash(cell);
		vec2 spot = (vec2(hash(cell + 7.0), hash(cell + 19.0)) * 0.7 + 0.15) * 26.0;
		float r = mix(0.7, 1.9, pow(hash(cell + 3.0), 6.0));
		float s = step(0.80, h) * (1.0 - smoothstep(r * 0.5, r + 0.9, length(px - cell * 26.0 - spot)));
		c += s * stars * (0.55 + 0.35 * sin(clock * (0.6 + h) + h * 90.0)) * (1.0 - smoothstep(0.45, 0.95, y)) * vec3(0.86, 0.92, 1.0);
	}
	float r = length(px - sun);
	float wobble = (tone - 0.5) * 3.0;
	vec3 face = mix(glow * 1.05, vec3(0.93, 0.95, 0.90) - 0.08 * smoothstep(0.42, 0.66, texture(bands, vec2(0.31 + (px.x - sun.x) / 1500.0, 0.83 + (px.y - sun.y) / 1400.0)).r), face_of_moon);
	float l = clamp(light + 0.16 * exp(-d * d / 0.25) - 0.04, 0.0, 1.0);
	vec3 half_ = (cloud + cloud_shade) * 0.5 * vec3(1.08, 0.97, 0.99);
	vec3 body = mix(mix(cloud_shade, half_, smoothstep(0.14, 0.48, l)), cloud, smoothstep(0.42, 0.80, l));
	body = mix(body, low, smoothstep(0.55, 1.05, y) * 0.55);
	// Light side, shadow side and rim keep their order, but the darkest of them is STEP brighter than the sky behind it, at every hour: a body never goes over into the sky and leaves a line hanging in the air.
	float behind = dot(c, GRAY), dark = dot(cloud_shade, GRAY), bright = dot(cloud, GRAY), have = dot(body, GRAY);
	float least = max(dark, behind + STEP + 0.02 * l), most = max(bright, least + 0.12);
	most = mix(most, min(most, least + 0.15 + 0.5 * exp(-d * d / 0.10)), moon);                                  // by night only what is near the moon may shine
	float want = mix(least, most, clamp((have - dark) / max(bright - dark, 0.05), 0.0, 1.0));
	body = clamp(body + (want - have) * (0.5 + 0.5 * cloud / max(bright, 0.05)), vec3(0.0), vec3(1.0));
	body += (1.0 - body) * clamp((want - dot(body, GRAY)) / max(1.0 - dot(body, GRAY), 0.02), 0.0, 1.0);          // before the glow of the sun one colour is full: what it cannot hold goes into the others
	c = mix(c, body, cover * 0.96);
	if (r < disc + 6.0) {                                                  // sun and moon shine through a cloud: its soft picture lies on them at a third, never a bite in the colour of the sky
		float over = 0.0;
		for (int i = 0; i < 8; i++) {
			vec2 o = vec2(cos(float(i) * 0.785), sin(float(i) * 0.785)) * (i % 2 == 0 ? 14.0 : 7.0) / size;
			over += mix(texture(bands, vec2((at.x + o.x) * side, (1.0 + clamp(y + o.y, 0.0, 1.0)) / 3.0)).r, two > 0.5 ? texture(evening, vec2((at.x + o.x) * side, (1.0 + clamp(y + o.y, 0.0, 1.0)) / 3.0)).r : 0.0, two > 0.5 ? turn : 0.0) / 8.0;
		}
		over = smoothstep(0.10, 0.85, over);
		vec3 lit = mix(face, mix(vec3(0.80, 0.77, 0.71), body * 1.15, 1.0 - face_of_moon), over * mix(0.6, 0.35, face_of_moon));
		c = mix(c, lit, (1.0 - smoothstep(disc - 2.0, disc + 1.5, r + wobble)) * (1.0 - smoothstep(0.3, 0.7, cover_up)));
	}
	vec3 gray = mix(cloud_shade, middle, 0.35) * (0.86 + 0.34 * tone);
	gray = mix(gray, vec3(dot(gray, vec3(0.3, 0.6, 0.1))) * vec3(0.96, 1.0, 1.06), 0.55) * mix(0.82, 1.06, smoothstep(0.2, 1.0, y));
	c = mix(c, gray, cover_up * 0.92 * (1.0 - 0.28 * cover));
	COLOR = vec4(c, 1.0);
}
