shader_type canvas_item;
render_mode blend_mix;
// The usual look of what a place draws without a material (birds, butterflies, ropes): nothing is changed. ArtLook gives it to them while an art is on, and ArtBrush lets the craft in.
varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	COLOR = COLOR;
}
