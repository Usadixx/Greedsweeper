extends Node2D
class_name Cell

@onready var tile: Sprite2D = %Tile
@onready var mine: Sprite2D = %Mine
@onready var count: Label = %NeighborCount

var has_mine := false:
	set(new):
		if has_mine != new:
			has_mine = new
			mine.show()

var revealed := false:
	set(new):
		if revealed != new:
			revealed = new
			tile.hide()

var neighbors : int = 0:
	set(new):
		if neighbors != new:
			neighbors = new
			count.text = str(neighbors)
