extends Node3D
class_name PlayerCustomization


@export var player : int
@export var colored_outline : bool = false
@export var parent : bool = false

@export var estamos_en_ranking : bool = false
@export var hat_object_dic : Dictionary[Gorro_Data, Node3D]

@export var set_color : bool = true
@export var set_hat : bool = true


func _ready() -> void:
	if set_color: set_players_colors()
	if set_hat : set_players_hat()
	if parent : set_parameters_children()
	
func set_parameters_children() :
	for child in get_children():
		if "Poses" in child.name:
			for grandchild in child.get_children():
				print("POSE: " , grandchild.name, " JUGADOR: ", player)
				if grandchild is PlayerCustomization:
					grandchild.player = player
					grandchild.colored_outline = colored_outline
					grandchild.set_players_colors()
					grandchild.set_players_hat()

func set_players_colors() -> void:
	if player <= 0:
		return
	
	print("Colores de jugado ", player)
	var player_color: Color = DataManager.get_player_color(player)
	var outline_color: Color = player_color.darkened(0.5) if colored_outline else Color(0.217, 0.1, 0.118, 1.0)

	for child in get_children():
		if child is MeshInstance3D and child.mesh != null:
			var surface_count: int = child.mesh.get_surface_count()

			for i in range(surface_count):
				var base_mat = child.get_active_material(i)
				if base_mat is ShaderMaterial:
					var mat = base_mat.duplicate() as ShaderMaterial
					mat.set_shader_parameter("color", player_color)

					if mat.next_pass is ShaderMaterial:
						var outline_mat := mat.next_pass.duplicate() as ShaderMaterial
						outline_mat.set_shader_parameter("color", outline_color)
						mat.next_pass = outline_mat

					child.set_surface_override_material(i, mat)

func set_players_hat() :
	if player > 0:
		if not estamos_en_ranking:
			var hat_object = self.get_child(1)
			print("Rotacion: ", hat_object.rotation)
			var hat_mesh = get_mesh()
			if not hat_mesh:
				return
			
			hat_object.mesh = hat_mesh
			
			var hat_data = DataManager.get_player_hat(player)
			
			hat_object.scale = hat_data.escala * Vector3(0.2, 0.2, 0.2)
			hat_object.rotation = hat_data.rotacion + hat_object.rotation
			hat_object.position = hat_data.posicion
		
		else:
			var hat_data = DataManager.get_player_hat(player)
			
			if not hat_data == null and not hat_data.nombre == "none":
				for obj in hat_object_dic:
					hat_object_dic[obj].visible = false
					
				hat_object_dic[hat_data].visible = true
				print("GORRO: " , hat_object_dic[hat_data].name , " jugador: " , player)
			

func get_mesh() :
	var current = DataManager.get_player_hat(player)
	if current:
		var current_scene = current.modelo.instantiate()
		var current_mesh = current_scene.get_child(0).mesh
		print(current_mesh)
		return current_mesh

	
	
