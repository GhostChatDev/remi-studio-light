// After "shockwave" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: it bends the screen itself, the ring is counted, runs by one number and splits the colours a little.

shader_type canvas_item;
// For a square ColorRect with its middle on an explosion, a landing, a parry. Run `progress` from 0 to 1 in about 0.4 s, then free it.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
/** How far the picture is pushed at most, as a share of its height: the same look in 320 x 180 and in 1920 x 1080. */
uniform float push : hint_range(0.0, 0.3) = 0.06;
uniform float thickness : hint_range(0.02, 0.5) = 0.2;
/** How far red and blue come apart. */
uniform float split : hint_range(0.0, 1.0) = 0.15;
uniform vec4 glow : source_color = vec4(1.0, 0.95, 0.85, 0.22);
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec2 from = UV * 2.0 - 1.0;
	float far = length(from);
	float ring = progress * (1.0 - thickness);
	float wave = (far - ring) / thickness;                      // -1 behind the ring, 0 on it, 1 before it
	float strong = (1.0 - smoothstep(0.0, 1.0, abs(wave))) * (1.0 - progress) * step(0.0001, progress);
	float half_side = 0.5 / max(length(vec2(dFdx(UV.x), dFdy(UV.x))), 0.0000001);      // of this rectangle, in pixels
	// Never further than the ring is wide, or it shows the other side of the blast and tears what stands there.
	vec2 bend = from / max(far, 0.001) * strong * min(push / SCREEN_PIXEL_SIZE.y, ring * half_side * 0.6);
	vec3 seen;                                                  // whole pixels, so pixel art stays pixel art
	seen.r = texture(screen_texture, SCREEN_UV - round(bend * (1.0 + split)) * SCREEN_PIXEL_SIZE).r;
	seen.g = texture(screen_texture, SCREEN_UV - round(bend) * SCREEN_PIXEL_SIZE).g;
	seen.b = texture(screen_texture, SCREEN_UV - round(bend * (1.0 - split)) * SCREEN_PIXEL_SIZE).b;
	COLOR = vec4(mix(seen, glow.rgb, strong * strong * glow.a), step(far, 1.0));
}
