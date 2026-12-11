shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 scene = texture(screen_texture, uv).rgb;
	vec2 px = SCREEN_PIXEL_SIZE * 2.0;
	vec3 halo = vec3(0.0);
	halo += texture(screen_texture, uv + vec2(px.x, 0.0)).rgb;
	halo += texture(screen_texture, uv - vec2(px.x, 0.0)).rgb;
	halo += texture(screen_texture, uv + vec2(0.0, px.y)).rgb;
	halo += texture(screen_texture, uv - vec2(0.0, px.y)).rgb;
	halo *= 0.25;
	float highlight = smoothstep(0.43, 0.78, dot(halo, vec3(0.3, 0.59, 0.11)));
	scene += halo * highlight * 0.055;
	vec2 centered = (uv - vec2(0.5)) * vec2(1.0, 0.8);
	float edge = smoothstep(0.2, 0.7, length(centered));
	scene *= 1.0 - edge * 0.13;
	float grain = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898, 78.233))) * 43758.5453);
	scene += (grain - 0.5) * 0.006;
	COLOR = vec4(scene, 1.0);
}
