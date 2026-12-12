extends TileMapLayer
class_name Board

signal cell_revealed(cell : Cell)

@export var width : int = 16
@export var height : int = 16
@export var mines : int = 30

var cells : Dictionary = {
	"empty" : [],
	"mines" : []
}

const source_id : int = 0
const alt_id : int = 1

func _ready() -> void:
	setup_board()
	await get_tree().process_frame
	for i in get_children():
		if i is Cell:
			cells["empty"].append(i)
	setup_mines()
	setup_numbers()
	Globals.cells = cells

func setup_board():
	Globals.board = self
	for y in range(height):
		for x in range(width):
			set_cell(Vector2i(x, y), source_id, Vector2i.ZERO, alt_id)

func setup_mines():
	var placed : int = 0
	while placed < mines:
		var idx = randi() % cells["empty"].size()
		if !cells["empty"][idx].has_mine:
			cells["empty"][idx].has_mine = true
			cells["mines"].append(cells["empty"][idx])
			cells["empty"].erase(cells["empty"][idx])
			placed += 1
	print(placed)

func setup_numbers():
	var mine_pos := []
	for mine in cells["mines"]:
		mine_pos.append(local_to_map(mine.position))
	for cell in cells["empty"]:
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
	if cell.neighbors == 0 and !cell.has_mine:
		reveal_empty_neighbors(cell)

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
