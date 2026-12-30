shader_type canvas_item;
// Things and the edge of the ground. COLOR of the corners: r how much it sways, g how far it has faded, b its own beat, a cover.
#include "wld_light.gdshaderinc"

uniform float night = 0.0;
uniform sampler2D light : filter_linear, repeat_enable;
uniform float haze = 0.0;
uniform float dim = 1.0;
uniform float dusk = 0.0;                   // 1 in the last light, before the moon: WldPlace.last_light
uniform float behind = 0.0;                 // 1: walls, carts and trees right behind the people
uniform float fade = 1.0;                   // before the play: it gives way when somebody stands behind it
varying vec2 at;
varying vec3 own;

void vertex() {
	own = vec3(COLOR.r, COLOR.g, COLOR.b);
	at = VERTEX;
	float g = gust(at.x + own.z * 300.0);
	VERTEX.x += own.x * wind * (46.0 * (0.30 + g) + 7.0 * sin(clock * 2.6 + own.z * 40.0 + at.y * 0.012));
	VERTEX.y += own.x * own.x * wind * 7.0 * g;
	COLOR = vec4(1.0, 1.0, 1.0, COLOR.a);
}

void fragment() {
	vec2 uv = UV;
	uv += own.x * wind * TEXTURE_PIXEL_SIZE * vec2(sin(at.y * 0.09 + clock * 5.0 + at.x * 0.05), sin(at.x * 0.08 + clock * 4.3)) * 1.6;    // leaves tremble
	vec4 p = texture(TEXTURE, uv);
	float l = texture(light, uv).r + own.x * wind * gust(at.x + own.z * 300.0) * 0.12;
	vec3 c = lit(p.rgb, l, 0.0) * dim;
	if (wet + snow > 0.01) {
		c = weathered(c, l, TOPS(TEXTURE, light, uv, TEXTURE_PIXEL_SIZE, l));
	}
	c *= 1.0 - 0.32 * night * (1.0 - smoothstep(0.15, 0.65, l));                   // by night what stands behind the people is a dark shape with a moonlit rim, so that they are lighter
	c *= mix(vec3(1.0), vec3(0.65, 0.72, 0.86), night * behind * (1.0 - 0.45 * smoothstep(0.6, 0.95, l)) * step(silver.b, 0.01));      // one step darker and bluer than they
	if (silver.b > 0.01) {
		c += silver * (0.16 + p.rgb) * 0.62 * TOPS(TEXTURE, light, uv, TEXTURE_PIXEL_SIZE, l) * smoothstep(0.35, 0.8, l);
	}
	c = mix(c, haze_colour * 0.96, 0.20 * dusk * behind);                          // in the last light the mist of the water lies between them and the people
	c += by_lamp(p.rgb, l, at) * (1.0 - 0.22 * night * behind);
	COLOR = vec4(mix(c, haze_colour, haze), p.a * COLOR.a * (1.0 - own.y) * fade);
}
