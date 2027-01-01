// After "foliage_wind_tree_leaves" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: no pictures and no colours in the mesh are needed: a leaf is counted, every leaf shivers by its own place, and light falls on the crown as on one round thing.

shader_type spatial;
render_mode cull_disabled;
// For small quads in a MultiMesh around the middle of a crown. shf_leaves.gd makes a bush or a tree.

uniform vec4 shade : source_color = vec4(0.05, 0.22, 0.16, 1.0);
uniform vec4 lit : source_color = vec4(0.5, 0.78, 0.25, 1.0);
/** Metres from the middle to the edge of the crown. */
uniform float radius = 1.4;
uniform vec2 wind = vec2(1.0, 0.4);
uniform float strength : hint_range(0.0, 2.0) = 0.5;
uniform float speed = 1.0;

varying float outer;
varying float own;

float rand(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

void vertex() {
	// INSTANCE_CUSTOM.xyz: the place of the leaf in the crown, in radii
	vec3 from_middle = INSTANCE_CUSTOM.xyz;
	own = rand(from_middle);
	outer = clamp(length(from_middle), 0.0, 1.0);
	vec3 way = vec3(normalize(wind).x, 0.0, normalize(wind).y);
	vec3 tree = NODE_POSITION_WORLD;
	float seed = rand(floor(tree));
	float sway = sin(TIME * speed * 1.3 + seed * 6.28) * 0.5 + sin(TIME * speed * 2.9 + seed * 17.0) * 0.25 + 0.45;
	float branch = sin(TIME * speed * 3.1 + dot(from_middle, vec3(5.0, 3.0, 4.0)) + seed * 9.0);
	float shiver = sin(TIME * speed * (9.0 + own * 5.0) + own * 40.0);
	vec3 move = way * (sway * (from_middle.y * 0.5 + 0.6) * 0.16 + branch * 0.05 * outer) * strength * radius;
	move.y += (branch * 0.03 + shiver * 0.02) * outer * strength * radius;
	VERTEX = mix(VERTEX, VERTEX.yxz, shiver * 0.12 * strength);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * move;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * (from_middle + vec3(0.0, 0.25, 0.0)));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;                      // a leaf: two bows from tip to tip
	if (abs(p.x) > 0.62 * (1.0 - p.y * p.y)) {
		discard;
	}
	float vein = smoothstep(0.0, 0.07, abs(p.x));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;     // the normal is that of the crown, whichever side of the leaf is seen
	NORMAL = faceforward(NORMAL, -NORMAL, NORMAL);
	ALBEDO = mix(shade.rgb, lit.rgb, smoothstep(0.45, 1.0, outer) * (0.65 + own * 0.35)) * mix(0.85, 1.0, vein);
	BACKLIGHT = lit.rgb * 0.3;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
}
