shader_type canvas_item;
// Tufts along the way. `life` holds one px for every 16 px of the world: r how it is pushed (0.5 not at all), g how high it still stands.
// COLOR of the corners: r how far above its foot (0 to 1), g own beat, b x of its foot inside the picture part, a px that are 1.0 of r / 200.
#include "wld_light.gdshaderinc"

uniform sampler2D light : filter_linear;
uniform sampler2D life : filter_linear, repeat_disable;
uniform float life_px = 5760.0;
uniform float dim = 1.0;
varying vec2 at;
varying float up;
varying float fresh;

void vertex() {
	up = COLOR.r;
	float high = COLOR.a * 200.0;
	vec4 now = textureLod(life, vec2(VERTEX.x / life_px, 0.5), 0.0);
	float push = (now.r - 0.5) * 2.0;
	fresh = now.g;
	float g = gust(VERTEX.x + COLOR.g * 60.0);
	float lean = wind * (0.10 + 0.30 * g + 0.05 * sin(clock * 5.0 + COLOR.g * 30.0)) * (1.0 - abs(push)) + push * 0.95;
	float h = up * high;
	VERTEX.x += sin(lean) * h * (0.4 + 0.6 * up);
	VERTEX.y += (1.0 - cos(lean)) * h;
	at = VERTEX;
	COLOR = vec4(1.0);
}

void fragment() {
	if (up > mix(0.16, 1.05, fresh) + 0.05 * sin(at.x * 0.7)) {
		discard;                                                          // cut
	}
	vec4 p = texture(TEXTURE, UV);
	float l = texture(light, UV).r + wind * gust(at.x) * 0.20 * up;
	vec3 c = lit(p.rgb, l, 0.0) * dim;
	if (wet + snow > 0.01) {
		c = weathered(c, l, smoothstep(0.35, 1.0, up) * 0.75);
	}
	c += by_lamp(p.rgb, l, at);
	COLOR = vec4(c * mix(0.78, 1.0, smoothstep(0.0, 0.35, up)), p.a);
}
