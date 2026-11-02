extends Node3D

@export var players : Array [MeshInstance3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var my_label = Label.new()
	my_label.text = "J1"
	$CanvasLayer/UI.add_child(my_label)
	my_label.position = $"CanvasLayer/UI/Botones color/ColorRect".global_position
	$"CanvasLayer/UI/Botones color/ColorRect".grab_focus()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	pass

func change_player_color(player : int, color : Color) :
	var current_player = players[player]
	
	var mat = current_player.get_active_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = color
	
