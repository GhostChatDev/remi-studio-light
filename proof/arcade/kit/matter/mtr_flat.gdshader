shader_type canvas_item;
render_mode unshaded;
// The forearm and hand in a flat picture of a hero as matter. The picture keeps its own outline, folds and fingers; only what it is made of changes, along the line elbow, wrist, fist.
// Without a picture (drawn 1) the arm itself is painted here, round and with a fist: for heroes that draw themselves.

#include "mtr_skin.gdshaderinc"

uniform vec2 elbow = vec2(0.0);             // in the coordinates of this node, px
uniform vec2 wrist = vec2(1.0, 0.0);
uniform vec2 fist = vec2(2.0, 0.0);
uniform vec3 thick = vec3(20.0, 16.0, 24.0);      // half the breadth at elbow, wrist and fist, px: what lies farther from the line stays as it is
uniform sampler2D mask : hint_default_black, filter_linear;      // the same picture, white where the turning arm is (its red); with it nothing else can turn
uniform float masked = 0.0;
uniform float drawn = 0.0;
uniform float alone = 0.0;                  // 1: this picture lies over the hero's own one, and only the arm of it is seen
uniform float grid = 0.0;                   // a pixel hero: px of the picture in one of his; the matter is laid on in the same squares and in few tones

varying vec2 at;
varying vec4 tint;

void vertex() {
	at = VERTEX;
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = at;
	if (grid > 0.0) {
		p = (floor(p / grid) + 0.5) * grid;
	}
	vec2 a = wrist - elbow;
	vec2 b = fist - wrist;
	float ta = dot(p - elbow, a) / max(dot(a, a), 1e-3);
	float tb = dot(p - wrist, b) / max(dot(b, b), 1e-3);
	float u = ta < 1.0 && (ta < 0.9 || tb < 0.0) ? ta : 1.0 + max(tb, 0.0) * 0.42;       // the middle of the fist is 1.42, its end about 1.8
	vec2 on = u < 1.0 ? elbow + a * u : wrist + b * clamp(tb, 0.0, 1.0);
	float half_ = u < 1.0 ? mix(thick.x, thick.y, clamp(u, 0.0, 1.0)) : mix(thick.y, thick.z, smoothstep(0.0, 0.55, tb));
	vec2 d = normalize(u < 1.0 ? a : b + a * 0.001);
	vec2 off = p - on;
	float v = (off.x * -d.y + off.y * d.x) / half_;
	float far = length(off) / half_;
	float ahead = dot(off, d) / half_;
	vec3 n = vec3((off.x) / half_, -(off.y) / half_, 0.0);
	n.z = sqrt(max(1.0 - dot(n.xy, n.xy), 0.0));
	float around = asin(clamp(v, -0.99, 0.99)) / TAU + 0.25;
	vec2 g = vec2(length(vec2(dFdx(at.x), dFdy(at.y))) / max(length(a), 1.0));
	vec2 dx = vec2(g.x * d.x, g.x * 1.2 * -d.y);
	vec2 dy = vec2(g.x * d.y, g.x * 1.2 * d.x);
	vec4 m = matter(u, around, dx, dy, normalize(n + vec3(0.0, 0.0, 0.05)));
	vec3 mine = m.rgb;
	if (grid > 0.0) {
		mine = floor(mine * 6.0 + 0.5) / 6.0;
	}
	float in_ = masked > 0.5 ? step(0.5, texture(mask, UV).r) : step(far, 1.0);
	in_ *= step(0.0, m.w) * step(0.0005, share);
	if (drawn > 0.5) {
		float soft = fwidth(far) + 0.001;
		float folds = smoothstep(0.10, 0.0, abs(abs(fract(tb * 1.6 + v * 0.10) - 0.5) - 0.44)) * smoothstep(0.55, 0.75, tb) * step(tb, 1.25) * step(-0.55, v) * step(v, 0.75);      // where the fingers lie side by side
		mine = mix(mine, rim * room * 0.75, max(smoothstep(0.70, 0.92, far) * 0.85, folds * 0.6));       // nobody has drawn a line round it, so here it is
		COLOR = vec4(mine, in_ * (1.0 - smoothstep(1.0 - soft, 1.0, far)) * tint.a);
	} else {
		float dark = smoothstep(0.02, 0.34, dot(c.rgb, vec3(0.3, 0.55, 0.15)));           // the lines and deep folds of the picture stay: in a dark tone of the matter, or, in one that shines, in its deep one
		mine = mix(mix(rim * room, mine * 0.34, clamp(form * 2.0, 0.0, 1.0)), mine, dark);
		COLOR = vec4(mix(c.rgb * tint.rgb, mine, in_), c.a * tint.a * mix(1.0, in_, alone));
	}
}
