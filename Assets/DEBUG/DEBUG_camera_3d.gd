extends Camera3D

@export var target: Node3D
@export var follow_speed: float = 10.0
@export var offset: Vector3 = Vector3(0, 7, 5)

func _process(delta: float) -> void:
	if target:
		var target_position = target.global_position + offset
		global_position = global_position.lerp(target_position, follow_speed * delta)
		#look_at(target.global_position)
