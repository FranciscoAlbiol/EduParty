extends Node2D

var players_finished = 0
var total_players = 2

signal all_players_finished_minigame

@onready var escena_tutorial = $TutorialMinijuego
@onready var controlador_tutorial = $TutorialMinijuego/ControladorPantallas

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	controlador_tutorial.jugar_pressed.connect(start_minigame)
	escena_tutorial.show()
	escena_tutorial.process_mode = Node.PROCESS_MODE_INHERIT

	for nodo in get_children():#desactivar todo menos el tutorial
		if nodo != escena_tutorial:
			nodo.hide()
			nodo.process_mode = Node.PROCESS_MODE_DISABLED

	for minigame in get_minigames():
		minigame.minigame_ended.connect(check_end_minigame)

func start_minigame() -> void:
	# Ocultar y desactivar tutorial
	escena_tutorial.hide()
	escena_tutorial.process_mode = Node.PROCESS_MODE_DISABLED

	# Activar minijuegos, cronómetro y marcos
	for nodo in get_children():
		if nodo != escena_tutorial:
			nodo.show()
			nodo.process_mode = Node.PROCESS_MODE_INHERIT

func get_minigames() -> Array:
	var minigames = []

	for nodo in get_children():
		if nodo == escena_tutorial:
			continue

		if nodo.has_signal("minigame_ended"):
			minigames.append(nodo)
		else:
			for hijo in nodo.get_children():
				if hijo.has_signal("minigame_ended"):
					minigames.append(hijo)

	return minigames

func check_end_minigame(player : int):
	players_finished += 1 #del 1 al 4
	DataManager.set_player_win_position(player, players_finished)
	if players_finished >= total_players:
		print("Everyone finished")
		all_players_finished_minigame.emit()
	
	print("Players done: ", players_finished)
