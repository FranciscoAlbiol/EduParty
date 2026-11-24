shader_type spatial;
render_mode unshaded, cull_front;

uniform float width = 0.03;
uniform vec3 color : source_color;

void vertex() {
	VERTEX += NORMAL * (width - 0.0005);
}

void fragment() {
	ALBEDO = color;
}
