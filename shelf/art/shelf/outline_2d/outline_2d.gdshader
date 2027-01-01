// After "outline2D_outer" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: the picture grows by the line, so it needs no empty edge; a frame of a sheet never shows its neighbours; whole pixels stay whole.

shader_type canvas_item;
// A line around a sprite: chosen, picked up, a foe before a dark wall. For Sprite2D and AnimatedSprite2D, at any scale.
// Turn a sprite with scale.x = -1. With flip_h or flip_v the quad can not grow: then each frame needs 2 * width empty pixels around it.

uniform vec4 line_color : source_color = vec4(1.0, 0.95, 0.6, 1.0);
/** Pixels of the picture. */
uniform float width : hint_range(0.0, 8.0) = 1.0;
/** true: not over the corners, a finer line. */
uniform bool thin = false;

void vertex() {
	const vec2 CORNERS[6] = {vec2(-1.0, -1.0), vec2(-1.0, 1.0), vec2(1.0, 1.0), vec2(1.0, -1.0), vec2(-1.0, -1.0), vec2(1.0, 1.0)};
	VERTEX += CORNERS[VERTEX_ID % 6] * width;
}

// How much of the picture is at a place; outside of this frame there is none.
#define COVER(at) (texture(TEXTURE, at).a * step(region.x, (at).x) * step(region.y, (at).y) * step((at).x, region.x + region.z) * step((at).y, region.y + region.w))

void fragment() {
	vec4 region = vec4(REGION_RECT.xy, abs(REGION_RECT.zw));                 // below 0: flipped
	vec2 middle = region.xy + region.zw * 0.5;
	vec2 uv = middle + (UV - middle) * (1.0 + 2.0 * width * TEXTURE_PIXEL_SIZE / REGION_RECT.zw);
	float line = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			if (!thin || x == 0 || y == 0) {
				line = max(line, COVER(uv + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE * width));
			}
		}
	}
	float own = COVER(uv);
	vec4 picture = vec4(texture(TEXTURE, uv).rgb, own) * COLOR;
	float back = line * line_color.a * COLOR.a * (1.0 - picture.a);
	COLOR = vec4((picture.rgb * picture.a + line_color.rgb * back) / max(picture.a + back, 0.0001), picture.a + back);
}
