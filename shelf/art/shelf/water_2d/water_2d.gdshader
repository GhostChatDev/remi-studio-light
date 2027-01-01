// After "water_sidescroll_2D_simple and mirror_y" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: it finds the mirror line by itself, needs no script and no picture, keeps to the pixels of pixel art, and has a bright moving edge and glints.

shader_type canvas_item;
// For a ColorRect whose upper edge is the surface of the water: it mirrors what is above it on the screen. The world must be drawn before it.

uniform vec4 tint : source_color = vec4(0.1, 0.42, 0.62, 0.45);
uniform vec4 deep : source_color = vec4(0.02, 0.09, 0.22, 0.85);
uniform vec4 line_color : source_color = vec4(0.85, 1.0, 1.0, 0.9);
/** Size of one pixel of the art on the screen; 1: smooth. */
uniform float dot_px = 1.0;
/** How far the mirror picture is pulled to the side, in dots. */
uniform float waver = 5.0;
uniform float speed = 0.35;
/** Height of the waves at the edge, in dots. */
uniform float swell = 2.0;
/** 1: the picture is as high as the world above; more: seen from higher up. */
uniform float squeeze = 1.6;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec2 px = 1.0 / SCREEN_PIXEL_SIZE;
	float under = UV.y / max(abs(dFdy(UV.y)), 0.0000001);                    // pixels of the screen below the edge
	vec2 cell = floor(vec2(SCREEN_UV.x * px.x, under) / dot_px);
	float high = floor((0.5 + 0.5 * sin(cell.x * 0.07 + TIME * speed * 5.0) * sin(cell.x * 0.023 - TIME * speed * 3.1)) * swell + 0.5);
	float below = cell.y - high;
	if (below < 0.0) {
		discard;
	}
	float far = clamp(below * dot_px / (px.y * 0.35), 0.0, 1.0);
	float n = texture(noise, vec2(cell.x * 0.004, cell.y * 0.03) + vec2(TIME * speed * 0.12, -TIME * speed * 0.3)).r - 0.5;
	float side = floor(n * 2.0 * waver * (0.4 + far * 1.6) + 0.5) * dot_px;
	vec2 mirror = SCREEN_UV + vec2(side, -(under + (below + 1.0) * dot_px * squeeze)) * SCREEN_PIXEL_SIZE;
	vec3 seen = texture(screen_texture, vec2(mirror.x, max(mirror.y, 0.001))).rgb;
	seen *= smoothstep(-0.02, 0.05, mirror.y);
	vec4 water = mix(tint, deep, smoothstep(0.0, 1.0, far));
	vec3 out_color = mix(seen, water.rgb, water.a);
	float glint = step(0.77 + far * 0.12, texture(noise, vec2(cell.x * 0.011 - TIME * speed * 0.1, cell.y * 0.06 + TIME * speed * 0.05)).r);
	out_color = mix(out_color, line_color.rgb, line_color.a * max(step(below, 0.5), glint * 0.35 * (1.0 - far)));
	COLOR = vec4(out_color, 1.0);
}
