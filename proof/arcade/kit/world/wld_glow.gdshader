shader_type canvas_item;
render_mode blend_add;
// Light in the air. COLOR: r by chance, g power, a which light it is (wld_lights.gd), b kind: 0 a round shine, 0.15 paper with a light in it, 0.22 a round window, 0.62 an open fire, 0.35 a window with a round top, 0.5 a square one, 0.68 and 0.72 the last flame in a glass that leans to the right or to the left, 1 the sun in slanting shafts over the whole picture.
uniform float clock = 0.0;
uniform vec3 colour = vec3(1.0, 0.68, 0.32);
uniform vec3 sun_colour = vec3(1.0, 0.85, 0.6);
uniform vec2 sun = vec2(500.0, 300.0);
uniform vec2 view = vec2(1920.0, 1080.0);
uniform vec2 scroll = vec2(0.0);
uniform sampler2D lights : filter_nearest;  // how bright each light of the place burns, 1 is 0.667
uniform float power = 0.0;                  // of the lamps
uniform float shafts = 0.0;
uniform float still = 0.0;                  // calm mode: no flicker
varying vec4 own;
varying vec2 px;

void vertex() {
	own = COLOR;
	px = VERTEX;
}

float ray(float a) {
	return 0.5 + 0.5 * sin(a * 23.0 + 0.9 * sin(a * 9.0 + clock * 0.05) + clock * 0.06) * sin(a * 41.0 - clock * 0.045 + 1.3);
}

void fragment() {
	if (own.b > 0.75) {
		vec2 d = px - sun;
		float a = atan(d.x, d.y);
		float far = length(d) / view.y;
		float s = smoothstep(0.42, 0.95, ray(a)) * smoothstep(0.10, 0.45, far) * (1.0 - smoothstep(0.7, 1.7, far)) * smoothstep(0.0, 0.35, d.y / view.y);
		COLOR = vec4(sun_colour * s * shafts, 1.0);
	} else {
		vec2 q = UV * 2.0 - 1.0;
		float burns = texelFetch(lights, ivec2(int(own.a * 255.0 + 0.5), 0), 0).r * 1.5;
		float beat = 1.0 - (1.0 - still) * 0.07 * (1.0 + sin(clock * 9.0 + own.r * 50.0) * sin(clock * 5.3 + own.r * 20.0));
		float r = length(q);
		float round_ = own.b < 0.42 && q.y < -0.1 ? sqrt(max(1.0 - pow((q.y + 0.1) / 0.9, 2.0), 0.004)) : 1.0;
		float s;
		vec3 c = colour;
		float hour = power;
		if (own.b < 0.10) {
			hour = own.b > 0.04 ? max(power, 0.35) : power;                     // the shine of a fire is there at noon too
			s = (0.34 * exp(-r * r * 5.0) + 0.6 * exp(-r * r * 60.0)) * (1.0 - smoothstep(0.75, 1.0, r));
		} else if (own.b < 0.19) {
			s = (1.0 - smoothstep(0.62, 1.0, r)) * (0.62 + 0.55 * exp(-dot(q - vec2(0.0, 0.25), q - vec2(0.0, 0.25)) * 3.0));
		} else if (own.b < 0.28) {
			s = 1.0 - smoothstep(0.80, 1.0, r);
		} else if (own.b > 0.65) {                                         // one small flame on its wick, far from the frame, and a warm air in the glass that is gone before the panes end
			hour = max(power, 0.45);
			float lean = own.b < 0.70 ? 1.0 : -1.0;
			vec2 g = vec2(q.x - lean * 0.22 * q.y, q.y);                       // upright in the glass, however it hangs
			float sway = (1.0 - still) * 0.05 * sin(clock * 2.3 + own.r * 9.0) * (0.6 - g.y);
			float up = clamp((0.74 - g.y) / 0.95, 0.0, 1.0);                   // 0 at the wick, 1 at the tip
			float wide = 0.20 * sin(3.1416 * pow(up, 0.62)) + 0.012;
			float body = (1.0 - smoothstep(wide * 0.45, wide * 1.25, abs(g.x - sway))) * smoothstep(0.80, 0.70, g.y) * smoothstep(1.0, 0.84, up);
			float air = exp(-dot(g - vec2(0.0, 0.32), g - vec2(0.0, 0.32)) * 4.2) * (1.0 - smoothstep(0.46, 0.70, abs(g.x))) * (1.0 - smoothstep(0.70, 0.95, abs(g.y)));
			s = body * 1.25 + air * 0.42;
			c = mix(vec3(1.0, 0.50, 0.18), vec3(1.0, 0.86, 0.58), smoothstep(0.25, 0.9, body));
		} else if (own.b > 0.56) {                                         // fire: tongues that lick up, brightest at the foot
			hour = 1.0;                                                        // a fire burns at any hour
			float lick = 0.22 * sin(q.x * 6.0 + clock * 7.0 * (1.0 - still)) + 0.16 * sin(q.x * 11.0 - clock * 11.0 * (1.0 - still) + 1.0);
			s = (1.0 - smoothstep(0.55, 1.0, max(abs(q.x), abs(q.y)))) * (0.45 + 0.75 * smoothstep(-0.5 + lick, 0.9, q.y));
			s *= smoothstep(-0.10, 0.30, q.y + 0.72 - 0.95 * abs(q.x) - lick);
			c = mix(vec3(1.0, 0.42, 0.14), vec3(1.0, 0.78, 0.40), smoothstep(0.1, 0.9, q.y - lick));
		} else {
			s = 1.0 - smoothstep(0.55, 1.0, max(abs(q.x) / round_, own.b < 0.42 ? q.y : abs(q.y)));
		}
		COLOR = vec4(c * s * own.g * hour * beat * burns, 1.0);
	}
}
