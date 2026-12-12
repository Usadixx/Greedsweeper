extends Node2D
class_name Cell

@export var money_worth : int = 5

@onready var tile: Sprite2D = %Tile
@onready var mine: Sprite2D = %Mine
@onready var count: Label = %NeighborCount

var grid_pos : Vector2i

var has_mine := false:
	set(new):
		if has_mine != new:
			has_mine = new
			mine.texture.region = Rect2(randi_range(0, 1) * 16, 0, 16, 16)
			mine.visible = has_mine

var revealed := false:
	set(new):
		if revealed != new:
			revealed = new
			Globals.board.cell_revealed.emit(self)
			tile.hide()
			if !has_mine: Globals.add_score(money_worth, global_position)
			else: Globals.add_score(-money_worth * 2, global_position)

var neighbors : int = 0:
	set(new):
		if neighbors != new:
			neighbors = new
			count.text = str(neighbors)
