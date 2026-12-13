extends HBoxContainer

@export var artifact_scene : PackedScene


func _ready() -> void:
	Globals.artifact_bought.connect(artifact_bought)

func artifact_bought(artifact : Artifact):
	var art : ArtifactPower = artifact_scene.instantiate()
	artifact.disabled = true
	add_child(art)
	art.setup(artifact)
	art.cost.hide()
	art.art_name.hide()
	art.desc.hide()
