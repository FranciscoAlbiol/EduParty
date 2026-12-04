extends Node2D

var players_finished : int = 0
var total_players : int = 4 # NOTA: CAMBIAR A 4
var modo_prueba : bool = false
var jugadores_preparados : int = 0
var minigame_finished : bool = false
var finished_players : Array[int] = []

signal all_players_finished_minigame(es_prueba: bool)

@onready var escena_tutorial = $TutorialMinijuego
@onready var controlador_tutorial = $TutorialMinijuego/ControladorPantallas
@onready var mensaje_prueba_1 = $MensajePrueba1
@onready var mensaje_prueba_2 = $MensajePrueba2
@onready var mensaje_prueba_3 = $MensajePrueba3
@onready var mensaje_prueba_4 = $MensajePrueba4


func _ready() -> void:
	controlador_tutorial.jugar_pressed.connect(start_minigame)
	controlador_tutorial.prueba_pressed.connect(start_prueba)
	mensaje_prueba_1.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_2.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_3.jugador_preparado.connect(_on_jugador_preparado)
	mensaje_prueba_4.jugador_preparado.connect(_on_jugador_preparado)

	escena_tutorial.show()
	escena_tutorial.process_mode = Node.PROCESS_MODE_INHERIT

	for nodo in get_children(): # desactivar todo menos el tutorial
		if nodo != escena_tutorial:
			nodo.hide()
			nodo.process_mode = Node.PROCESS_MODE_DISABLED

	for minigame in get_minigames():
		if not minigame.minigame_ended.is_connected(check_end_minigame):
			minigame.minigame_ended.connect(check_end_minigame)


func reset_minigame_state() -> void:
	players_finished = 0
	jugadores_preparados = 0
	minigame_finished = false
	finished_players.clear()


func start_minigame() -> void:
	modo_prueba = false
	reset_minigame_state()
	iniciar_escena_minijuego()


func start_prueba() -> void:
	modo_prueba = true
	reset_minigame_state()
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
	var minigames := []

	for nodo in get_children():
		if nodo == escena_tutorial:
			continue

		if nodo.has_signal("minigame_ended"):
			if not minigames.has(nodo):
				minigames.append(nodo)
		else:
			for hijo in nodo.get_children():
				if hijo.has_signal("minigame_ended") and not minigames.has(hijo):
					minigames.append(hijo)

	return minigames


func _on_jugador_preparado(player: int) -> void:
	jugadores_preparados += 1
	print("Jugadores preparados: ", jugadores_preparados)

	if jugadores_preparados >= total_players:
		finalizar_minijuego()


func check_end_minigame(player: int) -> void:
	if minigame_finished:
		return

	if player in finished_players:
		push_warning("Jugador %d ya había terminado el minijuego." % player)
		return

	finished_players.append(player)
	players_finished = finished_players.size()

	if not modo_prueba:
		DataManager.set_player_win_position(player, players_finished)
		print("Posición asignada -> Jugador: ", player, " | Puesto: ", players_finished)

	if players_finished >= total_players:
		print("Everyone finished")
		finalizar_minijuego()
		print("Enviando info al tablero")

	print("Players done: ", players_finished)


func finalizar_minijuego() -> void:
	if minigame_finished:
		return
	
	await MusicPlayer.fade_out()
	
	minigame_finished = true
	print("win_order_minigame final: ", DataManager.win_order_minigame)
	TransicionSlide.play_animation()
	await get_tree().create_timer(0.5).timeout
	
	all_players_finished_minigame.emit(modo_prueba)
