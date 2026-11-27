extends Node3D

const SHADER = preload("res://Assets/Shaders/toon_shader.gdshader")

func _ready() -> void:
	for child in get_children():
		for grandson in child.get_children():
			if grandson is MeshInstance3D and grandson.mesh:
				for surface_idx in range(grandson.mesh.get_surface_count()):
					var orig = grandson.get_active_material(surface_idx)
					var mat = ShaderMaterial.new()
					mat.shader = SHADER

					if orig is BaseMaterial3D:
						mat.set_shader_parameter("color", orig.albedo_color)
						mat.set_shader_parameter("uv_scale", orig.uv1_scale)
						mat.set_shader_parameter("uv_offset", orig.uv1_offset)
						if orig.albedo_texture:
							mat.set_shader_parameter("albedo_texture", orig.albedo_texture)
							mat.set_shader_parameter("use_texture", true)

					grandson.set_surface_override_material(surface_idx, mat)
