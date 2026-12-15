extends Node

signal score_changed(amount : int)
signal board_count_changed(count : int)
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

const SAVE_PATH := "user://save.cfg"

# for the board
var board : TileMapLayer
var cells : Dictionary
var board_count : int = 0:
	set(new):
		if board_count != new:
			board_count = new
			board_count_changed.emit(board_count)

# for the playwr
var player_pos : Vector2
var artifacts : Array[String] = []

#for score

var canvas_layer : CanvasLayer
var score_pos : Vector2 = Vector2(350, 120)
var high_Score : int = 0
var curent_score : int = 0:
	set(new):
		var value : int = new - curent_score
		curent_score = new
		if value != 0:
			score_changed.emit(value)
var combo_level : int = 0
var quota_needed : int = 0
var round_number : int = 1
var permanent_mult : float = 0
var streak : int = 0

func _ready() -> void:
	load_high_score()

func add_score(amount : int, from : Vector2):
	var tween : Tween = create_tween()
	var display : RichTextLabel = load("res://Scenes/score_display.tscn").instantiate()
	display.text = "[font_size=20]$[/font_size]" + str(amount)
	canvas_layer.call_deferred("add_child", display)
	display.global_position = from
	curent_score += amount
	tween.tween_property(display, "global_position", score_pos, randf_range(1, 1.5)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
	await tween.finished
	display.queue_free()

# savess

func save_high_score():
	var config := ConfigFile.new()
	config.set_value("stats", "high_score", high_Score)
	config.save(SAVE_PATH)

func load_high_score():
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_Score = config.get_value("stats", "high_score", 0)
