
extends Node2D

@export var player = 1

signal minigame_ended(player : int)

@onready var fraccion_manager: FraccionManager = $FraccionManager
@onready var hud_fracciones: Control = $HudFracciones
@onready var mecanica_cortes: MecanicaCortes = $MecanicaCortes
@onready var vista_pieza: VistaPieza2D = $VistaPieza2D
@onready var plato: Plato2D = $ControlPlato/Plato
@onready var cuchillos: Cuchillos = $Cuchillos
@onready var nota_aviso: Control = $NotaAviso
@onready var texto_denominador: Label = $NotaAviso/TextoDenominador
@onready var texto_numerador: Label = $NotaAviso/TextoNumerador
@onready var texto_porciones: Label = $NotaAviso/TextoPorciones
@onready var texto_enhorabuena: Sprite2D = $EnhorabuenaTexto
@onready var barra_hud: Panel = $BarraDivision
@onready var postit: Sprite2D = $Postit

var reinicio_en_curso: bool = false
var transicion_en_curso: bool = true
var juego_completado: bool = false
var accion_cuchillo_en_curso: bool = false
var posicion_final_nota: Vector2

var movimiento_alimento_terminado: bool = false
var limpieza_plato_terminada: bool = false
var controles_activos: bool = false

@export var alimento_pan: AlimentoData
@export var alimento_pizza: AlimentoData
@export var alimento_coca: AlimentoData
@export var alimento_tarta: AlimentoData
@export var alimento_chocolate: AlimentoData

@export_category("Audio")
var music_audioPlayer : AudioStreamPlayer

var ui_audioPlayer : AudioStreamPlayer

@export var sfx_click : AudioStream
@export var sfx_confirm : AudioStream
@export var sfx_cancel : AudioStream
@export var sfx_change_op : AudioStream

var alimentos: Array[AlimentoData] = []
var ronda_actual: int = 0

func bloquear_controles_cuenta_atras() -> void:
	controles_activos = false
	await get_tree().create_timer(3.0).timeout
	controles_activos = true

func _ready() -> void:
	ui_audioPlayer = AudioStreamPlayer.new()
	
	#music_audioPlayer.bus = "Musica"
	add_child(ui_audioPlayer)
	
	MusicPlayer.play_song("minijuego_fracciones")
	
	posicion_final_nota = nota_aviso.position
	_ocultar_mensajes()
	nota_aviso.hide()
	texto_enhorabuena.hide()

	_preparar_alimentos()

	if alimentos.size() != 5:
		push_error("Asignar los AlimentoData.")
		return

	fraccion_manager.nueva_fraccion_generada.connect(
		_on_nueva_fraccion_generada
	)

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

	vista_pieza.entrada_inicial_completada.connect(
		_on_entrada_inicial_completada
	)

	vista_pieza.establecer_alimento(alimentos[0])

	vista_pieza.iniciar_entrada_inicial()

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

func _process(_delta: float) -> void:
	if not controles_activos:
		return

	if reinicio_en_curso or transicion_en_curso or accion_cuchillo_en_curso:
		return

	if Input.is_action_just_pressed("MANDO" + str(player) + "_Arriba"):
		_cambiar_seleccion_y_devolver(1)

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_Abajo"):
		_cambiar_seleccion_y_devolver(-1)

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_BotonArriba"):
		_ejecutar_corte(3)

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_BotonIzquierda"):
		_ejecutar_corte(2)

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_Cancelar"):
		_ejecutar_corte(5)

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_Confirmar"):
		_confirmar_entrega_con_cuchillo()

	elif Input.is_action_just_pressed("MANDO" + str(player) + "_R2"):
		_reiniciar_con_cuchillo()

func _ejecutar_corte(numero: int) -> void:
	ui_audioPlayer.stream = sfx_click
	
	if accion_cuchillo_en_curso:
		return
		
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	await cuchillos.mover_a_corte(numero)

	mecanica_cortes.aplicar_corte(numero)

	accion_cuchillo_en_curso = false


func _cambiar_seleccion_y_devolver(direccion: int) -> void:
	ui_audioPlayer.stream = sfx_change_op
	ui_audioPlayer.play()
	
	if accion_cuchillo_en_curso:
		return
		
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	mecanica_cortes.cambiar_seleccion(direccion)

	await cuchillos.devolver_a_mesa()

	accion_cuchillo_en_curso = false


func _confirmar_entrega_con_cuchillo() -> void:
	ui_audioPlayer.stream = sfx_confirm
	accion_cuchillo_en_curso = true

	await cuchillos.devolver_a_mesa()

	mecanica_cortes.confirmar_entrega()

	accion_cuchillo_en_curso = false


func _reiniciar_con_cuchillo() -> void:
	ui_audioPlayer.stream = sfx_cancel
	ui_audioPlayer.play()
	
	_ocultar_nota()

	accion_cuchillo_en_curso = true

	await cuchillos.devolver_a_mesa()

	accion_cuchillo_en_curso = false

	_reiniciar_pieza()

func _on_entrada_inicial_completada() -> void:

	transicion_en_curso = false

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

func _on_fraccion_actualizada(
	porciones_seleccionadas: int,
	total_porciones: int
) -> void:

	vista_pieza.actualizar_vista(
		porciones_seleccionadas,
		total_porciones
	)

func _on_fraccion_completada() -> void:

	if transicion_en_curso or reinicio_en_curso:
		return

	transicion_en_curso = true

	vista_pieza.animar_entrega(
		plato,
		mecanica_cortes.porciones_seleccionadas,

		func():
			_iniciar_fase_descartes()
	)

func _iniciar_fase_descartes() -> void:

	movimiento_alimento_terminado = false
	limpieza_plato_terminada = false

	plato.limpiar_y_reiniciar(
		func():
			limpieza_plato_terminada = true
			_comprobar_fin_transicion()
	)

	vista_pieza.animar_siguiente_fraccion(
		null,

		func():
			avanzar_ronda(),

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

func _comprobar_fin_transicion() -> void:

	if movimiento_alimento_terminado and limpieza_plato_terminada:

		if juego_completado:
			transicion_en_curso = true
			ui_audioPlayer.stream = sfx_confirm
			ui_audioPlayer.play()
			
			print("Fin de la partida.")
			hud_fracciones.hide()
			barra_hud.hide()
			postit.hide()
			await _mostrar_mensaje_animado(texto_enhorabuena)
			minigame_ended.emit(player)
			return

		transicion_en_curso = false

func _reiniciar_pieza() -> void:

	if reinicio_en_curso or transicion_en_curso:
		return

	reinicio_en_curso = true

	vista_pieza.animar_reinicio(

		func():
			mecanica_cortes.iniciar_nueva_pieza(
				fraccion_manager.numerador_actual,
				fraccion_manager.denominador_actual
			),

		func():
			reinicio_en_curso = false
	)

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
	

func _mostrar_mensaje_animado(texto: Sprite2D) -> void:

	texto.centered = true
	texto.scale = Vector2(0.5, 0.5)
	texto.show()

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		texto,
		"scale",
		Vector2(1.04, 1.04),
		0.2
	)

	tween.tween_property(
		texto,
		"scale",
		Vector2.ONE,
		0.1
	)
	await tween.finished

	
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
		0.5
	)

	tween.tween_callback(nota_aviso.hide)
