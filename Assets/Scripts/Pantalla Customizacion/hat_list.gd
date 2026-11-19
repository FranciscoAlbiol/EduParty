extends Node3D

var index= 0

@export var data_list : Array[Gorro_Data]
var mesh_list : Array[Mesh]

@export var player : int = 1
@export var player_hat : MeshInstance3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(data_list.size()) :
		print(i)
		var mesh = get_mesh(i)
		mesh_list.append(mesh)
	
	self.mesh = mesh_list[0]
	self.scale = data_list[index].escala * Vector3(2, 2, 2)
	self.rotation = data_list[index].rotacion
	
	if player_hat:
		player_hat.mesh = mesh_list[index]
		player_hat.scale = data_list[index].escala * Vector3(0.2, 0.2, 0.2)
		player_hat.rotation = data_list[index].rotacion
		player_hat.position = data_list[index].posicion


func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		DataManager.set_player_hat(player, data_list[index])
		return
		
	if Input.is_action_just_pressed("ui_right"):
		index += 1
		if index >= mesh_list.size():
			index = 0
	
	if Input.is_action_just_pressed("ui_left"):
		index -= 1
		if index < 0:
			index = mesh_list.size() - 1
	
	self.mesh = mesh_list[index]
	self.scale = data_list[index].escala * Vector3(2, 2, 2)
	self.rotation = data_list[index].rotacion
	
	if player_hat:
		player_hat.mesh = mesh_list[index]
		player_hat.scale = data_list[index].escala * Vector3(0.2, 0.2, 0.2)
		player_hat.rotation = data_list[index].rotacion
		player_hat.position = data_list[index].posicion


func get_mesh(index : int) :
	var current = data_list[index]
	var current_scene = current.modelo.instantiate()
	var current_mesh = current_scene.get_child(0).mesh
	print(current_mesh)
	return current_mesh
	
