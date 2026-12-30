shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Puts the drawn figure into the picture: a last pass of the brush over it, the flash of a hit, and how he goes to ash and leaves.

uniform float brush : hint_range(0.0, 1.0) = 1.0;       // 0: without the last pass, for weak machines
uniform vec3 face = vec3(-9.0, -9.0, 0.03);            // where in the picture his face is, and how large: there the brush does less,
uniform float clear = 0.0;                              // when he is small, so that eyes and mouth stay clear
uniform vec2 rim_way = vec2(-0.8, -0.45);               // where the light behind him comes from, y down
uniform vec3 rim_colour = vec3(0.62, 0.86, 1.0);
uniform float rim_wide = 3.0;                           // px of his picture
uniform float rim_power = 0.6;                          // the rim is never laid on thicker than this
uniform vec3 key_colour = vec3(1.0, 0.94, 0.84);
uniform float key_edge = 0.32;                          // and a thinner, warm one on the side of the light
uniform vec4 flash : source_color = vec4(1.0, 0.98, 0.92, 0.0);
uniform vec2 flash_way = vec2(0.0);                    // the side the blow came from, y down; there its light is full, on the other side the paint stays
uniform vec4 tone : source_color = vec4(1.0);           // the light of the whole room lies over it
uniform float ash : hint_range(0.0, 1.0) = 0.0;         // 0 whole, 1 gone
uniform float seed = 0.0;
uniform vec4 ember : source_color = vec4(1.0, 0.62, 0.25, 1.0);

float spot(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 k = vec2(127.1, 311.7);
	float a = fract(sin(dot(i, k) + seed) * 43758.5);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), k) + seed) * 43758.5);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), k) + seed) * 43758.5);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), k) + seed) * 43758.5);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (brush > 0.0) {
		// four corners of 3 x 3: the calmest one is what the brush would have laid there
		vec4 best = c;
		float least = 1e6;
		for (int k = 0; k < 4; k++) {
			vec2 s = vec2((k & 1) == 0 ? -1.0 : 1.0, (k & 2) == 0 ? -1.0 : 1.0) * TEXTURE_PIXEL_SIZE;
			vec4 sum = vec4(0.0);
			vec3 sq = vec3(0.0);
			for (int y = 0; y < 3; y++) {
				for (int x = 0; x < 3; x++) {
					vec4 q = texture(TEXTURE, UV + s * vec2(float(x), float(y)));
					sum += q;
					sq += q.rgb * q.rgb;
				}
			}
			sum /= 9.0;
			vec3 v = abs(sq / 9.0 - sum.rgb * sum.rgb);
			float w = v.r + v.g + v.b;
			if (w < least) {
				least = w;
				best = sum;
			}
		}
		c.rgb = mix(c.rgb, best.rgb / max(best.a, 0.02) * c.a, brush * (1.0 - clear * smoothstep(1.0, 0.75, length((UV - face.xy) * vec2(TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x, 1.0)) / face.z)));
	}
	// the rims lie just inside the outline that is seen, nowhere else, and the brush breaks them
	if (c.a > 0.5) {
		vec2 w = rim_way * TEXTURE_PIXEL_SIZE * rim_wide;
		vec2 at_px = UV / TEXTURE_PIXEL_SIZE;
		float grain = spot(vec2(dot(at_px, vec2(0.30, 0.16)), dot(at_px, vec2(-0.05, 0.11))) + 7.0);
		float out_a = 1.0 - texture(TEXTURE, UV + w).a;
		float line = 1.0 - texture(TEXTURE, UV + w * 0.36).a;           // the dark line itself stays dark
		c.rgb = mix(c.rgb, rim_colour * (0.45 + 0.55 * max(c.r, max(c.g, c.b))) * c.a, out_a * (1.0 - line) * smoothstep(0.22, 0.55, grain) * rim_power);
		vec2 k = vec2(-rim_way.x, rim_way.y) * TEXTURE_PIXEL_SIZE * rim_wide * 0.8;
		out_a = 1.0 - texture(TEXTURE, UV + k).a;
		line = 1.0 - texture(TEXTURE, UV + k * 0.45).a;
		c.rgb = mix(c.rgb, min(c.rgb * 1.5 + key_colour * 0.16, vec3(1.0)), out_a * (1.0 - line) * smoothstep(0.15, 0.5, grain) * key_edge * 1.8);
	}
	c.rgb *= tone.rgb;
	if (flash.a > 0.0) {
		// laid on with a brush: full on the side of the blow, torn towards the other one; the dark line and the deep shadows stay
		vec3 own = c.rgb / max(c.a, 0.02);
		float ink = smoothstep(0.05, 0.24, max(own.r, max(own.g, own.b)));
		vec2 px = UV / TEXTURE_PIXEL_SIZE;
		float lit = 1.0;
		if (dot(flash_way, flash_way) > 0.01) {
			vec2 way = normalize(flash_way);
			float open = 0.0;                              // how soon the picture ends towards the blow: near its edge it is brightest
			for (int k = 1; k <= 6; k++) {
				open += 1.0 - texture(TEXTURE, UV + way * TEXTURE_PIXEL_SIZE * float(k * k) * rim_wide * 0.55).a;
			}
			float hair = spot(vec2(dot(px, way) * 0.045, dot(px, vec2(-way.y, way.x)) * 0.20) + 3.0) - 0.5;
			lit = smoothstep(-0.10, 0.62, open / 6.0 + hair * 0.55);
		}
		vec3 to = mix(flash.rgb, flash.rgb * (0.45 + 0.8 * own), 0.45);
		c.rgb = mix(c.rgb, to * c.a, clamp(flash.a * (0.24 + 0.78 * lit), 0.0, 1.0) * ink);
	}
	if (ash > 0.0) {
		vec2 q = UV / TEXTURE_PIXEL_SIZE;
		float n = spot(q * 0.055) * 0.6 + spot(q * 0.17) * 0.3 + (1.0 - UV.y) * 0.35;
		float cut = ash * 1.35 - n;
		c.rgb = mix(c.rgb, ember.rgb * c.a, smoothstep(-0.10, -0.01, cut) * 0.9);
		c.rgb = mix(c.rgb, vec3(0.16, 0.13, 0.13) * c.a, smoothstep(-0.30, -0.10, cut) * 0.55);
		c *= 1.0 - smoothstep(-0.02, 0.0, cut);
	}
	COLOR = c * COLOR.a;
}
