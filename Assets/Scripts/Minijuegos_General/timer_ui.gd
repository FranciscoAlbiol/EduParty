extends Control

@export var minigame_time = 60
@onready var timer: Timer = $Timer
@onready var timer_label: Label = $Timer_Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.wait_time = minigame_time #aqui es donde lo cambiariamos dependiendo del nivel de dificultad
	timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer_label.text = "%d" % [int(timer.time_left) % 60]
