extends Button


var rng = RandomNumberGenerator.new()
@export var follower : Follower
@onready var dice: Node3D = $"../../Dice"
@onready var dice_1: Dice = $"../../Dice/Dice1"
@onready var extra_dice : Dice = $"../../Dice/Dice2"

@onready var board: Node3D = $"../.."

@onready var dice_place_1: Node3D = $"../../Dice/Dice_Place1"
@onready var dice_place_2: Node3D = $"../../Dice/Dice_Place2"
@onready var dice_place_3: Node3D = $"../../Dice/Dice_Place3"
@onready var dice_place_4: Node3D = $"../../Dice/Dice_Place4"

var dice_thrown = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var first_place : DataManager.dice_reward = DataManager.dice_reward.new()
	first_place.reward = [dice_place_1.get_child(0), dice_place_1.get_child(1)]
	
	var second_place : DataManager.dice_reward = DataManager.dice_reward.new()
	second_place.reward = [dice_place_2.get_child(0), dice_place_2.get_child(1)]
	
	var third_place : DataManager.dice_reward = DataManager.dice_reward.new()
	third_place.reward = [dice_place_3.get_child(0)]
	
	var last_place : DataManager.dice_reward = DataManager.dice_reward.new()
	last_place.reward = [dice_place_4.get_child(0), dice_place_4.get_child(1)]
	
	DataManager.minigame_rewards = [first_place, second_place, third_place, last_place]

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("MANDO" + str(board.current_turn) + "_Confirmar"):
		if not board.dice_thrown_this_turn : throw_dice()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func throw_dice():
	board.dice_thrown_this_turn = true
	var die = get_player_dice()
	var num = dice.calculate_points(die)
	await get_tree().create_timer(1.5 + 2).timeout #1.5 : roll_duration (esto esta cogido con pinzas)
	follower.move(num)
	print(num)

func get_player_dice() -> Array[Dice] :
	var position_index = DataManager.get_player_win_position(board.current_turn)
	print("POSICION INDICE: ", position_index)
	return DataManager.minigame_rewards[position_index - 1].reward

func _on_pressed() -> void:
	throw_dice()
