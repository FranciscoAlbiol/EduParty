extends Panel

@export var player : int = 1

func _ready() -> void:
	var color_marco: Color
	color_marco = DataManager.get_player_color(player)
	cambiar_color_borde(color_marco)

func cambiar_color_borde(color_marco: Color):
	var estilo = get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if estilo:
		estilo.border_color = color_marco
		add_theme_stylebox_override("panel", estilo)

	
	
	
