extends Node3D

@onready var aula_ordenada = $aula_ordenada
@onready var aula_tablero= $aula_tablero
@onready var cinematica = $AnimationPlayer
@onready var path_follow = $Path3D/PathFollow3D

func _ready() -> void:
	aula_ordenada.show()
	aula_tablero.hide()
	cinematica.cinematica_terminada.connect(_on_cinematica_terminada)

func _on_cinematica_terminada():
	aula_ordenada.hide()
	aula_tablero.show()
	path_follow.iniciar_recorrido()
	
