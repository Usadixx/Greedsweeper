extends CharacterBody2D
class_name Player

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var step: AudioStreamPlayer = %Step
@onready var dig: AudioStreamPlayer = %Dig

var tween : Tween = null

var can_move : bool = true
var speed_modifier : float = 1
var first : bool = true

func _ready() -> void:
	Globals.artifact_bought.connect(func(_art):
		if Globals.artifacts.has("hermesboots"): speed_modifier = 0.5
		)
	Globals.board.cell_revealed.connect(func(_cell):
		if Globals.artifacts.has("martshat"):
			speed_modifier = 1.0 - (minf(Globals.combo_level, 10) / 20.0)
		)
	Globals.board_clear.connect(board_clear)
	await get_tree().process_frame
	global_position = Globals.board.to_global(Globals.board.map_to_local(Globals.board.get_used_cells().pick_random()))

func _unhandled_input(_event: InputEvent) -> void:
	if !can_move: return
	var dir := Input.get_vector("left", "right", "up", "down").round()
	if Input.is_action_just_pressed("action"):
		grid_mine()
	if Input.is_action_just_pressed("addmoney"):
		Globals.curent_score += 1000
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
		tween.parallel().tween_property(self, "global_position", target_pos, 0.065 * speed_modifier).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "offset:y", 0, 0.065 * speed_modifier).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
		await tween.finished
		step.play()
		Globals.player_pos = global_position

func grid_mine():
	if Globals.cells.is_empty(): return
	var current := Globals.board.local_to_map(Globals.board.to_local(global_position))
	for cell : Cell in Globals.cells["empty"] + Globals.cells["mines"]:
		if !is_instance_valid(cell): continue
		var cell_pos := Globals.board.local_to_map(Globals.board.to_local(cell.global_position))
		if cell_pos == current:
			if cell.revealed: return
			dig.play()
			if first:
				first = false
				cell.money_worth += 50 if Globals.artifacts.has("luckyclover") else 15
				if cell.has_mine:
					cell.has_mine = false
					Globals.cells["mines"].erase(cell)
					Globals.cells["empty"].append(cell)
				Globals.board.setup_numbers()
			cell.revealed = true
			if Globals.artifacts.has("magnet"):
				var safe = Globals.cells["empty"].filter(func(c): return is_instance_valid(c) and !c.revealed and c.grid_pos in Globals.board.get_neighbors(current))
				if !safe.is_empty(): safe.pick_random().revealed = true
			if Globals.artifacts.has("cubicbomb"):
				for c in Globals.cells["empty"]:
					if is_instance_valid(c) and !c.revealed and c.grid_pos in Globals.board.get_surrounding_cells(current): c.revealed = true

func board_clear():
	if tween: tween.kill()
	sprite.offset = Vector2.ZERO
	can_move = false
	await get_tree().create_timer(0.25).timeout
	tween = create_tween()
	sprite.play("piece")
	tween.tween_property(self, "global_position", Vector2(136, 40), 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(0.35)
	tween.tween_property(self, "global_position", Globals.board.to_global(Globals.board.map_to_local(Globals.board.get_used_cells().pick_random())), 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tween.finished
	sprite.play("default")
	first = true
	can_move = true
	Globals.board_start.emit()

func explode():
	if Globals.artifacts.has("landmine"): return
	speed_modifier = 2
	sprite.modulate =  Color(0.227, 0.169, 0.259, 1.0)
	await get_tree().create_timer(5).timeout
	@warning_ignore("incompatible_ternary")
	speed_modifier = 1 if !Globals.artifacts.has("hermesboots") else 0.5
	sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
