shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The drawing before this one, for a moment: coat, sleeves and legs laid in with a dry brush and pulled back into long strokes along the way he flew, so they hang on him.

uniform sampler2D paint : source_color, filter_linear_mipmap;
uniform sampler2D hairs : hint_default_white, filter_linear, repeat_enable;       // strokes.png: green is how much paint is on the brush
uniform vec3 light = vec3(1.0, 0.92, 0.80);
uniform vec3 coat : source_color = vec3(0.70, 0.22, 0.16);
uniform vec2 way = vec2(1.0, 0.0);                      // where it flew, in the picture
uniform float pull = 0.12;                              // body heights the strokes are pulled back
uniform float old : hint_range(0.0, 1.0) = 0.0;       // 1: gone

varying vec3 at;

float hair(float across) {
	return textureLod(hairs, vec2(0.37, fract(across * 2.4)), 0.0).g;
}

void vertex() {
	vec2 u = normalize(way);
	float across = dot(VERTEX.xy, vec2(-u.y, u.x));
	float back = pull * (0.45 + 0.75 * hair(across)) * (0.7 + 0.6 * old);
	VERTEX.xy -= u * back;
	at = VERTEX;
	vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX += normalize(VERTEX - eye) * 0.9;           // it lies under everything of today
}

void fragment() {
	vec2 u = normalize(way);
	float brush = texture(hairs, vec2(dot(at.xy, u) * 0.32 + 0.4, fract(dot(at.xy, vec2(-u.y, u.x)) * 2.4))).g;
	float full = mix(0.62, 0.28, clamp(old * 2.0 - 1.0, 0.0, 1.0));       // half there, then a quarter
	if (brush < 0.34 + (1.0 - full) * 0.30) {
		discard;
	}
	vec3 c = mix(texture(paint, UV).rgb, coat, 0.45);
	ALBEDO = mix(c * light, light, 0.12);
	ALPHA = full;
}
