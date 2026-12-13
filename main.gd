extends Node

@onready var scene_container: Node = %SceneContainer

func _ready() -> void:
	Globals.change_scene.connect(change_scene)
	change_scene("res://Scenes/main_menu.tscn")

func change_scene(scene : String):
	if scene_container.get_child_count() > 0:
		var old := scene_container.get_child(0)
		await transition(old)
	var new : PackedScene = load(scene)
	scene_container.add_child(new.instantiate())

func transition(node : Variant):
	var tween : Tween = create_tween()
	tween.tween_property(node, "global_position:y", 500, 1).set_trans(Tween.TRANS_QUINT)
	await tween.finished
	node.queue_free()
