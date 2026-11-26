extends Node3D

@export var player : int


func _ready() -> void:
	set_players_colors()
	set_players_hat()

func set_players_colors():
	if player > 0:
		var model = self.get_child(0)
		var mat = model.get_active_material(0).duplicate() as StandardMaterial3D
		if mat:
			mat.albedo_color = DataManager.get_player_color(player)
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

	
	
