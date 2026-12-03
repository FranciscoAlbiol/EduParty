extends Node2D

var players_finished = 0
var total_players = 2 #NOTA: CAMBIAR A 4
var modo_prueba = false
var jugadores_preparados = 0
var minigame_finished = false

signal all_players_finished_minigame(es_prueba: bool)

@onready var escena_tutorial = $TutorialMinijuego
@onready var controlador_tutorial = $TutorialMinijuego/ControladorPantallas
@onready var mensaje_prueba_1 = $MensajePrueba1
@onready var mensaje_prueba_2 = $MensajePrueba2
@onready var mensaje_prueba_3 = $MensajePrueba3
@onready var mensaje_prueba_4 = $MensajePrueba4

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	controlador_tutorial.jugar_pressed.connect(start_minigame)
	controlador_tutorial.prueba_pressed.connect(start_prueba)
	mensaje_prueba_1.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_2.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_3.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_4.jugador_preparado.connect(_on_jugador_preparado)
	escena_tutorial.show()
	escena_tutorial.process_mode = Node.PROCESS_MODE_INHERIT

	for nodo in get_children():#desactivar todo menos el tutorial
		if nodo != escena_tutorial:
			nodo.hide()
			nodo.process_mode = Node.PROCESS_MODE_DISABLED

	for minigame in get_minigames():
		minigame.minigame_ended.connect(check_end_minigame)

func start_minigame() -> void:
	modo_prueba = false
	iniciar_escena_minijuego()
	
func start_prueba() -> void:
	modo_prueba = true
	iniciar_escena_minijuego()
	
func es_prueba() -> bool:
	return modo_prueba

func iniciar_escena_minijuego() -> void:
	escena_tutorial.hide()
	
		
	escena_tutorial.process_mode = Node.PROCESS_MODE_DISABLED

	for nodo in get_children():
		if nodo != escena_tutorial:
			nodo.show()
			nodo.process_mode = Node.PROCESS_MODE_INHERIT
			if not modo_prueba:
				mensaje_prueba_1.hide()
				mensaje_prueba_2.hide()
				mensaje_prueba_3.hide()
				mensaje_prueba_4.hide()
				
			
	for minigame in get_minigames():
		if minigame.has_method("bloquear_controles_cuenta_atras"):
			minigame.bloquear_controles_cuenta_atras()
			
			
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
	
func _on_jugador_preparado(player: int) -> void:
	jugadores_preparados += 1

	print("Jugadores preparados: ", jugadores_preparados)

	if jugadores_preparados >= total_players:
		finalizar_minijuego()
		
func check_end_minigame(player : int):
	players_finished += 1
	
	if not modo_prueba:
		DataManager.set_player_win_position(player, players_finished)

	if players_finished >= total_players:
		print("Everyone finished")
		finalizar_minijuego()
		print("Enviando info al tablero")

	print("Players done: ", players_finished)
	
func finalizar_minijuego() -> void:
	if minigame_finished:
		return

	minigame_finished = true
	TransicionCirculo.play_animation()
	all_players_finished_minigame.emit(modo_prueba)
