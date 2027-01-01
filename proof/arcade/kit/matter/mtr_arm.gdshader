shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, shadows_disabled;
// The forearm and hand of a painted figure (kit paint) as matter: their own mesh once more, a little thicker, and only where the border has passed.
// CUSTOM0: how far along the arm (0 elbow, 1 wrist), the cosine and sine of the way round it, 0 near arm, 1 far arm.

#include "mtr_skin.gdshaderinc"

uniform float grows = 0.007;                // body heights
uniform float facing = 1.0;
uniform vec2 which = vec2(1.0);             // 1: this arm turns (near, far)

varying vec4 on;

void vertex() {
	on = CUSTOM0;
	float high = textureLod(skin, vec2(on.x / 1.9, atan(on.z, on.y) / TAU), 2.0).a;
	VERTEX += NORMAL * grows * (0.45 + 1.1 * high) * smoothstep(-0.10, 0.12, on.x + (high - 0.5) * jag - border);
}

void fragment() {
	vec2 w = normalize(on.yz);
	vec2 wx = dFdx(w);
	vec2 wy = dFdy(w);
	vec2 dx = vec2(dFdx(on.x), (w.x * wx.y - w.y * wx.x) / TAU);
	vec2 dy = vec2(dFdy(on.x), (w.x * wy.y - w.y * wy.x) / TAU);
	vec3 n = normalize(NORMAL);
	vec4 m = matter(on.x, atan(w.y, w.x) / TAU, dx, dy, vec3(n.x * facing, n.y, n.z));
	if (m.w < 0.0 || share <= 0.0 || (on.w < 0.5 ? which.x : which.y) < 0.5) {
		discard;
	}
	ALBEDO = clamp(m.rgb, 0.0, 1.0);
}
