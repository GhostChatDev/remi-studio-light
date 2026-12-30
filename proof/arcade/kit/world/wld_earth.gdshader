shader_type canvas_item;
// The inside of the ground. by_depth 1: a strip that is laid by its depth under the line (UV). 0: a tile that goes on in all directions, of own pictures.
// COLOR of the corners: r px under the line / 1000, g px to the nearest open end / 200, a cover.
#include "wld_light.gdshaderinc"

uniform sampler2D light : filter_linear, repeat_enable;
uniform sampler2D paint : source_color, filter_linear, repeat_enable;
uniform float side = 1.0;
uniform float by_depth = 0.0;
varying vec2 at;
varying vec2 own;

void vertex() {
	at = VERTEX;
	own = COLOR.rg;
}

void fragment() {
	if (by_depth > 0.5) {
		vec2 uv = vec2(UV.x, clamp(UV.y, 0.003, 0.997));
		vec3 p = texture(paint, uv).rgb;
		float l = texture(light, uv).r;
		COLOR = vec4(soaked(lit(p, l, 0.0), at) + by_lamp(p, l, at) * (1.0 - 0.7 * smoothstep(0.1, 0.6, uv.y)), 1.0);
	} else {
		vec2 uv = at * vec2(side, 1.0) / 1024.0;
		vec3 p = texture(paint, uv).rgb;
		vec3 q = texture(paint, uv * 0.43 + vec2(0.37, 0.11)).rgb;             // a second, larger one hides that the first comes again
		float l = texture(light, uv).r;
		float ragged = 13.0 + 6.0 * sin(at.y * 0.021 + at.x * 0.001) + 5.0 * sin(at.y * 0.057 + 2.0) + 90.0 * (texture(light, vec2(0.3, at.y / 420.0)).r - 0.5);
		float edge = own.g * 200.0 - 8.0 - clamp(ragged, 0.0, 34.0);
		p *= 0.62 + 0.76 * dot(q, vec3(0.8));
		float deep = own.r * 1000.0;
		vec3 c = lit(p, l * (1.0 - 0.75 * smoothstep(60.0, 420.0, deep)), 0.0);
		c = soaked(c, at);
		c += by_lamp(p, l, at);
		c *= mix(1.0, 0.42, smoothstep(70.0, 460.0, deep));
		c *= mix(0.72, 1.0, smoothstep(0.0, 34.0, edge));
		COLOR = vec4(c, smoothstep(-1.0, 2.0, edge));
	}
}
