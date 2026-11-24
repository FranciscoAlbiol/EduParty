extends Node3D

@export var player_models : Array[Node3D]

#POSITIONS
var first_place : Vector3 = Vector3(-0.478, 0.014, 0.19)
var second_place : Vector3 = Vector3(-0.168, -0.041, 0.19)
var third_place : Vector3 = Vector3(0.144, -0.099, 0.19)
var last_place : Vector3  = Vector3(0.468, -0.142, 0.19)

var dict_positions = {
	0 : first_place,
	1 : second_place,
	2 : third_place,
	3 : last_place,
	-1 : last_place
}
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var index = 1
	
	for player in player_models:
		var current_pos = dict_positions[DataManager.get_player_win_position(index)]
		player.position = current_pos
		index += 1

func back_to_game() :
	get_viewport().get_camera_3d().projection = Camera3D.PROJECTION_PERSPECTIVE
	self.queue_free()
	
