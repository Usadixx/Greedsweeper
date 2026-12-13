extends CanvasLayer

func _ready() -> void:
	Globals.canvas_layer = self
	var tween : Tween = create_tween()
	offset.x = 500
	tween.tween_property(self, "offset:x", 0, 1.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
