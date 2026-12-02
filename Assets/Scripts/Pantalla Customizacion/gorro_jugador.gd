extends MeshInstance3D

@export var lista_gorros_data : Array[Gorro_Data]
@export var valor_escala_gorro = 0.2


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#DEBUG
	if not get_parent().get_parent().parent:
		var player = get_parent().get_parent().get_parent().get_parent().player
		print(player)
		DataManager.set_player_hat(player, lista_gorros_data[player])
		if player == 1:
			DataManager.set_player_hat(player, lista_gorros_data[5])

	
func get_mesh_gorro(index : int) -> Mesh:
	var current = lista_gorros_data[index]
	var current_scene = current.modelo.instantiate()
	var current_mesh = current_scene.get_child(0).mesh
	print(current_mesh)
	return current_mesh
