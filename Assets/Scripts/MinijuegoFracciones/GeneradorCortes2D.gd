
class_name GeneradorCortes2D
extends Node

enum TipoCorte { RODAJA_1D, REJILLA_2D, CIRCULAR }


static func generar_trozos(
	texture: Texture2D,
	total_porciones: int,
	tipo: TipoCorte,
	grid_columns: int = 1,
	grid_rows: int = 1
) -> Array[Polygon2D]:

	var trozos: Array[Polygon2D] = []

	if not texture or total_porciones < 1:
		return trozos

	var imagen: Image = texture.get_image()
	var rect_usado: Rect2i = imagen.get_used_rect()

	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(imagen)

	var poligonos_base: Array[PackedVector2Array] = (
		bitmap.opaque_to_polygons(rect_usado)
	)
	
	print("========== DEBUG BITMAP ==========")
	print("Polígonos base: ", poligonos_base.size())

	for i in range(poligonos_base.size()):
		print(
			"Polígono base ", i,
			" -> vértices: ",
			poligonos_base[i].size()
		)
	print("================================")

	if poligonos_base.is_empty():
		return trozos
		
	if tipo == TipoCorte.REJILLA_2D:
		return _generar_trozos_rejilla(
			poligonos_base,
			texture,
			rect_usado,
			grid_columns,
			grid_rows
		)

	# CORTE CIRCULAR
	if tipo == TipoCorte.CIRCULAR:

		if total_porciones == 1:
			for poli_base in poligonos_base:
				trozos.append(
					_crear_nodo_polygon(poli_base, texture)
				)
			return trozos

		return _generar_trozos_circulares(
			poligonos_base,
			texture,
			total_porciones
		)

	# CORTE EN RODAJAS
	var lineas_corte: Array[PackedVector2Array] = []

	match tipo:
		TipoCorte.RODAJA_1D:
			lineas_corte = _generar_lineas_rodaja(
				rect_usado,
				total_porciones
			)

		TipoCorte.REJILLA_2D:
			pass

	if total_porciones == 1 or lineas_corte.is_empty():

		for poli_base in poligonos_base:
			trozos.append(
				_crear_nodo_polygon(poli_base, texture)
			)

		return trozos

	var poligonos_actuales: Array[PackedVector2Array] = (
		poligonos_base
	)

	for linea in lineas_corte:

		var linea_inflada: Array[PackedVector2Array] = (
			Geometry2D.offset_polyline(linea, 0.01)
		)

		if linea_inflada.is_empty():
			continue

		var nuevos_poligonos: Array[PackedVector2Array] = []

		for poli in poligonos_actuales:

			var resultado_corte: Array[PackedVector2Array] = (
				Geometry2D.clip_polygons(
					poli,
					linea_inflada[0]
				)
			)

			if resultado_corte.is_empty():
				nuevos_poligonos.append(poli)
			else:
				nuevos_poligonos.append_array(resultado_corte)

		poligonos_actuales = nuevos_poligonos

	# Ordenar de izquierda a derecha
	poligonos_actuales.sort_custom(
		func(a: PackedVector2Array, b: PackedVector2Array) -> bool:
			return _obtener_centro_x(a) < _obtener_centro_x(b)
	)

	for poli_final in poligonos_actuales:
		trozos.append(
			_crear_nodo_polygon(poli_final, texture)
		)

	return trozos


# --------------------------------------------------
# GENERACIÓN DE PORCIONES CIRCULARES
# --------------------------------------------------

static func _generar_trozos_circulares(
	poligonos_base: Array[PackedVector2Array],
	texture: Texture2D,
	partes: int
) -> Array[Polygon2D]:

	var trozos: Array[Polygon2D] = []

	var centro: Vector2 = texture.get_size() / 2.0

	# Radio suficiente para cubrir toda la textura.
	var radio: float = Vector2(texture.get_size()).length() + 10.0

	# Resolución de la curva circular.
	var pasos_arco: int = maxi(
		4,
		int(ceil(64.0 / float(partes)))
	)

	# Comenzamos arriba y avanzamos en sentido horario.
	var angulo_inicial: float = -PI / 2.0 

	for orden in range(partes):
		
		var i: int = (partes - 1 + orden) % partes

		var angulo_inicio: float = (
			angulo_inicial + TAU * float(i) / float(partes)
		)

		var angulo_final: float = (
			angulo_inicial + TAU * float(i + 1) / float(partes)
		)

		# Crear el sector circular.
		var sector := PackedVector2Array()
		sector.append(centro)

		for j in range(pasos_arco + 1):

			var progreso: float = (
				float(j) / float(pasos_arco)
			)

			var angulo: float = lerpf(
				angulo_inicio,
				angulo_final,
				progreso
			)

			var punto: Vector2 = centro + Vector2(
				cos(angulo),
				sin(angulo)
			) * radio

			sector.append(punto)

		# Dirección radial de esta porción.
		var angulo_medio: float = (
			angulo_inicio + angulo_final
		) / 2.0

		var direccion_radial := Vector2(
			cos(angulo_medio),
			sin(angulo_medio)
		)

		# Recortar la textura con el sector.
		for poli_base in poligonos_base:

			var resultado: Array[PackedVector2Array] = (
				Geometry2D.intersect_polygons(
					poli_base,
					sector
				)
			)

			for poli_resultante in resultado:

				var trozo: Polygon2D = (
					_crear_nodo_polygon(
						poli_resultante,
						texture
					)
				)

				# Guardamos la dirección para las animaciones.
				trozo.set_meta(
					"direccion_radial",
					direccion_radial
				)

				trozo.set_meta(
					"indice_porcion",
					i
				)

				trozos.append(trozo)

	return trozos


# --------------------------------------------------
# FUNCIONES AUXILIARES
# --------------------------------------------------

static func _obtener_centro_x(
	vertices: PackedVector2Array
) -> float:

	var suma_x: float = 0.0

	for v in vertices:
		suma_x += v.x

	return suma_x / float(vertices.size())


static func _generar_lineas_rodaja(
	rect: Rect2i,
	partes: int
) -> Array[PackedVector2Array]:

	var lineas: Array[PackedVector2Array] = []
	var paso_x: float = float(rect.size.x) / float(partes)

	for i in range(1, partes):

		var pos_x: float = (
			rect.position.x + paso_x * i
		)

		var linea := PackedVector2Array([
			Vector2(pos_x, rect.position.y - 20),
			Vector2(
				pos_x,
				rect.position.y + rect.size.y + 20
			)
		])

		lineas.append(linea)

	return lineas


static func _crear_nodo_polygon(
	vertices: PackedVector2Array,
	texture: Texture2D
) -> Polygon2D:

	var poli := Polygon2D.new()

	poli.uv = vertices

	var centro: Vector2 = texture.get_size() / 2.0

	var vertices_centrados := PackedVector2Array()

	for v in vertices:
		vertices_centrados.append(v - centro)

	poli.polygon = vertices_centrados
	poli.texture = texture

	return poli
	
# --------------------------------------------------
# GENERACIÓN DE PORCIONES EN REJILLA
# --------------------------------------------------

static func _generar_trozos_rejilla(
	poligonos_base: Array[PackedVector2Array],
	texture: Texture2D,
	rect: Rect2i,
	columnas: int,
	filas: int
) -> Array[Polygon2D]:

	var trozos: Array[Polygon2D] = []

	columnas = maxi(1, columnas)
	filas = maxi(1, filas)

	var ancho_celda: float = float(rect.size.x) / float(columnas)
	var alto_celda: float = float(rect.size.y) / float(filas)

	var centro_textura: Vector2 = texture.get_size() / 2.0
	#para ver qué falla
	var total_poligonos_generados: int = 0

	for fila in range(filas):

		for columna in range(columnas):
			var poligonos_por_celda: int = 0

			var x0: float = rect.position.x + columna * ancho_celda
			var y0: float = rect.position.y + fila * alto_celda

			var x1: float = rect.position.x + (columna + 1) * ancho_celda
			var y1: float = rect.position.y + (fila + 1) * alto_celda

			# Rectángulo que define esta celda.
			var celda := PackedVector2Array([
				Vector2(x0, y0),
				Vector2(x1, y0),
				Vector2(x1, y1),
				Vector2(x0, y1)
			])

			var centro_celda := Vector2(
				(x0 + x1) / 2.0,
				(y0 + y1) / 2.0
			)

			# Recortamos cada celda con la silueta
			# original para respetar la transparencia.
			for poli_base in poligonos_base:

				var resultado: Array[PackedVector2Array] = (
					Geometry2D.intersect_polygons(
						poli_base,
						celda
					)
				)

				for poli_resultante in resultado:

					if poli_resultante.size() < 3:
						continue

					var trozo: Polygon2D = _crear_nodo_polygon(
						poli_resultante,
						texture
					)

					trozo.set_meta("fila_rejilla", fila)
					trozo.set_meta("columna_rejilla", columna)
					
					trozo.set_meta(
						"indice_celda",
						fila * columnas + columna
					)

					trozo.set_meta(
						"centro_celda_local",
						centro_celda - centro_textura
					)

					trozo.set_meta("ancho_celda", ancho_celda)
					trozo.set_meta("alto_celda", alto_celda)
					# DEBUG: contar polígonos
					poligonos_por_celda += 1
					total_poligonos_generados += 1

					trozos.append(trozo)
	# DEBUG: resumen final
	print("========== DEBUG REJILLA ==========")
	print("Celdas lógicas: ", filas * columnas)
	print("Polígonos generados: ", total_poligonos_generados)
	print("=================================")
	return trozos
