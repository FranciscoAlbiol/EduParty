extends Node2D
class_name Minijuego_Planetas

signal minigame_ended(player : int)

const TOTAL_SLOTS = 8



@export var planet_data : Array[Planeta_data] = []
@export var player : int = 1
@export var usar_tamano_cuadrante: bool = false
@export var tamano_cuadrante: Vector2 = Vector2(576, 324)

@export_category("Audio")
var music_audioPlayer : AudioStreamPlayer

var ui_audioPlayer : AudioStreamPlayer

@export var sfx_click : AudioStream
@export var sfx_confirm : AudioStream
@export var sfx_cancel : AudioStream
@export var sfx_change_op : AudioStream

func obtener_tamano_pantalla() -> Vector2:
	if usar_tamano_cuadrante:
		return tamano_cuadrante
	return get_viewport().get_visible_rect().size

var escena_planeta = preload("res://Assets/Scenes/MinijuegoPlanetas/planeta.tscn")

@onready var orbitas = $Cuadrante/Orbitas
@onready var garra = $Cuadrante/Garra
@onready var grab_point = $Cuadrante/Garra/GrabPoint
@onready var contenedor_planetas = $Cuadrante/Planetas
@onready var label_planeta: Label = $Cuadrante/ControlLabel/NombrePlaneta
@onready var control_label: Control = $Cuadrante/ControlLabel
@onready var texto_enhorabuena: Sprite2D = $Cuadrante/EnhorabuenaTexto

const OPACIDAD_LABEL := 0.4
const OPACIDAD_LABEL_AGARRADO := 1.0
const ALTURA_LABEL := 0.65

var indice_seleccionado: int = 0
var planetas_en_slots = {} 
var planeta_agarrado: Node2D = null
var ocupado: bool = false
var altura_reposo_y: float = 0.0
var minijuego_terminado: bool = false
var controles_activos: bool = false

func bloquear_controles_cuenta_atras() -> void:
	controles_activos = false
	await get_tree().create_timer(3.0).timeout
	controles_activos = true

func _ready():
	#altura garra
	altura_reposo_y = garra.global_position.y
	texto_enhorabuena.hide()
	generar_y_mezclar_planetas()
	mover_garra_a_slot(indice_seleccionado, false)
	label_planeta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_planeta.modulate.a = OPACIDAD_LABEL
	
	ui_audioPlayer = AudioStreamPlayer.new()
	
	#music_audioPlayer.bus = "Musica"
	add_child(ui_audioPlayer)
	
	MusicPlayer.play_song("minijuego_planetas")
	

func _process(_delta):
	if minijuego_terminado:
		return
		
	actualizar_label_planeta()
	
	if not controles_activos:
		return
	
	if ocupado:
		return

	if Input.is_action_just_pressed("MANDO" + str(player) + "_Derecha"):
		indice_seleccionado = wrapi(indice_seleccionado + 1, 0, TOTAL_SLOTS)
		mover_garra_a_slot(indice_seleccionado, true)
	elif Input.is_action_just_pressed("MANDO" + str(player) + "_Izquierda"):
		indice_seleccionado = wrapi(indice_seleccionado - 1, 0, TOTAL_SLOTS)
		mover_garra_a_slot(indice_seleccionado, true)

	if Input.is_action_just_pressed("MANDO" + str(player) + "_Confirmar"):
		ejecutar_bajada_y_subida()

func mover_garra_a_slot(slot_idx: int, animado: bool = true):
	if ui_audioPlayer:
		ui_audioPlayer.stream = sfx_change_op
		ui_audioPlayer.play()
	
	var slot_destino = orbitas.get_child(slot_idx)
	var pos_x_destino = slot_destino.global_position.x
	
	if animado:
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(garra, "global_position:x", pos_x_destino, 0.25)
	else:
		garra.global_position.x = pos_x_destino

func ejecutar_bajada_y_subida():
	var slot_actual = orbitas.get_child(indice_seleccionado)
	var planeta_en_slot = planetas_en_slots.get(indice_seleccionado, null)
	
	ocupado = true
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	var offset_grab = grab_point.global_position - garra.global_position
	var pos_garra_bajada_y = slot_actual.global_position.y - offset_grab.y

	#baja
	tween.tween_property(garra, "global_position:y", pos_garra_bajada_y, 0.4)
	#agarra
	tween.tween_callback(func():
		if planeta_agarrado == null:
			if planeta_en_slot != null:
				agarrar_planeta(indice_seleccionado, planeta_en_slot)
		else:
			intercambiar_planeta(indice_seleccionado, planeta_en_slot)
			comprobar_victoria()
	)
	#sube
	tween.tween_property(garra, "global_position:y", altura_reposo_y, 0.4)
	tween.tween_callback(func(): ocupado = false)

func agarrar_planeta(slot_idx: int, planeta: Node2D):
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	planeta_agarrado = planeta
	planetas_en_slots[slot_idx] = null
	planeta.reparent(grab_point)
	planeta.position = Vector2.ZERO

func intercambiar_planeta(slot_idx: int, planeta_existente: Node2D):
	var slot = orbitas.get_child(slot_idx)
	planeta_agarrado.reparent(contenedor_planetas)
	planeta_agarrado.global_position = slot.global_position
	var planeta_soltado = planeta_agarrado

	if planeta_existente != null:
		planeta_agarrado = planeta_existente
		planeta_agarrado.reparent(grab_point)
		planeta_agarrado.position = Vector2.ZERO
	else:
		planeta_agarrado = null

	planetas_en_slots[slot_idx] = planeta_soltado

func generar_y_mezclar_planetas():
	var datos_mezclados = planet_data.duplicate()
	datos_mezclados.shuffle()
	
	for i in range(TOTAL_SLOTS):
		var slot = orbitas.get_child(i)
		var datos = datos_mezclados[i]
		
		var nuevo_planeta = escena_planeta.instantiate()
		contenedor_planetas.add_child(nuevo_planeta)
		
		nuevo_planeta.configurar(datos.nombre, datos.id, datos.textura)
		nuevo_planeta.global_position = slot.global_position
		planetas_en_slots[i] = nuevo_planeta

func comprobar_victoria():
	for i in range(TOTAL_SLOTS):
		var planeta = planetas_en_slots.get(i)
		if planeta == null or planeta.id_correcto != i:
			return
			
	minijuego_terminado = true		
	print("¡ENHORABUENA! Has ordenado los planetas")
	ui_audioPlayer.stream = sfx_confirm
	ui_audioPlayer.play()
	
	await _mostrar_mensaje_animado(texto_enhorabuena)
	minigame_ended.emit(player)
	
func actualizar_label_planeta():
	var viewport_size = obtener_tamano_pantalla()

	# Altura: 75% de la pantalla
	var posicion_y = viewport_size.y * ALTURA_LABEL

	if planeta_agarrado != null:
		# PLANETA AGARRADO
		label_planeta.text = planeta_agarrado.nombre_planeta
		label_planeta.modulate.a = OPACIDAD_LABEL_AGARRADO

		# Posición del planeta en pantalla
		var posicion_pantalla = control_label.get_global_transform_with_canvas().affine_inverse() * planeta_agarrado.get_global_transform_with_canvas().origin

		# Centrar label en X respecto al planeta
		label_planeta.position = Vector2(
			posicion_pantalla.x - label_planeta.size.x / 2.0,
			posicion_y
		)

	else:
		# PLANETA AL QUE APUNTA LA GARRA
		var planeta = planetas_en_slots.get(indice_seleccionado, null)

		if planeta != null:
			label_planeta.text = planeta.nombre_planeta
		else:
			label_planeta.text = ""

		label_planeta.modulate.a = OPACIDAD_LABEL

		# Posición del marcador de órbita en pantalla
		var slot = orbitas.get_child(indice_seleccionado)
		var posicion_pantalla = control_label.get_global_transform_with_canvas().affine_inverse() * slot.get_global_transform_with_canvas().origin

		# Centrar label en X respecto a la órbita
		label_planeta.position = Vector2(
			posicion_pantalla.x - label_planeta.size.x / 2.0,
			posicion_y
		)
		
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
	
