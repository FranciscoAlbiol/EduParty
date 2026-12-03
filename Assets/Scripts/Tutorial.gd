
extends Node

signal jugar_pressed
signal prueba_pressed

@onready var pantalla_video: Node2D = $Pantallas/PantallaVideo
@onready var pantalla_1: Node2D = $Pantallas/Pantalla1
@onready var pantalla_2 = get_node_or_null("Pantallas/Pantalla2")
@onready var pantalla_controles: Node2D = $Pantallas/PantallaControles
@onready var titulo_tutorial: Sprite2D = $Pantallas/TituloTutorial

@export var tiene_dos_pantallas: bool = true

var ui_audioPlayer : AudioStreamPlayer
@export var sfx_click : AudioStream



func _ready() -> void:
	ui_audioPlayer = AudioStreamPlayer.new()
	ui_audioPlayer.bus = "sfx"
	add_child(ui_audioPlayer)

	
	titulo_tutorial.show()
	pantalla_video.show()
	pantalla_1.hide()
	pantalla_controles.hide()

	if pantalla_2 != null:
		pantalla_2.hide()


# VIDEO -> REGLAS
func _on_boton_reglas_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	titulo_tutorial.show()
	pantalla_video.hide()
	pantalla_1.show()


# PANTALLA 1 -> PANTALLA 2
func _on_boton_siguiente_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	if pantalla_2 == null:
		return

	pantalla_1.hide()
	pantalla_2.show()


# PANTALLA 1 -> CONTROLES (una página)
func _on_boton_controles_1_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	titulo_tutorial.hide()
	pantalla_1.hide()
	pantalla_controles.show()


# PANTALLA 1 -> VIDEO
func _on_boton_atras_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	pantalla_1.hide()
	pantalla_video.show()


# PANTALLA 2 -> PANTALLA 1
func _on_boton_atras_2_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	if pantalla_2 == null:
		return

	pantalla_2.hide()
	pantalla_1.show()


# PANTALLA 2 -> CONTROLES (dos páginas)
func _on_boton_controles_2_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	if pantalla_2 == null:
		return

	titulo_tutorial.hide()
	pantalla_2.hide()
	pantalla_controles.show()


# CONTROLES -> VOLVER A REGLAS
func _on_boton_atras_3_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	titulo_tutorial.show()
	pantalla_controles.hide()

	if tiene_dos_pantallas and pantalla_2 != null:
		pantalla_2.show()
	else:
		pantalla_1.show()


# CONTROLES -> JUGAR
func _on_boton_jugar_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	jugar_pressed.emit()


func _on_boton_prueba_pressed() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	prueba_pressed.emit()
	
func volver_a_controles() -> void:
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	pantalla_video.hide()
	pantalla_1.hide()

	if pantalla_2 != null:
		pantalla_2.hide()

	pantalla_controles.show()
	titulo_tutorial.hide()
