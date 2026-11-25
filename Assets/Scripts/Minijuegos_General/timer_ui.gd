extends Control

@export var minigame_time = 60

@onready var timer: Timer = $Timer
@onready var timer_label: Label = $Timer_Label
@onready var minigame_manager = get_parent()

var countdown_active := false
var pop_en_curso := false
var ultimo_segundo := -1

# Colores
var color_3 := Color("#6ed2e7")
var color_2 := Color("#84ee54")
var color_1 := Color("#fcec2b")
var color_ya := Color("#df502e")
var color_timer := Color("#323845")
var color_outline := Color("#323845")
var color_urgente := Color("#e53935")


func _ready() -> void:
	timer.wait_time = minigame_time
	print(minigame_time)
	timer.timeout.connect(_on_timer_timeout)
	start_timer()

	timer_label.pivot_offset = timer_label.size / 2.0

	start_countdown()

func start_countdown() -> void:
	countdown_active = true
	timer_label.visible = true

	timer_label.add_theme_constant_override("outline_size", 10)
	timer_label.add_theme_color_override("font_outline_color", color_outline)

	var countdown = [
		["3", color_3],
		["2", color_2],
		["1", color_1],
		["¡YA!", color_ya]
	]

	for item in countdown:
		timer_label.text = item[0]
		timer_label.add_theme_color_override("font_color", item[1])

		timer_label.scale = Vector2.ZERO

		var tween = create_tween()

		tween.tween_property(timer_label, "scale", Vector2(1.3, 1.3), 0.2)\
			.set_trans(Tween.TRANS_BACK)\
			.set_ease(Tween.EASE_OUT)

		tween.tween_property(timer_label, "scale", Vector2.ONE, 0.12)\
			.set_trans(Tween.TRANS_BACK)\
			.set_ease(Tween.EASE_OUT)

		await tween.finished
		await get_tree().create_timer(0.35).timeout

	countdown_active = false

	timer_label.add_theme_constant_override("outline_size", 0)

	timer_label.add_theme_color_override("font_color", color_timer)

	start_timer()

func start_timer() -> void:
	timer.start()

func _process(delta: float) -> void:
	if countdown_active:
		return

	if timer.is_stopped():
		return

	var time = int(ceil(timer.time_left))
	var minutes = time / 60
	var seconds = time % 60

	timer_label.text = "%02d:%02d" % [minutes, seconds]

	if time <= 10:
		timer_label.add_theme_color_override("font_color", color_urgente)

		if time != ultimo_segundo:
			ultimo_segundo = time
			efecto_pop_urgente()
	else:
		timer_label.add_theme_color_override("font_color", color_timer)
		ultimo_segundo = -1

func efecto_pop_urgente() -> void:
	if pop_en_curso:
		return

	pop_en_curso = true
	timer_label.scale = Vector2.ONE

	var tween = create_tween()

	tween.tween_property(timer_label, "scale", Vector2(1.2, 1.2), 0.12)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(timer_label, "scale", Vector2.ONE, 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN_OUT)

	await tween.finished
	pop_en_curso = false

func _on_timer_timeout() -> void:
	timer_label.text = "00:00"
	timer_label.add_theme_color_override("font_color", color_urgente)

	if pop_en_curso:
		await get_tree().create_tween().tween_interval(0.05).finished

	pop_en_curso = true
	timer_label.scale = Vector2.ONE

	var tween = create_tween()

	tween.tween_property(timer_label, "scale", Vector2(1.3, 1.3), 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(timer_label, "scale", Vector2.ONE, 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN_OUT)

	await tween.finished

	pop_en_curso = false

	print("Se acabo")
	minigame_manager.finalizar_minijuego()
