extends Node

@export_category("Audio")
var music_audioPlayer : AudioStreamPlayer
@export var music_dict : Dictionary[String, AudioStream]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music_audioPlayer = AudioStreamPlayer.new()
	music_audioPlayer.bus = "Musica"
	add_child(music_audioPlayer)
	
	music_audioPlayer.stream = music_dict["titulo"]
	music_audioPlayer.play()

func play_song(song : String) :
	await fade_out()
	music_audioPlayer.stream = music_dict[song]
	music_audioPlayer.play()
	fade_in()

func play_now(song : String) :
	music_audioPlayer.volume_db = 0
	music_audioPlayer.stream = music_dict[song]
	music_audioPlayer.play()

func fade_out(duration: float = 1.0) -> void:
	var tween := create_tween()
	tween.tween_property(music_audioPlayer, "volume_db", -80.0, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	await tween.finished
	music_audioPlayer.stop()

func fade_in(duration : float = 1.0) :
	music_audioPlayer.volume_db = -80.0
	
	var tween := create_tween()
	tween.tween_property(music_audioPlayer, "volume_db", 0, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	await tween.finished
