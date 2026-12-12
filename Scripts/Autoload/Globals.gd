extends Node

signal score_changed(amount : int)

# for the board
var board : TileMapLayer
var cells : Dictionary

# for the playwr
var player_pos : Vector2

#for score

var canvas_layer : CanvasLayer
var score_pos : Vector2 = Vector2(384, 120)
var high_Score : int = 0
var previous_score : int = 0
var curent_score : int = 0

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
