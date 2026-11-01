extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var my_label = Label.new()
	my_label.text = "J1"
	$CanvasLayer/UI.add_child(my_label)
	my_label.position = $CanvasLayer/UI/GridContainer/ColorRect.global_position

	$CanvasLayer/UI/GridContainer/ColorRect.grab_focus()
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
