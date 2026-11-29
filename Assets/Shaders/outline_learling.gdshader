shader_type spatial;
uniform vec3 color : source_color = vec3(1);

void fragment() {
	ALBEDO = color;
}

void light() {
	float facing = dot(NORMAL, LIGHT);
	float lit = step(0.0, facing);
	float edge = 1.0 - dot(NORMAL, VIEW);
	float rim = step(0.6, edge) * lit;
	vec3 lamp = LIGHT_COLOR * ATTENUATION;
	DIFFUSE_LIGHT += lamp / PI * lit + rim;
}