shader_type spatial;
render_mode unshaded, cull_front;

uniform float width = 0.03;
uniform vec3 color : source_color = vec3(0.0);

void vertex() {
	// Decode smoothed normal from COLOR (falls back to NORMAL if no vertex color exists)
	vec3 smooth_n = COLOR.rgb * 2.0 - 1.0;
	if (length(smooth_n) < 0.1) {
		smooth_n = NORMAL;
	} else {
		smooth_n = normalize(smooth_n);
	}

	VERTEX += smooth_n * max(width, 0.0);
}

void fragment() {
	ALBEDO = color;
}