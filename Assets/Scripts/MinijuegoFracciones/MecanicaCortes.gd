extends Node
class_name MecanicaCortes

signal fraccion_actualizada(porciones_seleccionadas: int, total_porciones: int)
signal fraccion_completada
signal intento_fallido(mensaje: String)
signal piezas_demasiado_pequenas(mensaje: String)

const MAX_PORCIONES: int = 20

var porciones_seleccionadas: int = 0
var total_porciones: int = 1

var numerador_objetivo: int = 0
var denominador_objetivo: int = 0

func iniciar_nueva_pieza(numerador: int, denominador: int) -> void:
	numerador_objetivo = numerador
	denominador_objetivo = denominador
	
	total_porciones = 1
	porciones_seleccionadas = 0
	
	fraccion_actualizada.emit(porciones_seleccionadas, total_porciones)

func aplicar_corte(factor: int) -> void:
	if not factor in [2, 3, 5]:
		return
	
	var nuevo_total: int = total_porciones * factor
	
	if nuevo_total > MAX_PORCIONES:
		piezas_demasiado_pequenas.emit("Las porciones son demasiado pequeñas. Inténtalo de nuevo.")
		iniciar_nueva_pieza(numerador_objetivo, denominador_objetivo)
		return

	total_porciones = nuevo_total
	porciones_seleccionadas = 0
	
	fraccion_actualizada.emit(porciones_seleccionadas, total_porciones)

func cambiar_seleccion(cantidad: int) -> void:
	porciones_seleccionadas = clampi(porciones_seleccionadas + cantidad, 0, total_porciones)
	fraccion_actualizada.emit(porciones_seleccionadas, total_porciones)



func confirmar_entrega() -> void:

	if total_porciones != denominador_objetivo:
		intento_fallido.emit(
			"El número de porciones cortadas no coincide con el denominador."
		)
		return

	if porciones_seleccionadas != numerador_objetivo:
		intento_fallido.emit(
			"El número de porciones seleccionadas no coincide con el numerador."
		)
		return

	fraccion_completada.emit()
