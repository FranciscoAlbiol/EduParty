extends Path3D
class_name Follower

@export var speed_duration: float = 1.0 # Time in seconds to go from point to point

var point_count = self.curve.point_count
var current_point
var current_point_P1 = 0
var current_point_P2 = 0

var current_turn = 0
@onready var player_1: PathFollow3D = $"Player 1"
@onready var player_2: PathFollow3D = $"Player 2"
var current_player

@onready var camera_3d: Camera3D = $"../Camera3D"


func go_to_point(point : int):
	var point_position: Vector3 = curve.get_point_position(point)
		
	var point_progress: float = curve.get_closest_offset(point_position)
	var target_ratio: float = point_progress / curve.get_baked_length()
	print(target_ratio)
	
	var tween = create_tween()
	tween.tween_property($PathFollow3D, "progress_ratio", target_ratio, speed_duration)

func move(add: int) -> void:
	if current_turn % 2 == 0:
		current_player = player_1
		current_point = current_point_P1
	else:
		current_player = player_2
		current_point = current_point_P2
	
	var total_points: int = curve.point_count
	var total_length: float = curve.get_baked_length()
	
	var tween = create_tween()
	var step_point = current_point
	
	for i in range(add):
		# Advance point index
		step_point += 1
		
		# STOP CONDITION: Cap movement at the last point
		if step_point >= total_points - 1:
			step_point = total_points - 1
			
			var end_pos: Vector3 = curve.get_point_position(step_point)
			var end_offset: float = curve.get_closest_offset(end_pos)
			
			# Queue final step to the last point
			tween.tween_property(current_player, "progress", end_offset, speed_duration)
			
			# Stop processing any remaining steps from the die roll
			break
		
		# Normal tile step logic
		var step_pos: Vector3 = curve.get_point_position(step_point)
		var step_offset: float = curve.get_closest_offset(step_pos)
		
		tween.tween_property(current_player, "progress", step_offset, speed_duration)

	# Save updated point destination (clamped to end)
	var final_point: int = min(current_point + add, total_points - 1)
	if current_turn % 2 == 0:
		current_point_P1 = final_point
	else:
		current_point_P2 = final_point

	# Wait until movement tween completes
	await tween.finished
	
	# CHECK IF PLAYER REACHED THE END
	if final_point == total_points - 1:
		print("Player reached the finish line!")
		_on_player_won(current_player)
		#return # Stop turn rotation / camera switches once the game is over

	# Screen transition & camera switch for normal turns
	$"../CanvasLayer/Screen_transition".position = Vector2(-800, 0)
	var trans_tween = create_tween()
	trans_tween.tween_property($"../CanvasLayer/Screen_transition", "position", Vector2(2500.0, 0), 0.5)
	await get_tree().create_timer(0.1).timeout
	
	if current_turn % 2 == 0:
		camera_3d.target = player_2
	else:
		camera_3d.target = player_1
		
	current_turn += 1

func _on_player_won(winner: PathFollow3D) -> void:
	print(winner.name, " wins!")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
