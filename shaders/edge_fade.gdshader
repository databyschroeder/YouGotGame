shader_type canvas_item;

uniform float fade_left = 0.0;
uniform float fade_right = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float left_edge = fade_left <= 0.001 ? 1.0 : smoothstep(0.0, fade_left, UV.x);
	float right_edge = fade_right <= 0.001 ? 1.0 : smoothstep(1.0, 1.0 - fade_right, UV.x);
	COLOR = vec4(tex.rgb, tex.a * left_edge * right_edge);
}
