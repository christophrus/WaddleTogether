shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back;

uniform vec3 shallow_color : source_color = vec3(0.35, 0.75, 0.75);
uniform vec3 deep_color : source_color = vec3(0.10, 0.35, 0.50);
uniform float wave_height : hint_range(0.0, 0.3) = 0.06;
uniform float foam_depth : hint_range(0.0, 2.0) = 0.35;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear;

void vertex() {
	float w = sin(VERTEX.x * 1.7 + TIME * 1.1) * cos(VERTEX.z * 1.3 + TIME * 0.9)
			+ 0.5 * sin(VERTEX.x * 3.1 - TIME * 1.6);
	VERTEX.y += w * wave_height;
}

void fragment() {
	float depth_raw = texture(depth_texture, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	view.xyz /= view.w;
	float water_depth = VERTEX.z - view.z;
	float depth_t = clamp(water_depth / 2.0, 0.0, 1.0);
	vec3 col = mix(shallow_color, deep_color, depth_t);
	float foam = 1.0 - smoothstep(0.0, foam_depth, water_depth);
	col = mix(col, vec3(1.0), foam * 0.8);
	ALBEDO = col;
	ALPHA = mix(0.75, 0.92, depth_t);
	ROUGHNESS = 0.1;
	SPECULAR = 0.6;
}
