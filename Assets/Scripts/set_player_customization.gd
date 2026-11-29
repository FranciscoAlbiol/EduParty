extends Node3D

@export var player : int
@export var colored_outline : bool = false


func _ready() -> void:
	set_players_colors()
	set_players_hat()

func set_players_colors() -> void:
	if player > 0:
		var model := get_child(0)
		var base_mat = model.get_active_material(0)
		if base_mat is ShaderMaterial:
			var mat := base_mat.duplicate() as ShaderMaterial
			mat.set_shader_parameter("color", DataManager.get_player_color(player))
			print("color: ", mat.get_shader_parameter("color"))
			model.set_surface_override_material(0, mat)
			
			if colored_outline:
				base_mat.next_pass.set_shader_parameter("color", DataManager.get_player_color(player).darkened(0.5))
			else:
				base_mat.next_pass.set_shader_parameter("color", Color(0.217, 0.1, 0.118, 1.0))

			print("Outine color: ", base_mat.next_pass.get_shader_parameter("color"))
			model.set_surface_override_material(0, mat)

func set_players_hat() :
	if player > 0:
		var hat_object = self.get_child(1)
		var hat_mesh = get_mesh()
		if not hat_mesh:
			return
		
		hat_object.mesh = hat_mesh
		
		var hat_data = DataManager.get_player_hat(player)
		
		hat_object.scale = hat_data.escala * Vector3(0.2, 0.2, 0.2)
		hat_object.rotation = hat_data.rotacion
		hat_object.position = hat_data.posicion

func get_mesh() :
	var current = DataManager.get_player_hat(player)
	if current:
		var current_scene = current.modelo.instantiate()
		var current_mesh = current_scene.get_child(0).mesh
		print(current_mesh)
		return current_mesh

	
	
