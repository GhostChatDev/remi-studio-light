class_name ArtBrush
extends RefCounted
## Makes the shaders of an art. It takes the usual shader of a thing as it stands in kit paint or kit world, leaves it where the thing is, how it bends in the wind and how it is lit,
## and lets the craft in at a few places: before the light is laid on, and at the end. So a change in the usual shaders comes into every art by itself.
##   ArtBrush.kind_of(shader) -> "wld_layer" or ""        ArtBrush.made(craft_file, shader) -> Shader, or null and a sentence in `told`
## PLACES: which part of a craft it needs, and [what stands in the usual shader, what stands there now]. Each piece has to be there exactly once; tests/test_art_brush.gd tells when a kit has changed it.

const BASE: String = "res://kit/art/art_base.gdshaderinc"
const END: String = "<the end of fragment>"
const FRONT: String = "if (art_front > 0.5) {\n\t\tCOLOR.a *= 1.0 - art_page(SCREEN_UV * vec2(1920.0, 1080.0)).a;\n\t}"      # what stands before the people ends where the bare margin of the page begins
const LIGHT: Array = ['#include "wld_light.gdshaderinc"', '#include "res://kit/world/wld_light.gdshaderinc"\n<craft>\n#ifndef ART_FLAT\n#define ART_FLAT 0.0\n#endif']
const PLACES: Dictionary = {
	"wld_layer": ["PLACE", [LIGHT, ["TOPS(paint, light, uv, texel, l)", "art_tops(uv, texel, l, ART_FLAT)"], ["vec3 c = lit(", "ART_NOTHING(p, uv)\n\tvec4 k = art_take(p, l, uv, at, 1.0 / size, haze);\n\tvec3 c = art_lit("], [END, "COLOR = art_end(COLOR, p, l, k, uv, at, haze);"]]],
	"wld_mesh": ["PLACE", [LIGHT, ["TOPS(TEXTURE, light, uv, TEXTURE_PIXEL_SIZE, l)", "art_tops(uv, TEXTURE_PIXEL_SIZE, l, ART_FLAT)"], ["vec3 c = lit(", "ART_NOTHING(p, uv)\n\tvec4 k = art_take(p, l, uv, at, TEXTURE_PIXEL_SIZE, haze);\n\tvec3 c = art_lit("], [END, "COLOR = art_end(COLOR, p, l, k, uv, at, haze);"]]],
	"wld_edge": ["PLACE", [LIGHT, ["TOPS(TEXTURE, light, uv, TEXTURE_PIXEL_SIZE, l)", "art_tops(uv, TEXTURE_PIXEL_SIZE, l, ART_FLAT)"], ["vec3 c = lit(", "ART_NOTHING(p, uv)\n\tvec4 k = art_take(p, l, uv, at, TEXTURE_PIXEL_SIZE, 0.0);\n\tvec3 c = art_lit("], [END, """float art_deep = (0.5 - own.r) * 376.0;
	vec3 art_bank = art_earth(COLOR.rgb, at, max(art_deep, 0.0));                     // far under its line a bank of earth is the same earth as beside it, not another picture
	COLOR = art_end(COLOR, p, l, k, uv, at, 0.0);
	float art_under = art_deep + 34.0 * (art_a(at * vec2(0.9, 0.3)).a - 0.5);
	COLOR.rgb = mix(COLOR.rgb, art_bank, mix(smoothstep(50.0, 110.0, art_deep), smoothstep(43.0, 44.6, art_under), ART_FLAT) * (1.0 - art_kind(uv).x));"""]]],
	"wld_grass": ["PLACE", [LIGHT, ["vec3 c = lit(", "vec4 k = art_take(p, l, UV, at, TEXTURE_PIXEL_SIZE, 0.0);\n\tvec3 c = art_lit("], [END, "COLOR = art_end(COLOR, p, l, k, UV, at, 0.0);"]]],
	"wld_earth": ["PLACE", [LIGHT, ["lit(p, ", "art_lit(p, "], [END, "COLOR.rgb = art_earth(COLOR.rgb, at, by_depth > 0.5 ? UV.y * 448.0 : own.r * 1000.0);"]]],
	"wld_sky": ["SKY", [["varying vec2 px;", "<craft>\nvarying vec2 px;"], ["COLOR = vec4(c, 1.0);", """#ifdef ART_CLOUDS
	{                                                                    // a cloud that is cut has no crumbs: its outline comes from all round, not from one px
		vec2 sum = vec2(0.0);
		for (int k = 0; k < 6; k++) {
			vec2 o = vec2(cos(float(k) * 1.047), sin(float(k) * 1.047)) * ART_CLOUDS / size;
			vec2 q = vec2(uv.x + o.x, clamp(y + o.y, 0.002, 0.998));
			vec2 one = vec2(texture(bands, vec2(q.x, q.y / 3.0)).r, texture(bands, vec2(q.x, (1.0 + q.y) / 3.0)).r);
			if (two > 0.5 && turn > 0.001) {
				vec2 other = vec2(texture(evening, vec2(q.x, q.y / 3.0)).r, texture(evening, vec2(q.x, (1.0 + q.y) / 3.0)).r);
				float gone = one.y * (1.0 - smoothstep(0.0, 0.62, turn));
				float come = other.y * smoothstep(0.38, 1.0, turn);
				one = vec2(mix(one.x, other.x, come / max(come + gone, 0.001)), max(gone, come));
			}
			sum += one / 6.0;
		}
		light = sum.x;
		cover = sum.y;
	}
#endif
	vec3 art_c = art_sky(c, cover, light, tone, y, d, r, px, uv * size);
	vec3 art_g = vec3(art_gray(art_c)) * mix(vec3(1.0), c / max(art_gray(c), 0.05), 0.6) * mix(1.0, 0.86, smoothstep(0.3, 0.7, art_gray(art_c)));
	COLOR = vec4(mix(art_c, art_g, cover_up * 0.72), 1.0);"""]]],
	"wld_water": ["PLACE", [LIGHT, ["alpha *= shore;", "alpha *= 1.0;            // no wet rim that fades: see art_bank below"], ["COLOR = vec4(c, alpha);", """float art_open = mix(1.0, mix(0.22, 1.0, smoothstep(0.0, 40.0, down)), soft) * step(far, 0.5) + step(0.5, far);      // where open water goes on behind it there is no bank
	float art_bank = far > 0.5 ? 999.0 : ART_FAR(alpha / art_open, 0.50 + (art_a(world * vec2(1.0, 1.4)).a - 0.5) * 0.9);
	for (int i = 0; i < cut_count; i++) {                                 // at its sides it ends where the earth begins, drawn by the same hand, not with a ruler
		float art_in = (world.x - cuts[i].x) * cuts[i].y;
		art_bank = art_in > -75.0 ? min(art_bank, art_in - art_inset[i] - 11.0 * (art_a(vec2(world.y * 1.3, cuts[i].x)).a - 0.5)) : art_bank;
	}
	COLOR = vec4(art_water(c, seen, vec4(stroke, ring, path * sparkle, down), world, far, art_bank), mix(1.0, smoothstep(0.24, 0.80, art_open), soft) * smoothstep(-0.8, 0.8, art_bank) * art_shore(world.x, down / mix(0.5, 1.0, max(far, soft))));"""]]],
	"wld_shore": ["PLACE", [LIGHT, [END, "COLOR = art_mirror(COLOR, mirrors, at, own.g);"]]],
	"wld_streak": ["AIR", [["render_mode blend_add;", "render_mode blend_mix;\n<craft>"], [END, "COLOR = art_streak(COLOR.rgb * smoothstep(0.25, 0.60, glow), vec2(UV.x * 2.0 - 1.0, UV.y), y);"]]],
	"wld_glow": ["AIR", [["render_mode blend_add;", "render_mode blend_mix;\n<craft>"], [END, "COLOR = art_glow(COLOR.rgb, own, UV * 2.0 - 1.0, px);"]]],
	"wld_smoke": ["SMOKE", [LIGHT, [END, "COLOR = art_smoke(COLOR, own.b, UV * 2.0 - 1.0, at);"]]],
	"wld_air": ["AIR", [["render_mode blend_mix;", "render_mode blend_mix;\n<craft>"], [END, "COLOR = art_fall(COLOR, kind, q, own);"]]],
	"wld_signs": ["AIR", [["render_mode unshaded;", "render_mode unshaded;\n<craft>"], [END, "COLOR = art_sign(vec4(art_said(COLOR.rgb), COLOR.a), kind, vec2(u, v));"]]],
	"art_small": ["AIR", [["render_mode blend_mix;", "render_mode blend_mix;\n<craft>"], [END, """COLOR.rgb = mix(COLOR.rgb, art_line, 0.45 * (1.0 - smoothstep(0.10, 0.45, art_gray(COLOR.rgb))));
#ifdef ART_STICK
	COLOR = vec4(mix(ART_STICK(COLOR.rgb), art_light, 0.35), COLOR.a * mix(0.55, 1.0, smoothstep(0.35, 0.55, art_b(at * 0.92).a)));
#else
	COLOR.rgb *= 0.94 + 0.12 * art_a(at * 1.4).r * art_grain;
#endif"""]]],
	"pnt_skin": ["SKIN", [["varying vec3 at;", "<craft>\nvarying vec3 at;"], ["if (small > 0.0) {", "c = art_skin(c, p.rgb, textureLod(paint, UV, 3.0).rgb, l, h, n, at, COLOR);\n\tif (small > 0.0) {"]]],
	"pnt_line": ["LINE", [["uniform sampler2D paint", "<craft>\nuniform sampler2D paint"], ["VERTEX += n * thick", "VERTEX += n * art_swell(VERTEX) * thick"], ["ALBEDO = c;", "ALBEDO = art_line_of(c, texture(paint, UV).rgb);"]]],
	"pnt_show": ["SHOW", [["float spot(vec2 p) {", "<craft>\n#ifndef ART_INNER\n#define ART_INNER 0.5\n#endif\n#ifndef ART_REACH\n#define ART_REACH 1.0\n#endif\n#ifndef ART_SIDE\n#define ART_SIDE 1.0\n#endif\n#ifndef ART_LEAN\n#define ART_LEAN 0.0\n#endif\nfloat spot(vec2 p) {"], ["COLOR = c * COLOR.a;", """float art_way = sign(dFdx(UV.x)) * art_scale;
	vec2 art_sun_way = vec2(art_way * art_from, -art_scale);
	// how near he is: two rings of eight, a narrow one and a wide one; between them a craft can lay two bands round him. Each of them ends softly within a pixel
	float art_near = 0.0;
	float art_most = 0.0;
	float art_least = 1.0;
	float art_ring = 0.0;
	for (int k = 0; k < 16; k++) {
		bool wide = (k & 1) == 0;
		vec2 w = vec2(ART_X[k], ART_X[(k + 12) & 15]) * art_halo * ART_REACH * (wide ? 1.0 : ART_INNER) * art_scale + art_sun_way * 0.7071 * (wide ? 0.0 : ART_LEAN);
		float there = texture(TEXTURE, UV + w * TEXTURE_PIXEL_SIZE).a;
		art_most = max(art_most, wide ? there : 0.0);
		art_near = max(art_near, wide ? 0.0 : there);
		art_least = min(art_least, wide ? there : 1.0);
		art_ring += there * 0.125;                  // half of them are near when one stands at his edge
	}
	art_near = smoothstep(0.25, 0.75, art_near);              // soft over one pixel, not over three: a border that melts away is no border
	art_most = max(smoothstep(0.25, 0.75, art_most), art_near);
#ifdef ART_AURA
	art_most = art_ring;
#endif
	float art_drop = texture(TEXTURE, UV + vec2(-art_way, -art_scale) * art_fall_of * TEXTURE_PIXEL_SIZE).a;
	float art_lit_side = texture(TEXTURE, UV + art_sun_way * art_halo * ART_SIDE * TEXTURE_PIXEL_SIZE).a;
	vec4 art_edge_of = vec4(0.0);                    // his own edge is laid on once more, softly: a thin line at it is no row of dots
	for (int k = 0; k < 4; k++) {
		art_edge_of += texture(TEXTURE, UV + vec2((k & 1) == 0 ? -0.65 : 0.65, (k & 2) == 0 ? -0.65 : 0.65) * max(art_scale, 1.0) * TEXTURE_PIXEL_SIZE) * 0.25;
	}
	if (ash > 0.0) {
		// he goes: what lies round him goes with him, and through the holes in him one sees the land, not his border
		float art_there = step(0.02, texture(TEXTURE, UV).a);
		art_most *= (1.0 - art_there) * (1.0 - smoothstep(0.0, 0.6, ash));
		art_near *= (1.0 - art_there) * (1.0 - smoothstep(0.0, 0.6, ash));
		art_drop *= (1.0 - art_there) * (1.0 - smoothstep(0.0, 0.6, ash));
	} else {
		art_edge_of.rgb *= tone.rgb;
		c = mix(c, art_edge_of, 0.8 * smoothstep(0.02, 0.15, art_edge_of.a) * (1.0 - smoothstep(0.85, 0.98, art_edge_of.a)));
	}
	COLOR = art_show(c, art_near, art_most, art_least, art_drop, art_lit_side, vec2(UV.x / TEXTURE_PIXEL_SIZE.x * sign(art_way), UV.y / TEXTURE_PIXEL_SIZE.y) / art_scale, length((UV - face.xy) * vec2(TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x, 1.0)) / face.z) * art_whole;"""]]],
	"pnt_smear": ["BLOW", [["uniform vec4 edge", "<craft>\nuniform vec4 edge"], [END, "COLOR = art_blow(COLOR, UV, FRAGCOORD.xy, old, weight, dark, blade.rgb);"]]],
	"pnt_frog_stroke": ["BLOW", [["uniform vec4 edge", "<craft>\nuniform vec4 edge"], [END, "COLOR = art_blow(COLOR, UV, FRAGCOORD.xy, old, weight, dark, blade.rgb);"]]],
}

static var told: Array[String] = []
static var _made: Dictionary = {}


static func kind_of(shader: Shader) -> String:
	if shader == null:
		return ""
	var word := shader.resource_path.get_file().get_basename()
	return word if PLACES.has(word) else ""


## Birds, butterflies, ropes and strings of kites are drawn by their node, without a material.
static func bare(n: Node) -> bool:
	return n is CanvasItem and ClassDB.class_get_property(n, "material") == null and (n is WldLife or n.get_parent() is WldStrings and n == n.get_parent()._rope or n.get_parent() is WldSmall and n == n.get_parent()._lines)


## How far in from each of its cuts a pool ends, in px: under a deck the bank stands a hand before the cut, at an open bank the place let the water lap over the painted face (WldPlace.LAPS), and a flat craft shows no face through it.
static func insets(ground: WldGround, cuts: PackedVector2Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(8)
	for i in mini(cuts.size(), 8):
		var c := cuts[i]
		var decked := is_equal_approx(WldMaker.bank_end(ground, c.x - c.y * WldMaker.UNDER_DECK, c.y), c.x)
		out[i] = -10.0 if decked else (27.0 if c.y > 0.0 else 30.0)
	return out


static func made(craft: String, usual: Shader) -> Shader:
	var kind := kind_of(usual)
	var key := craft + "|" + usual.resource_path
	if _made.has(key):
		return _made[key]
	var code := code_of(craft, kind, usual.code)
	var out: Shader = null
	if code != "":
		out = Shader.new()
		out.code = code
	_made[key] = out
	return out


## The text of the new shader; "" and a sentence when the usual one is not as it was.
static func code_of(craft: String, kind: String, code: String) -> String:
	var how: Array = PLACES[kind]
	var steps: Array = how[1]
	var things: bool = kind.begins_with("wld_") and not kind in ["wld_sky", "wld_signs"]
	if things:
		steps = steps + [[END, FRONT]]
	var top := ("#define ART_PAGE\n" if things else "") + "#define ART_%s\n#define ART_%s\n#include \"%s\"\n#include \"%s\"" % [how[0], kind.to_upper(), BASE, craft]
	for one: Array in steps:
		var there: String = one[0]
		var now: String = String(one[1]).replace("<craft>", top)
		if there == END:
			var last := code.rstrip(" \n\t").rfind("}")
			if last < 0 or not "void fragment()" in code:
				return _no(kind, there)
			code = code.substr(0, last) + "\t" + now + "\n}\n"
		else:
			var many := code.count(there)
			if many == 0 or many > 1 and there != "lit(p, " and not there.begins_with("TOPS("):
				return _no(kind, there)
			code = code.replace(there, now)
	return code


static func _no(kind: String, there: String) -> String:
	var line := "%s.gdshader has changed: \"%s\" is not in it once. This thing keeps its usual look until ArtBrush.PLACES knows the new words" % [kind, there]
	if not line in told:
		told.append(line)
		push_warning("ArtBrush: " + line)
	return ""


static func forget() -> void:
	_made.clear()
	told.clear()
