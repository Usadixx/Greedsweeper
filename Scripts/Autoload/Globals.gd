extends Node

signal score_changed(amount : int)
signal board_count_changed()
@warning_ignore("unused_signal")
signal change_scene(scene : String)
@warning_ignore("unused_signal")
signal board_start
@warning_ignore("unused_signal")
signal board_clear
@warning_ignore("unused_signal")
signal round_start()
@warning_ignore("unused_signal")
signal round_clear
@warning_ignore("unused_signal")
signal game_over
@warning_ignore("unused_signal")
signal artifact_bought(artifact : Artifact)

# for the board
var board : TileMapLayer
var cells : Dictionary
var board_count : int = 0:
	set(new):
		if board_count != new:
			board_count = new
			board_count_changed.emit()

# for the playwr
var player_pos : Vector2
var artifacts : Array[String] = []

#for score

var canvas_layer : CanvasLayer
var score_pos : Vector2 = Vector2(384, 120)
var high_Score : int = 0
var curent_score : int = 0
var combo_level : int = 0
var quota_needed : int = 0
var round_number : int = 1

func add_score(amount : int, from : Vector2):
	var tween : Tween = create_tween()
	var display : RichTextLabel = load("res://Scenes/score_display.tscn").instantiate()
	display.text = "[font_size=20]$[/font_size]" + str(amount)
	canvas_layer.call_deferred("add_child", display)
	display.global_position = from
	curent_score += amount
	tween.tween_property(display, "global_position", score_pos, 1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
	await tween.finished
	score_changed.emit(amount)
	display.queue_free()
