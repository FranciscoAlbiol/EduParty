extends Sprite2D

func _ready():
	position = get_viewport_rect().size / 2

	# Escala inicial
	scale = Vector2(0.14, 0.14)

	# Empieza invisible
	modulate.a = 0.0

	# Esperar 10 segundos
	await get_tree().create_timer(10.0).timeout

	# Fade In
	var fade = create_tween()
	fade.tween_property(self, "modulate:a", 1.0, 1.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	# Pop continuo, sin interrupciones
	var pop = create_tween().set_loops()

	pop.tween_property(self, "scale", Vector2(0.17, 0.17), 0.75)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	pop.tween_property(self, "scale", Vector2(0.14, 0.14), 0.75)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
