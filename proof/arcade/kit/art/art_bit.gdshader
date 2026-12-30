shader_type canvas_item;
render_mode unshaded;
// Sparks, dust and the star of a hit, drawn by the craft. UV: -1 to 1. COLOR: r kind / 4, g age 0 to 1, b by chance.
#define ART_BIT
#include "res://kit/art/art_base.gdshaderinc"
#include "res://kit/art/crafts/ink.gdshaderinc"

varying vec4 own;
varying vec2 at;

void vertex() {
	own = COLOR;
	at = VERTEX;
}

void fragment() {
	COLOR = art_bit(int(own.r * 4.0 + 0.5), UV, own.g, own.b, at);
}
