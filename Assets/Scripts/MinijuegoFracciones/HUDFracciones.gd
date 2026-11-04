extends CanvasLayer

@onready var label_numerador: Label = $PanelContainer/VBoxContainer/LabelNumerador
@onready var label_denominador: Label = $PanelContainer/VBoxContainer/LabelDenominador


func actualizar_fraccion(numerador: int, denominador: int) -> void:
	label_numerador.text = str(numerador)
	label_denominador.text = str(denominador)
