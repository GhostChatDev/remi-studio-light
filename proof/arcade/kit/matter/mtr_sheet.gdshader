shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Puts painted matter into the picture: a blade, what falls from it, what breaks. What shines by itself (own_light) gives light where it is thin, and covers where it is solid.

uniform float own_light = 0.0;
uniform vec3 face = vec3(-99999.0, -99999.0, 1.0);      // the middle of the face in the coordinates of this node, px, and one body height in px: no blade goes over it (MtrRules.clear)
uniform vec2 keeps = vec2(0.078, 0.113);                // body heights round it: nothing, and all of it again
uniform float hard = 0.0;                               // 1: for a pixel hero: no half-seen px, and few tones
uniform vec3 black = vec3(0.0);                         // x 1: as a black shape, to judge outlines

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a = c.a * COLOR.a * smoothstep(keeps.x * face.z, keeps.y * face.z, distance(at, face.xy));
	if (hard > 0.5) {
		a = step(0.45, a);
		c.rgb = floor(c.rgb * 6.0 + 0.5) / 6.0;
	}
	a = mix(a, smoothstep(0.12, 0.35, a), black.x);          // an outline is where it is solid: no glow
	vec3 tone = mix(c.rgb * COLOR.rgb, vec3(0.05), black.x);
	COLOR = vec4(tone * a, a * mix(1.0, smoothstep(0.15, 0.85, a), own_light * 0.75 * (1.0 - black.x)));
}
