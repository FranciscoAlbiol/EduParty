extends Button

var rng = RandomNumberGenerator.new()
@export var follower : Follower
@onready var dice: Node3D = $"../../Dice"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	var num = dice.calculate_points()
	await get_tree().create_timer(1.5 + 1).timeout #1.5 : roll_duration (esto esta cogido con pinzas)
	follower.move(num)
	print(num)
