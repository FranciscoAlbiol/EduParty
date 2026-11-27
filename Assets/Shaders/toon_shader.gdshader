	shader_type spatial;

	uniform vec3 color : source_color = vec3(1.0);
	uniform sampler2D albedo_texture : source_color;

	uniform bool use_texture = false;
	uniform vec3 uv_scale = vec3(1.0);
	uniform vec3 uv_offset = vec3(0.0);

	void fragment() {
		vec2 scaled_uv = UV * uv_scale.xy + uv_offset.xy;
		vec3 base_color = color;
		if (use_texture) {
			base_color *= texture(albedo_texture, scaled_uv).rgb;
		}
		ALBEDO = base_color;
	}

	/*void light() {
		float facing = dot(NORMAL, LIGHT);
		float lit = step(0.0, facing);
		float edge = 1.0 - dot(NORMAL, VIEW);
		float rim = step(0.6, edge) * lit;
		vec3 lamp = LIGHT_COLOR * ATTENUATION;
		DIFFUSE_LIGHT += (lamp / PI) * (lit + rim);
	}*/