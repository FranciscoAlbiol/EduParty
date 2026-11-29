extends AnimationPlayer

@onready var tablero = $mr_tablero/AnimationPlayer

func _ready():
	
	play("cinematica_aula")
	tablero.play("idle_float")
