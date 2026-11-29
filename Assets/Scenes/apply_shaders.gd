extends Node3D

const SHADER = preload("res://Assets/Shaders/toon_shader_class.gdshader")
const OUTLINE_SHADER = preload("res://Assets/Shaders/outline.gdshader")

func _ready() -> void:
	for child in get_children():
		if not "eduparty_casilla_" in child.name and not "NOSHADER" in child.name:
			for grandson in child.get_children():
				if grandson is MeshInstance3D and grandson.mesh:
					_bake_smooth_normals_to_color(grandson)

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
						
						
						var outline_mat = ShaderMaterial.new()
						outline_mat.shader = OUTLINE_SHADER
						outline_mat.set_shader_parameter("color", Color(0.217, 0.1, 0.118, 1.0))
						
						var world_scale = grandson.global_transform.basis.get_scale()
						var avg_scale = (world_scale.x + world_scale.y + world_scale.z) / 3.0
						if avg_scale > 0.0001:
							outline_mat.set_shader_parameter("width", 0.08 / avg_scale)
		
						mat.next_pass = outline_mat

						grandson.set_surface_override_material(surface_idx, mat)

func _bake_smooth_normals_to_color(mesh_instance: MeshInstance3D) -> void:
	var array_mesh := ArrayMesh.new()
	var source_mesh := mesh_instance.mesh

	for surf_idx in range(source_mesh.get_surface_count()):
		var mdt := MeshDataTool.new()
		if mdt.create_from_surface(source_mesh, surf_idx) != OK:
			continue

		# Group vertex indices by rounded position so split/hard vertices share a key
		var pos_to_indices: Dictionary = {}
		for v_idx in range(mdt.get_vertex_count()):
			var pos := mdt.get_vertex(v_idx)
			var key := Vector3(
				snappedf(pos.x, 0.0001),
				snappedf(pos.y, 0.0001),
				snappedf(pos.z, 0.0001)
			)
			if not pos_to_indices.has(key):
				pos_to_indices[key] = []
			pos_to_indices[key].append(v_idx)

		# Average normals per shared position and store in vertex color (RGB mapped from [-1, 1] to [0, 1])
		for key in pos_to_indices.keys():
			var indices: Array = pos_to_indices[key]
			var avg_normal := Vector3.ZERO
			for v_idx in indices:
				avg_normal += mdt.get_vertex_normal(v_idx)

			if avg_normal.length_squared() > 0.00001:
				avg_normal = avg_normal.normalized()
			else:
				avg_normal = mdt.get_vertex_normal(indices[0]).normalized()

			var encoded_color := Color(
				avg_normal.x * 0.5 + 0.5,
				avg_normal.y * 0.5 + 0.5,
				avg_normal.z * 0.5 + 0.5,
				1.0
			)
			for v_idx in indices:
				mdt.set_vertex_color(v_idx, encoded_color)

		mdt.commit_to_surface(array_mesh)

	mesh_instance.mesh = array_mesh
