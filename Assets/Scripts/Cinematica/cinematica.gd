
extends AnimationPlayer

signal cinematica_terminada

@onready var tablero = $mr_tablero/AnimationPlayer
@onready var frase = $CanvasLayer/Label
@onready var fondo = $CanvasLayer/CajaDiálogoBocadillo

var escena_a_cambiar = preload("res://Assets/Scenes/customizacion_scene.tscn")

func _ready():
	play("cinematica_aula")
	iniciar_ciclo_tablero()
	


func iniciar_ciclo_tablero():
	frase.hide()
	fondo.hide()

	# Comenzar idle
	tablero.play("idle_float")
	await esperar_fin_de_ciclo("idle_float", 13.0)

	# Comenzar a hablar
	tablero.play("talk")
	mostrar_frase()

	# Hablar al menos 5 segundos y esperar al final del ciclo
	await esperar_fin_de_ciclo("talk", 2.5)

	# Volver a idle desde el principio
	tablero.play("idle_float")
	
	await get_tree().create_timer(2.0).timeout
	# Ocultar diálogo
	frase.hide()
	fondo.hide()

	# Esperar un segundo en idle
	await get_tree().create_timer(2.0).timeout
	await TransicionFundido.play_animation()
	await get_tree().create_timer(1.0).timeout
	# Avisar de que la cinemática ha terminado
	cinematica_terminada.emit()

	# Esperar antes de la transición
	#await get_tree().create_timer(1.0).timeout
	#await TransicionCirculo.play_animation()
	#await get_tree().create_timer(2.0).timeout

	#get_tree().change_scene_to_packed(escena_a_cambiar)


func esperar_fin_de_ciclo(nombre_anim: String, tiempo: float):
	if get_tree() == null:
		return
	
	await get_tree().create_timer(tiempo).timeout

	var anim = tablero.get_animation(nombre_anim)
	var duracion = anim.length
	var posicion = tablero.current_animation_position

	var restante = duracion - fposmod(posicion, duracion)

	if restante > 0.05:
		await get_tree().create_timer(restante).timeout


func mostrar_frase():
	fondo.show()
	frase.show()

	frase.visible_characters = 0

	var tween = create_tween()
	tween.tween_property(
		frase,
		"visible_characters",
		frase.get_total_character_count(),
		3.0
	)
