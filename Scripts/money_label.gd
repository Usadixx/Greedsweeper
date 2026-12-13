extends RichTextLabel

var money : int = 0:
	set(new):
		if money != new:
			money = new
			var tween : Tween = create_tween()
			offset_transform_position.y -= 2.5
			tween.tween_property(self, "offset_transform_position:y", 0, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
			await tween.finished
			text = "[font_size=35]$[/font_size]MONEY: " + str(money)


func _ready() -> void:
	Globals.connect("score_changed", on_score_changed)

func on_score_changed(amount : int):
	money += amount
