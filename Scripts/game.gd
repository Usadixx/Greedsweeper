extends Node

@onready var shop: Control = %Shop
@onready var gameplay: Node2D = %Gameplay

func _ready() -> void:
	Globals.score_changed.connect(game_over)
	Globals.round_clear.connect(round_passed)

func round_passed():
	gameplay.hide()
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED
	shop.show()

func game_over(_amount):
	if Globals.curent_score < 0:
		get_tree().quit()
