extends Node2D
class_name Cell

signal cell_revealed(cell)

var has_mine := false
var revealed := false
var neighbors : int = 0:
	set(new_neighbor):
		if neighbors != new_neighbor:
			neighbors = new_neighbor
			$BG/NeighborCount.text = str(neighbors)
