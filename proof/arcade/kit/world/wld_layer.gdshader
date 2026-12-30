shader_type canvas_item;
// One painted layer behind or before the play: goes on for ever to both sides, moves with the camera by its depth, bends in the wind.
#include "wld_light.gdshaderinc"

uniform sampler2D paint : source_color, filter_linear, repeat_enable;
uniform sampler2D light : filter_linear, repeat_enable;
uniform vec2 size = vec2(2048.0, 400.0);    // px of the picture as it is shown
uniform vec2 scroll = vec2(0.0);
uniform float haze = 0.0;
uniform float sway = 0.0;                   // 0 stone .. 1 reeds
uniform float side = 1.0;                   // -1: mirrored, the light comes from the right
uniform float dim = 1.0;                    // before the play: darker, so that it frames
uniform float glow = 0.0;                   // light in its windows
uniform vec4 windows[6];                    // x, y, half wide, half high, in px of the picture as it is shown
uniform int window_count = 0;
uniform float window_power[6];              // how bright each of them burns
uniform vec4 clumps[6];                     // of a layer before the eye: x on the picture, half wide, px it has sunk
uniform int clump_count = 0;
varying vec2 px;

void vertex() {
	px = VERTEX;
}

void fragment() {
	vec2 at = px + scroll;
	for (int i = 0; i < clump_count; i++) {
		at.y -= clumps[i].z * step(abs(px.x - clumps[i].x), clumps[i].y);
	}
	float up = clamp(1.0 - at.y / size.y, 0.0, 1.0);
	float g = gust(at.x);
	float move = sway * wind * pow(up, 1.5) * (30.0 * (0.35 + g) + 5.0 * sin(at.x * 0.045 + at.y * 0.03 + clock * 4.0));
	vec2 uv = vec2((at.x - move) * side, at.y) / size;
	float half_px = 0.5 / float(textureSize(paint, 0).y);              // the picture goes on to its other end: half a px there would be a line across the whole width
	if (uv.y < half_px || uv.y > 1.0 - half_px) {
		discard;
	}
	vec4 p = texture(paint, uv);
	float l = texture(light, uv).r + sway * wind * g * 0.16 * up;
	vec3 c = lit(p.rgb, l, 0.0) * dim;
	if (wet + snow > 0.01 && dim > 0.9) {
		vec2 texel = 1.0 / vec2(textureSize(paint, 0));
		c = weathered(c, l, TOPS(paint, light, uv, texel, l));
	}
	for (int i = 0; i < window_count; i++) {
		vec2 d = vec2(mod(uv.x, 1.0) * size.x, at.y) - windows[i].xy;
		vec2 q = max(abs(d) - windows[i].zw * 0.5, 0.0);
		float inside = 1.0 - smoothstep(0.0, windows[i].z * 0.5, length(q));
		float on = glow * window_power[i];
		c = mix(c, vec3(1.0, 0.74, 0.36), min(on, 1.0) * inside * 0.92);
		c += vec3(1.0, 0.6, 0.26) * on * 0.22 * exp(-dot(d, d) / (windows[i].z * windows[i].z * 9.0));
	}
	float mist = haze + haze * 0.7 * smoothstep(0.45, 1.0, uv.y);    // the air is thicker near the water
	COLOR = vec4(mix(c, haze_colour, clamp(mist, 0.0, 1.0)), p.a);
}
