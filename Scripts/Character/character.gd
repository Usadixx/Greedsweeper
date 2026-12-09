extends CharacterBody2D

var tween : Tween = null

func _unhandled_input(_event: InputEvent) -> void:
	var dir := Input.get_vector("left", "right", "up", "down").round()
	if tween and tween.is_running(): return
	if dir != Vector2.ZERO:
		grid_move(dir)

func grid_move(dir : Vector2):
	if Globals.Board == null: return
	if tween: tween.kill()
	var board := Globals.Board
	var current := board.local_to_map(board.to_local(global_position))
	var target := current + Vector2i(dir)
	if board.get_cell_source_id(target) != -1:
		var target_pos := board.to_global(board.map_to_local(target))
		tween = create_tween()
		tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(self, "global_position", target_pos, 0.05).set_trans(Tween.TRANS_SINE)
