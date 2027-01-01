// After "wind_grass" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: waves of wind run over the field by the metre, blades lean away from up to four walkers and keep their length, light falls on them as on the ground.

shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// For blades in a MultiMesh: UV.y 1 at the root and 0 at the tip. shf_grass.gd makes a field.

uniform vec4 root_color : source_color = vec4(0.07, 0.2, 0.09, 1.0);
uniform vec4 tip_color : source_color = vec4(0.56, 0.76, 0.24, 1.0);
/** A second colour in patches. */
uniform vec4 dry_color : source_color = vec4(0.85, 0.75, 0.32, 1.0);
uniform float dry : hint_range(0.0, 1.0) = 0.35;
uniform vec2 wind = vec2(1.0, 0.45);
uniform float wind_speed = 0.9;
/** How far a tip goes, in lengths of the blade. */
uniform float strength : hint_range(0.0, 1.5) = 0.55;
/** Metres from one gust to the next. */
uniform float gust = 9.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
/** xyz: feet of a walker in the world, w: metres around it that he treads down; 0 for nobody. */
uniform vec4 walkers[4];

varying float bright;
varying float patches;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float tall = length(MODEL_MATRIX[1].xyz);
	float up = 1.0 - UV.y;
	vec2 way = normalize(wind);
	float wave = textureLod(noise, root.xz / gust - way * TIME * wind_speed / gust, 0.0).r;
	float shiver = sin(TIME * 5.0 + root.x * 7.0 + root.z * 5.0) * 0.06;
	vec2 lean = way * (wave * wave * 1.5 - 0.12 + shiver) * strength;
	for (int i = 0; i < 4; i++) {
		vec2 off = root.xz - walkers[i].xz;
		float near = 1.0 - smoothstep(0.35, 1.0, length(off) / max(walkers[i].w, 0.001));
		near *= step(0.001, walkers[i].w) * (1.0 - smoothstep(0.3, 1.0, abs(walkers[i].y - root.y)));
		lean = mix(lean, off / max(length(off), 0.05) * 1.3, near);
	}
	float far = min(length(lean), 0.95);
	vec3 move = vec3(lean.x, 0.0, lean.y) * up * up * tall;
	move.y = -(1.0 - sqrt(1.0 - far * far)) * up * up * tall;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * move;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * vec3(lean.x * 0.4, 1.0, lean.y * 0.4));
	bright = 0.85 + wave * 0.5 * up;
	patches = smoothstep(0.45, 0.8, textureLod(noise, root.zx / 13.0, 0.0).r) * dry;
}

void fragment() {
	float up = 1.0 - UV.y;
	ALBEDO = mix(root_color.rgb, mix(tip_color.rgb, dry_color.rgb, patches), up) * bright;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz * 0.8 + (FRONT_FACING ? NORMAL : -NORMAL) * 0.2);
	BACKLIGHT = tip_color.rgb * up * 0.35;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
