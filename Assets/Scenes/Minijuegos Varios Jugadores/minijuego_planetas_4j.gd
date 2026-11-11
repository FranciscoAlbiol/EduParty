extends Node2D

var players_finished = 0
var total_players = 2

signal all_players_finished_minigame

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for minigame in self.get_children():
		print("I found a minigame")
		if minigame.has_signal("minigame_ended"):
			minigame.minigame_ended.connect(check_end_minigame)


func check_end_minigame():
	players_finished += 1
	if players_finished >= total_players:
		print("Everyone finished")
		all_players_finished_minigame.emit()
	
	print("Players done: ", players_finished)
