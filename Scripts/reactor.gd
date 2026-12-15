extends Control

@onready var emotion: AnimatedSprite2D = %Emotion

func _ready() -> void:
	Globals.board_start.connect(reaction.bind("default"))
	Globals.board.cell_revealed.connect(func(cell : Cell): if cell.has_mine: reaction("unlucky"))
	Globals.board_clear.connect(reaction.bind("success"))

func reaction(state : String):
	emotion.play(state)
	if state != "default":
		await get_tree().create_timer(3).timeout
		emotion.play("default")
