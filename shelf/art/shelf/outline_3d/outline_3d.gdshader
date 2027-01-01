// After "pixel_perfect_outline3D" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: never thicker than `thickest` metres, so that far people do not turn black; fog and shadows leave it alone.

shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, fog_disabled;
// The line of a comic around a body: its back sides, blown up. Hang it on a material as `next_pass`.

uniform vec4 line_color : source_color = vec4(0.05, 0.03, 0.09, 1.0);
/** Pixels on the screen. */
uniform float width : hint_range(0.0, 12.0) = 3.0;
/** Metres. */
uniform float thickest = 0.03;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec2 way = (PROJECTION_MATRIX * vec4(mat3(MODELVIEW_MATRIX) * NORMAL, 0.0)).xy * VIEWPORT_SIZE;
	float px = min(width, thickest * abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5 / clip.w);
	clip.xy += way / max(length(way), 0.0001) * px * 2.0 / VIEWPORT_SIZE * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = line_color.rgb;
}
