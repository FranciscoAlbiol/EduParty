extends Control

@export var minigame_time = 60
@onready var timer: Timer = $Timer
@onready var timer_label: Label = $Timer_Label
@onready var minigame_manager = get_parent()

func _ready() -> void:
	timer.wait_time = minigame_time
	print(minigame_time)
	timer.timeout.connect(_on_timer_timeout)
	start_timer()

func start_timer() -> void:
	timer.start()

func _process(delta: float) -> void:
	var time = int(timer.time_left)
	var minutes = time / 60
	var seconds = time % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func _on_timer_timeout() -> void:
	print("Se acabo")
	minigame_manager.finalizar_minijuego()
