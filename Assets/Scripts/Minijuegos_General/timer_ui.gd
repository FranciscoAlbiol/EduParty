extends Control

@export var minigame_time = 60
@onready var timer: Timer = $Timer
@onready var timer_label: Label = $Timer_Label

func _ready() -> void:
	timer.wait_time = minigame_time
	timer.timeout.connect(_on_timer_timeout)

func start_timer() -> void:
	timer.start()

func _process(delta: float) -> void:
	var time = int(timer.time_left)
	var minutes = time / 60
	var seconds = time % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func _on_timer_timeout() -> void:
	print("Se acabo")
	get_parent().all_players_finished_minigame.emit()
