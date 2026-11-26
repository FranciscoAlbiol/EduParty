
class_name Plato2D
extends Sprite2D

var tween_plato: Tween
var limpieza_en_curso: bool = false

var posicion_inicial: Vector2

@export var usar_tamano_cuadrante: bool = false
@export var tamano_cuadrante: Vector2 = Vector2(576, 324)

func obtener_tamano_pantalla() -> Vector2:
	if usar_tamano_cuadrante:
		return tamano_cuadrante
	return get_viewport_rect().size


func _ready() -> void:
	posicion_inicial = position

func recibir_trozos(
	trozos: Array[Polygon2D],
	on_completado: Callable = Callable()
) -> void:

	if trozos.is_empty():
		if on_completado.is_valid():
			on_completado.call()
		return

	var tween := create_tween()
	tween.set_parallel(true)

	for i in range(trozos.size()):

		var trozo: Polygon2D = trozos[i]

		var transformacion_global: Transform2D = trozo.global_transform

		var padre_anterior := trozo.get_parent()

		if padre_anterior:
			padre_anterior.remove_child(trozo)

		add_child(trozo)

		trozo.global_transform = transformacion_global

		var destino: Vector2 = _obtener_posicion_destino(i, trozos.size())

		var rotacion_destino: float = deg_to_rad(
			float((i * 73) % 51 - 25)
		)

		var duracion: float = 0.55 + float(i % 3) * 0.08

		tween.tween_property(
			trozo,
			"position",
			destino,
			duracion
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

		tween.tween_property(
			trozo,
			"rotation",
			rotacion_destino,
			duracion
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.chain().tween_callback(func():

		if on_completado.is_valid():
			on_completado.call()
	)


func _obtener_posicion_destino(
	indice: int,
	total: int
) -> Vector2:

	if total <= 1:
		return Vector2.ZERO

	var tamano := Vector2(160.0, 110.0)

	if texture:
		tamano = texture.get_size()

	var radio_x: float = tamano.x * 0.14
	var radio_y: float = tamano.y * 0.14

	var angulo: float = (
		TAU * float(indice) / float(total)
	)

	var desplazamiento := Vector2(
		cos(angulo) * radio_x + 200,
		sin(angulo) * radio_y
	)

	desplazamiento.x += float((indice * 17) % 7 - 3)
	desplazamiento.y += float((indice * 11) % 7 - 3)

	return desplazamiento


func limpiar_y_reiniciar(on_completado: Callable = Callable()) -> void:
	if limpieza_en_curso:
		return

	limpieza_en_curso = true

	if tween_plato and tween_plato.is_running():
		tween_plato.kill()

	var alto_pantalla: float = obtener_tamano_pantalla().y

	tween_plato = create_tween()

	tween_plato.tween_property(
		self,
		"position:y",
		posicion_inicial.y - alto_pantalla,
		0.4
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	tween_plato.tween_callback(func():
		for hijo in get_children():
			if hijo is Polygon2D:
				hijo.queue_free()
	)

	tween_plato.tween_property(
	self,
	"position",
	posicion_inicial,
	0.6
).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween_plato.tween_callback(func():
		limpieza_en_curso = false

		if on_completado.is_valid():
			on_completado.call()
	)
