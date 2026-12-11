extends TileMapLayer
class_name Board

@export var width : int = 16
@export var height : int = 16
@export var mines : int = 32


var cells : Dictionary = {
	"empty" : [],
	"mines" : []
}

const source_id : int = 0
const alt_id : int = 1

func _ready() -> void:
	setup_board()
	await get_tree().process_frame
	cells["empty"] = get_children()
	setup_mines()
	setup_numbers()
	Globals.Cells = cells

func setup_board():
	Globals.Board = self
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

func reveal_empty_neighbors(cell : Cell):
	for other : Cell in cells["empty"]:
		var neighbors := get_neighbors(local_to_map(cell.position))
		other.revealed = true
		for n : Cell in neighbors:
			if other.neighbor_mines > 0:
				other.neighbors = other.neighbor_mines
			else:
				reveal_empty_neighbors(other)
