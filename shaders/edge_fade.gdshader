shader_type canvas_item;

uniform float fade_left = 0.0;
uniform float fade_right = 0.0;
uniform float uv_span = 1.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float span = max(uv_span, 0.0001);
	float u = UV.x / span;
	float left_edge = fade_left <= 0.001 ? 1.0 : smoothstep(0.0, fade_left, u);
	float right_edge = fade_right <= 0.001 ? 1.0 : 1.0 - smoothstep(1.0 - fade_right, 1.0, u);
	COLOR = vec4(tex.rgb * COLOR.rgb, tex.a * COLOR.a * left_edge * right_edge);
}
