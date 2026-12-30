shader_type canvas_item;

// Draws one stretch of backdrop or floor in world space.
// Repeats crossfade into each other, and the left edge dissolves over the stretch behind.

uniform sampler2D tex : filter_linear, repeat_disable;
uniform bool flat_fill = false;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec2 tile = vec2(1600.0, 900.0);
uniform vec2 origin = vec2(0.0, 400.0);
uniform float overlap = 0.18;
uniform vec2 crop_y = vec2(0.0, 1.0);
uniform float fade_from = -100000.0;
uniform float fade_to = -99999.0;
uniform float ragged = 0.0;
uniform vec4 sky : source_color = vec4(0.3, 0.35, 0.35, 1.0);
uniform float sky_fade = 0.0;
uniform float shade = 0.0;
uniform float shade_top = 1280.0;
uniform float shade_depth = 160.0;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 sample_row(float u, float v) {
	return texture(tex, vec2(clamp(u, 0.002, 0.998), clamp(v, 0.002, 0.998))).rgb;
}

vec3 tiled(float x, float v) {
	float keep = 1.0 - overlap;
	float period = tile.x * keep;
	float u = mod(x - origin.x, period) / tile.x;
	vec3 a = sample_row(u, v);
	if (u < overlap) {
		vec3 b = sample_row(u + keep, v);
		a = mix(b, a, smoothstep(0.0, overlap, u));
	}
	return a;
}

void fragment() {
	vec3 col = tint.rgb;
	if (!flat_fill) {
		float t = (world.y - origin.y) / tile.y;
		float v = mix(crop_y.x, crop_y.y, clamp(t, 0.0, 1.0));
		col = tiled(world.x, v) * tint.rgb;
		if (sky_fade > 0.0) {
			float up = 1.0 - smoothstep(origin.y - sky_fade, origin.y + sky_fade, world.y);
			if (up > 0.0) {
				// Above the painting, continue with a soft mirrored band of its top edge.
				float m = abs(fract((world.y - origin.y) / (tile.y * 0.7)) * 2.0 - 1.0);
				float mv = 0.04 + m * 0.3;
				vec3 soft = vec3(0.0);
				for (int i = 0; i < 8; i++) {
					float a = float(i) * 2.4;
					vec2 o = vec2(cos(a), sin(a)) * (10.0 + float(i) * 9.0);
					soft += tiled(world.x + o.x, clamp(mv + o.y / tile.y, 0.01, 0.99));
				}
				soft = mix(soft / 8.0 * tint.rgb, sky.rgb, 0.55) * 0.85;
				col = mix(col, soft, up);
			}
		}
	}
	if (shade > 0.0) {
		col *= 1.0 - shade * smoothstep(shade_top, shade_top + shade_depth, world.y);
	}
	float n = 0.0;
	if (ragged > 0.0) {
		n = (noise(world / 90.0) * 0.65 + noise(world / 23.0) * 0.35 - 0.5) * ragged;
	}
	float edge = smoothstep(fade_from + ragged * 0.5, fade_to - ragged * 0.5, world.x + n);
	COLOR = vec4(col, edge * tint.a);
}
