extends CharacterBody2D

@onready var sprite: Sprite2D = %Sprite

var tween : Tween = null

var first : bool = true

func _ready() -> void:
	position = Globals.board.to_global(Globals.board.map_to_local(Globals.board.get_used_cells().pick_random()))

func _unhandled_input(_event: InputEvent) -> void:
	var dir := Input.get_vector("left", "right", "up", "down").round()
	if Input.is_action_just_pressed("action"):
		grid_mine()
	if tween and tween.is_running(): return
	if dir != Vector2.ZERO:
		grid_move(dir)

func grid_move(dir : Vector2):
	if Globals.board == null: return
	if tween: tween.kill()
	sprite.flip_h = true if (dir.x < 0 or dir.y < 0) else false
	var current := Globals.board.local_to_map(Globals.board.to_local(global_position))
	var target := current + Vector2i(dir)
	if Globals.board.get_cell_source_id(target) != -1:
		var target_pos := Globals.board.to_global(Globals.board.map_to_local(target))
		tween = create_tween()
		tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		sprite.offset.y = -5
		tween.parallel().tween_property(self, "global_position", target_pos, 0.065).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "offset:y", 0, 0.065).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
		await tween.finished
		Globals.player_pos = global_position

func grid_mine():
	var current := Globals.board.local_to_map(Globals.board.to_local(global_position))
	for cell : Cell in Globals.cells["empty"] + Globals.cells["mines"]:
		var cell_pos := Globals.board.local_to_map(Globals.board.to_local(cell.global_position))
		if cell_pos == current:
			if first:
				first = false
				cell.money_worth += 15
				cell.has_mine = false
			cell.revealed = true
