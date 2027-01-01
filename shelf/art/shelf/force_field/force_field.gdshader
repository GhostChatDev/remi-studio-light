// After "force_field" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: a honeycomb of our own, counted from its geometry, instead of a picture; its cells flicker, and `hit` sends a ring from the place that was struck.

shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// For a SphereMesh around a hero, a door, a base. It brightens at its rim and where it cuts through the floor or a wall.

uniform vec4 color : source_color = vec4(0.2, 0.6, 1.0, 1.0);
/** Cells once around; whole numbers have no seam. */
uniform float cells = 26.0;
uniform float cell_light : hint_range(0.0, 2.0) = 0.5;
/** Higher: a thinner rim. */
uniform float rim_power : hint_range(0.5, 8.0) = 2.6;
uniform float rim_light : hint_range(0.0, 3.0) = 1.1;
/** Metres in which the glow at the floor fades. */
uniform float touch : hint_range(0.01, 2.0) = 0.35;
/** xyz: where it was hit, in the space of the mesh; w: seconds since then. Far in the past: nothing. */
uniform vec4 hit = vec4(0.0, 0.0, 1.0, 100.0);

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

varying vec3 place;

void vertex() {
	place = VERTEX;
}

// The middles of the cells lie 1 apart in rows, every second row half a cell further on. A place belongs to the nearest middle, and the wall stands
// half way to the second nearest: both are among the two middles beside it in the row below and in the row above.
// x: way to the wall, 0 at the wall and 0.5 in the middle; y: which cell of its row, the same at both ends of the seam; z: which row.
vec3 honeycomb(vec2 p) {
	const float ROW = 0.8660254;                    // from one row to the next
	float nearest = 9.0;
	float second = 9.0;
	vec2 cell = vec2(0.0);
	for (int i = 0; i < 4; i++) {
		float row = floor(p.y / ROW) + float(i / 2);
		float shift = mod(row, 2.0) * 0.5;
		float column = floor(p.x - shift) + float(i % 2);
		vec2 way = p - vec2(column + shift, row * ROW);
		float far = dot(way, way);
		if (far < nearest) {
			second = nearest;
			nearest = far;
			cell = vec2(mod(column, cells), row);
		} else {
			second = min(second, far);
		}
	}
	return vec3((second - nearest) * 0.5, cell);
}

float metres(float raw, vec2 uv, mat4 inverse_projection, bool opengl) {
	vec3 ndc = opengl ? vec3(uv, raw) * 2.0 - 1.0 : vec3(uv * 2.0 - 1.0, raw);
	vec4 view = inverse_projection * vec4(ndc, 1.0);
	return -view.z / view.w;
}

void fragment() {
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), rim_power) * rim_light;
	float behind = metres(texture(depth_texture, SCREEN_UV).x, SCREEN_UV, INV_PROJECTION_MATRIX, OUTPUT_IS_SRGB) + VERTEX.z;
	float contact = pow(1.0 - clamp(behind / touch, 0.0, 1.0), 3.0) * 1.2;

	vec3 cell = honeycomb(UV * vec2(cells, cells * 0.5));
	float line = 1.0 - smoothstep(0.02, 0.09, cell.x);
	float own = fract(sin(dot(cell.yz, vec2(12.9898, 78.233))) * 43758.5453);
	float flicker = pow(0.5 + 0.5 * sin(TIME * (0.6 + own) + own * 40.0), 12.0) * 0.6;
	float poles = smoothstep(0.02, 0.2, UV.y) * smoothstep(0.98, 0.8, UV.y);

	float far = distance(normalize(place), normalize(hit.xyz));
	float ring = exp(-pow((far - hit.w * 1.9) * 7.0, 2.0)) * exp(-hit.w * 2.2) * 3.0;

	float light = rim + contact + (line * (0.12 + rim + ring) + flicker * (0.25 + rim)) * cell_light * poles + ring * (0.35 + line);
	ALBEDO = color.rgb * light * (FRONT_FACING ? 1.0 : 0.35);
	ALPHA = color.a;
}
