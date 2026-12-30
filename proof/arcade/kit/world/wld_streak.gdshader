shader_type canvas_item;
render_mode blend_add;
// The light of a lamp, a window or a lampion on the water under it: a warm streak that the ripples break. It goes out with its light.
// COLOR: r by chance, g how strong, b half as wide in px / 100, a which light it is (wld_lights.gd).
uniform sampler2D lights : filter_nearest;
uniform float clock = 0.0;
uniform float glow = 0.0;                   // how much the hour asks for lamps
uniform float wind = 0.5;
varying vec4 own;
varying float y;

void vertex() {
	own = COLOR;
	y = VERTEX.y;
}

void fragment() {
	float half_ = own.b * 100.0;
	float down = UV.y;
	float burns = texelFetch(lights, ivec2(int(own.a * 255.0 + 0.5), 0), 0).r * 1.5;
	float size = mix(1.5, 0.75, down);                                       // near the lamp the waves are far off, so they are small there
	float wave = 0.5 + 0.5 * sin(y * 0.34 * size + 1.4 * sin(y * 0.09 + clock * 1.1 + own.r * 9.0) - clock * 2.4);
	float aside = (5.0 + 9.0 * down) * sin(y * 0.21 * size + clock * 1.7 + own.r * 20.0) * (0.6 + 0.6 * wind) + 4.0 * sin(y * 0.47 - clock * 3.1);
	float x = (UV.x * 2.0 - 1.0) * half_ * 2.0 - aside;
	float s = exp(-pow(x / (half_ * (0.34 + 0.60 * wave)), 2.0)) * mix(0.16, 1.0, wave * wave);
	s *= smoothstep(0.0, 0.03, down) * (1.0 - smoothstep(0.45, 1.0, down)) * (1.0 - smoothstep(0.82, 1.0, abs(UV.x * 2.0 - 1.0)));
	vec3 warm = mix(vec3(1.0, 0.50, 0.14), vec3(1.0, 0.74, 0.38), smoothstep(0.45, 1.0, s));
	COLOR = vec4(warm * s * own.g * glow * burns, 1.0);
}
