extends RichTextLabel

var sfx := preload("res://Scenes/ding.tscn")
var sfx_list : Array = []

var money : int = 0:
	set(new):
		if money != new:
			money = new
			var tween : Tween = create_tween()
			offset_transform_position.y -= 2.5
			tween.tween_property(self, "offset_transform_position:y", 0, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
			await tween.finished
			text = "[font_size=25]$[/font_size]MONEY: " + str(money)

func _ready() -> void:
	Globals.connect("score_changed", on_score_changed)

func on_score_changed(amount : int):
	money += amount
	var ding : AudioStreamPlayer = sfx.instantiate()
	if sfx_list.size() >= 8: return
	ding.finished.connect(func(): sfx_list.erase(ding); ding.queue_free())
	add_child(ding)
	sfx_list.append(ding)
	var step : float = minf(Globals.combo_level, 10)
	await get_tree().create_timer(sfx_list.size() * 0.05).timeout
	if is_instance_valid(ding):
		ding.pitch_scale += (step / 24)
		ding.play()
