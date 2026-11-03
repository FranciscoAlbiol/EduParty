extends Node3D

@export var players : Array [MeshInstance3D]

@export_category("Botones de colores")
@export var color_buttons : Array [ColorButton]
@export var rows : int = 2
@export var columns : int = 6 

# Player 1 (Row 0, Col 0)
var p1_color : ColorButton
var p1_index_x : int = 0
var p1_index_y : int = 0

# Player 2 (Row 0, Col 1)
var p2_color : ColorButton
var p2_index_x : int = 1
var p2_index_y : int = 0

# Player 3 (Row 1, Col 0)
var p3_color : ColorButton
var p3_index_x : int = 0
var p3_index_y : int = 1

# Player 4 (Row 1, Col 1)
var p4_color : ColorButton
var p4_index_x : int = 1
var p4_index_y : int = 1



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	p1_color = color_buttons[p1_index_y * columns + p1_index_x] #rojo
	p2_color = color_buttons[p2_index_y * columns + p2_index_x] #naranja
	p3_color = color_buttons[p3_index_y * columns + p3_index_x] #azul celeste
	p4_color = color_buttons[p4_index_y * columns + p4_index_x] #rosa

	change_player_color(0, p1_color.color)
	change_player_color(1, p2_color.color)
	change_player_color(2, p3_color.color)
	change_player_color(3, p4_color.color)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	var moved = false

	if Input.is_action_just_pressed("MANDO1_Derecha"):
		p1_index_x += 1
		moved = true
	elif Input.is_action_just_pressed("MANDO1_Izquierda"):
		p1_index_x -= 1
		moved = true
	elif Input.is_action_just_pressed("MANDO1_Arriba"):
		p1_index_y -= 1
		moved = true
	elif Input.is_action_just_pressed("MANDO1_Abajo"):
		p1_index_y += 1
		moved = true

	if moved:
		# 1. Keep the player inside the grid bounds (0 to columns-1 and 0 to rows-1)
		p1_index_x = clamp(p1_index_x, 0, columns - 1)
		p1_index_y = clamp(p1_index_y, 0, rows - 1)

	var index = p1_index_y * columns + p1_index_x
	if index >= 0 and index < color_buttons.size():
		p1_color = color_buttons[index]
		change_player_color(0, p1_color.color)
	


func change_player_color(player : int, color : Color) :
	var current_player = players[player]
	
	var mat = current_player.get_active_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = color
	
