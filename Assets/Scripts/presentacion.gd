extends Node3D

@onready var dialogue_manager: Dialogue_Manager = $Player_Dialogue_Interface
@onready var animacion_personaje: AnimationPlayer = $mr_tablero/AnimationPlayer


func _ready():
	if dialogue_manager.sfx_dialogue_button == null:
		dialogue_manager.sfx_dialogue_button = load("res://Assets/Audio/SonidoBotón.mp3")
	dialogue_manager.get_json("res://Assets/Scripts/dialogo_tablero.json")
	dialogue_manager.texto_iniciado.connect(_on_texto_iniciado)
	dialogue_manager.texto_terminado.connect(_on_texto_terminado)
	
func _on_texto_iniciado():
	animacion_personaje.play("talk",0.3)

func _on_texto_terminado():
	animacion_personaje.play("idle_float",0.3)
	
