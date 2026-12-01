
extends AnimationPlayer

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
	
	var leaving_scene = false
	while not leaving_scene:
		# Reproducir idle y esperar a que termine su ciclo
		tablero.play("idle_float")
		await esperar_fin_de_ciclo("idle_float", 13.0)

		# Empezar a hablar y mostrar el diálogo
		tablero.play("talk")
		mostrar_frase()

		# Esperar al menos 5 segundos y terminar el ciclo de talk
		await esperar_fin_de_ciclo("talk", 5.0)

		# Ocultar el diálogo
		frase.hide()
		fondo.hide()
		
		leaving_scene = true
		
	#cambiar de escena
	await get_tree().create_timer(1.0).timeout
	await TransicionCirculo.play_animation()
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_packed(escena_a_cambiar)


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
		4.0
	)
