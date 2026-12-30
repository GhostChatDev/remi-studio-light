shader_type canvas_item;
// The light of a room on a painted hero. A corner with UV.x above 1.5 belongs to the rim: the same piece in one flat colour, behind him.
uniform vec4 tint : source_color = vec4(1.0);              // the colour of the light in the room
uniform vec4 air : source_color = vec4(0.1, 0.12, 0.25, 0.0);      // what his dark parts take on from it; a: how much
varying vec4 tone;
varying float rim;

void vertex() {
	tone = COLOR;
	rim = step(1.5, UV.x);
	UV.x -= 2.0 * rim;
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	vec3 lit = paint.rgb * tone.rgb * tint.rgb;
	float dark = 1.0 - clamp(dot(lit, vec3(0.3, 0.55, 0.15)) * 1.4, 0.0, 1.0);
	lit = mix(lit, max(air.rgb, lit), air.a * dark);
	COLOR = vec4(mix(lit, tone.rgb, rim), paint.a * tone.a);
}
