extends CharacterBody2D

var tween : Tween = null

func _unhandled_input(_event: InputEvent) -> void:
	var dir := Input.get_vector("left", "right", "up", "down").round()
	if Input.is_action_just_pressed("action"):
		grid_mine()
	if tween and tween.is_running(): return
	if dir != Vector2.ZERO:
		grid_move(dir)

func grid_move(dir : Vector2):
	if Globals.Board == null: return
	if tween: tween.kill()
	var current := Globals.Board.local_to_map(Globals.Board.to_local(global_position))
	var target := current + Vector2i(dir)
	if Globals.Board.get_cell_source_id(target) != -1:
		var target_pos := Globals.Board.to_global(Globals.Board.map_to_local(target))
		tween = create_tween()
		tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(self, "global_position", target_pos, 0.065).set_trans(Tween.TRANS_SINE)

func grid_mine():
	var current := Globals.Board.local_to_map(Globals.Board.to_local(global_position))
	for cell : Cell in Globals.Cells["empty"] + Globals.Cells["mines"]:
		var cell_pos := Globals.Board.local_to_map(Globals.Board.to_local(cell.global_position))
		if cell_pos == current:
			cell.revealed = true
