class_name GeneradorCortes2D
extends Node

enum TipoCorte { RODAJA_1D, REJILLA_2D, CIRCULAR }


static func generar_trozos(texture: Texture2D, total_porciones: int, tipo: TipoCorte) -> Array[Polygon2D]:
	var trozos: Array[Polygon2D] = []
	if not texture or total_porciones < 1:
		return trozos

	var imagen: Image = texture.get_image()
	var rect_usado: Rect2i = imagen.get_used_rect()
	
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(imagen)
	var poligonos_base: Array[PackedVector2Array] = bitmap.opaque_to_polygons(rect_usado)

	if poligonos_base.is_empty():
		return trozos

	var lineas_corte: Array[PackedVector2Array] = []
	match tipo:
		TipoCorte.RODAJA_1D:
			lineas_corte = _generar_lineas_rodaja(rect_usado, total_porciones)
		TipoCorte.REJILLA_2D, TipoCorte.CIRCULAR:
			pass

	if total_porciones == 1 or lineas_corte.is_empty():
		for poli_base in poligonos_base:
			trozos.append(_crear_nodo_polygon(poli_base, texture))
		return trozos

	var poligonos_actuales: Array[PackedVector2Array] = poligonos_base
	
	for linea in lineas_corte:
		var linea_inflada: Array[PackedVector2Array] = Geometry2D.offset_polyline(linea, 0.01)
		if linea_inflada.is_empty():
			continue
			
		var nuevos_poligonos: Array[PackedVector2Array] = []
		for poli in poligonos_actuales:
			var resultado_corte: Array[PackedVector2Array] = Geometry2D.clip_polygons(poli, linea_inflada[0])
			if resultado_corte.is_empty():
				nuevos_poligonos.append(poli)
			else:
				nuevos_poligonos.append_array(resultado_corte)
		
		poligonos_actuales = nuevos_poligonos

	# --- CORRECCIÓN: ORDENAR DE IZQUIERDA A DERECHA ---
	poligonos_actuales.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool:
		return _obtener_centro_x(a) < _obtener_centro_x(b)
	)

	for poli_final in poligonos_actuales:
		trozos.append(_crear_nodo_polygon(poli_final, texture))

	return trozos


# Función auxiliar para encontrar el centro en X de un polígono
static func _obtener_centro_x(vertices: PackedVector2Array) -> float:
	var suma_x: float = 0.0
	for v in vertices:
		suma_x += v.x
	return suma_x / float(vertices.size())


static func _generar_lineas_rodaja(rect: Rect2i, partes: int) -> Array[PackedVector2Array]:
	var lineas: Array[PackedVector2Array] = []
	var paso_x: float = float(rect.size.x) / float(partes)

	for i in range(1, partes):
		var pos_x: float = rect.position.x + (paso_x * i)
		var linea := PackedVector2Array([
			Vector2(pos_x, rect.position.y - 20),
			Vector2(pos_x, rect.position.y + rect.size.y + 20)
		])
		lineas.append(linea)

	return lineas


static func _crear_nodo_polygon(vertices: PackedVector2Array, texture: Texture2D) -> Polygon2D:
	var poli := Polygon2D.new()
	poli.uv = vertices
	
	var centro := texture.get_size() / 2.0
	var vertices_centrados := PackedVector2Array()
	for v in vertices:
		vertices_centrados.append(v - centro)
		
	poli.polygon = vertices_centrados
	poli.texture = texture
	return poli
