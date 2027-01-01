// After "gaussian_blur_lod_9_samples" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: it blurs what is on the screen behind it in one pass (16 looks at a small copy of the screen), and can darken and take colour away.

shader_type canvas_item;
// For a ColorRect over the game and under a menu: the world goes soft behind it. Turn `amount` from 0 to 1 when the menu opens.

uniform float amount : hint_range(0.0, 1.0) = 1.0;
/** Share of the height of the picture, so it looks the same in 320 x 180 and in 1920 x 1080. */
uniform float radius : hint_range(0.0, 0.1) = 0.03;
uniform vec4 tint : source_color = vec4(0.05, 0.05, 0.14, 0.38);
uniform float grey : hint_range(0.0, 1.0) = 0.25;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;

void fragment() {
	float far = radius * amount / SCREEN_PIXEL_SIZE.y;            // pixels
	float lod = log2(max(far * 0.45, 1.0));
	vec3 sum = textureLod(screen_texture, SCREEN_UV, lod).rgb;
	float weights = 1.0;
	for (int i = 0; i < 16; i++) {
		float turn = float(i) * 2.39996;                         // the seeds of a sunflower lie so
		float way = sqrt((float(i) + 0.5) / 16.0);
		float weight = exp(-way * way * 2.0);
		sum += textureLod(screen_texture, SCREEN_UV + vec2(cos(turn), sin(turn)) * way * far * SCREEN_PIXEL_SIZE, lod).rgb * weight;
		weights += weight;
	}
	vec3 soft = sum / weights;
	soft = mix(soft, vec3(dot(soft, vec3(0.3, 0.59, 0.11))), grey * amount);
	COLOR = vec4(mix(soft, tint.rgb, tint.a * amount), 1.0);
}
