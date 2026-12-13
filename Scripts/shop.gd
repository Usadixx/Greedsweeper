extends Control

@export var artifacts : Array[Artifact] = []
@export var artifact_scene : PackedScene

@onready var holder: VBoxContainer = %Artifacts

var can_hold := 3

func _ready() -> void:
	Globals.round_clear.connect(roll_shop)

func roll_shop():
	for c in holder.get_children():
		c.queue_free()
	
	var available : Array = []
	for i in artifacts:
		if !Globals.artifacts.has(i.function):
			available.append(i)
	available.shuffle()
	
	for j in mini(can_hold, available.size()):
		var artifact : ArtifactPower = artifact_scene.instantiate()
		holder.add_child(artifact)
		artifact.setup(available[j])
	holder.get_child(0).grab_focus()

func _on_done_pressed() -> void:
	hide()
	Globals.round_start.emit()
