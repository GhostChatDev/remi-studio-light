shader_type canvas_item;
// Smoke, mist and splashes of rain. COLOR: r by chance, g its moment 0 to 1, b kind: 0 smoke, 0.5 a splash, 1 mist over the water; a how strong.
#include "wld_light.gdshaderinc"
uniform sampler2D bands : filter_linear, repeat_enable;
uniform float rain = 0.0;
uniform float mist = 0.0;
varying vec4 own;
varying float age;
varying vec2 at;

void vertex() {
	own = COLOR;
	vec2 q = UV * 2.0 - 1.0;
	if (own.b < 0.25) {
		age = fract(clock * 0.085 + own.g);
		float r = mix(15.0, 72.0, sqrt(age));
		vec2 way = vec2(age * age * (30.0 + 260.0 * wind) + 14.0 * sin(age * 9.0 + own.r * 9.0), -230.0 * age);
		VERTEX += way + q * r * vec2(1.0, 0.86);
	} else if (own.b < 0.75) {
		age = fract(clock * 2.1 + own.g);
		VERTEX += q * vec2(16.0, 9.0) + vec2(0.0, -7.0);
	} else {
		age = 0.0;
		VERTEX += q * vec2(520.0, 74.0) + vec2(70.0 * sin(clock * 0.07 + own.g * 6.28), 0.0);
	}
	at = VERTEX;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	if (own.b < 0.25) {
		float n = texture(bands, vec2(UV.x * 0.05 + own.r, 0.70 + UV.y * 0.09 + age * 0.05)).r;
		float a = (1.0 - smoothstep(0.35, 0.95, r + (n - 0.5) * 0.7)) * (1.0 - smoothstep(0.70, 1.0, r)) * smoothstep(0.0, 0.03, age) * (1.0 - age) * (1.0 - age) * own.a;      // the second bracket has no noise in it: at the rim of its square a puff is gone, whatever the noise says
		COLOR = vec4(mix(haze_colour * 0.86, min(key, vec3(1.0)), smoothstep(0.30, 0.70, n - q.x * 0.22 - q.y * 0.18)), a * 0.55);
	} else if (own.b < 0.75) {
		float ring = 1.0 - smoothstep(0.0, 0.25, abs(length(q * vec2(1.0, 2.0) - vec2(0.0, 1.2)) - age * 0.9));
		float drop = 1.0 - smoothstep(0.05, 0.16, length(vec2(abs(q.x) - age * 0.7, (q.y - 0.5 + 3.2 * age * (1.0 - age)) * 0.6)));
		COLOR = vec4(mix(haze_colour, vec3(1.0), 0.45), max(ring * 0.5, drop) * (1.0 - age) * rain * step(own.r, rain));
	} else {
		float n = texture(bands, vec2(at.x / 2600.0 + clock * 0.004, 0.80 + q.y * 0.06)).r;
		COLOR = vec4(haze_colour * 1.04, (1.0 - smoothstep(0.1, 1.0, r)) * mist * own.a * (0.5 + 0.9 * n));
	}
}
