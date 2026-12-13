extends CanvasLayer

func _ready() -> void:
	Globals.canvas_layer = self
	transition(true)
	Globals.game_over.connect(transition.bind(false))

func transition(inout : bool):
	var tween : Tween = create_tween()
	offset.x = 500 if inout else 0
	if inout:
		tween.tween_property(self, "offset:x", 0, 1.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	else:
		tween.tween_property(self, "offset:x", 500, 1.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
