shader_type canvas_item;
// Water that mirrors what stands above its line. far: the marsh behind the play, seen flat, down to the lower edge. near: a pool in the play, with rings under feet.
#include "wld_light.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D bands : filter_linear, repeat_enable;     // the brush of the sky paints the water too
uniform vec3 deep = vec3(0.12, 0.2, 0.25);
uniform vec3 glint = vec3(1.0);
uniform float top = 640.0;                  // y of its line in px of this node
uniform float far = 1.0;
uniform vec2 scroll = vec2(0.0);
uniform float sun_x = 600.0;
uniform float sparkle = 1.0;
uniform float soft = 0.0;                   // 1: open water goes on behind it, so it has no edge there, it begins within 40 px
uniform float rain = 0.0;
uniform vec2 cuts[8];                       // a pool: x where a bank ends under a deck, and on which side the water is (1 right, -1 left)
uniform int cut_count = 0;
uniform vec4 rings[12];                     // x, y, age 0 to 1, strength
uniform int ring_count = 0;
varying vec2 px;
varying vec2 world;

void vertex() {
	px = VERTEX;
	world = VERTEX + scroll;
}

float brush(vec2 p) {
	return texture(bands, vec2(p.x, 0.70 + 0.27 * abs(fract(p.y) * 2.0 - 1.0))).r;
}

void fragment() {
	float down = px.y - top;
	float line = top;
	if (far < 0.5) {
		down -= 2.5 * sin(world.x * 0.021 + clock * 1.7) + 1.8 * sin(world.x * 0.047 - clock * 2.3);
	}
	if (down < 0.0) {
		discard;
	}
	float size = far > 0.5 ? 0.35 + down / 170.0 : 1.4;                  // near waves are larger than far ones
	float row = down / size;
	vec2 q = vec2(world.x / size, row * 7.0);
	float a = brush(vec2(q.x / 900.0 + clock * 0.010, q.y / 700.0 + clock * 0.022));
	float b = brush(vec2(q.x / 420.0 - clock * 0.014 + 0.4, q.y / 300.0 - clock * 0.016));
	vec2 bend = vec2((a - 0.5) * 26.0 + (b - 0.5) * 12.0, (b - 0.5) * 22.0 * (0.4 + 0.6 * far)) * size * 0.8;
	float ring = 0.0;
	for (int i = 0; i < ring_count; i++) {
		vec2 d = (world - rings[i].xy) * vec2(1.0, 3.2);
		float r = 12.0 + rings[i].z * 150.0;
		float w = exp(-pow((length(d) - r) / 7.0, 2.0)) + 0.6 * exp(-pow((length(d) - r * 0.62) / 6.0, 2.0));
		ring += w * rings[i].w * (1.0 - rings[i].z);
	}
	bend.y += ring * 14.0;
	vec2 there = vec2(px.x + bend.x, line - down * (far > 0.5 ? 1.0 : 0.9) + bend.y);
	vec2 moved = SCREEN_UV + (there - px) * SCREEN_PIXEL_SIZE;
	float off = smoothstep(0.0, 0.06, moved.y);
	moved.y = clamp(moved.y, 0.004, 0.996);
	vec3 seen = texture(screen, clamp(moved, vec2(0.002), vec2(0.998))).rgb;
	vec3 c = mix(deep, seen, (far > 0.5 ? 0.80 : 0.62) * mix(0.75, 1.0, off));
	c *= mix(0.93, 0.70, smoothstep(0.0, 420.0, down));
	c = mix(c, haze_colour, far * 0.30 * exp(-down / 60.0));
	float stroke = smoothstep(0.60, 0.72, a * 0.6 + b * 0.5);
	float begins = mix(1.0, smoothstep(0.0, 9.0, down), far);              // far water begins without glitter, or its first row is one bright line across the picture
	c += glint * stroke * begins * 0.10 * (1.0 - smoothstep(0.0, 500.0, down));
	float path = exp(-pow((px.x - sun_x) / (60.0 + down * 0.55), 2.0)) * far;
	c += glint * path * begins * sparkle * smoothstep(0.52, 0.66, b * 0.7 + a * 0.35) * (0.75 - 0.4 * smoothstep(0.0, 400.0, down));
	c += glint * ring * 0.34;
	if (rain > 0.01) {
		vec2 cell = floor(vec2(world.x / (34.0 * size), row / 5.0));
		float h = fract(sin(dot(cell, vec2(12.99, 78.23))) * 43758.5);
		float age = fract(clock * 1.6 + h * 9.0);
		vec2 f = (fract(vec2(world.x / (34.0 * size), row / 5.0)) - 0.5) * vec2(2.0, 2.0);
		c += glint * rain * 0.20 * step(0.45, h) * (1.0 - age) * (1.0 - smoothstep(0.0, 0.22, abs(length(f) - age * 0.9)));
	}
	float alpha = 1.0;
	if (far < 0.5) {
		alpha = mix(1.0, mix(0.22, 1.0, smoothstep(0.0, 40.0, down)), soft);
		alpha *= smoothstep(2.0, 40.0, UV.y + 6.0 * sin(world.x * 0.031) + 4.0 * sin(world.x * 0.083));      // no lens on the grass: it thins out over its bed
		c += glint * 0.42 * (1.0 - 0.6 * soft) * exp(-down / 3.0);                              // the bright rim where it touches the air
		vec3 through = texture(screen, SCREEN_UV + vec2(bend.x * 0.25, 0.0) * SCREEN_PIXEL_SIZE).rgb;
		c = mix(c, mix(through, deep, 0.35), 0.45 * exp(-down / 70.0));
		c += by_lamp(vec3(0.5), 0.6, world) * 0.5;
		for (int i = 0; i < cut_count; i++) {
			float in_ = (world.x - cuts[i].x) * cuts[i].y;                  // one slow bend, as a bank has it, and a soft wet rim
			if (in_ > -75.0) {
				float shore = smoothstep(-12.0, 12.0, in_ - 13.0 * sin(world.y * 0.0314 + cuts[i].x));
				alpha *= shore;
				c *= mix(0.62, 1.0, smoothstep(2.0, 46.0, in_));
			}
		}
	}
	COLOR = vec4(c, alpha);
}
