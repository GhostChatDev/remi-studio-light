shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;
// Air and lens in one, over the whole 3D picture. Air: what is far goes to the colour of the sky. Lens: sharp at the hero, soft far behind him.
uniform sampler2D shot : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 haze : source_color = vec3(0.6, 0.73, 0.9);
uniform float haze_from = 12.0;        // m
uniform float haze_long = 45.0;        // m until two thirds of it are haze
uniform float haze_most = 0.7;
uniform float focus = 6.0;             // m to the hero
uniform float sharp = 5.0;             // m behind him that stay sharp
uniform float wide = 0.008;            // blur far behind, in heights of the picture. 0: all is sharp
const int TAPS = 20;

void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

float away(vec2 uv, mat4 back) {
	vec4 p = back * vec4(vec3(uv, texture(depth_tex, uv).r) * 2.0 - 1.0, 1.0);
	return -p.z / p.w;
}

float circle(float z) { return wide * clamp((z - focus - sharp) / max(z, 0.1) * 1.4, 0.0, 1.0); }      // only behind: what is near a foe or a hero stays clear

void fragment() {
	float z = away(SCREEN_UV, INV_PROJECTION_MATRIX);
	float r = circle(z);
	vec3 c = textureLod(shot, SCREEN_UV, 0.0).rgb;
	if (r > 0.0006) {
		vec2 px = vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0);
		float all = 1.0;
		float turn = 6.2832 * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));      // another turn for each point: no rings
		for (int i = 1; i < TAPS; i++) {
			float a = float(i) * 2.399963 + turn;
			vec2 at = SCREEN_UV + vec2(cos(a), sin(a)) * sqrt(float(i) / float(TAPS)) * r * px;
			float on = step(0.0006, circle(away(at, INV_PROJECTION_MATRIX)));                                    // what is sharp does not run over what is soft
			c += textureLod(shot, at, 1.0).rgb * on;
			all += on;
		}
		c /= all;
	}
	ALBEDO = mix(c, haze, haze_most * (1.0 - exp(-max(z - haze_from, 0.0) / haze_long)));
}
