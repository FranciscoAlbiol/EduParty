extends Node
class_name FraccionManager

signal nueva_fraccion_generada(numerador: int, denominador: int)

#denominadores múltiplos de 2, 3 o 5 y máximo 10
const DENOMINADORES_VALIDOS: Array[int] = [2, 3, 4, 5, 6, 8, 9, 10]

var numerador_actual: int = 0
var denominador_actual: int = 0

func _ready() -> void:
	randomize()

func generar_nueva_fraccion() -> void:
	denominador_actual = DENOMINADORES_VALIDOS.pick_random()
	numerador_actual = randi_range(1, denominador_actual - 1)
	nueva_fraccion_generada.emit(numerador_actual, denominador_actual)
