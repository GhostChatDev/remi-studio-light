// After "stylized_liquid" by GDQuest, https://github.com/gdquest-demos/godot-shaders, MIT License, Copyright (c) 2020-present GDQuest: see LICENSE.txt beside this file.
// Changed by the studio: the surface is a plane that tips (`tilt`), so it works in any glass and at any turn; small waves and rising bubbles.

shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// For the inside of a bottle: a closed mesh of which only the part below the surface is drawn. shf_liquid.gd moves `tilt` and makes a bottle.

uniform vec4 color : source_color = vec4(0.85, 0.08, 0.22, 1.0);
uniform vec4 surface : source_color = vec4(1.0, 0.45, 0.45, 1.0);
/** Height of the surface over the middle of the mesh, metres. */
uniform float level = 0.0;
/** Metres the surface rises for each metre to +x and to +z of the world. */
uniform vec2 tilt = vec2(0.0);
uniform float glow : hint_range(0.0, 3.0) = 0.5;
uniform float foam_line = 0.012;
uniform float bubbles : hint_range(0.0, 1.0) = 0.6;

varying vec3 from_middle;

void vertex() {
	from_middle = mat3(MODEL_MATRIX) * VERTEX;
}

void fragment() {
	float ripple = sin(from_middle.x * 34.0 + TIME * 5.0) * sin(from_middle.z * 29.0 + TIME * 4.0) * min(length(tilt), 0.25) * 0.03;
	float under = level + dot(from_middle.xz, tilt) + ripple - from_middle.y;
	if (under < 0.0) {
		discard;
	}
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 3.0);
	if (FRONT_FACING) {
		vec2 cell = vec2(atan(from_middle.x, from_middle.z) * 7.0, from_middle.y * 40.0 - TIME * 1.4);
		vec2 id = floor(cell);
		float own = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
		float bubble = (1.0 - smoothstep(0.1, 0.2 + own * 0.15, length(fract(cell) - 0.5))) * step(0.82, own) * bubbles;
		float line = 1.0 - smoothstep(foam_line * 0.7, foam_line, under);
		float depth = clamp(under * 5.0, 0.0, 1.0);
		ALBEDO = mix(mix(surface.rgb, color.rgb, 0.35 + 0.65 * depth), surface.rgb, max(line, bubble * 0.7));
		EMISSION = ALBEDO * (glow * (0.35 + rim * 1.4 + line * 0.6 + bubble * 0.6));
	} else {
		ALBEDO = surface.rgb;                 // the far wall, seen through the surface, passes for the surface
		NORMAL = normalize((VIEW_MATRIX * vec4(-tilt.x, 1.0, -tilt.y, 0.0)).xyz);
		EMISSION = surface.rgb * glow * 0.7;
	}
	ROUGHNESS = 0.25;
}
