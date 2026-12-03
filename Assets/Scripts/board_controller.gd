extends Node

var current_player : Node3D
var current_turn : int = 1

var load_minigame_next = false

var dice_thrown_this_turn = false

var volver_a_controles_al_cargar := false

var minigame_index : int = -1 #OG : -1

@export_group("Game Objects")
@export var camera_3d : Camera3D
@export var dice : Node3D

@export_group("Players")
@export var players : Array[Node3D] = []
var current_player_positions : Array[int]
var current_position : int

@export_group("Minigames")
@export var minigames : Array[String] = [] #esto, en algun punto, moverlo a un "data" autoload
var ranking
var active_minigame


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	preload("res://Assets/Scenes/Minijuegos Varios Jugadores/minijuego_fracciones_4j.tscn")
	preload("res://Assets/Scenes/Minijuegos Varios Jugadores/minijuego_planetas_4j.tscn")
	preload("res://Assets/Scenes/Minijuegos Varios Jugadores/ranking.tscn")
	
	
	if players.size() <= 0:
		print("Tonto culo no tenemos jugadores")
		return
	
	for i in range(players.size()):
		current_player_positions.append(0)
	
	current_player = players[0]
	current_position = current_player_positions[0]
	print(current_position)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start_new_turn() -> Node3D:
	if current_turn > 0 and current_turn % players.size() == 0:
		print("All players had their turn. Loading minigame!")
		trigger_minigame()
		return current_player
		
	var player_index = current_turn % players.size()
	current_player = players[player_index]
	current_position = current_player_positions[player_index]
	
	camera_3d.target = current_player
	dice.position = current_player.global_position + Vector3(0, 3, 0)
	
	current_turn += 1
	print("INICIO: Jugador ", player_index, ", posicion ", current_player_positions[player_index]
		, ", turno ", current_turn)
	
	return current_player


func trigger_minigame():
	TransicionSlide.play_animation()
	await get_tree().create_timer(0.2).timeout 
	
	self.process_mode = Node.PROCESS_MODE_DISABLED
	if not volver_a_controles_al_cargar:
		minigame_index+=1
		if minigame_index>=2:
			var final_scene = load("res://Assets/Scenes/pantalla_final.tscn")
			var scene_final = final_scene.instantiate()
			get_tree().root.add_child(scene_final)
			self.queue_free()
			return
			
			
	var minigame_scene = load(minigames[minigame_index])
	active_minigame = minigame_scene.instantiate()
	get_tree().root.add_child(active_minigame)
	
	if active_minigame.has_signal("all_players_finished_minigame"):
		active_minigame.all_players_finished_minigame.connect(_on_minigame_ended)
		
	#Al acabar una prueba	
	if volver_a_controles_al_cargar:
		active_minigame.controlador_tutorial.volver_a_controles()
		volver_a_controles_al_cargar = false

func _on_minigame_ended(es_prueba: bool):
	print("Minigame finished! Returning to board.")

	if active_minigame:
		active_minigame.queue_free()
		active_minigame = null

	if es_prueba:
		print("Test finished. Reloading minigame.")
		volver_a_controles_al_cargar = true
		trigger_minigame()
		return

	self.process_mode = Node.PROCESS_MODE_INHERIT
	
	#VERSION DE RANKING INSTANCIANDO LA ESCENA
	'''ranking = load("res://Assets/Scenes/Minijuegos Varios Jugadores/ranking.tscn")
	
	ranking = ranking.instantiate()
	camera_3d.add_child(ranking)'''
	
	#VERSION DE RANKING TENIENDOLO SIEMPRE ENCIMA
	'''var ranking_obj = $Camera3D/Ranking
	ranking_obj.set_ranking()
	ranking_obj.visible = true'''
	
	hide_show_scene(false)
	
	var ranking_obj = $Camera3D/Ranking
	ranking_obj.visible = true

	# Keep it safely in front of the camera lens (-Z is forward in Camera3D)
	ranking_obj.position = Vector3(0.0, 0.0, -10.0)
	ranking_obj.rotation = Vector3.ZERO

	# Uniform scale: increase this multiplier until the ranking fits the view
	var view_scale := 10
	ranking_obj.scale = Vector3.ONE * view_scale

	ranking_obj.set_ranking()
	
	
	current_turn = 0
	start_new_turn()

func set_player_position(pos : int):
	var player_index = current_turn - 1 % players.size()
	#current_player_positions[player_index] = pos
	current_player_positions[player_index - 1] = pos
	#print("FINAL: Jugador ", player_index, ", posicion ", current_player_positions[player_index]
	#	, ", turno ", current_turn)
	
func hide_show_scene(show : bool) :
	$EscenarioPrincipal.visible = show
	$Path3D.visible = show
