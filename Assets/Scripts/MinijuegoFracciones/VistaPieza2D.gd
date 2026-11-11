
class_name VistaPieza2D
extends Node2D

signal entrada_inicial_completada

@export var alimento_actual: AlimentoData
@export var sprite_referencia: Sprite2D
@export var separacion_pixeles: float = 12.0

const SEPARACION_SELECCION_CIRCULAR: float = 14.0
const SEPARACION_SELECCION_REJILLA: float = 14.0


var textura_alimento: Texture2D
var tipo_corte: GeneradorCortes2D.TipoCorte = GeneradorCortes2D.TipoCorte.RODAJA_1D

var trozos_actuales: Array[Polygon2D] = []

var tween_animacion: Tween
var tween_transicion: Tween

var total_porciones_previo: int = -1

# Distribución de los cortes de rejilla.
var grid_columns: int = 1
var grid_rows: int = 1
var siguiente_corte_vertical: bool = true

@onready var posicion_centro: Vector2 = position


func _ready() -> void:

	if sprite_referencia:
		sprite_referencia.visible = false


func establecer_alimento(alimento: AlimentoData) -> void:

	if alimento == null:
		return

	alimento_actual = alimento
	textura_alimento = alimento.textura
	tipo_corte = alimento.tipo_corte

	_reiniciar_distribucion_rejilla()
	total_porciones_previo = -1

	actualizar_vista(0, 1)


func _reiniciar_distribucion_rejilla() -> void:

	grid_columns = 1
	grid_rows = 1
	siguiente_corte_vertical = true


func _actualizar_distribucion_rejilla(
	total_porciones: int
) -> void:

	if tipo_corte != GeneradorCortes2D.TipoCorte.REJILLA_2D:
		return

	# Una pieza nueva o un reinicio.
	if total_porciones_previo <= 0 or total_porciones <= 1:
		_reiniciar_distribucion_rejilla()
		return

	# Calculamos el multiplicador de esta operación.
	if total_porciones_previo > 0:

		var factor: int = int(
			total_porciones / total_porciones_previo
		)

		if factor <= 1:
			return

		if siguiente_corte_vertical:
			grid_columns *= factor
		else:
			grid_rows *= factor

		# La siguiente operación tendrá otra orientación.
		siguiente_corte_vertical = not siguiente_corte_vertical


# --------------------------------------------------
# FASE 1: ENTREGA AL PLATO
# --------------------------------------------------


func animar_entrega(
	plato: Plato2D,
	cantidad_seleccionada: int,
	on_completado: Callable = Callable()
) -> void:

	if tween_animacion and tween_animacion.is_running():
		tween_animacion.kill()

	var trozos_entregados: Array[Polygon2D] = []

	# ------------------------------------------
	# REJILLA: entregar todas las piezas
	# pertenecientes a las celdas seleccionadas
	# ------------------------------------------

	if tipo_corte == GeneradorCortes2D.TipoCorte.REJILLA_2D:

		for trozo in trozos_actuales:

			var indice_celda: int = int(
				trozo.get_meta("indice_celda", -1)
			)

			if indice_celda >= 0 and indice_celda < cantidad_seleccionada:
				trozos_entregados.append(trozo)

	# ------------------------------------------
	# PIZZA Y PAN: comportamiento original
	# ------------------------------------------

	else:

		var cantidad: int = mini(
			cantidad_seleccionada,
			trozos_actuales.size()
		)

		for i in range(cantidad):

			var trozo: Polygon2D = trozos_actuales[i]
			trozos_entregados.append(trozo)

	# ------------------------------------------
	# ELIMINAR LOS TROZOS ENTREGADOS
	# ------------------------------------------

	for trozo in trozos_entregados:
		trozos_actuales.erase(trozo)

	# ------------------------------------------
	# ENTREGAR AL PLATO
	# ------------------------------------------

	plato.recibir_trozos(
		trozos_entregados,
		func():
			if on_completado.is_valid():
				on_completado.call()
	)



# --------------------------------------------------
# FASE 2: DESCARTE Y SIGUIENTE FRACCIÓN
# --------------------------------------------------

func animar_siguiente_fraccion(
	nueva_textura: Texture2D = null,
	on_oculto_callback: Callable = Callable(),
	on_completado_callback: Callable = Callable()
) -> void:

	if tween_transicion and tween_transicion.is_running():
		tween_transicion.kill()

	if tween_animacion and tween_animacion.is_running():
		tween_animacion.kill()

	if nueva_textura:
		textura_alimento = nueva_textura

	var ancho_pantalla: float = get_viewport_rect().size.x

	tween_transicion = create_tween()

	tween_transicion.tween_property(
		self,
		"position:x",
		posicion_centro.x - ancho_pantalla,
		0.4
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	tween_transicion.tween_callback(func():

		for trozo in trozos_actuales:
			trozo.queue_free()

		trozos_actuales.clear()

		total_porciones_previo = -1
		_reiniciar_distribucion_rejilla()

		position = Vector2(
			posicion_centro.x + ancho_pantalla,
			posicion_centro.y
		)

		if on_oculto_callback.is_valid():
			on_oculto_callback.call()
		else:
			actualizar_vista(0, 1)
	)

	tween_transicion.tween_property(
		self,
		"position",
		posicion_centro,
		0.45
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween_transicion.tween_callback(func():

		if on_completado_callback.is_valid():
			on_completado_callback.call()
	)


# --------------------------------------------------
# REINICIO
# --------------------------------------------------

func animar_reinicio(
	on_oculto_callback: Callable = Callable(),
	on_completado_callback: Callable = Callable()
) -> void:

	if tween_transicion and tween_transicion.is_running():
		tween_transicion.kill()

	if tween_animacion and tween_animacion.is_running():
		tween_animacion.kill()

	var alto_pantalla: float = get_viewport_rect().size.y

	tween_transicion = create_tween()

	tween_transicion.tween_property(
		self,
		"position:y",
		posicion_centro.y + alto_pantalla,
		0.3
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	tween_transicion.tween_callback(func():

		total_porciones_previo = -1
		_reiniciar_distribucion_rejilla()

		position = Vector2(
			posicion_centro.x,
			posicion_centro.y - alto_pantalla
		)

		if on_oculto_callback.is_valid():
			on_oculto_callback.call()
		else:
			actualizar_vista(0, 1)
	)

	tween_transicion.tween_property(
		self,
		"position",
		posicion_centro,
		0.4
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween_transicion.tween_callback(func():

		if on_completado_callback.is_valid():
			on_completado_callback.call()
	)


# --------------------------------------------------
# ENTRADA INICIAL
# --------------------------------------------------

func _animar_entrada_desde_derecha() -> void:

	var ancho_pantalla: float = get_viewport_rect().size.x

	position = Vector2(
		posicion_centro.x + ancho_pantalla,
		posicion_centro.y
	)

	tween_transicion = create_tween()

	tween_transicion.tween_property(
		self,
		"position",
		posicion_centro,
		0.6
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween_transicion.tween_callback(func():
		entrada_inicial_completada.emit()
	)


func iniciar_entrada_inicial() -> void:

	_animar_entrada_desde_derecha()


# --------------------------------------------------
# ACTUALIZACIÓN DE PIEZAS
# --------------------------------------------------

func actualizar_vista(
	porciones_seleccionadas: int,
	total_porciones: int
) -> void:

	var es_nuevo_corte: bool = (
		total_porciones != total_porciones_previo
	)

	if es_nuevo_corte:
		_actualizar_distribucion_rejilla(total_porciones)

	total_porciones_previo = total_porciones

	var escala_deseada := Vector2.ONE

	if sprite_referencia:
		escala_deseada = sprite_referencia.scale

	if es_nuevo_corte or trozos_actuales.is_empty():

		for trozo in trozos_actuales:
			trozo.queue_free()

		trozos_actuales.clear()

		trozos_actuales = GeneradorCortes2D.generar_trozos(
			textura_alimento,
			total_porciones,
			tipo_corte,
			grid_columns,
			grid_rows
		)

		for trozo in trozos_actuales:
			trozo.scale = escala_deseada
			add_child(trozo)

	if trozos_actuales.is_empty():
		return

	if tween_animacion and tween_animacion.is_running():
		tween_animacion.kill()

	tween_animacion = create_tween().set_parallel(true)

	var n_trozos: int = trozos_actuales.size()

	for i in range(n_trozos):

		var trozo: Polygon2D = trozos_actuales[i]

		trozo.scale = escala_deseada

		var posicion_destino := Vector2.ZERO

		# ------------------------------------------
		# PIZZA: DESPLAZAMIENTO RADIAL
		# ------------------------------------------

		if tipo_corte == GeneradorCortes2D.TipoCorte.CIRCULAR:

			var direccion: Vector2 = trozo.get_meta(
				"direccion_radial",
				Vector2.ZERO
			)

			var distancia: float = separacion_pixeles

			if i < porciones_seleccionadas:

				distancia += SEPARACION_SELECCION_CIRCULAR

				trozo.modulate = Color(1.2, 1.2, 0.9, 1.0)

			else:
				trozo.modulate = Color.WHITE

			posicion_destino = direccion * distancia

		# ------------------------------------------
		# COCA Y CHOCOLATE: REJILLA
		# ------------------------------------------

		elif tipo_corte == GeneradorCortes2D.TipoCorte.REJILLA_2D:

			var fila: int = int(
				trozo.get_meta("fila_rejilla", 0)
			)

			var columna: int = int(
				trozo.get_meta("columna_rejilla", 0)
			)

			var centro_original: Vector2 = trozo.get_meta(
				"centro_celda_local",
				Vector2.ZERO
			)

			var ancho_celda: float = float(
				trozo.get_meta("ancho_celda", 0.0)
			)

			var alto_celda: float = float(
				trozo.get_meta("alto_celda", 0.0)
			)

			# Separación entre centros de las celdas.
			var paso_x: float = (
				ancho_celda * escala_deseada.x
				+ separacion_pixeles
			)

			var paso_y: float = (
				alto_celda * escala_deseada.y
				+ separacion_pixeles
			)

			# Posición de cada celda en la cuadrícula.
			var centro_destino := Vector2(
				(
					float(columna)
					- float(grid_columns - 1) / 2.0
				) * paso_x,

				(
					float(fila)
					- float(grid_rows - 1) / 2.0
				) * paso_y
			)

			# Corregimos su posición original.
			posicion_destino = (
				centro_destino
				- centro_original * escala_deseada
			)


			var indice_celda: int = int(
				trozo.get_meta("indice_celda", -1)
			)

			if indice_celda >= 0 and indice_celda < porciones_seleccionadas:
				posicion_destino.y -= SEPARACION_SELECCION_REJILLA
				trozo.modulate = Color(1.2, 1.2, 0.9, 1.0)
			else:
				trozo.modulate = Color.WHITE


		# ------------------------------------------
		# PAN: DESPLAZAMIENTO ORIGINAL
		# ------------------------------------------

		else:

			var factor_centrado: float = (
				float(i) - float(n_trozos - 1) / 2.0
			)

			var pos_x: float = (
				factor_centrado * separacion_pixeles
			)

			var pos_y: float = 0.0

			if i < porciones_seleccionadas:

				pos_y = -14.0

				trozo.modulate = Color(1.2, 1.2, 0.9, 1.0)

			else:
				trozo.modulate = Color.WHITE

			posicion_destino = Vector2(pos_x, pos_y)

		if es_nuevo_corte:
			trozo.position = Vector2.ZERO

		tween_animacion.tween_property(
			trozo,
			"position",
			posicion_destino,
			0.15
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
