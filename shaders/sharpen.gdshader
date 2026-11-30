shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float amount : hint_range(0.0, 0.6) = 0.12;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec3 center = texture(screen_texture, SCREEN_UV).rgb;
	vec3 near = texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb;
	near += texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb;
	near += texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb;
	near += texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb;
	vec3 sharpened = center + (center - near * 0.25) * amount * 4.0;
	COLOR = vec4(clamp(sharpened, vec3(0.0), vec3(1.0)), 1.0);
}
