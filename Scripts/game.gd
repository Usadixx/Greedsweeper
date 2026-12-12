extends Node


func _ready() -> void:
	Globals.connect("score_changed", game_over)

func round_passed():
	pass

func game_over(_amount):
	if Globals.curent_score < 0:
		get_tree().quit()
