
extends Node2D

@onready var fraccion_manager: FraccionManager = $FraccionManager
@onready var hud_fracciones: CanvasLayer = $HudFracciones
@onready var mecanica_cortes: MecanicaCortes = $MecanicaCortes
@onready var vista_pieza: VistaPieza2D = $VistaPieza2D

var reinicio_en_curso: bool = false
var transicion_en_curso: bool = true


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

	# Esperar a que termine la animación inicial
	vista_pieza.entrada_inicial_completada.connect(
		_on_entrada_inicial_completada
	)

	# Generar la primera fracción
	fraccion_manager.generar_nueva_fraccion()


# --------------------------------------------------
# CONTROLES DEL JUGADOR
# --------------------------------------------------

func _process(_delta: float) -> void:

	if reinicio_en_curso or transicion_en_curso:
		return

	# Navegación y selección
	if Input.is_action_just_pressed("MANDO1_Arriba"):
		mecanica_cortes.cambiar_seleccion(1)

	elif Input.is_action_just_pressed("MANDO1_Abajo"):
		mecanica_cortes.cambiar_seleccion(-1)

	# Aplicar cortes
	elif Input.is_action_just_pressed("MANDO1_BotonArriba"):
		mecanica_cortes.aplicar_corte(2)

	elif Input.is_action_just_pressed("MANDO1_BotonIzquierda"):
		mecanica_cortes.aplicar_corte(3)

	elif Input.is_action_just_pressed("MANDO1_Cancelar"):
		mecanica_cortes.aplicar_corte(5)

	# Confirmar entrega
	elif Input.is_action_just_pressed("MANDO1_Confirmar"):
		mecanica_cortes.confirmar_entrega()

	# Reiniciar con R2
	elif Input.is_action_just_pressed("MANDO1_R2"):
		_reiniciar_pieza()


# --------------------------------------------------
# ENTRADA INICIAL
# --------------------------------------------------

func _on_entrada_inicial_completada() -> void:

	transicion_en_curso = false


# --------------------------------------------------
# NUEVA FRACCIÓN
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
# SIGUIENTE FRACCIÓN
# --------------------------------------------------

func _on_fraccion_completada() -> void:

	if transicion_en_curso or reinicio_en_curso:
		return

	transicion_en_curso = true

	vista_pieza.animar_siguiente_fraccion(
		null,

		# La pieza anterior ya ha desaparecido
		func():
			fraccion_manager.generar_nueva_fraccion(),

		# La nueva pieza ya ha entrado
		func():
			transicion_en_curso = false
	)


# --------------------------------------------------
# REINICIO R2
# --------------------------------------------------

func _reiniciar_pieza() -> void:

	if reinicio_en_curso or transicion_en_curso:
		return

	reinicio_en_curso = true

	vista_pieza.animar_reinicio(

		# La pieza anterior ya ha desaparecido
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
# MENSAJES
# --------------------------------------------------

func _on_intento_fallido(mensaje: String) -> void:

	print("ERROR: ", mensaje)


func _on_piezas_demasiado_pequenas(mensaje: String) -> void:

	print("AVISO: ", mensaje)
