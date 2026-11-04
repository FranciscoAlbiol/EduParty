extends Node2D

@onready var fraccion_manager: FraccionManager = $FraccionManager
@onready var hud_fracciones: CanvasLayer = $HudFracciones


func _ready() -> void:
	fraccion_manager.nueva_fraccion_generada.connect(hud_fracciones.actualizar_fraccion)
	fraccion_manager.generar_nueva_fraccion()
