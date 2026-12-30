shader_type canvas_item;
render_mode blend_mix;
// What falls and floats: every bit is a small quad that knows by its own number where it is at each moment. Nothing is counted in the game for it.
// UV: corner -1 to 1. COLOR: four numbers by chance.
uniform int kind = 0;                       // 0 pollen, 1 rain, 2 snow, 3 leaves, 4 fireflies
uniform vec2 view = vec2(1920.0, 1080.0);
uniform vec2 scroll = vec2(0.0);
uniform vec3 colour = vec3(1.0);
uniform vec3 colour_2 = vec3(1.0);
uniform float power = 1.0;                  // how many of them there are, 0 to 1
uniform float clock = 0.0;
uniform float wind = 0.5;
varying vec2 q;
varying vec4 own;
varying float bright;

void vertex() {
	own = COLOR;
	q = UV;
	float far = mix(0.55, 1.25, own.z);
	vec2 speed; vec2 size; vec2 sway = vec2(0.0);
	float turn = 0.0;
	bright = 1.0;
	if (kind == 1) {
		far = own.z < 0.62 ? mix(0.42, 0.58, own.w) : mix(1.05, 1.45, own.w);     // two depths: fine ones far away, few heavy ones near
		speed = vec2(620.0 * wind + 90.0, 2300.0) * far;
		size = vec2(far < 0.8 ? 1.5 : 2.9, far < 0.8 ? 30.0 : 66.0);
		bright = far < 0.8 ? 0.55 : 0.85;
		turn = -atan(speed.x, speed.y);
	} else if (kind == 2) {
		speed = vec2(150.0 * wind + 10.0, 95.0) * far;
		float kind_ = own.w < 0.55 ? 0.0 : (own.w < 0.90 ? 1.0 : 2.0);           // three sizes: many small, some larger, few that are out of focus
		size = vec2(kind_ < 0.5 ? 2.6 + 2.0 * own.z : (kind_ < 1.5 ? 5.5 + 2.5 * own.z : 15.0 + 9.0 * own.z));
		bright = kind_ < 1.5 ? 0.95 : 0.34;
		sway = vec2(sin(clock * (0.8 + own.w) + own.x * 40.0) * 34.0, 0.0);
	} else if (kind == 3) {
		speed = vec2(360.0 * wind + 30.0, 105.0) * far;
		size = vec2(12.0, 6.0) * far * (0.7 + 0.6 * own.w);
		sway = vec2(sin(clock * 1.3 + own.x * 40.0) * 60.0, cos(clock * 2.1 + own.x * 40.0) * 18.0);
		turn = clock * (1.0 + own.w * 2.0) + own.x * 20.0;
		size.y *= 0.35 + 0.65 * abs(sin(clock * 2.2 + own.y * 30.0));
	} else if (kind == 4) {
		speed = vec2(9.0, 0.0);
		size = vec2(30.0) * far;
		sway = vec2(sin(clock * 0.7 + own.x * 50.0) + 0.6 * sin(clock * 1.3 + own.y * 30.0), 0.7 * sin(clock * 0.9 + own.y * 50.0)) * 46.0;
		bright = pow(0.5 + 0.5 * sin(clock * (0.9 + 0.7 * own.w) + own.x * 70.0), 3.0);
	} else {
		speed = vec2(60.0 * wind + 6.0, -9.0) * far;
		size = vec2(2.0 + 3.2 * own.w * own.w) * far;
		sway = vec2(sin(clock * 0.5 + own.x * 50.0), cos(clock * 0.4 + own.y * 50.0)) * 40.0;
		bright = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(clock * 0.8 + own.x * 90.0), 2.0);
	}
	vec2 room = view + vec2(240.0);
	vec2 at = own.xy * room + speed * clock + sway - scroll * far;
	at = mod(at, room) - vec2(120.0);
	if (kind == 4) {
		at.y = view.y * (0.36 + 0.46 * own.y) + sway.y - scroll.y;
	}
	if (kind == 0) {
		bright *= smoothstep(0.22, 0.60, at.y / view.y);                    // not before the sky, there they would be stars
	}
	float c = cos(turn); float s = sin(turn);
	VERTEX = at + mat2(vec2(c, s), vec2(-s, c)) * (UV * size);
	if (own.x * 0.999 + fract(own.y * 13.0) * 0.001 > 2.0 || fract(own.w * 7.31) > power) {
		VERTEX = vec2(-9999.0);
	}
}

void fragment() {
	float r = length(q);
	vec3 c = mix(colour, colour_2, fract(own.w * 5.0));
	float a;
	if (kind == 1) {
		float t = q.y * 0.5 + 0.5;                                          // thin above, a round heavy end below
		a = bright * (1.0 - smoothstep(0.35, 1.0, abs(q.x) / mix(0.22, 1.0, t))) * t * t * (1.0 - smoothstep(0.90, 1.0, t));
	} else if (kind == 3) {
		a = 1.0 - smoothstep(0.80, 1.0, abs(q.y) + q.x * q.x * 0.9);
		c *= 0.8 + 0.35 * step(0.0, q.y);
	} else if (kind == 4) {
		a = (exp(-r * r * 9.0) * 0.55 + (1.0 - smoothstep(0.07, 0.15, r))) * bright * (1.0 - smoothstep(0.8, 1.0, r));
	} else {
		a = (1.0 - smoothstep(kind == 2 ? 0.25 : 0.1, 1.0, r)) * bright * (kind == 2 ? 0.95 : 0.75);
	}
	COLOR = vec4(c, a);
}
