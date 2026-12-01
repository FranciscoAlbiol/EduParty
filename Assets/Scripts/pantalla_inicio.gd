extends CanvasLayer

@onready var titulo: Sprite2D = $TituloJuego
@onready var texto: Label = $TextoInicio

var cinematica_escena

func _ready():
	cinematica_escena = preload("res://Assets/Scenes/EscenarioCinematica.tscn")
	
	
	# Título
	titulo.scale = Vector2(0.14, 0.14)
	titulo.modulate.a = 0.0

	# Texto
	texto.modulate.a = 0.0

	# Espera inicial
	await get_tree().create_timer(6.0).timeout

	# Fade del título
	var fade_titulo = create_tween()
	fade_titulo.tween_property(titulo, "modulate:a", 1.0, 1.5)

	# Pop infinito del título
	var pop = create_tween().set_loops(2)

	pop.tween_property(titulo, "scale", Vector2(0.17, 0.17), 0.75)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	pop.tween_property(titulo, "scale", Vector2(0.14, 0.14), 0.75)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	# Esperar antes de mostrar el texto
	await get_tree().create_timer(2.0).timeout

	# Fade del texto inferior
	var fade_texto = create_tween()
	fade_texto.tween_property(texto, "modulate:a", 1.0, 1.0)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
		
		
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		cambiar_escena()

	elif event is InputEventMouseButton and event.pressed:
		cambiar_escena()


func cambiar_escena():
	await TransicionCirculo.play_animation()
	await get_tree().create_timer(2.0).timeout
	print("menu ", Engine.get_process_frames())
	get_tree().change_scene_to_packed(cinematica_escena)
