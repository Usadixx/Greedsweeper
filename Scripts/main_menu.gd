extends Control

@onready var high_score: RichTextLabel = %HighScore

func _ready() -> void:
	high_score.text = "Highscore: " + str(Globals.high_Score)
	$Panel/VBoxContainer/Play.grab_focus()

func _on_play_pressed() -> void:
	Globals.change_scene.emit("res://Scenes/game.tscn")

func _on_settings_pressed() -> void:
	pass # Replace with function body.

func _on_quit_pressed() -> void:
	get_tree().quit()
