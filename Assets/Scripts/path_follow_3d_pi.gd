extends PathFollow3D

@export var velocidad: float = 0.05
@export var punto_objetivo: Node3D

@onready var camara: Camera3D = $Camera3D

func _process(delta):
	progress_ratio += velocidad * delta
	camara.look_at(punto_objetivo.global_position)
