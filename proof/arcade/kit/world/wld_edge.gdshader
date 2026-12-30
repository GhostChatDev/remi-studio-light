shader_type canvas_item;
// The edge of the ground and its painted ends. COLOR of the corners: r 1 at the upper rim, 0.5 on the line, 0 at 188 px under it (what stands above the line bends in the wind, snow lies on the line),
// g 1 at the lower rim of a ledge, which is ragged and dark, b how far down a wall, a cover.
#include "wld_light.gdshaderinc"

uniform sampler2D light : filter_linear, repeat_enable;
varying vec2 at;
varying vec3 own;

void vertex() {
	own = COLOR.rgb;
	at = VERTEX;
	COLOR = vec4(1.0, 1.0, 1.0, COLOR.a);
}

void fragment() {
	float up = max(own.r - 0.5, 0.0) * 2.0;
	float g = gust(at.x);
	vec2 uv = UV + vec2(-(5.0 * (0.4 + g) + 1.6 * sin(clock * 3.1 + at.x * 0.05)) * 3.0 * wind * up * up / 2048.0, 0.0);
	vec4 p = texture(TEXTURE, uv);
	float l = texture(light, uv).r + wind * g * 0.26 * smoothstep(0.0, 0.25, up);
	float n = 0.5 + 0.22 * sin(at.x * 0.043) + 0.18 * sin(at.x * 0.107 + 1.7) + 0.10 * sin(at.x * 0.29);
	float below = 1.0 - smoothstep(0.20 + 0.62 * n, 0.34 + 0.62 * n, own.g);
	vec3 c = lit(p.rgb, l * (1.0 - 0.6 * own.g) * (1.0 - 0.25 * own.b), 0.0);
	if (wet + snow > 0.01) {
		float under = (0.5 - own.r) * 376.0;                               // px under the line: there it lies thick, with an uneven lower rim
		float thick = 12.0 + 7.0 * sin(at.x * 0.013) + 5.0 * sin(at.x * 0.031 + 1.7) + 2.0 * sin(at.x * 0.083 + 0.6) + 8.0 * (l - 0.5);
		float lies = 1.0 - smoothstep(thick, thick + 5.0, under);
		float top = TOPS(TEXTURE, light, uv, TEXTURE_PIXEL_SIZE, l);
		c = weathered(c, mix(l, 0.72 - 0.010 * max(under, 0.0), lies * snow), max(top * mix(0.4, 0.8, lies), lies * snow));
	}
	c *= (1.0 - 0.35 * own.g) * (1.0 - 0.28 * own.b);
	float down = (0.5 - own.r) * 376.0 + 9.0 * sin(at.x * 0.017) + 5.0 * sin(at.x * 0.051 + 2.0);      // px under the line: the way lies in the moon, in patches, as light falls through leaves
	c += silver * p.rgb * (1.0 - smoothstep(14.0, 54.0, down)) * (0.35 + 0.95 * l) * (0.72 + 0.28 * sin(at.x * 0.0061 + 1.0 + sin(at.x * 0.0023))) * (1.0 - own.b);
	c = soaked(c, at);
	c += by_lamp(p.rgb, l, at) * (1.0 - 0.5 * own.g);
	COLOR = vec4(c, p.a * COLOR.a * below);
}
