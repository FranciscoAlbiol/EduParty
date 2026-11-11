
extends Node2D

@onready var fraccion_manager: FraccionManager = $FraccionManager
@onready var hud_fracciones: CanvasLayer = $HudFracciones
@onready var mecanica_cortes: MecanicaCortes = $MecanicaCortes
@onready var vista_pieza: VistaPieza2D = $VistaPieza2D
@onready var plato: Plato2D = $Plato
@onready var cuchillos: Cuchillos = $Cuchillos
@onready var nota_aviso: Control = $NotaAviso
@onready var texto_denominador: Label = $NotaAviso/TextoDenominador
@onready var texto_numerador: Label = $NotaAviso/TextoNumerador
@onready var texto_porciones: Label = $NotaAviso/TextoPorciones

var reinicio_en_curso: bool = false
var transicion_en_curso: bool = true
var juego_completado: bool = false
var accion_cuchillo_en_curso: bool = false
var posicion_final_nota: Vector2

# Control de las dos animaciones de la fase 2
var movimiento_alimento_terminado: bool = false
var limpieza_plato_terminada: bool = false

@export var alimento_pan: AlimentoData
@export var alimento_pizza: AlimentoData
@export var alimento_coca: AlimentoData
@export var alimento_tarta: AlimentoData
@export var alimento_chocolate: AlimentoData

var alimentos: Array[AlimentoData] = []
var ronda_actual: int = 0


func _ready() -> void:
	posicion_final_nota = nota_aviso.position
	_ocultar_mensajes()
	nota_aviso.hide()

	_preparar_alimentos()

	if alimentos.size() != 5:
		push_error("Debes asignar los cinco recursos AlimentoData.")
		return

	# Conectar señales del gestor de fracciones
	fraccion_manager.nueva_fraccion_generada.connect(
		_on_nueva_fraccion_generada
	)

	# Conectar señales de la mecánica de cortes
	mecanica_cortes.fraccion_completada.connect(
		_on_fraccion_completada
	)

	mecanica_cortes.intento_fallido.connect(
		_on_intento_fallido
	)

	mecanica_cortes.piezas_demasiado_pequenas.connect(
		_on_piezas_demasiado_pequenas
	)

	mecanica_cortes.fraccion_actualizada.connect(
		_on_fraccion_actualizada
	)

	# Conectar la señal antes de iniciar la animación
	vista_pieza.entrada_inicial_completada.connect(
		_on_entrada_inicial_completada
	)

	# Asignar el primer alimento
	vista_pieza.establecer_alimento(alimentos[0])

	# Iniciar la animación de entrada
	vista_pieza.iniciar_entrada_inicial()

	# Generar la primera fracción
	fraccion_manager.generar_nueva_fraccion()

func _preparar_alimentos() -> void:

	alimentos = [
		alimento_pan,
		alimento_pizza,
		alimento_coca,
		alimento_tarta,
		alimento_chocolate
	]

	ronda_actual = 0

# --------------------------------------------------
# CONTROLES
# --------------------------------------------------

func _process(_delta: float) -> void:

	if reinicio_en_curso or transicion_en_curso or accion_cuchillo_en_curso:
		return

	# Navegación
	if Input.is_action_just_pressed("MANDO1_Arriba"):
		_cambiar_seleccion_y_devolver(1)

	elif Input.is_action_just_pressed("MANDO1_Abajo"):
		_cambiar_seleccion_y_devolver(-1)

	# Cortes
	elif Input.is_action_just_pressed("MANDO1_BotonArriba"):
		_ejecutar_corte(2)

	elif Input.is_action_just_pressed("MANDO1_BotonIzquierda"):
		_ejecutar_corte(3)

	elif Input.is_action_just_pressed("MANDO1_Cancelar"):
		_ejecutar_corte(5)

	# Confirmar entrega
	elif Input.is_action_just_pressed("MANDO1_Confirmar"):
		_confirmar_entrega_con_cuchillo()

	# Reinicio R2
	elif Input.is_action_just_pressed("MANDO1_R2"):
		_reiniciar_con_cuchillo()

func _ejecutar_corte(numero: int) -> void:

	if accion_cuchillo_en_curso:
		return
		
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	await cuchillos.mover_a_corte(numero)

	mecanica_cortes.aplicar_corte(numero)

	accion_cuchillo_en_curso = false


func _cambiar_seleccion_y_devolver(direccion: int) -> void:

	if accion_cuchillo_en_curso:
		return
		
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	mecanica_cortes.cambiar_seleccion(direccion)

	await cuchillos.devolver_a_mesa()

	accion_cuchillo_en_curso = false


func _confirmar_entrega_con_cuchillo() -> void:

	accion_cuchillo_en_curso = true

	await cuchillos.devolver_a_mesa()

	mecanica_cortes.confirmar_entrega()

	accion_cuchillo_en_curso = false


func _reiniciar_con_cuchillo() -> void:
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	await cuchillos.devolver_a_mesa()

	accion_cuchillo_en_curso = false

	_reiniciar_pieza()

# --------------------------------------------------
# ENTRADA INICIAL
# --------------------------------------------------

func _on_entrada_inicial_completada() -> void:

	transicion_en_curso = false


# --------------------------------------------------
# GENERACIÓN DE FRACCIONES
# --------------------------------------------------

func _on_nueva_fraccion_generada(
	numerador: int,
	denominador: int
) -> void:

	hud_fracciones.actualizar_fraccion(
		numerador,
		denominador
	)

	mecanica_cortes.iniciar_nueva_pieza(
		numerador,
		denominador
	)


# --------------------------------------------------
# ACTUALIZACIÓN VISUAL
# --------------------------------------------------

func _on_fraccion_actualizada(
	porciones_seleccionadas: int,
	total_porciones: int
) -> void:

	vista_pieza.actualizar_vista(
		porciones_seleccionadas,
		total_porciones
	)


# --------------------------------------------------
# FASE 1: ENTREGA AL PLATO
# --------------------------------------------------

func _on_fraccion_completada() -> void:

	if transicion_en_curso or reinicio_en_curso:
		return

	transicion_en_curso = true

	# Enviar los trozos seleccionados al plato
	vista_pieza.animar_entrega(
		plato,
		mecanica_cortes.porciones_seleccionadas,

		# Cuando todos los trozos aterrizan
		func():
			_iniciar_fase_descartes()
	)


# --------------------------------------------------
# FASE 2: DESCARTE Y REPOSICIÓN
# --------------------------------------------------

func _iniciar_fase_descartes() -> void:

	movimiento_alimento_terminado = false
	limpieza_plato_terminada = false

	# Limpiar el plato al iniciar el movimiento horizontal
	plato.limpiar_y_reiniciar(
		func():
			limpieza_plato_terminada = true
			_comprobar_fin_transicion()
	)

	# Sacar el alimento restante y generar el siguiente
	vista_pieza.animar_siguiente_fraccion(
		null,

		# El alimento anterior ya ha salido
		func():
			avanzar_ronda(),

		# El alimento nuevo ya ha entrado
		func():
			movimiento_alimento_terminado = true
			_comprobar_fin_transicion()
	)

func avanzar_ronda() -> void:

	ronda_actual += 1

	if ronda_actual >= alimentos.size():

		juego_completado = true
		print("¡Juego completado!")

		return

	vista_pieza.establecer_alimento(
		alimentos[ronda_actual]
	)

	fraccion_manager.generar_nueva_fraccion()

# --------------------------------------------------
# SINCRONIZAR FINAL DE LAS ANIMACIONES
# --------------------------------------------------

func _comprobar_fin_transicion() -> void:

	if movimiento_alimento_terminado and limpieza_plato_terminada:

		if juego_completado:
			transicion_en_curso = true
			print("Fin de la partida.")
			return

		transicion_en_curso = false


# --------------------------------------------------
# REINICIO R2
# --------------------------------------------------

func _reiniciar_pieza() -> void:

	if reinicio_en_curso or transicion_en_curso:
		return

	reinicio_en_curso = true

	vista_pieza.animar_reinicio(

		# La pieza anterior ya ha salido
		func():
			mecanica_cortes.iniciar_nueva_pieza(
				fraccion_manager.numerador_actual,
				fraccion_manager.denominador_actual
			),

		# La pieza reiniciada ya ha entrado
		func():
			reinicio_en_curso = false
	)


# --------------------------------------------------
# ERRORES Y AVISOS
# --------------------------------------------------

func _on_intento_fallido(mensaje: String) -> void:

	print("ERROR: ", mensaje)

	texto_denominador.hide()
	texto_numerador.hide()
	texto_porciones.hide()

	if mecanica_cortes.total_porciones != mecanica_cortes.denominador_objetivo:
		_mostrar_aviso(texto_denominador)
	else:
		_mostrar_aviso(texto_numerador)


func _on_piezas_demasiado_pequenas(mensaje: String) -> void:

	print("AVISO: ", mensaje)

	texto_denominador.hide()
	texto_numerador.hide()
	_mostrar_aviso(texto_porciones)
	
func _ocultar_mensajes() -> void:

	texto_denominador.hide()
	texto_numerador.hide()
	texto_porciones.hide()
	
func _mostrar_mensaje_animado(label: Label) -> void:

	label.pivot_offset = label.size / 2.0
	label.scale = Vector2(0.5, 0.5)
	label.show()

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		label,
		"scale",
		Vector2(1.04, 1.04),
		0.2
	)

	tween.tween_property(
		label,
		"scale",
		Vector2.ONE,
		0.1
	)
	
func _mostrar_aviso(label: Label) -> void:
	_ocultar_mensajes()

	label.show()
	nota_aviso.show()

	nota_aviso.position.x = -600
	nota_aviso.position.y = posicion_final_nota.y

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		nota_aviso,
		"position",
		posicion_final_nota,
		0.8
	)


func _ocultar_nota() -> void:
	if not nota_aviso.visible:
		return

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(
		nota_aviso,
		"position:x",
		-600,
		0.8
	)

	tween.tween_callback(nota_aviso.hide)
