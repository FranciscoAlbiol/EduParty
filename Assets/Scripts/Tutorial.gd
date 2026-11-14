extends Node

@onready var pantalla_video: Node2D = $Fracciones/PantallaVideo
@onready var pantalla_1: Node2D = $Fracciones/Pantalla1
@onready var pantalla_2: Node2D = $Fracciones/Pantalla2
@onready var pantalla_controles: Node2D = $Fracciones/PantallaControles
@onready var titulo_tutorial: Sprite2D = $Fracciones/TituloTutorial

func _ready() -> void:
	titulo_tutorial.show()
	pantalla_video.show()
	pantalla_1.hide()
	pantalla_2.hide()
	pantalla_controles.hide()
	
func _on_boton_reglas_pressed() -> void:
	titulo_tutorial.show()
	pantalla_video.hide()
	pantalla_1.show()

func _on_boton_siguiente_pressed() -> void:
	titulo_tutorial.show()
	pantalla_1.hide()
	pantalla_2.show()


func _on_boton_atras_pressed() -> void:
	titulo_tutorial.show()
	pantalla_1.hide()
	pantalla_video.show()


func _on_boton_atras_2_pressed() -> void:
	pantalla_2.hide()
	pantalla_1.show()
	


func _on_boton_controles_pressed() -> void:
	titulo_tutorial.hide()
	pantalla_2.hide()
	pantalla_controles.show()
	


func _on_boton_atras_3_pressed() -> void:
	titulo_tutorial.show()
	pantalla_controles.hide()
	pantalla_2.show()


func _on_boton_jugar_pressed() -> void:
	pass # Replace with function body.
