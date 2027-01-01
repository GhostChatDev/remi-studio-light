// After "water_3d" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: it takes light, so the sun glitters on it; its pattern is laid out in metres of the world, so pieces of water fit together; foam runs in at the shore.

shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back;
// For a PlaneMesh with a side cut into pieces of about 0.25 m. What lies in it is seen bent and coloured by the depth.

uniform vec4 shallow : source_color = vec4(0.16, 0.72, 0.72, 0.35);
uniform vec4 deep : source_color = vec4(0.02, 0.16, 0.34, 0.95);
/** Metres of water until `deep`. */
uniform float depth_far = 2.2;
uniform vec4 foam_color : source_color = vec4(0.93, 1.0, 1.0, 1.0);
/** Metres of depth in which there is foam. */
uniform float foam_width = 0.45;
uniform float bend : hint_range(0.0, 0.2) = 0.03;
/** Metres. */
uniform float wave = 0.07;
/** Metres after which the pattern comes again. */
uniform float size = 6.0;
uniform vec2 wind = vec2(0.35, 0.16);
uniform sampler2D ripples : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D swell : repeat_enable, filter_linear_mipmap;
uniform sampler2D foam : repeat_enable, filter_linear_mipmap;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

varying vec2 ground;

float metres(float raw, vec2 uv, mat4 inverse_projection, bool opengl) {
	vec3 ndc = opengl ? vec3(uv, raw) * 2.0 - 1.0 : vec3(uv * 2.0 - 1.0, raw);
	vec4 view = inverse_projection * vec4(ndc, 1.0);
	return -view.z / view.w;
}

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz / size;
	VERTEX.y += (textureLod(swell, ground * 0.5 + TIME * wind * 0.2, 0.0).r - 0.5) * 2.0 * wave;
}

void fragment() {
	vec3 a = texture(ripples, ground + TIME * wind * 0.25).xyz * 2.0 - 1.0;
	vec3 b = texture(ripples, ground * 1.7 - TIME * wind.yx * 0.2 + 0.37).xyz * 2.0 - 1.0;
	vec2 slope = a.xy + b.xy;
	NORMAL = normalize((VIEW_MATRIX * vec4(slope.x * 0.35, 1.0, slope.y * 0.35, 0.0)).xyz);

	float here = -VERTEX.z;
	float still = metres(texture(depth_texture, SCREEN_UV).x, SCREEN_UV, INV_PROJECTION_MATRIX, OUTPUT_IS_SRGB) - here;
	vec2 uv = SCREEN_UV + slope * bend * clamp(still, 0.0, 1.0) / max(here * 0.15, 1.0);
	float bent = metres(texture(depth_texture, uv).x, uv, INV_PROJECTION_MATRIX, OUTPUT_IS_SRGB) - here;
	if (bent < 0.0) {                    // it stands in front of the water: do not smear it
		uv = SCREEN_UV;
		bent = still;
	}
	vec4 water = mix(shallow, deep, 1.0 - exp(-max(bent, 0.0) * 2.0 / depth_far));
	vec3 through = mix(textureLod(screen_texture, uv, 0.0).rgb, water.rgb, water.a);

	float shore = 1.0 - clamp(still / foam_width, 0.0, 1.0);
	float grain = texture(foam, ground * 2.0 + TIME * wind * 0.12 + slope * 0.02).r;
	float lines = smoothstep(0.62, 0.7, sin((shore * 2.2 - TIME * 0.35) * 6.2831) * 0.5 + 0.5 - (1.0 - shore) * 0.3 - grain * 0.55 + 0.25);
	float white = clamp(smoothstep(0.75, 0.85, shore + grain * 0.3) + lines * step(0.02, shore), 0.0, 1.0) * 0.9;

	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = foam_color.rgb * white * 0.7;
	EMISSION = through * (1.0 - white) * (1.0 - grazing * 0.4) + foam_color.rgb * white * 0.3;
	ROUGHNESS = mix(0.06, 0.9, white);
	SPECULAR = 0.6;
}
