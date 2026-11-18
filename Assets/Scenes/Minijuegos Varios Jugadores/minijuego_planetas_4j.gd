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

	for minigame in self.get_children():
		if minigame != escena_tutorial:
			minigame.hide()
			minigame.process_mode = Node.PROCESS_MODE_DISABLED

			if minigame.has_signal("minigame_ended"):
				minigame.minigame_ended.connect(check_end_minigame)

func start_minigame() -> void:
	# Ocultar y desactivar tutorial
	escena_tutorial.hide()
	escena_tutorial.process_mode = Node.PROCESS_MODE_DISABLED

	# Activar resto de escenas
	for minigame in self.get_children():
		if minigame != escena_tutorial:
			minigame.show()
			minigame.process_mode = Node.PROCESS_MODE_INHERIT

func check_end_minigame(player : int):
	players_finished += 1 #del 1 al 4
	DataManager.set_player_win_position(player, players_finished)
	if players_finished >= total_players:
		print("Everyone finished")
		all_players_finished_minigame.emit()
	
	print("Players done: ", players_finished)
