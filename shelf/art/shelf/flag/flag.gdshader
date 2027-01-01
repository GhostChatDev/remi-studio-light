// After "flag_3d" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: the cloth takes light on its folds, hangs from the pole by its own weight, wears a sign, and goes in the wind by the metre.

shader_type spatial;
render_mode cull_disabled;
// For a QuadMesh (standing, side cut into 24 x 12). The pole is at its left edge, UV.x = 0.

uniform vec4 color : source_color = vec4(0.75, 0.1, 0.13, 1.0);
/** A second colour in stripes along the edge. */
uniform vec4 border : source_color = vec4(0.95, 0.75, 0.3, 1.0);
uniform float border_width : hint_range(0.0, 0.3) = 0.07;
/** A white sign with alpha, in the middle. */
uniform sampler2D sign_picture : hint_default_transparent, repeat_disable, filter_linear_mipmap;
uniform float sign_size : hint_range(0.1, 1.0) = 0.6;
/** Metres. */
uniform vec2 size = vec2(2.4, 1.5);
uniform float wave = 0.4;
uniform float speed = 0.45;
uniform float droop : hint_range(0.0, 1.0) = 0.16;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

float fold(vec2 uv) {
	float run = sin((uv.x * 1.35 + uv.y * 0.22 - TIME * speed) * TAU) * 0.42;
	float n = textureLod(noise, vec2(uv.x * 0.45 + uv.y * 0.18 - TIME * speed * 0.6, uv.y * 0.2 + TIME * speed * 0.13), 3.0).r - 0.5;
	return (run + n * 1.1) * wave * smoothstep(0.0, 0.55, uv.x) * (0.6 + 0.8 * uv.x);
}

varying float bright;

// How far a thread from the pole reaches: it keeps its length, so what goes into the folds is missing at the free edge. Added up along the thread, the hem stays one line.
float reach(vec2 uv) {
	const int PIECES = 10;
	float piece = uv.x * size.x / float(PIECES);
	float was = 0.0;                                            // no fold at the pole
	float far = 0.0;
	for (int i = 1; i <= PIECES; i++) {
		float now = fold(vec2(uv.x * float(i) / float(PIECES), uv.y));
		far += sqrt(max(piece * piece - (now - was) * (now - was), piece * piece * 0.1));
		was = now;
	}
	return far;
}

void vertex() {
	float here = fold(UV);
	float dx = (fold(UV + vec2(0.02, 0.0)) - here) / (0.02 * size.x);
	float dy = (fold(UV + vec2(0.0, 0.02)) - here) / (0.02 * size.y);
	VERTEX.z += here;
	VERTEX.x += reach(UV) - UV.x * size.x;
	VERTEX.y -= UV.x * UV.x * droop * size.y * (1.0 - UV.y * 0.4);
	NORMAL = normalize(vec3(-dx, dy, 1.0));
	bright = 1.0 + clamp(here / max(wave, 0.001), -1.0, 1.0) * 0.4;
}

void fragment() {
	vec2 rim = min(UV, 1.0 - UV) * size / size.y;
	vec3 cloth = min(rim.x, rim.y) < border_width ? border.rgb : color.rgb;
	vec2 at = (UV - 0.5) * size / size.y / sign_size + 0.5;
	float on = texture(sign_picture, clamp(at, 0.0, 1.0)).a * step(abs(at.x - 0.5), 0.5) * step(abs(at.y - 0.5), 0.5);
	ALBEDO = mix(cloth, border.rgb, on) * bright;
	ROUGHNESS = 0.9;
	BACKLIGHT = cloth * 0.35;
}
