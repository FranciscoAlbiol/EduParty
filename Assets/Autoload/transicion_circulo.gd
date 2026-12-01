extends CanvasLayer

func _ready() -> void:
	pass
	
func play_animation() :
	print("animacion ", Engine.get_process_frames())
	$AnimationPlayer.play("transicion_circulo")
