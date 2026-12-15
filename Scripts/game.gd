extends Node

@onready var shop: Control = %Shop
@onready var gameplay: Node2D = %Gameplay
@onready var board: Board = %Board
@onready var start_label: RichTextLabel = %START
@onready var gameover: Control = %Gameover

func _ready() -> void:
	reset_value()
	Globals.score_changed.connect(score_changed)
	Globals.game_over.connect(game_over)
	Globals.round_clear.connect(round_passed)
	Globals.round_start.connect(round_start)

func reset_value():
	Globals.curent_score = 0
	Globals.quota_needed = 0
	Globals.combo_level = 0
	Globals.round_number = 0
	Globals.board_count = 0
	Globals.permanent_mult = 0.0
	Globals.streak = 0
	Globals.artifacts.clear()
	Globals.cells.clear()

func round_start():
	shop.hide()
	gameplay.show()
	gameplay.process_mode = Node.PROCESS_MODE_INHERIT

func round_passed():
	gameplay.hide()
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED
	shop.show()

func score_changed(_amount : int):
	if Globals.curent_score < 0:
		Globals.game_over.emit()

func game_over():
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED
	$HUD/Gameover/Panel/MainMenu.grab_focus()
	Globals.high_Score = max(Globals.high_Score, Globals.curent_score)
	Globals.save_high_score()
	gameover.show()

func _on_main_menu_pressed() -> void:
	gameover.hide()
	reset_value()
	Globals.change_scene.emit("res://Scenes/main_menu.tscn")
