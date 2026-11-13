extends Node

class dice_reward:
	var reward : Array[Dice]

class customization:
	var player_color: Color
	var player_hat: int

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

var win_order_minigame : Dictionary[int, int]  = { #jugador / posicion
	1: 0,
	2: 1,
	3: 2,
	4: 3
}

var minigame_rewards : Array[dice_reward] = []

func _ready() -> void:
	#INICIALIZAR LOS VALORES DE LOS JUGADORES
	var p1_data = customization.new()
	p1_data.player_color = Color.RED
	p1_data.player_hat = 0
	
	var p2_data = customization.new()
	p2_data.player_color = Color.ORANGE
	p2_data.player_hat = 0
	
	var p3_data = customization.new()
	p3_data.player_color = Color.LAWN_GREEN
	p3_data.player_hat = 0
	
	var p4_data = customization.new()
	p4_data.player_color = Color.SKY_BLUE
	p4_data.player_hat = 0
	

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
	win_order_minigame[player] = position
	print("Jugador ", player, " en posicion ", win_order_minigame[player])
	print("Recompensa ", minigame_rewards[position])

func get_player_win_position(player : int) -> int :
	print("Cogiendo resultados:")
	print("Jugador: ", player)
	print("Posición: ", win_order_minigame[player])
	return win_order_minigame[player]

func set_player_color(player : int, new_color : Color) :
	player_data[player].player_color = new_color
	
func get_player_color(player : int) -> Color:
	return player_data[player].player_color

func set_player_hat(player : int, new_hat : int) :
	player_data[player].player_hat = new_hat
