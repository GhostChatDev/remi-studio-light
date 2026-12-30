// The light of the hour on painted pictures. paint: the colours of a thing on a gray day; l: how much of it the sun reaches, 0 to 1.
// The same sums stand in tools/pictures/wld_brush.py, lit().

uniform vec3 key = vec3(1.0);
uniform vec3 shade = vec3(0.6);
uniform vec3 haze_colour = vec3(0.8);
uniform float clock = 0.0;                  // seconds, in steps of the game
uniform float wind = 0.5;                   // 0 to 1
uniform vec4 lamps[8];                      // x, y in the world, reach px, power
uniform int lamp_count = 0;
uniform float wet = 0.0;                    // 0 to 1: rain has darkened everything, what looks up shines with the sky
uniform float snow = 0.0;                   // 0 to 1: how much of it lies on what looks up
uniform vec3 silver = vec3(0.0);             // moonlight that lies on the way and on every upper rim, where the place asks for it (mist: moonlit)
uniform vec3 lamp_colour = vec3(1.0, 0.72, 0.36);

vec3 lit(vec3 paint, float l, float haze) {
	vec3 bright = paint * key;
	vec3 c = mix(paint * shade, bright, smoothstep(0.12, 0.88, l));
	c += key * 0.16 * smoothstep(0.80, 1.0, l) * paint;
	return mix(c, haze_colour, haze);
}

vec3 by_lamp(vec3 paint, float l, vec2 at) {
	vec3 sum = vec3(0.0);
	for (int i = 0; i < lamp_count; i++) {
		vec2 d = at - lamps[i].xy;
		float near = 1.0 - clamp(dot(d, d) / (lamps[i].z * lamps[i].z), 0.0, 1.0);
		sum += paint * lamp_colour * lamps[i].w * near * near * (0.30 + 0.62 * l);
	}
	return sum / (1.0 + 0.62 * max(sum.r, max(sum.g, sum.b)));                // many lamps together make it warm, never white
}

// The wind comes in long waves that wander to the right: -1 to 1.
float gust(float x) {
	return (sin(x * 0.0021 - clock * 1.3) + 0.6 * sin(x * 0.0047 - clock * 2.1 + 1.7) + 0.35 * sin(x * 0.0113 - clock * 3.4 + 0.6)) * 0.52;
}

// What the weather does to a lit colour. top: how much this px looks up, 0 to 1 (tops()).
vec3 weathered(vec3 c, float l, float top) {
	float gray = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, mix(vec3(gray), c, 0.86) * 0.80, wet);
	c += haze_colour * wet * top * 0.34;
	vec3 white = mix(shade * vec3(1.02, 1.06, 1.12), mix(key, vec3(dot(key, vec3(0.3, 0.59, 0.11))), 0.5) * vec3(0.95, 0.98, 1.03), smoothstep(0.15, 0.75, l));
	c = mix(c, mix(vec3(gray), c, 0.62), snow * 0.8);                      // in snow the rest loses its colour
	return mix(c, white, snow * clamp(top * 1.15 + 0.66 * smoothstep(0.36, 0.72, l), 0.0, 0.97));
}

// Does this px look up? It does when it is lighter than what is 5 px over it, or when nothing is over it. (A macro: the picture itself can't be handed to a function in the Compatibility renderer.)
#define TOPS(paint, light, uv, texel, l) clamp((l - texture(light, uv - vec2(0.0, 5.0 * texel.y)).r) * 2.6 + 1.0 - texture(paint, uv - vec2(0.0, 11.0 * texel.y)).a, 0.0, 1.0)

uniform vec4 tides[6];                      // from, to, y of the surface of each water in the play
uniform int tide_count = 0;

// The edge where earth meets water: under the line and a hand above it all is dark and soaked, with an uneven upper rim that the waves have drawn, and a thread of light just over it, only right at the water: further in it would be a ripple on earth.
vec3 soaked(vec3 c, vec2 at) {
	for (int i = 0; i < tide_count; i++) {
		if (at.x > tides[i].x - 150.0 && at.x < tides[i].y + 150.0) {
			float over = tides[i].z - at.y;                                    // px over the water
			float rim = 25.0 + 6.0 * sin(at.x * 0.031) + 4.0 * sin(at.x * 0.083 + 1.0) + 2.0 * sin(clock * 0.8 + at.x * 0.011);
			float side = smoothstep(-110.0, -20.0, min(at.x - tides[i].x, tides[i].y - at.x));
			float damp = (1.0 - smoothstep(rim * 0.55, rim * 1.35, over)) * side;
			c = mix(c, c * mix(vec3(0.72, 0.78, 0.84), vec3(0.48, 0.54, 0.60), smoothstep(-70.0, -10.0, over)), damp);
			c += haze_colour * 0.20 * exp(-pow((over - rim * 0.40) / 2.4, 2.0)) * side * smoothstep(-13.0, -1.0, min(at.x - tides[i].x, tides[i].y - at.x)) * smoothstep(-0.2, 0.7, sin(at.x * 0.047 + 0.6 * sin(at.x * 0.013)));
		}
	}
	return c;
}
