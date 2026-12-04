extends PathFollow3D

@export var velocidad: float = 10.0
@export var suavidad_giro: float = 2.0
@export var inclinacion: float = -20.0

@onready var camara: Camera3D = $Camera3D_paneo
var escena_a_cambiar = preload("res://Assets/Scenes/Presentacion.tscn")

var recorrido_activo := false
var rotacion_suavizada: Quaternion
var cambio_escena_iniciado := false

func _ready():
	loop = false
	rotation_mode = PathFollow3D.ROTATION_NONE

	rotacion_suavizada = camara.global_transform.basis.get_rotation_quaternion()

func _process(delta):
	if not recorrido_activo:
		return

	# Avanzar por el recorrido
	progress += velocidad * delta

	var longitud = get_parent().curve.get_baked_length()

	# Calcular tiempo restante
	var tiempo_restante = (longitud - progress) / velocidad

	# Cambiar de escena 2 segundos antes de terminar
	if tiempo_restante <= 2.0 and not cambio_escena_iniciado:
		cambio_escena_iniciado = true
		await TransicionFundido.play_animation()
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_packed(escena_a_cambiar)
		MusicPlayer.play_song("ascensor")
		print("cambio escena")
		return

	if progress >= longitud:
		progress = longitud
		recorrido_activo = false

	# Calcular dirección del recorrido
	var direccion = get_parent().curve.sample_baked(
		progress + 0.1, true
	) - get_parent().curve.sample_baked(
		progress, true
	)

	if direccion.length_squared() > 0.0001:

		var objetivo = Transform3D.IDENTITY.looking_at(
			direccion.normalized(),
			Vector3.UP
		)

		# Aplicar inclinación
		var rotacion_objetivo = (
			objetivo.basis *
			Basis(Vector3.RIGHT, deg_to_rad(inclinacion))
		).get_rotation_quaternion()

		# Suavizar giro
		rotacion_suavizada = rotacion_suavizada.slerp(
			rotacion_objetivo,
			1.0 - exp(-suavidad_giro * delta)
		)

		camara.global_transform = Transform3D(
			Basis(rotacion_suavizada),
			camara.global_position
		)

func iniciar_recorrido():
	recorrido_activo = true
	camara.make_current()
