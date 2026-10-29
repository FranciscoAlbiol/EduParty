extends Node2D

signal minigame_ended

const TOTAL_SLOTS = 8

const DATOS_PLANETAS = [
	{"nombre": "Mercurio", "id": 0, "textura": preload("res://Assets/Art/MinijuegoPlanetas/MERCURIO.png")},
	{"nombre": "Venus",    "id": 1, "textura": preload("res://Assets/Art/MinijuegoPlanetas/VENUS.png")},
	{"nombre": "Tierra",   "id": 2, "textura": preload("res://Assets/Art/MinijuegoPlanetas/TIERRA.png")},
	{"nombre": "Marte",    "id": 3, "textura": preload("res://Assets/Art/MinijuegoPlanetas/MARTE.png")},
	{"nombre": "Jupiter",  "id": 4, "textura": preload("res://Assets/Art/MinijuegoPlanetas/JUPITER.png")},
	{"nombre": "Saturno",  "id": 5, "textura": preload("res://Assets/Art/MinijuegoPlanetas/SATURNO.png")},
	{"nombre": "Urano",    "id": 6, "textura": preload("res://Assets/Art/MinijuegoPlanetas/URANO.png")},
	{"nombre": "Neptuno",  "id": 7, "textura": preload("res://Assets/Art/MinijuegoPlanetas/NEPTUNO.png")},
]

var escena_planeta = preload("res://Assets/Scenes/MinijuegoPlanetas/planeta.tscn")

@onready var orbitas = $Orbitas
@onready var garra = $Garra
@onready var grab_point = $Garra/GrabPoint
@onready var contenedor_planetas = $Planetas

var indice_seleccionado: int = 0
var planetas_en_slots = {} 
var planeta_agarrado: Node2D = null
var ocupado: bool = false
var altura_reposo_y: float = 0.0

func _ready():
	#altura garra
	altura_reposo_y = garra.global_position.y
	
	generar_y_mezclar_planetas()
	mover_garra_a_slot(indice_seleccionado, false)

func _process(_delta):
	if ocupado:
		return

	if Input.is_action_just_pressed("mover_derecha"):
		indice_seleccionado = wrapi(indice_seleccionado + 1, 0, TOTAL_SLOTS)
		mover_garra_a_slot(indice_seleccionado, true)
	elif Input.is_action_just_pressed("mover_izquierda"):
		indice_seleccionado = wrapi(indice_seleccionado - 1, 0, TOTAL_SLOTS)
		mover_garra_a_slot(indice_seleccionado, true)

	if Input.is_action_just_pressed("confirmar"):
		ejecutar_bajada_y_subida()

func mover_garra_a_slot(slot_idx: int, animado: bool = true):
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
	var datos_mezclados = DATOS_PLANETAS.duplicate()
	datos_mezclados.shuffle()
	
	for i in range(TOTAL_SLOTS):
		var slot = orbitas.get_child(i)
		var datos = datos_mezclados[i]
		
		var nuevo_planeta = escena_planeta.instantiate()
		contenedor_planetas.add_child(nuevo_planeta)
		
		nuevo_planeta.configurar(datos["nombre"], datos["id"], datos["textura"])
		nuevo_planeta.global_position = slot.global_position
		planetas_en_slots[i] = nuevo_planeta

func comprobar_victoria():
	for i in range(TOTAL_SLOTS):
		var planeta = planetas_en_slots.get(i)
		if planeta == null or planeta.id_correcto != i:
			return
			
	print("¡ENHORABUENA! Has ordenado los planetas")
	minigame_ended.emit()
	
