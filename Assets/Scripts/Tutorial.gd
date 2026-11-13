extends Node

@onready var pantalla_video: Node2D = $Fracciones/PantallaVideo
@onready var pantalla_1: Node2D = $Fracciones/Pantalla1
@onready var pantalla_2: Node2D = $Fracciones/Pantalla2
@onready var boton_reglas: TextureButton = $Fracciones/PantallaVideo/BotonReglas

func _ready() -> void:
	pantalla_video.show()
	pantalla_1.hide()
	pantalla_2.hide()
	
func _on_boton_reglas_pressed() -> void:
	pantalla_video.hide()
	pantalla_1.show()

func _on_boton_siguiente_pressed() -> void:
	pantalla_1.hide()
	pantalla_2.show()


func _on_boton_atras_pressed() -> void:
	pantalla_1.hide()
	pantalla_video.show()


func _on_boton_atras_2_pressed() -> void:
	pantalla_2.hide()
	pantalla_1.show()
	
