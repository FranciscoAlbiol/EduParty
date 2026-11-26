extends TextureButton
class_name ColorButton

@export var color : Color
var taken : bool = false

signal color_picked(player : int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#self.connect("pressed", select_color)
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func select_color() -> void:
	#if not taken:
	taken = true
	print(color)
	color_picked.emit(0, color)
	
