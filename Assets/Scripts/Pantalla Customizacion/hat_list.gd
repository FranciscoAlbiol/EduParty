extends Node3D

@export var list : Array[Mesh]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.mesh = list[0]

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_right"):
		self.mesh = list[1]
	
	if Input.is_action_just_pressed("ui_left"):
		self.mesh = list[0]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
