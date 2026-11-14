extends Path3D
class_name Follower

@export var speed_duration: float = 1.0 # Time in seconds to go from point to point
@export var dice : Node3D
var total_points = self.curve.point_count
var total_length: float = curve.get_baked_length()

var current_point
var current_point_P1 = 0
var current_point_P2 = 0

var current_turn = 0
@onready var player_1: Node3D = $"Player 1"
@onready var player_2: Node3D = $"Player 2"
var current_player

@onready var camera_3d: Camera3D = $"../Camera3D"
@onready var board_controller : Node = $".."

func _ready() -> void:
	set_players_colors()

func set_players_colors():
	var current_player = player_1.get_child(0).get_child(0)
	var mat = current_player.get_active_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = DataManager.get_player_color(1)
	
	current_player = player_2.get_child(0)
	mat = current_player.get_active_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = DataManager.get_player_color(2)

func go_to_point(point : int, player : Node3D, duration : int):
	var point_position: Vector3 = curve.get_point_position(point)
		
	var point_progress: float = curve.get_closest_offset(point_position)
	var target_ratio: float = point_progress / curve.get_baked_length()
	print(target_ratio)
	
	var tween = create_tween()
	tween.tween_property(player, "progress_ratio", target_ratio, duration*0.8)
	await tween.finished
	board_controller.dice_thrown_this_turn = false
	
func move(add: int) -> void:
	var active_player_index = board_controller.players.find(board_controller.current_player)
	var current_player_pos = board_controller.current_player_positions[active_player_index]
	
	if current_player_pos + add > total_points - 1:
		var duration = total_points - current_player_pos
		await go_to_point(total_points - 1, board_controller.current_player, duration)
	
	else:
		await go_to_point(current_player_pos + add, board_controller.current_player, add)
		board_controller.set_player_position(current_player_pos + add)
	

	# CHECK IF PLAYER REACHED THE END
	if board_controller.current_player_positions[active_player_index] >= total_points - 1:
		print("Player reached the finish line!")
		#return # Stop turn rotation / camera switches once the game is over

	screen_transition()
	current_player = board_controller.start_new_turn()
	
func screen_transition():
	#await get_tree().create_timer(0.5).timeout
	$"../CanvasLayer/Screen_transition".position = Vector2(-800, 0)
	var trans_tween = create_tween()
	trans_tween.tween_property($"../CanvasLayer/Screen_transition", "position", Vector2(2500.0, 0), 0.5)
	await get_tree().create_timer(0.1).timeout
