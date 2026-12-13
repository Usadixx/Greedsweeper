extends Control

@onready var emotion: AnimatedSprite2D = %Emotion

func _ready() -> void:
	Globals.board_start.connect(reaction.bind("default"))
	Globals.board_clear.connect(reaction.bind("success"))

func reaction(state : String):
	emotion.play(state)
