extends Node3D

@export var players : Array [MeshInstance3D]
@onready var start_button : TextureButton = $CanvasLayer/BotonJugar

@export_category("Botones de colores")
@export var color_buttons : Array [ColorButton]
@export var rows : int = 2
@export var columns : int = 12 

@export_category("Jugadores")
@export var menu_gorros : Array [hat_list]

@export_category("Escena a cargar")
@export var main_game_scene : String

@export_category("Audio")
var ui_audioPlayer : AudioStreamPlayer

var p1_audioPlayer : AudioStreamPlayer
var p2_audioPlayer : AudioStreamPlayer
var p3_audioPlayer : AudioStreamPlayer
var p4_audioPlayer : AudioStreamPlayer

@export var sfx_click : AudioStream
@export var sfx_confirm : AudioStream
@export var sfx_cancel : AudioStream
@export var sfx_change_op : AudioStream


const HOVER_OFFSET_Y : float = 150.0

# Stick hysteresis, cooldown & diagonal filtering
const AXIS_PRESS_THRESHOLD : float = 0.75
const AXIS_RELEASE_THRESHOLD : float = 0.30
const MOVE_COOLDOWN : float = 0.08

var axis_latch : Array[int] = [0, 0, 0, 0]
var move_cooldowns : Array[float] = [0.0, 0.0, 0.0, 0.0]

# Player 1 (Row 0, Col 0)
var p1_color : ColorButton
var p1_index_x : int = 0
var p1_index_y : int = 0

var p1_locked = false

# Player 2 (Row 0, Col 1)
var p2_color : ColorButton
var p2_index_x : int = 1
var p2_index_y : int = 0

var p2_locked = false

# Player 3 (Row 1, Col 0)
var p3_color : ColorButton
var p3_index_x : int = 2
var p3_index_y : int = 0

var p3_locked = false #deberia ser false pero de momento es true porque solo tengo 2 mandos

# Player 4 (Row 1, Col 1)
var p4_color : ColorButton
var p4_index_x : int = 3
var p4_index_y : int = 0

var p4_locked = false #deberia ser false pero de momento es true porque solo tengo 2 mandos

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ui_audioPlayer = AudioStreamPlayer.new()
	p1_audioPlayer = AudioStreamPlayer.new()
	p2_audioPlayer = AudioStreamPlayer.new()
	p3_audioPlayer = AudioStreamPlayer.new()
	p4_audioPlayer = AudioStreamPlayer.new()
	
	ui_audioPlayer.bus = "SFX"
	add_child(ui_audioPlayer)
	add_child(p1_audioPlayer)
	add_child(p2_audioPlayer)
	add_child(p3_audioPlayer)
	add_child(p4_audioPlayer)


	p1_color = get_button_at(p1_index_x, p1_index_y)
	p2_color = get_button_at(p2_index_x, p2_index_y)
	p3_color = get_button_at(p3_index_x, p3_index_y)
	p4_color = get_button_at(p4_index_x, p4_index_y)

	# Mark initial starting colors as taken and put them in the "up" (hovered) state
	for btn in [p1_color, p2_color, p3_color, p4_color]:
		if btn != null:
			set_color_taken(btn, true)
			set_hovered(btn, true)
	
	print(players)

	if p1_color != null: change_player_color(0, p1_color.color)
	if p2_color != null: change_player_color(1, p2_color.color)
	if p3_color != null: change_player_color(2, p3_color.color)
	if p4_color != null: change_player_color(3, p4_color.color)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for i in range(move_cooldowns.size()):
		if move_cooldowns[i] > 0.0:
			move_cooldowns[i] = maxf(0.0, move_cooldowns[i] - delta)

func _unhandled_input(event: InputEvent) -> void:
	handle_player_input(0, "MANDO1", p1_index_x, p1_index_y)
	handle_player_input(1, "MANDO2", p2_index_x, p2_index_y)
	handle_player_input(2, "MANDO3", p3_index_x, p3_index_y)
	handle_player_input(3, "MANDO4", p4_index_x, p4_index_y)

func handle_player_input(player_id: int, prefix: String, grid_x: int, grid_y: int) -> void:
	if Input.is_action_just_pressed(prefix + "_Cancelar"):
		match player_id: #cancelar eleccion
			0:
				if p1_locked:
					p1_locked = false
					p1_audioPlayer.stream = sfx_cancel
					p1_audioPlayer.play()
			1:
				if p2_locked:
					p2_locked = false
					p2_audioPlayer.stream = sfx_cancel
					p2_audioPlayer.play()
			2:
				if p3_locked:
					p3_locked = false
					p3_audioPlayer.stream = sfx_cancel
					p3_audioPlayer.play()
			3:
				if p4_locked:
					p4_locked = false
					p4_audioPlayer.stream = sfx_cancel
					p4_audioPlayer.play()
		
		menu_gorros[player_id].hide_show(false)
	
	match player_id: #check if player already picked a color
		0:
			if p1_locked: return
		1:
			if p2_locked: return
		2:
			if p3_locked: return
		3:
			if p4_locked: return
	
	if Input.is_action_just_pressed(prefix + "_Confirmar"):
		match player_id: #confirmar eleccion
			0:
				p1_locked = true
				print("Color del jugador ", player_id + 1, ": ", p1_color.color)
				p1_audioPlayer.stream = sfx_confirm
				p1_audioPlayer.play()
			1:
				p2_locked = true
				p2_audioPlayer.stream = sfx_confirm
				p2_audioPlayer.play()
				print("Color del jugador ", player_id + 1, ": ", p2_color.color)
			2:
				p3_locked = true
				p3_audioPlayer.stream = sfx_confirm
				p3_audioPlayer.play()
				print("Color del jugador ", player_id + 1, ": ", p3_color.color)
			3:
				p4_locked = true
				p4_audioPlayer.stream = sfx_confirm
				p4_audioPlayer.play()
				print("Color del jugador ", player_id + 1, ": ", p4_color.color)
		
		menu_gorros[player_id].hide_show(true)
		return
	
	var axis_x := Input.get_axis(prefix + "_Izquierda", prefix + "_Derecha")
	var axis_y := Input.get_axis(prefix + "_Arriba", prefix + "_Abajo")

	# Reset horizontal latch once stick returns near center
	if absf(axis_x) < AXIS_RELEASE_THRESHOLD:
		axis_latch[player_id] = 0

	var step_x := 0
	var step_y := 0
	var moved := false

	# Only trigger horizontal step when stick is pushed mainly horizontally
	# (prevents diagonal down-left / down-right pulls from skipping)
	if move_cooldowns[player_id] <= 0.0 and axis_latch[player_id] == 0 and absf(axis_x) > absf(axis_y):
		if axis_x >= AXIS_PRESS_THRESHOLD:
			step_x = 1
			axis_latch[player_id] = 1
			moved = true
		elif axis_x <= -AXIS_PRESS_THRESHOLD:
			step_x = -1
			axis_latch[player_id] = -1
			moved = true

	if moved:
		var old_x := grid_x
		var old_y := grid_y
		var old_btn := get_player_color_button(player_id)

		var found_x := old_x
		var found_y := old_y
		var found_btn := old_btn

		# Step in the requested direction, skipping over any consecutive taken colors
		if step_x != 0:
			var cx := old_x + step_x
			while cx >= 0 and cx < columns:
				var candidate := get_button_at(cx, old_y)
				if candidate == null:
					break
				if candidate == old_btn or not is_color_taken(candidate, player_id):
					found_x = cx
					found_y = old_y
					found_btn = candidate
					break
				cx += step_x
		elif step_y != 0:
			var cy := old_y + step_y
			while cy >= 0 and cy < rows:
				var candidate := get_button_at(old_x, cy)
				if candidate == null:
					break
				if candidate == old_btn or not is_color_taken(candidate, player_id):
					found_x = old_x
					found_y = cy
					found_btn = candidate
					break
				cy += step_y

		move_cooldowns[player_id] = MOVE_COOLDOWN

		# Stay put if no free color was found before the edge
		if found_btn == null or found_btn == old_btn:
			return

		# Move to the first available color past the taken ones
		if old_btn != null:
			set_hovered(old_btn, false)
			set_color_taken(old_btn, false)

		set_hovered(found_btn, true)
		set_color_taken(found_btn, true)

		match player_id:
			0:
				p1_index_x = found_x
				p1_index_y = found_y
				p1_color = found_btn
				p1_audioPlayer.stream = sfx_change_op
				p1_audioPlayer.play()
			1:
				p2_index_x = found_x
				p2_index_y = found_y
				p2_color = found_btn
				p2_audioPlayer.stream = sfx_change_op
				p2_audioPlayer.play()
			2:
				p3_index_x = found_x
				p3_index_y = found_y
				p3_color = found_btn
				p3_audioPlayer.stream = sfx_change_op
				p3_audioPlayer.play()
			3:
				p4_index_x = found_x
				p4_index_y = found_y
				p4_color = found_btn
				p4_audioPlayer.stream = sfx_change_op
				p4_audioPlayer.play()

		change_player_color(player_id, found_btn.color)
		return

func set_hovered(btn: ColorButton, hovered: bool) -> void:
	if btn == null:
		return
	# Avoid applying the offset twice if already in that state
	if btn.get_meta("is_hovered", false) == hovered:
		return
	btn.set_meta("is_hovered", hovered)
	if hovered:
		btn.offset_transform_position.y -= HOVER_OFFSET_Y
	else:
		btn.offset_transform_position.y += HOVER_OFFSET_Y

func get_button_at(x: int, y: int) -> ColorButton:
	var idx := y * columns + x
	if idx < 0 or idx >= color_buttons.size():
		return null
	return color_buttons[idx]

func get_player_color_button(player_id: int) -> ColorButton:
	match player_id:
		0: return p1_color
		1: return p2_color
		2: return p3_color
		3: return p4_color
	return null

func is_color_taken(btn: ColorButton, _for_player_id: int) -> bool:
	if btn == null:
		return true
	return bool(btn.taken)

func set_color_taken(btn: ColorButton, value: bool) -> void:
	if btn == null:
		return
	btn.taken = value

func start_game() :
	print("Empieza el juego !!")
	
	ui_audioPlayer.stream = sfx_click
	ui_audioPlayer.play()
	
	await TransicionCirculo.play_animation()
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file(main_game_scene)
	
func change_player_color(player : int, color : Color) :
	DataManager.set_player_color(player + 1, color)
	
	var current_player = players[player]
	if current_player == null:
		return

	var base_mat := current_player.get_active_material(0) as ShaderMaterial
	if base_mat == null:
		push_warning("No ShaderMaterial on surface 0 for player %d (%s)" % [player + 1, current_player.name])
		return

	var mat := base_mat.duplicate() as ShaderMaterial
	#print("P", player + 1, " mat id: ", mat.get_instance_id(), " color: ", mat.albedo_color)
	mat.set_shader_parameter("color", color)
	current_player.set_surface_override_material(0, mat)
