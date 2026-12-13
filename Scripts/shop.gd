extends Control

@export var artifacts : Array[Artifact] = []
@export var artifact_scene : PackedScene

@onready var holder: VBoxContainer = %Artifacts

var can_hold := 3

func _ready() -> void:
	Globals.round_clear.connect(roll_shop)

func roll_shop():
	var available : Array = []
	for i in available:
		if Globals.artifacts.has(i.function):
			available.append(i)
	available.shuffle()
	
	for j in mini(3, available.size()):
		var artifact : ArtifactPower = holder.get_child(j)
		if j < available.size():
			artifact.setup(available[j])
		else:
			artifact.hide()

func _on_done_pressed() -> void:
	hide()
	Globals.round_start.emit()
