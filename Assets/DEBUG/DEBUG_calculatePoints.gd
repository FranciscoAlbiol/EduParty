extends Node3D

@export var dice : Array [Node3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func calculate_points() -> int:
	var total_points = 0
	
	for die in dice:
		die.show()
		var current_points = randi_range(1, 3)
		die.roll_dice(current_points)
		if die.is_negative: 
			current_points *= (-1)
			
		total_points += current_points
	
	return total_points

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		print(calculate_points())
