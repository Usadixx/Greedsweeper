extends RichTextLabel

func _ready() -> void:
	Globals.board_count_changed.connect(on_board_count_changed)
	on_board_count_changed.call_deferred(Globals.board_count)
	print(Globals.board_count)

func on_board_count_changed(count : int):
	text = "[font_size=25]" + str(count) + "[/font_size]/" + str(Globals.board.boards_per_round) + " BOARDS"
