extends TileMapLayer
class_name Board

@warning_ignore("unused_signal")
signal cell_revealed(cell : Cell)

@export var width : int = 10
@export var height : int = 10
@export var mines : int = 12
@export var boards_per_round : int = 3

var cells : Dictionary = {
	"empty" : [],
	"mines" : []
}
var board_count : int = 1

const source_id : int = 0
const alt_id : int = 1

func _ready() -> void:
	board_count = 0
	Globals.round_start.connect(_on_round_start)
	new_board()

func _on_round_start():
	board_count = 1
	@warning_ignore("integer_division")
	boards_per_round = maxi(3 - int(Globals.round_number / 2), 1)
	@warning_ignore("integer_division")
	mines = mini(mines + int(Globals.round_number / 2), 32)
	flip_midpoint()

func new_board():
	print_stack()
	if Globals.artifacts.has("minefield"): mines += 5
	board_count += 1
	Globals.board_count = board_count
	cells["empty"].clear()
	cells["mines"].clear()
	setup_board()
	while get_active_cells().size() < (width * height):
		await get_tree().process_frame
	for i in get_active_cells():
		i.grid_pos = local_to_map(i.position)
		cells["empty"].append(i)
	setup_mines()
	Globals.cells = cells
	if Globals.artifacts.has("blueprism"): Globals.add_score(100, Globals.score_pos)

func setup_board():
	Globals.board = self
	for y in range(height):
		for x in range(width):
			set_cell(Vector2i(x, y), source_id, Vector2i.ZERO, alt_id)

func setup_mines():
	var placed : int = 0
	var tries : int = 0
	while placed < mines:
		tries += 1
		var cell : Cell = cells["empty"].pick_random()
		if cell.neighbors < randi_range(2, 4) or tries > 300:
			cell.has_mine = true
			cells["mines"].append(cell)
			cells["empty"].erase(cell)
			placed += 1
			var around := get_neighbors(cell.grid_pos)
			for other : Cell in cells["empty"]:
				if other.grid_pos in around:
					other.neighbors += 1

func setup_numbers():
	var mine_pos := []
	for mine in cells["mines"]:
		mine_pos.append(local_to_map(mine.position))
	for cell in cells["empty"]:
		cell.grid_pos = local_to_map(cell.position)
		var count : int = 0
		for i in get_neighbors(local_to_map(cell.position)):
			if mine_pos.has(i):
				count += 1
		if count > 0:
			cell.neighbors = count

func reveal_empty_neighbors(cell : Cell):
	for other : Cell in cells["empty"]:
		if other.revealed: continue
		var is_neighbor : bool = abs(get_grid_pos(cell).x - get_grid_pos(other).x) <= 1 and abs(get_grid_pos(cell).y - get_grid_pos(other).y) <= 1
		if is_neighbor:
			other.revealed = true
			if other.neighbors > 0:
				other.neighbors = other.neighbors
			else:
				reveal_empty_neighbors(other)

func _on_cell_revealed(cell: Cell) -> void:
	if cells["empty"].is_empty(): return
	if cell.neighbors == 0 and !cell.has_mine:
		reveal_empty_neighbors(cell)
	if cells["empty"].is_empty(): return
	for c in cells["empty"]:
		if !c.revealed:
			return
	check_clear()

func flip_board():
	var tween : Tween = create_tween()
	var offset := (get_used_rect().size.y * 16) * 0.5
	tween.set_parallel(true)
	tween.tween_property(self, "scale:y", 0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "position:y", offset, 0.5).as_relative().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(flip_midpoint)
	tween.tween_interval(0.05)
	tween.chain().tween_property(self, "scale:y", 1, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", -offset, 0.5).as_relative().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func flip_midpoint():
	clear()
	while get_active_cells().size() > 0:
		await get_tree().process_frame
	new_board()

func check_clear():
	if Globals.artifacts.has("perfection") and !cells["mines"].any(func(i): return i.revealed): Globals.permanent_mult += 0.5
	if Globals.artifacts.has("taxreturn"):
		var count : int = 0
		for c in cells["empty"] + cells["mines"]:
			if is_instance_valid(c) and !c.revealed:
				count += 1
		if count > 0:
			Globals.add_score(count * 15, global_position)
	cells["empty"].clear()
	cells["mines"].clear()
	if board_count >= boards_per_round or Globals.curent_score >= Globals.quota_needed:
		if Globals.quota_needed > Globals.curent_score:
			Globals.game_over.emit()
		else:
			Globals.board_clear.emit()
			Globals.round_number += 1
			if Globals.artifacts.has("redprism"): Globals.permanent_mult += 0.125
			if Globals.artifacts.has("piggybank") and Globals.curent_score > 0:
				Globals.add_score(int(Globals.curent_score * 0.1), Globals.score_pos)
			Globals.board_count = 0
			await get_tree().create_timer(1.0).timeout
			Globals.round_clear.emit()
	else:
		flip_board()
		Globals.board_clear.emit()

# hamburger helper

func get_grid_pos(cell : Cell) -> Vector2i:
	var grid_pos : Vector2i = local_to_map(cell.position)
	return grid_pos

func get_neighbors(cell : Vector2i) -> Array:
	var surronding_cells := []
	var neighbor : Vector2i
	for y in range(3):
		for x in range(3):
			neighbor = cell + Vector2i(x - 1, y - 1)
			if neighbor == cell: continue
			if get_cell_source_id(neighbor) != -1:
				surronding_cells.append(neighbor)
	return surronding_cells

func get_active_cells() -> Array:
	var active : Array = []
	for child in get_children():
		if child is Cell and !child.is_queued_for_deletion():
			active.append(child)
	return active
