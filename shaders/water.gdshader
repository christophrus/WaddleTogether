shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 shallow_color : source_color = vec3(0.45, 0.8, 0.8);
uniform vec3 deep_color : source_color = vec3(0.10, 0.35, 0.50);
uniform float wave_height : hint_range(0.0, 0.3) = 0.06;
uniform float pond_radius : hint_range(0.5, 20.0) = 4.2;
uniform float foam_width : hint_range(0.0, 3.0) = 0.35;

varying float v_dist;

void vertex() {
	v_dist = length(VERTEX.xz);
	float w = sin(VERTEX.x * 1.7 + TIME * 1.1) * cos(VERTEX.z * 1.3 + TIME * 0.9)
			+ 0.5 * sin(VERTEX.x * 3.1 - TIME * 1.6);
	// Only ever displace upward so wave troughs never dip the surface
	// below the pond floor/terrain (which would let ground poke through).
	VERTEX.y += max(w, 0.0) * wave_height;
}

void fragment() {
	if (v_dist > pond_radius) {
		discard;
	}
	float depth_t = clamp(v_dist / pond_radius, 0.0, 1.0);
	vec3 col = mix(deep_color, shallow_color, depth_t);
	float foam = smoothstep(pond_radius - foam_width, pond_radius, v_dist);
	col = mix(col, vec3(1.0), foam * 0.85);
	ALBEDO = col;
	ALPHA = mix(0.92, 0.72, depth_t);
	ROUGHNESS = 0.1;
	SPECULAR = 0.6;
}
