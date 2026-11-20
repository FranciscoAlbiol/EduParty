extends Node3D
class_name Dice

const FACE_VECTORS = {
	6: Vector3.UP,     3: Vector3.RIGHT, 2: Vector3.FORWARD,
	5: Vector3.BACK,   4: Vector3.LEFT,  1: Vector3.DOWN
}

@export var roll_duration: float = 1.5
@export var is_negative: bool = false
@export var maximum_value : int = 6

func _ready() -> void:
	pass

func roll_dice(target_number: int):
	if not FACE_VECTORS.has(target_number): return
	
	rotation = Vector3(
		fmod(rotation.x, TAU),
		fmod(rotation.y, TAU),
		fmod(rotation.z, TAU)
	)

	var rotation_q = Quaternion(FACE_VECTORS[target_number], Vector3.FORWARD)
	var final_rotation = Basis(rotation_q).get_euler()
	
	var extra_spins = final_rotation + Vector3(TAU * 3, TAU * 3, TAU * 3)


	var tween = create_tween()
	
	tween.tween_property(self, "rotation", extra_spins, roll_duration)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.parallel().tween_property(self, "position:y", 1.5, roll_duration * 0.4)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
	tween.tween_property(self, "position:y", 0.0, roll_duration * 0.6)\
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		
	await tween.finished
	await get_tree().create_timer(0.2).timeout
	self.hide()
