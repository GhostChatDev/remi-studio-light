shader_type canvas_item;
// The water behind a deck, between its planks and the water before it: the houses stand in it upside down, and rows of ripples lie on it that get smaller with the distance.
// COLOR: r 0 the ripples and the shadow of the deck, 1 a house in the mirror; g how far down it is, 0 at the deck, 1 at the near water; a how strong.
#include "wld_light.gdshaderinc"
uniform sampler2D light : filter_linear;
uniform vec3 glint = vec3(1.0);
uniform float mirrors = 0.0;                // 1: this mesh is made of houses
varying vec2 at;
varying vec4 own;

void vertex() {
	at = VERTEX;
	own = COLOR;
}

void fragment() {
	if (mirrors > 0.5) {
		float down = own.g;
		vec2 uv = UV + TEXTURE_PIXEL_SIZE * vec2(sin(at.y * 0.17 + clock * 1.9 + at.x * 0.006) * 7.0 + sin(at.y * 0.41 - clock * 2.7) * 3.0, 0.0) * (0.35 + down);
		vec4 p = texture(TEXTURE, uv);
		vec3 c = lit(p.rgb, texture(light, uv).r, 0.12) * 0.86;
		float gaps = 0.72 + 0.28 * sin(at.y * 0.30 + 1.2 * sin(at.x * 0.012 + clock * 0.7) - clock * 1.4);
		COLOR = vec4(c, p.a * own.a * gaps * smoothstep(0.0, 0.05, down) * (1.0 - 0.35 * down));
	} else {
		float sum = 0.0;
		for (int i = 0; i < 4; i++) {
			float v = float(i);
			float row = 0.24 + 0.22 * v;                                        // the lowest one lies nearest
			float long_ = 26.0 + 24.0 * v;
			float x = at.x / long_ + clock * (0.10 + 0.05 * v) * (i % 2 == 0 ? 1.0 : -1.0) + v * 0.37;
			float cell = floor(x);
			float h = fract(sin(cell * 91.7 + v * 47.3) * 43758.5);
			float thick = 0.014 + 0.010 * v;
			float y = own.g - row - 0.05 * (h - 0.5) - 0.012 * sin(at.x * 0.05 + clock * 1.5 + v);
			sum += step(0.42, h) * smoothstep(0.0, 0.25, fract(x)) * smoothstep(1.0, 0.7, fract(x)) * exp(-y * y / (thick * thick)) * (0.55 + 0.45 * sin(clock * (0.8 + h) + h * 40.0));
		}
		float shadow = 0.42 * exp(-own.g * 7.0);
		vec3 bright = mix(haze_colour, min(glint, vec3(1.0)), 0.35) * 1.08;
		float a = clamp(sum * 0.42, 0.0, 0.6);
		COLOR = vec4(mix(shade * 0.42, bright, a / max(a + shadow, 0.001)), max(a, shadow) * own.a);
	}
}
