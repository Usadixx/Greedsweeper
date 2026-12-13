extends RichTextLabel

func _ready() -> void:
	Globals.round_start.connect(round_passed)

func round_passed():
	text = "Round " + str(Globals.round_number)
