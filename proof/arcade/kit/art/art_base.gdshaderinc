// What all crafts share: the words of the text of an art as uniforms (the same words, "art_" before them: ArtBook), the two pictures of grain, and small helpers.
// A craft is one .gdshaderinc with the functions named below, each under its #ifdef. ArtBrush puts this file and the craft before the usual shader of a thing.
//   ART_PLACE   vec4 art_take(inout vec4 p, inout float l, vec2 uv, vec2 at, vec2 px, float far)    before the light: p the paint and its cover, l how much sun; returns 4 numbers for art_end; k.x: 1 the thing itself, 0 its drop shadow
//               vec3 art_lit(vec3 raw, float l, float haze)          vec4 art_end(vec4 c, vec4 p, float l, vec4 k, vec2 uv, vec2 at, float far)
//               vec3 art_earth(vec3 c, vec2 at, float deep)            vec3 art_water(vec3 c, vec3 seen, vec4 w, vec2 at, float far, float bank)     w: stroke of light, ring, way of the sun, px under the line; bank: px from the bank of a pool
//               #define ART_FLAT 1.0 before art_take: its tones are plates, and rain and snow lie on a whole plate
//               vec4 art_mirror(vec4 c, float house, vec2 at, float down)       the water behind a deck: house 1 a house upside down in it, 0 its ripples
//   ART_PAGE    vec4 art_page(vec2 px)                                     the bare margin of the page and how much of it lies at this px of the picture; it knows art_key_now
//   ART_SKY     vec3 art_sky(vec3 c, float cover, float light, float tone, float y, float d, float r, vec2 px, vec2 at)       cover: clouds; y: 0 above, 1 the horizon; d: how far from the sun, r: the same in px; it knows the colours of the hour: sky middle low glow cloud cloud_shade
//   ART_AIR     vec4 art_glow(vec3 add, vec4 own, vec2 q, vec2 px)     vec4 art_fall(vec4 c, int kind, vec2 q, vec4 own)     vec4 art_sign(vec4 c, float kind, vec2 q)     vec4 art_streak(vec3 add, vec2 q, float y)
//   ART_SMOKE   vec4 art_smoke(vec4 c, float kind, vec2 q, vec2 at)          it knows haze_colour, key and shade of the hour
//   ART_SKIN    vec3 art_skin(vec3 c, vec3 raw, vec3 calm, float l, float h, vec3 n, vec3 at, vec4 own)          it knows key_colour, shade_colour, rim_colour
//   ART_LINE    float art_swell(vec3 at)     vec3 art_line_of(vec3 c, vec3 raw)
//   ART_SHOW    vec4 art_show(vec4 c, float near, float most, float least, float drop, float side, vec2 at, float to_face)     c is multiplied by its cover; it knows key_colour, rim_colour
//               near: he is within the narrow ring, most: within the wide one (art_halo px). A craft may say  #define ART_INNER 0.5 (the narrow ring, part of the wide one)  ART_REACH 1.0 (times both, may follow the hour)  ART_LEAN 0.0 (px the narrow ring is thicker on the side of the shade)  ART_SIDE 1.0 (how wide the light on his lit side is, times art_halo)  ART_AURA (most falls softly from 1 at him to 0 at the wide ring)
//   ART_BLOW    vec4 art_blow(vec4 c, vec2 uv, vec2 px, float old, float weight, float dark, vec3 blade)
//   ART_BIT     vec4 art_bit(int kind, vec2 q, float age, float seed, vec2 at)          0 a spark, 1 dust, 2 the star of a hit
//   ART_SHEET   vec3 art_sheet(vec3 c, vec2 px, vec2 at)

uniform vec3 art_paper = vec3(0.96, 0.92, 0.83);
uniform vec3 art_line = vec3(0.14, 0.15, 0.23);
uniform vec3 art_light = vec3(1.0, 0.98, 0.94);
uniform vec3 art_dark = vec3(0.11, 0.11, 0.18);
uniform vec3 art_blow_colour = vec3(0.17);
uniform vec3 art_heart = vec3(0.94, 0.54, 0.17);
uniform vec3 art_dust = vec3(0.85, 0.79, 0.65);
uniform vec3 art_lamp = vec3(1.0, 0.72, 0.36);
uniform vec3 art_hero = vec3(1.0, 0.7, 0.35);
uniform vec3 art_foe_rim = vec3(1.0, 0.41, 0.29);
uniform float art_line_wide = 3.0;
uniform float art_line_swell = 0.6;
uniform float art_line_figures = 1.0;
uniform float art_wander = 2.0;
uniform float art_gap = 3.0;
uniform float art_off = 0.0;
uniform float art_tones = 3.0;
uniform float art_wash = 0.8;
uniform float art_colour = 1.0;
uniform float art_grain = 0.5;
uniform float art_grain_size = 1.0;
uniform float art_hatch = 0.5;
uniform float art_edge = 0.5;
uniform float art_shadow = 8.0;
uniform float art_haze = 1.0;
uniform float art_mist = 0.5;
uniform float art_shine = 1.0;
uniform float art_rim = 0.5;
uniform float art_own = 0.5;
uniform float art_frame = 0.0;
uniform float art_from = -1.0;                // the side the light comes from
uniform vec3 art_rim_now = vec3(1.0);         // the colours of the hour that a usual shader doesn't know: rim, glow, sky, low
uniform vec3 art_glow_now = vec3(1.0);
uniform vec3 art_sky_now = vec3(0.4);
uniform vec3 art_low_now = vec3(0.8);
uniform vec3 art_key_now = vec3(1.0);
uniform float art_built = 0.7;                // how clearly planks, stones and windows are drawn on what is built
uniform float art_front = 0.0;                // 1: it stands before the people
uniform float art_beat = 0.0;                 // goes up by one for each new drawing of the line of people and blows; the land does not boil, its line only breathes (art_breath)
uniform sampler2D art_grain_a : filter_linear_mipmap, repeat_enable;     // tooth, fibre, wood, cloud
uniform sampler2D art_grain_b : filter_linear_mipmap, repeat_enable;     // hatch, hairs, bloom, chalk

const float ART_GRAIN_PX = 512.0;

vec4 art_a(vec2 at) {                         // at: px on the thing or on the paper
	return texture(art_grain_a, at / (ART_GRAIN_PX * art_grain_size));
}

vec4 art_b(vec2 at) {
	return texture(art_grain_b, at / (ART_GRAIN_PX * art_grain_size));
}

float art_slow(vec2 at) {                     // slow clouds of paint, 0 to 1, of any size
	return texture(art_grain_a, at / 1900.0).a;
}

float art_gray(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 art_strong(vec3 c, float much) {
	return max(mix(vec3(art_gray(c)), c, much), vec3(0.0));
}

float art_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// so many flat steps between 0 and 1, with a narrow soft edge between two; push moves the edges
float art_steps(float x, float n, float soft) {
	float y = clamp(x, 0.0, 0.9999) * n;
	float f = fract(y);
	return (floor(y) + smoothstep(1.0 - soft, 1.0, f)) / max(n - 1.0, 1.0);
}

// px from the line where a soft picture is `at`: more than 0 inside. It uses the slope on the screen, so a line is as thick on a far hill as on a near leaf.
#define ART_FAR(x, at) ((x - at) / max(length(vec2(dFdx(x), dFdy(x))), 0.004))

// the lines of the land live too, but nothing jumps: here and there they swell by a tenth
float art_breath(float slow) {
	return 1.0 + 0.10 * sin(art_beat * 1.1 + slow * 40.0);
}

// a painted number or warning takes the chalk or the pigment of the art: what is gray gets its light, what is gold its warm colour, and both stay as bright as they were or brighter
vec3 art_said(vec3 c) {
	float top = max(c.r, max(c.g, c.b));
	float gray = 1.0 - smoothstep(0.10, 0.30, top - min(c.r, min(c.g, c.b)));
	c = mix(c, art_light * max(top, 0.88), gray * smoothstep(0.30, 0.48, top) * 0.85);
	return mix(c, art_heart * mix(0.62, 1.12, smoothstep(0.35, 0.95, top)) + art_light * 0.10, smoothstep(0.34, 0.55, c.r - c.b) * smoothstep(0.42, 0.58, top) * step(c.r * 0.45, c.g) * 0.8);
}

// a sign on pale paper: only the filling takes the wash (much: how far towards `to`); its rim is the full line of the art, or a pale number is lost on a pale sky
vec4 art_rimmed(vec4 c, float kind, vec3 to, float much) {
	float body = smoothstep(0.42, 0.62, max(c.r, max(c.g, c.b)));
	float rim = (1.0 - body) * step(kind, 1.5);
	return vec4(mix(mix(c.rgb, to, much * body), art_line, rim * 0.92), c.a);
}

// px from the edge of the picture
float art_from_edge(vec2 on) {
	vec2 in_ = min(on, vec2(1920.0, 1080.0) - on);
	return min(in_.x, in_.y);
}

// the cross of a window, which the light behind it would swallow: 1 on its bars. q: -1 to 1 over the shine; only square ones have it
float art_bars(vec4 own, vec2 q) {
	float is = step(0.42, own.b) * step(own.b, 0.56);
	vec2 aa = fwidth(q) + 0.001;
	return is * max(1.0 - smoothstep(0.055, 0.055 + aa.x, abs(q.x)), 1.0 - smoothstep(0.075, 0.075 + aa.y, abs(q.y)));
}

// a lamp is a thing: round its small flame the shine lets a little of the lantern itself through, but never so much that hub and ring are two shapes. q: -1 to 1 over the shine
float art_lantern(vec2 q) {
	float far = length(q) / max(fwidth(q.x), 0.0001);       // px
	return 0.80 + 0.20 * max(1.0 - smoothstep(3.0, 7.0, far), smoothstep(8.0, 30.0, far));
}

#ifdef ART_BLOW
// How much of a stroke is there: it is laid on at its old end, whole at the young one, and tears open from the old end while it dries. grain 0 to 1: what goes first.
float art_life(vec2 uv, float old, float grain) {
	float x = clamp(uv.x, 0.0, 1.0);
	return smoothstep(old * 1.15 - 0.15, old * 1.15 + 0.10, x + (grain - 0.5) * 0.35 * step(0.001, old)) * smoothstep(0.0, 0.10, x + 0.01) * (1.0 - smoothstep(0.95, 1.0, x));
}
#endif

#ifdef ART_PLACE
uniform sampler2D art_soft : hint_default_transparent, filter_linear_mipmap, repeat_enable;      // the paint a quarter as large, multiplied by its cover
uniform sampler2D art_soft_light : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D art_kinds : hint_default_black, filter_nearest, repeat_enable;                 // red: built by hands, green: thin and tangled (ArtSoft)
uniform float art_has_soft = 0.0;
uniform float art_inset[8];                   // px from each cut of a pool to where its bank is drawn (ArtBrush.insets)

vec2 art_in(vec2 uv, float how) {                        // above and below a picture there is nothing, and its last row does not run on
	float m = exp2(how) * 0.6 / float(textureSize(art_soft, 0).y);
	return vec2(uv.x, clamp(uv.y, m, 1.0 - m));
}

float art_cover(vec2 uv, float how) {                    // how much of the thing is here, softly
	return textureLod(art_soft, art_in(uv, how), how).a * step(-0.001, uv.y) * step(uv.y, 1.001);
}

float art_sun(vec2 uv, float how) {                      // how much light lies here, softly
	return textureLod(art_soft_light, art_in(uv, how), how).r;
}

// Most of a layer is air. Where nothing is far and wide, neither a line nor a shadow falls: the brush needs not come there.
#define ART_NOTHING(p, uv) if (p.a < 0.004 && art_has_soft > 0.5 && textureLod(art_soft, art_in(uv, 3.0), 3.0).a < 0.002) { discard; }

vec3 art_calm(vec2 uv, float how, vec3 usual) {          // the colour round here without its brush strokes; how: 0 a little, 3 much
	vec4 s = textureLod(art_soft, art_in(uv, how), how);
	return s.a > 0.03 ? s.rgb / s.a : usual;
}

vec2 art_kind(vec2 uv) {                                 // x: 1 it is built, y: 1 reeds, herbs, a tangle
	return textureLod(art_kinds, uv, 0.0).rg * art_has_soft;
}

float art_seam(vec3 raw, vec2 uv) {                      // the dark joints between planks and stones, frames and straw: where the paint is darker than all round it
	vec4 s = textureLod(art_soft, art_in(uv, 1.5), 1.5);
	return smoothstep(0.018, 0.075, art_gray(s.rgb) / max(s.a, 0.05) - art_gray(raw)) * smoothstep(0.55, 0.85, s.a) * art_has_soft * art_built;
}

float art_tops(vec2 uv, vec2 texel, float l, float flat_) {           // what looks up is wet or white: by the tones of the art, not by every stroke of the usual picture
	return flat_ > 0.5 ? 0.55 * l : clamp((art_sun(uv, 0.7) - art_sun(uv - vec2(0.0, 7.0 * texel.y), 0.7)) * 2.4 + 1.0 - art_cover(uv - vec2(0.0, 11.0 * texel.y), 0.4), 0.0, 1.0);
}

float art_shore(float x, float down) {                   // the far shore is no ruler's line: px under it at which the water begins
	float hand = 9.0 * art_a(vec2(x * 0.8, 40.0)).a + 5.0 * art_a(vec2(x * 2.6, 140.0)).a;
	return smoothstep(-1.0, 1.2, down - hand);
}
#endif

#ifdef ART_SMOKE
// a cut or painted puff: one shape with an uneven edge that gets smaller while it goes. Neighbours have the same colour and nearly full cover, so they join; discs that show through each other would not
float art_puff(float a, vec2 at, vec2 q) {
	return smoothstep(0.060, 0.085, a + (art_a(at * 1.6).a - 0.5) * 0.10 + (art_a(at * 5.0).a - 0.5) * 0.04) * (1.0 - smoothstep(0.90, 0.99, length(q)));
}
#endif

#ifdef ART_SHOW
// 1: the air behind the people is bright (day, a low sun). There a dark band has to be the outer one, before dark air a light one: the outer band is what one sees him by
float art_bright() {
	return smoothstep(0.50, 0.70, art_gray(art_low_now));
}

varying float art_whole;                      // COLOR.a of the thing without its picture (in fragment() COLOR is already multiplied by the texture, and would cut off all that lies round him)

void vertex() {
	art_whole = COLOR.a;
}

uniform float art_foe = 0.0;                  // 1: he is a foe
uniform float art_scale = 1.0;                // px of his own picture for one px of the game
uniform float art_halo = 3.0;                 // px round him in which art_show knows whether he is near
uniform float art_fall_of = 0.0;              // px his shadow falls to the right and down
const float ART_X[16] = float[](1.0, 0.9239, 0.7071, 0.3827, 0.0, -0.3827, -0.7071, -0.9239, -1.0, -0.9239, -0.7071, -0.3827, 0.0, 0.3827, 0.7071, 0.9239);      // a circle in sixteen parts
#endif
