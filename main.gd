extends Node

@onready var scene_container: Node = %SceneContainer
@onready var bg: ColorRect = %BG

var tween : Tween

func _ready() -> void:
	Globals.change_scene.connect(change_scene)
	Globals.round_clear.connect(func():
		var color_tween : Tween = create_tween()
		color_tween.tween_property(bg, "color:h", randf(), randf_range(2.5, 10)))
	change_scene("res://Scenes/main_menu.tscn")

func change_scene(scene : String) -> void:
	if tween and tween.is_running(): return
	var old : Node = null
	if scene_container.get_child_count() > 0:
		old = scene_container.get_child(0)
		get_viewport().gui_release_focus()
	var new_scene : PackedScene = load(scene)
	var new := new_scene.instantiate()
	scene_container.add_child(new)
	await transition(old, new)

func transition(from = null, to = null) -> void:
	to.position.y = 500
	tween = create_tween()
	if from: tween.tween_property(from, "position:y", -500, 1.0).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	tween.tween_property(to, "position:y", 0, 1.0).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await tween.finished
	if from: from.queue_free()
