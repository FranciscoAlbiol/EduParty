extends Node2D
@export var nombre_planeta: String = ""
@export var id_correcto: int = 0

@onready var sprite = $Sprite2D

func configurar(nombre: String, id: int, textura: Texture2D):
	nombre_planeta = nombre
	id_correcto = id
	sprite.texture = textura
	sprite.scale = Vector2(1.0 / 5.0, 1.0 / 5.0)
