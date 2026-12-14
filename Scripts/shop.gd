extends Control

@export var artifacts : Array[Artifact] = []
@export var artifact_scene : PackedScene
@export var reroll_cost : int = 250

var free_roll : bool = false:
	set(new):
		if free_roll != new:
			free_roll = new
			if free_roll: reroll.text = "FREE"

@onready var reroll: Button = %Reroll

@onready var holder: VBoxContainer = %Artifacts

var can_hold := 3

func _ready() -> void:
	reroll.text = "Reroll: " + str(reroll_cost) + "$"
	Globals.round_clear.connect(func():
		if Globals.artifacts.has("slotmachine"): free_roll = true
		roll_shop()
		)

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
	await get_tree().process_frame
	holder.get_child(0).grab_focus()

func _on_done_pressed() -> void:
	hide()
	Globals.round_start.emit()

func _on_reroll_pressed() -> void:
	if free_roll: roll_shop()
	elif Globals.curent_score >= reroll_cost:
		Globals.curent_score -= reroll_cost
		reroll_cost += 100
		reroll.text = "Reroll: " + str(reroll_cost) + "$"
		roll_shop()
