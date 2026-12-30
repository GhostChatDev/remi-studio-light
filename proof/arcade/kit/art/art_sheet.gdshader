shader_type canvas_item;
render_mode unshaded;
// The whole picture once more: what a craft does with all of it at the end. One pass. The craft is put in by ArtLook.
#define ART_SHEET
#include "res://kit/art/art_base.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 corner = vec2(0.0);
uniform vec3 hour_key = vec3(1.0);
uniform vec3 hour_shade = vec3(0.6);
uniform vec3 hour_haze = vec3(0.8);
uniform vec3 hour_sky = vec3(0.5);
uniform vec3 hour_low = vec3(0.8);
uniform vec3 hour_glow = vec3(1.0);
uniform float hour_moon = 0.0;
#include "res://kit/art/crafts/ink.gdshaderinc"

varying vec2 px;

void vertex() {
	px = VERTEX;
}

void fragment() {
	COLOR = vec4(art_sheet(texture(screen, SCREEN_UV).rgb, px, px + corner), 1.0);
}
