extends Node3D
class_name Ranking

@export var player_models : Array[PlayerCustomization]
var ui_audioPlayer : AudioStreamPlayer
@export var sfx_click : AudioStream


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
	
	
func set_ranking() :
	$CanvasLayer.visible = true
	MusicPlayer.play_now("ranking")
	
	var puesto := 1
	for player_node in player_models:
		var player_id: int = DataManager.get_player_in_position(puesto)
		
		player_node.player = player_id
		player_node.set_parameters_children()
		
		print("Puesto ", puesto, " -> Jugador ", player_id)
		puesto += 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var index = 1
	get_viewport().get_camera_3d().projection = Camera3D.PROJECTION_ORTHOGONAL
	#set_ranking()
	
	ui_audioPlayer = AudioStreamPlayer.new()
	ui_audioPlayer.bus = "sfx"
	add_child(ui_audioPlayer)


	'''for player in player_models:
		var current_pos = dict_positions[DataManager.get_player_win_position(index)]
		player.position = current_pos
		
		set_face(player.get_child(2), DataManager.get_player_win_position(index))
		
		
		player.player = DataManager.get_player_win_position(index)
		player.set_parameters_children()
		print("Puesto ", index, " jugador ", player.player)
		
		index += 1'''
	

func back_to_game() :
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	MusicPlayer.play_song("tablero")
	
	TransicionSlide.play_animation()
	await get_tree().create_timer(0.7).timeout
	#get_viewport().get_camera_3d().projection = Camera3D.PROJECTION_PERSPECTIVE
	#self.queue_free()
	$CanvasLayer.visible = false
	self.visible = false
	$"../..".hide_show_scene(true)
	
'''func set_face(learling : SeleccionadorCaras , pos : int):
	match pos:
			0:
				learling.set_cara("cara_superFeliz")
			1:
				learling.set_cara("cara_feliz")
			2:
				learling.set_cara("cara_neutral")
			3:
				learling.set_cara("cara_triste")
			_:
				learling.set_cara("cara_neutral")'''
	
	
