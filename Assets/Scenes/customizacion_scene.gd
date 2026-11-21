extends Node3D

@export var players : Array [MeshInstance3D]
@onready var start_button : TextureButton = $CanvasLayer/BotonJugar

@export_category("Botones de colores")
@export var color_buttons : Array [ColorButton]
@export var rows : int = 2
@export var columns : int = 12 

@export_category("Jugadores")
@export var menu_gorros : Array [hat_list]

@export_category("Escena a cargar")
@export var main_game_scene : String

# Player 1 (Row 0, Col 0)
var p1_color : ColorButton
var p1_index_x : int = 0
var p1_index_y : int = 0

var p1_locked = false

# Player 2 (Row 0, Col 1)
var p2_color : ColorButton
var p2_index_x : int = 1
var p2_index_y : int = 0

var p2_locked = false

# Player 3 (Row 1, Col 0)
var p3_color : ColorButton
var p3_index_x : int = 2
var p3_index_y : int = 1

var p3_locked = true #deberia ser false pero de momento es true porque solo tengo 2 mandos

# Player 4 (Row 1, Col 1)
var p4_color : ColorButton
var p4_index_x : int = 3
var p4_index_y : int = 1

var p4_locked = true #deberia ser false pero de momento es true porque solo tengo 2 mandos

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	p1_color = color_buttons[p1_index_x] #rojo
	p2_color = color_buttons[p2_index_x] #naranja
	p3_color = color_buttons[p3_index_x] #azul celeste
	p4_color = color_buttons[p4_index_x] #rosa
	
	print(players)

	change_player_color(0, p1_color.color)
	change_player_color(1, p2_color.color)
	change_player_color(2, p3_color.color)
	change_player_color(3, p4_color.color)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	handle_player_input(0, "MANDO1", p1_index_x, p1_index_y)
	handle_player_input(1, "MANDO2", p2_index_x, p2_index_y)
	handle_player_input(2, "MANDO3", p3_index_x, p3_index_y)
	handle_player_input(3, "MANDO4", p4_index_x, p4_index_y)

func handle_player_input(player_id: int, prefix: String, grid_x: int, grid_y: int) -> void:
	
	if Input.is_action_just_pressed(prefix + "_Cancelar"):
		match player_id: #cancelar eleccion
			0:
				if (p1_locked):
					p1_locked = false
					p1_color.offset_transform_position.y += 150
			1:
				if (p2_locked):
					p2_locked = false
					p2_color.offset_transform_position.y += 150
			2:
				if (p3_locked):
					p3_locked = false
					p3_color.offset_transform_position.y += 150
			3:
				if (p4_locked):
					p4_locked = false
					p4_color.offset_transform_position.y += 150
		
		menu_gorros[player_id].hide_show(false)
	
	match player_id: #check if player already picked a color
		0:
			if p1_locked: return
		1:
			if p2_locked: return
		2:
			if p3_locked: return
		3:
			if p4_locked: return
	
	if Input.is_action_just_pressed(prefix + "_Confirmar"):
		match player_id: #cancelar eleccion
			0:
				p1_locked = true
				p1_color.offset_transform_position.y -= 150
				print("Color del jugador ", player_id + 1, ": ", p1_color.color)
			1:
				p2_locked = true
				p2_color.offset_transform_position.y -= 150
				print("Color del jugador ", player_id + 1, ": ", p2_color.color)
			2:
				p3_locked = true
				p3_color.offset_transform_position.y -= 150
				print("Color del jugador ", player_id + 1, ": ", p3_color.color)
			3:
				p4_locked = true
				p4_color.offset_transform_position.y -= 150
				print("Color del jugador ", player_id + 1, ": ", p4_color.color)
		
		menu_gorros[player_id].hide_show(true)
		
		return
	
	var moved = false
	
	if Input.is_action_just_pressed(prefix + "_Derecha"):
		grid_x += 1
		moved = true
	elif Input.is_action_just_pressed(prefix + "_Izquierda"):
		grid_x -= 1
		moved = true
	'''elif Input.is_action_just_pressed(prefix + "_Arriba"):
		grid_y -= 1
		moved = true
	elif Input.is_action_just_pressed(prefix + "_Abajo"):
		grid_y += 1
		moved = true'''

	if moved:
		grid_x = clamp(grid_x, 0, columns - 1)
		grid_y = clamp(grid_y, 0, rows - 1)

		# Save back to your specific variables
		match player_id:
			0:
				p1_index_x = grid_x
				p1_index_y = grid_y
				p1_color = color_buttons[p1_index_x]
			1:
				p2_index_x = grid_x
				p2_index_y = grid_y
				p2_color = color_buttons[p2_index_x]
			2:
				p3_index_x = grid_x
				p3_index_y = grid_y
				p3_color = color_buttons[p3_index_x]
			3:
				p4_index_x = grid_x
				p4_index_y = grid_y
				p4_color = color_buttons[p4_index_x]

		var index = grid_y * columns + grid_x
		if index >= 0 and index < color_buttons.size():
			var selected_color = color_buttons[index]
			change_player_color(player_id, selected_color.color)
		
		return
		

func start_game() :
	print("Empieza el juego !!")
	get_tree().change_scene_to_file(main_game_scene)
	
func change_player_color(player : int, color : Color) :
	DataManager.set_player_color(player + 1, color)
	
	var current_player = players[player]
	if current_player == null:
		return

	var base_mat := current_player.get_active_material(0) as StandardMaterial3D
	if base_mat == null:
		push_warning("No StandardMaterial3D on surface 0 for player %d (%s)" % [player + 1, current_player.name])
		return

	var mat := base_mat.duplicate() as StandardMaterial3D
	print("P", player + 1, " mat id: ", mat.get_instance_id(), " color: ", mat.albedo_color)
	mat.albedo_color = color
	current_player.set_surface_override_material(0, mat)
