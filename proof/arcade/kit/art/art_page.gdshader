shader_type canvas_item;
render_mode unshaded;
// The bare margin of the page, drawn by the craft on the land and under the people (ArtSheets). It stands still on the glass.
#define ART_PAGE
#include "res://kit/art/art_base.gdshaderinc"
#include "res://kit/art/crafts/ink.gdshaderinc"

void fragment() {
	COLOR = art_page(SCREEN_UV * vec2(1920.0, 1080.0));
}
