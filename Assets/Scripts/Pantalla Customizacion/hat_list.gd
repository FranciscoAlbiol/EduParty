extends Control
class_name hat_list

var index= 0

@export var data_list : Array[Gorro_Data]
var image_list : Array[Texture2D]
var mesh_list : Array[Mesh]

@export var player : int = 1
@export var player_hat : MeshInstance3D

var show_menu = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(data_list.size()) :
		var image = data_list[i].imagen
		image_list.append(image)
		
		var mesh = get_mesh(i)
		mesh_list.append(mesh)
	
	self.texture = image_list[0]
	
	if player_hat:
		player_hat.mesh = mesh_list[index]
		player_hat.scale = data_list[index].escala * Vector3(0.2, 0.2, 0.2)
		player_hat.rotation = data_list[index].rotacion
		player_hat.position = data_list[index].posicion
	
	hide_show(false)


func _unhandled_input(event: InputEvent) -> void:
	if self.get_parent().visible != true:
		return
		
	if Input.is_action_just_pressed("MANDO" + str(player) + "_Confirmar"):
		DataManager.set_player_hat(player, data_list[index])
		return
		
	if Input.is_action_just_pressed("MANDO" + str(player) + "_Derecha"):
		index += 1
		if index >= mesh_list.size():
			index = 0
	
	if Input.is_action_just_pressed("ui_right"):
		index += 1
		if index >= mesh_list.size():
			index = 0
	
	if Input.is_action_just_pressed("MANDO" + str(player) + "_Izquierda"):
		index -= 1
		if index < 0:
			index = mesh_list.size() - 1
	
	self.texture = image_list[index]
	
	if player_hat:
		player_hat.mesh = mesh_list[index]
		player_hat.scale = data_list[index].escala * Vector3(0.2, 0.2, 0.2)
		player_hat.rotation = data_list[index].rotacion
		player_hat.position = data_list[index].posicion


func get_mesh(index : int) :
	var current = data_list[index]
	if not current.modelo:
		return null
	
	var current_scene = current.modelo.instantiate()
	var current_mesh = current_scene.get_child(0).mesh
	print(current_mesh)
	return current_mesh

func hide_show(boolean : bool) :
	self.get_parent().visible = boolean
	if player_hat:
		player_hat.visible = boolean
	
