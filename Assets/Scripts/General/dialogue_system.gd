extends CanvasLayer
class_name Dialogue_Manager

signal new_letter
signal texto_iniciado
signal texto_terminado

var currently_talking : bool = false
var choice_active : bool = false
var voice_pitch : float = 0.7


@onready var dialogue_Audioplayer: AudioStreamPlayer
@onready var button_Audioplayer: AudioStreamPlayer
@export var sfx_dialogue_blip : AudioStream
@export var sfx_dialogue_button : AudioStream

@onready var dialogue_box: TextureRect = $DialogueBox

@onready var text_label: RichTextLabel = $DialogueBox/TextLabel
@onready var name_tag: Label = $DialogueBox/NamePlate/NameLabel

var escena_a_cambiar = preload("res://Assets/Scenes/customizacion_scene.tscn")


var scene_changing := false

var actor_moving: bool = false

var typing_tween: Tween = null
@export var text_speed: float = 0.03

@export_file("*.json") var json_src: String
var current_dialogue : Dictionary
var current_block : Dictionary

var actors: Dictionary = {}
var portraits : Dictionary


func _ready() -> void:
	dialogue_Audioplayer = AudioStreamPlayer.new()
	dialogue_Audioplayer.bus = "sfx"
	
	button_Audioplayer = AudioStreamPlayer.new()
	button_Audioplayer.bus = "sfx"
	
	add_child(dialogue_Audioplayer)
	add_child(button_Audioplayer)
	
	visible = false
	
func _input(event: InputEvent) -> void:

	if event.is_action_pressed("ui_accept") \
	and currently_talking \
	and not choice_active \
	and not actor_moving:
		get_next_line()

func start_dialogue():
	visible = true
	scene_changing = false
	text_label.text = "  "
	
	current_block = current_dialogue["start"];
	
	load_block(current_block)

func get_json(source: String):
	print(source)
	
	#get json file
	var json_text = FileAccess.get_file_as_string(source)
	if not FileAccess.file_exists(source):
		print("File does not exist at path: ", source)
	else:
		print("File found")
		
	current_dialogue = JSON.parse_string(json_text)

	await get_tree().process_frame
	currently_talking = true
	start_dialogue()


func load_block(block : Dictionary):
	visible = true
	if (block.has("voice_pitch")):
		voice_pitch = block["voice_pitch"]
	emit_signal("new_letter")
	
	if(block.has("text_speed")):
		text_speed = block["text_speed"]
		
	if block.has("text"):
		dialogue_Audioplayer.stream = sfx_dialogue_blip
		
		if typing_tween and typing_tween.is_running():
			typing_tween.kill()
		
		text_label.text = block["text"]
		text_label.visible_characters = 0
		
		var total_characters = block["text"].length()
		var duration = total_characters * text_speed
		texto_iniciado.emit()
		typing_tween = create_tween()
		var target_label 

		target_label = text_label
		
		typing_tween.tween_method(
			show_characters,
			0,
			total_characters,
			duration
		)
		typing_tween.finished.connect(func(): texto_terminado.emit())
	
	if(block.has("name")):
		name_tag.text = block["name"]
	
	if (block.has("portrait")):
		if not portraits.has(block["portrait"]):
			print("picture not found in database: ", name)
			return
			


func show_characters(new_char_count: int) -> void:
	var target_label 
	target_label = text_label
		
	if new_char_count > target_label.visible_characters:
		target_label.visible_characters = new_char_count

	var current_text = target_label.text
	if new_char_count <= current_text.length():
		if not dialogue_Audioplayer.playing:
			dialogue_Audioplayer.pitch_scale = randf_range(voice_pitch - 0.05, voice_pitch + 0.1)
			dialogue_Audioplayer.play()



func get_next_line():
	if scene_changing:
		return
		
	if typing_tween and typing_tween.is_running():
		typing_tween.kill()
		text_label.visible_characters = -1 # -1: show all characters
		texto_terminado.emit()
		return
		
	if current_block.has("change_scene"):
		scene_changing = true
		var scene_path: String = current_block["change_scene"]
		get_tree().change_scene_to_file(scene_path)
	
	if current_block.has("next"):
		current_block = current_dialogue[current_block["next"]]
		load_block(current_block)
		
	else:
		scene_changing = true
		currently_talking = false
		visible = false

		
		await get_tree().create_timer(1.0).timeout
		await TransicionCirculo.play_animation()
		await get_tree().create_timer(2.0).timeout
		# Avisar de que la cinemática ha terminado
		get_tree().change_scene_to_packed(escena_a_cambiar)

func end_dialogue() -> void:
	currently_talking = false
	choice_active = false

	if typing_tween and typing_tween.is_running():
		typing_tween.kill()

	hide()
