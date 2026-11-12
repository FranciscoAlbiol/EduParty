extends Button

var rng = RandomNumberGenerator.new()
@export var follower : Follower
@onready var dice: Node3D = $"../../Dice"
@onready var board: Node3D = $"../.."

var dice_thrown = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	print("MANDO" + str(board.current_turn) + "_Derecha")
	if Input.is_action_just_pressed("MANDO" + str(board.current_turn) + "_Confirmar"):
		if not board.dice_thrown_this_turn : throw_dice()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func throw_dice():
	board.dice_thrown_this_turn = true
	var num = dice.calculate_points()
	await get_tree().create_timer(1.5 + 2).timeout #1.5 : roll_duration (esto esta cogido con pinzas)
	follower.move(num)
	print(num)

func _on_pressed() -> void:
	var num = dice.calculate_points()
	await get_tree().create_timer(1.5 + 2).timeout #1.5 : roll_duration (esto esta cogido con pinzas)
	print(num)
