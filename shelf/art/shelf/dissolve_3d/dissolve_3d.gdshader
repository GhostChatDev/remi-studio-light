// After "dissolve" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: the noise lies on the body and not on its picture (bodies with a palette have no useful UV), it can also go from the feet up, holes throw light through their shadow, and it stays opaque.

shader_type spatial;
render_mode cull_disabled;
// A body burns away: `amount` from 0 (whole) to 1 (gone). Give it the picture of the body.

uniform sampler2D picture : source_color, filter_linear_mipmap, hint_default_white;
uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
/** Metres after which the noise comes again. */
uniform float grain = 1.6;
/** 0: everywhere at once, 1: from the feet to the head. */
uniform float upward : hint_range(0.0, 1.0) = 0.45;
/** Metres. */
uniform float height = 2.2;
uniform float edge : hint_range(0.0, 0.5) = 0.07;
uniform vec4 edge_color : source_color = vec4(1.0, 0.42, 0.08, 1.0);
uniform float edge_light : hint_range(0.0, 8.0) = 3.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.8;

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float n = texture(noise, (place.xy + place.z * vec2(0.71, 0.53)) / grain).r;
	float level = mix(n, clamp(place.y / height, 0.0, 1.0) * 0.8 + n * 0.2, upward);
	float cut = amount * (1.0 + edge) - 0.0001;
	if (level < cut) {
		discard;
	}
	float ember = (1.0 - smoothstep(cut, cut + edge, level)) * smoothstep(0.0, 0.05, amount);
	ALBEDO = mix(texture(picture, UV).rgb * color.rgb, vec3(0.02), smoothstep(0.0, 0.4, ember));
	EMISSION = edge_color.rgb * mix(1.0, 1.6, ember) * edge_light * ember * ember;
	ROUGHNESS = roughness;
}
