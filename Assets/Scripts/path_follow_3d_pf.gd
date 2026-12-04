extends PathFollow3D

@export var duracion_recorrido: float = 5.0

var recorrido_activo := false
var tiempo_transcurrido := 0.0
var distancia_total: float = 0.0

func _ready():
	MusicPlayer.play_song("ascensor")
	loop = false
	distancia_total = get_parent().curve.get_baked_length()
	iniciar_recorrido()

func _process(delta):
	if not recorrido_activo:
		return

	tiempo_transcurrido += delta

	var progreso = clampf(tiempo_transcurrido / duracion_recorrido, 0.0, 1.0)

	# Ease Out: empieza rápido y termina despacio.
	var progreso_suavizado = 1.0 - pow(1.0 - progreso, 3.0)

	progress = progreso_suavizado * distancia_total

	if progreso >= 1.0:
		recorrido_activo = false
		progress = distancia_total

func iniciar_recorrido():
	tiempo_transcurrido = 0.0
	progress = 0.0
	recorrido_activo = true
