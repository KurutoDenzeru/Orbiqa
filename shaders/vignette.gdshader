shader_type canvas_item;
render_mode unshaded;

uniform float strength : hint_range(0.0, 0.5) = 0.20;

void fragment() {
	vec2 uv = SCREEN_UV - vec2(0.5);
	float distance = length(uv * vec2(1.0, 0.80));
	float shade = smoothstep(0.30, 0.78, distance) * strength;
	COLOR = vec4(0.0, 0.0, 0.0, shade);
}
