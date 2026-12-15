extends HBoxContainer

@export var artifact_scene : PackedScene


func _ready() -> void:
	Globals.artifact_bought.connect(artifact_bought)

func artifact_bought(artifact : Artifact):
	var art : ArtifactPower = artifact_scene.instantiate()
	add_child(art)
	art.pressed.disconnect(art._on_pressed)
	art.pressed.connect(func():sell_artifact(art))
	art.flat = true
	art.setup(artifact)
	art.cost.hide()
	art.art_name.hide()
	art.desc.hide()
	art.sell.show()
	art.sell.text = "$" + str(art.sell_value)

func sell_artifact(artifact : ArtifactPower):
	if artifact.data.function == "rkey":
		Globals.board.flip_board()
		Globals.board_clear.emit()
		Globals.artifacts.erase(artifact.data.function)
		artifact.queue_free()
		return
	Globals.curent_score += artifact.sell_value
	Globals.artifacts.erase(artifact.data.function)
	artifact.queue_free()
