// After "dissolve2D" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: the noise is counted in pixels of the picture, so it stays pixel art and works on every frame of a sheet; two colours of ember.

shader_type canvas_item;
// A sprite burns away: `amount` from 0 (whole) to 1 (gone).

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D noise : repeat_enable, filter_nearest;
/** Side of one grain, pixels of the picture. */
uniform float grain = 1.0;
/** 0: everywhere at once, 1: from below upwards. */
uniform float upward : hint_range(0.0, 1.0) = 0.35;
uniform float edge : hint_range(0.0, 0.5) = 0.13;
uniform vec4 hot : source_color = vec4(1.0, 0.95, 0.6, 1.0);
uniform vec4 ember : source_color = vec4(0.95, 0.3, 0.1, 1.0);

void fragment() {
	vec2 dot_place = floor(UV / TEXTURE_PIXEL_SIZE / grain);
	float n = texture(noise, (dot_place + 0.5) / vec2(textureSize(noise, 0))).r;
	float down = (UV.y - REGION_RECT.y) / abs(REGION_RECT.w);
	float level = mix(n, (1.0 - down) * 0.75 + n * 0.25, upward);
	float cut = amount * (1.0 + edge) - 0.0001;
	float left = (level - cut) / edge;                       // below 0 gone, 0 to 1 burning
	vec4 picture = texture(TEXTURE, UV) * COLOR;
	float burning = step(left, 1.0) * step(0.001, amount);
	picture.rgb = mix(picture.rgb, left < 0.4 ? hot.rgb : ember.rgb, burning);
	picture.a *= step(0.0, left);
	COLOR = picture;
}
