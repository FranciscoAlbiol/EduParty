extends Node

class dice_reward:
	var reward : Array[Dice]

class customization:
	var player_color: Color
	var player_hat: Gorro_Data

enum dice_type {
	d6,
	d4,
	d0,
	nd4
}

@export_group("Minigames")
@export var minigames : Array[String] = [] #esto, en algun punto, moverlo a un "data" autoload
var active_minigame

#PLAYER DATA
var player_data : Dictionary[int, customization]

var win_order_minigame : Dictionary[int, int]  = { #jugador / posicion _> del 1 - 4
	1: 3,
	2: 3,
	3: 3,
	4: 3
}

var minigame_rewards : Array[dice_reward] = []

func _ready() -> void:
	#INICIALIZAR LOS VALORES DE LOS JUGADORES
	var p1_data = customization.new()
	p1_data.player_color = Color.RED
	p1_data.player_hat = null
	
	var p2_data = customization.new()
	p2_data.player_color = Color.ORANGE
	p2_data.player_hat = null
	
	var p3_data = customization.new()
	p3_data.player_color = Color.LAWN_GREEN
	p3_data.player_hat = null
	
	var p4_data = customization.new()
	p4_data.player_color = Color.SKY_BLUE
	p4_data.player_hat = null
	
	player_data = {
		1: p1_data,
		2: p2_data,
		3: p3_data,
		4: p4_data
	}
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_player_win_position(player : int, position : int) :
	var index = position
	win_order_minigame[player] = index
	print("Jugador ", player, " en posición de índice ", index)

func get_player_win_position(player : int) -> int :
	return win_order_minigame[player]

func get_player_in_position(puesto: int) -> int:
	var player_id = win_order_minigame.find_key(puesto)
	if player_id == null:
		push_warning("No player found for puesto %d in win_order_minigame: %s" % [puesto, str(win_order_minigame)])
		return 1
	return int(player_id)

func set_player_color(player : int, new_color : Color) :
	player_data[player].player_color = new_color
	
func get_player_color(player : int) -> Color:
	return player_data[player].player_color

func set_player_hat(player : int, new_hat : Gorro_Data) :
	player_data[player].player_hat = new_hat

func get_player_hat(player : int):
	return player_data[player].player_hat
