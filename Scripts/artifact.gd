extends Button
class_name ArtifactPower

@onready var cost: RichTextLabel = %cost
@onready var art_name: RichTextLabel = %name
@onready var desc: RichTextLabel = %desc
@onready var sell: RichTextLabel = %sell

@export var data : Artifact

var sell_value : int = 0

func _ready() -> void:
	Globals.artifact_bought.connect(func(_art : Artifact):
		if Globals.artifacts.size() >= 3 and !disabled:
			disabled = true
			cost.text = "FULL"
		)

func setup(art : Artifact):
	data = art
	art_name.text = data.name + ":"
	icon = data.texture
	cost.text = "$" + str(data.cost)
	desc.text = data.description
	sell_value = int(data.cost * 0.25)
	show()

func _on_pressed() -> void:
	if Globals.curent_score >= data.cost and Globals.artifacts.size() < 3:
		Globals.artifact_bought.emit(data)
		Globals.curent_score -= data.cost
		Globals.artifacts.append(data.function)
		disabled = true
		cost.text = "BOUGHT"
