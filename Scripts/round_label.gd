extends RichTextLabel

func _ready() -> void:
	Globals.board_count_changed.connect(on_board_count_changed)

func on_board_count_changed():
	text = "[font_size=35]" + str(Globals.board_count) + "[/font_size]/3 BOARD$"
