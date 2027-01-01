// After "stylized_fire (which follows an idea of Minions Art)" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: unshaded, a hot heart in every flame, every quad is a drop with a tongue that licks, no mask picture is needed.

shader_type spatial;
render_mode blend_mix, unshaded, shadows_disabled, depth_draw_never;
// For the quads of particles. fire.tscn is a whole camp fire: particles, sparks and light.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float light : hint_range(0.0, 6.0) = 1.25;
uniform float speed = 0.8;
/** How often the noise comes in one metre. */
uniform float grain = 0.8;
uniform float softness : hint_range(0.01, 1.0) = 0.12;
uniform vec4 heart : source_color = vec4(1.0, 0.93, 0.55, 1.0);

varying vec3 place;
varying float side;

void vertex() {
	mat4 facing = mat4(
			normalize(INV_VIEW_MATRIX[0]) * length(MODEL_MATRIX[0]),
			normalize(INV_VIEW_MATRIX[1]) * length(MODEL_MATRIX[0]),
			normalize(INV_VIEW_MATRIX[2]) * length(MODEL_MATRIX[2]),
			MODEL_MATRIX[3]);
	float c = cos(INSTANCE_CUSTOM.x);
	float s = sin(INSTANCE_CUSTOM.x);
	facing *= mat4(vec4(c, -s, 0.0, 0.0), vec4(s, c, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
	place = (facing * vec4(VERTEX, 1.0)).xyz;
	side = abs(normalize((facing * vec4(0.0, 0.0, 1.0, 0.0)).xyz).x);
}

void fragment() {
	vec2 rise = vec2(0.12, 1.0) * TIME * speed;
	vec2 at = vec2(mix(place.x, place.z, side), -place.y * 0.6) * grain;
	float n = texture(noise, at + rise).r;
	float lick = texture(noise, at * 0.5 + rise * 0.7 + 0.4).r - 0.5;
	float up = 1.0 - UV.y;
	float across = abs(UV.x - 0.5 + lick * 0.55 * up);
	float wide = 0.42 * smoothstep(-0.05, 0.28, up) * pow(1.0 - up, 0.75) + 0.001;      // a drop, its tip above
	float body = (1.0 - across / wide) * 0.9 + (n - 0.5) * 1.5 * (0.35 + up) - (1.0 - COLOR.a);
	ALBEDO = mix(COLOR.rgb, heart.rgb, smoothstep(0.35, 0.95, body)) * light;
	ALPHA = smoothstep(0.0, softness, body) * smoothstep(0.0, 0.06, up);
}
