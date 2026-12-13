extends TextureButton
class_name ArtifactPower

@onready var cost: RichTextLabel = %cost
@onready var art_name: RichTextLabel = %name
@onready var desc: RichTextLabel = %desc

@export var data : Artifact

func setup(art : Artifact):
	data = art
	art_name.text = data.name
	texture_normal = data.texture
	cost.text = "$" + str(data.cost)
	desc.text = data.description
	show()

func _on_pressed() -> void:
	if Globals.curent_score >= data.cost:
		Globals.artifact_bought.emit(data)
		Globals.curent_score -= data.cost
		Globals.artifacts.append(data.function)
		disabled = true
		cost.text = "OWNED"
