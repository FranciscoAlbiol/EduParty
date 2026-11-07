
extends Node2D

@onready var fraccion_manager: FraccionManager = $FraccionManager
@onready var hud_fracciones: CanvasLayer = $HudFracciones
@onready var mecanica_cortes: MecanicaCortes = $MecanicaCortes
@onready var vista_pieza: VistaPieza2D = $VistaPieza2D
@onready var plato: Plato2D = $Plato

var reinicio_en_curso: bool = false
var transicion_en_curso: bool = true

# Control de las dos animaciones de la fase 2
var movimiento_alimento_terminado: bool = false
var limpieza_plato_terminada: bool = false


func _ready() -> void:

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

	# Esperar a la entrada inicial
	vista_pieza.entrada_inicial_completada.connect(
		_on_entrada_inicial_completada
	)

	# Generar primera fracción
	fraccion_manager.generar_nueva_fraccion()


# --------------------------------------------------
# CONTROLES
# --------------------------------------------------

func _process(_delta: float) -> void:

	if reinicio_en_curso or transicion_en_curso:
		return

	# Navegación
	if Input.is_action_just_pressed("MANDO1_Arriba"):
		mecanica_cortes.cambiar_seleccion(1)

	elif Input.is_action_just_pressed("MANDO1_Abajo"):
		mecanica_cortes.cambiar_seleccion(-1)

	# Cortes
	elif Input.is_action_just_pressed("MANDO1_BotonArriba"):
		mecanica_cortes.aplicar_corte(2)

	elif Input.is_action_just_pressed("MANDO1_BotonIzquierda"):
		mecanica_cortes.aplicar_corte(3)

	elif Input.is_action_just_pressed("MANDO1_Cancelar"):
		mecanica_cortes.aplicar_corte(5)

	# Confirmar entrega
	elif Input.is_action_just_pressed("MANDO1_Confirmar"):
		mecanica_cortes.confirmar_entrega()

	# Reinicio R2
	elif Input.is_action_just_pressed("MANDO1_R2"):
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
			fraccion_manager.generar_nueva_fraccion(),

		# El alimento nuevo ya ha entrado
		func():
			movimiento_alimento_terminado = true
			_comprobar_fin_transicion()
	)


# --------------------------------------------------
# SINCRONIZAR FINAL DE LAS ANIMACIONES
# --------------------------------------------------

func _comprobar_fin_transicion() -> void:

	if movimiento_alimento_terminado and limpieza_plato_terminada:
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


func _on_piezas_demasiado_pequenas(mensaje: String) -> void:

	print("AVISO: ", mensaje)
