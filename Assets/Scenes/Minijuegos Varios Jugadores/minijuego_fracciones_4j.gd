extends Node2D

func _ready() -> void:
	#esto es para solucionar que no coja el tamaño del viewport
	for minijuego in get_children():
		var vista = minijuego.get_node_or_null("VistaPieza2D")
		var plato = minijuego.get_node_or_null("ControlPlato/Plato")

		if vista:
			vista.usar_tamano_cuadrante = true

		if plato:
			plato.usar_tamano_cuadrante = true
