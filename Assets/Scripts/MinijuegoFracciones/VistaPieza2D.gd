
class_name VistaPieza2D
extends Node2D

signal entrada_inicial_completada

@export var alimento_actual: AlimentoData
@export var sprite_referencia: Sprite2D
@export var separacion_pixeles: float = 12.0

var textura_alimento: Texture2D
var tipo_corte: GeneradorCortes2D.TipoCorte = GeneradorCortes2D.TipoCorte.RODAJA_1D

var trozos_actuales: Array[Polygon2D] = []

var tween_animacion: Tween
var tween_transicion: Tween

var total_porciones_previo: int = -1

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

	actualizar_vista(0, 1)
	
func iniciar_entrada_inicial() -> void:

	_animar_entrada_desde_derecha()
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

	var cantidad: int = mini(
		cantidad_seleccionada,
		trozos_actuales.size()
	)

	var trozos_entregados: Array[Polygon2D] = []

	# Seleccionar los trozos que se van a entregar
	for i in range(cantidad):

		var trozo: Polygon2D = trozos_actuales[i]

		trozos_entregados.append(trozo)

	# Retirarlos de la lista del alimento principal
	for trozo in trozos_entregados:
		trozos_actuales.erase(trozo)

	# Enviarlos al plato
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

	# Los trozos restantes salen hacia la izquierda
	tween_transicion.tween_property(
		self,
		"position:x",
		posicion_centro.x - ancho_pantalla,
		0.4
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	# La pieza anterior ya está fuera de pantalla
	tween_transicion.tween_callback(func():

		# Eliminar los trozos restantes
		for trozo in trozos_actuales:
			trozo.queue_free()

		trozos_actuales.clear()

		total_porciones_previo = -1

		# Colocar la vista a la derecha
		position = Vector2(
			posicion_centro.x + ancho_pantalla,
			posicion_centro.y
		)

		# Generar la siguiente fracción
		if on_oculto_callback.is_valid():
			on_oculto_callback.call()
		else:
			actualizar_vista(0, 1)
	)

	# Entrada del nuevo alimento
	tween_transicion.tween_property(
		self,
		"position",
		posicion_centro,
		0.45
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Fin de la transición
	tween_transicion.tween_callback(func():

		if on_completado_callback.is_valid():
			on_completado_callback.call()
	)


# --------------------------------------------------
# REINICIO R2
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

	# Salida hacia abajo
	tween_transicion.tween_property(
		self,
		"position:y",
		posicion_centro.y + alto_pantalla,
		0.3
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	# Reconstrucción
	tween_transicion.tween_callback(func():

		total_porciones_previo = -1

		position = Vector2(
			posicion_centro.x,
			posicion_centro.y - alto_pantalla
		)

		if on_oculto_callback.is_valid():
			on_oculto_callback.call()
		else:
			actualizar_vista(0, 1)
	)

	# Entrada desde arriba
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
			tipo_corte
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

		var factor_centrado: float = (
			float(i) - float(n_trozos - 1) / 2.0
		)

		var pos_x: float = factor_centrado * separacion_pixeles

		var pos_y: float = 0.0

		if i < porciones_seleccionadas:
			pos_y = -14.0
			trozo.modulate = Color(1.2, 1.2, 0.9, 1.0)
		else:
			trozo.modulate = Color(1.0, 1.0, 1.0, 1.0)

		var posicion_destino := Vector2(pos_x, pos_y)

		if not es_nuevo_corte:
			trozo.position.x = pos_x

		tween_animacion.tween_property(
			trozo,
			"position",
			posicion_destino,
			0.15
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
