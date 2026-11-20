extends Control

@export var player: int = 1

@onready var post_it: Sprite2D = $PostIt
@onready var flecha: Sprite2D = $Flecha
@onready var preparado: Label = $Preparado
@onready var esperando: Label = $Esperando

signal jugador_preparado(player: int)

var ya_preparado = false


func _ready() -> void:
	preparado.show()
	esperando.hide()
	post_it.show()
	flecha.show()


func _process(_delta: float) -> void:
	if ya_preparado:
		return

	if Input.is_action_just_pressed("MANDO" + str(player) + "_FlechaArriba"):
		ya_preparado = true

		preparado.hide()
		esperando.show()
		flecha.hide()

		jugador_preparado.emit(player)
