extends Sprite3D
class_name SeleccionadorCaras

@export var caras_diccionario : Dictionary[String, Texture2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.texture = caras_diccionario["cara_superFeliz"]

func set_cara(nombre : String) :
	self.texture = caras_diccionario[nombre]
