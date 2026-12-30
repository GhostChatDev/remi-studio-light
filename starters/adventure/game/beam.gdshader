shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// One shaft of light: a long sheet that turns round its own axis to whoever looks. Bright above, gone where it meets the ground.
uniform vec3 light : source_color = vec3(1.0, 0.78, 0.44);
uniform float strength = 0.35;
uniform float seed = 0.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
varying float far;

void vertex() {
	vec3 axis = normalize(MODEL_MATRIX[1].xyz);
	vec3 mid = MODEL_MATRIX[3].xyz;
	vec3 side = normalize(cross(axis, CAMERA_POSITION_WORLD - mid));
	vec4 seen = VIEW_MATRIX * vec4(mid + side * VERTEX.x * length(MODEL_MATRIX[0].xyz) + MODEL_MATRIX[1].xyz * VERTEX.y, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	far = -seen.z;
}

float hash(float n) { return fract(sin(n * 91.7 + seed * 13.1) * 43758.5); }
float noise(float p) { float i = floor(p); float f = fract(p); return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f)); }

void fragment() {
	float across = UV.x * 2.0 - 1.0;
	float edge = pow(max(1.0 - across * across, 0.0), 1.6);
	float strands = 0.35 + 1.3 * noise(UV.x * 7.0 + TIME * 0.05) * noise(UV.x * 19.0 - TIME * 0.08 + 7.0);
	float fade = smoothstep(0.0, 0.25, UV.y) * pow(1.0 - UV.y, 1.15);
	vec4 p = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(depth_tex, SCREEN_UV).r) * 2.0 - 1.0, 1.0);
	float soft = clamp((-p.z / p.w - far) / 1.5, 0.0, 1.0);          // no hard edge where it meets a tree
	ALBEDO = light;
	ALPHA = edge * strands * fade * soft * smoothstep(2.0, 7.0, far) * strength;
}
