
extends Node2D

class_name Cuchillos

@onready var pivot_2: Node2D = $Pivot2
@onready var pivot_3: Node2D = $Pivot3
@onready var pivot_5: Node2D = $Pivot5

@onready var cuchillo_2: Sprite2D = $Pivot2/Cuchillo2
@onready var cuchillo_3: Sprite2D = $Pivot3/Cuchillo3
@onready var cuchillo_5: Sprite2D = $Pivot5/Cuchillo5

@onready var destino_corte: Marker2D = $DestinoCorte

var posiciones_iniciales: Dictionary = {}

var cuchillo_activo: Sprite2D = null
var tween_actual: Tween = null

const ANGULO_CORTE := 16.0
const DURACION_GIRO := 0.12

const Z_MESA := 0
const Z_CORTE := 10


func _ready() -> void:

	# Guardamos las posiciones originales de los pivotes.
	posiciones_iniciales[pivot_2] = pivot_2.position
	posiciones_iniciales[pivot_3] = pivot_3.position
	posiciones_iniciales[pivot_5] = pivot_5.position

	# Orden inicial en la mesa.
	pivot_2.z_index = Z_MESA
	pivot_3.z_index = Z_MESA
	pivot_5.z_index = Z_MESA


func mover_a_corte(numero: int) -> void:

	var pivot: Node2D = _obtener_pivot(numero)

	if pivot == null:
		return

	# Esperamos a que termine cualquier movimiento anterior.
	if tween_actual and tween_actual.is_running():
		await tween_actual.finished

	# Si había otro cuchillo activo, lo devolvemos.
	if cuchillo_activo != null:
		await _devolver_cuchillo_activo()

	cuchillo_activo = _obtener_cuchillo(numero)

	# Pasamos el cuchillo al primer plano.
	pivot.z_index = Z_CORTE

	# Movimiento hacia la posición de corte.
	tween_actual = create_tween()
	tween_actual.set_trans(Tween.TRANS_SINE)
	tween_actual.set_ease(Tween.EASE_OUT)

	tween_actual.tween_property(
		pivot,
		"position",
		destino_corte.position,
		0.35
	)

	await tween_actual.finished

	# Realizamos el gesto de corte.
	await realizar_gesto_corte(pivot)

	# Iniciamos el regreso sin esperar a que termine.
	devolver_a_mesa()


func realizar_gesto_corte(pivot: Node2D) -> void:

	tween_actual = create_tween()
	tween_actual.set_trans(Tween.TRANS_SINE)
	tween_actual.set_ease(Tween.EASE_IN_OUT)

	# Giro horario.
	tween_actual.tween_property(
		pivot,
		"rotation_degrees",
		ANGULO_CORTE,
		DURACION_GIRO
	)

	# Regreso a la orientación original.
	tween_actual.tween_property(
		pivot,
		"rotation_degrees",
		0.0,
		DURACION_GIRO
	)

	await tween_actual.finished


func devolver_a_mesa() -> void:

	if cuchillo_activo == null:
		return

	if tween_actual and tween_actual.is_running():
		await tween_actual.finished

	await _devolver_cuchillo_activo()


func _devolver_cuchillo_activo() -> void:

	var cuchillo: Sprite2D = cuchillo_activo

	if cuchillo == null:
		return

	var pivot: Node2D = cuchillo.get_parent() as Node2D
	var posicion: Vector2 = posiciones_iniciales[pivot]

	tween_actual = create_tween()
	tween_actual.set_trans(Tween.TRANS_SINE)
	tween_actual.set_ease(Tween.EASE_IN_OUT)

	tween_actual.tween_property(
		pivot,
		"position",
		posicion,
		0.35
	)

	await tween_actual.finished

	# Recuperamos el orden de dibujo de la mesa.
	pivot.z_index = Z_MESA

	cuchillo_activo = null


func _obtener_cuchillo(numero: int) -> Sprite2D:

	match numero:
		2:
			return cuchillo_2
		3:
			return cuchillo_3
		5:
			return cuchillo_5

	return null


func _obtener_pivot(numero: int) -> Node2D:

	match numero:
		2:
			return pivot_2
		3:
			return pivot_3
		5:
			return pivot_5

	return null


func prueba_movimiento() -> void:

	await mover_a_corte(2)
	await get_tree().create_timer(0.7).timeout
	await devolver_a_mesa()

	await get_tree().create_timer(0.3).timeout

	await mover_a_corte(3)
	await get_tree().create_timer(0.7).timeout
	await devolver_a_mesa()

	await get_tree().create_timer(0.3).timeout

	await mover_a_corte(5)
	await get_tree().create_timer(0.7).timeout
	await devolver_a_mesa()
