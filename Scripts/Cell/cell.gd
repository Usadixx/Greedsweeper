extends Node2D
class_name Cell

@export var money_worth : int = 2

@onready var tile: Sprite2D = %Tile
@onready var mine: Sprite2D = %Mine
@onready var count: Label = %NeighborCount
@onready var explosion: AnimatedSprite2D = %Explosion
@onready var explosion_collision: CollisionShape2D = %ExplosionCollision
@onready var collision: CollisionShape2D = %Collision
@onready var explosion_area: Area2D = %ExplosionArea
@onready var boom: AudioStreamPlayer = %Boom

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
			@warning_ignore("integer_division")
			var mult : float = minf(1.0 + int(Globals.combo_level / 10) * 0.25, 3.0 if !Globals.artifacts.has("nocap") else 999.0)
			mult += Globals.permanent_mult
			if Globals.artifacts.has("nickel"): money_worth += 5
			if Globals.artifacts.has("pacifist"):
				if !has_mine: Globals.streak += 1
				else: Globals.streak = 0
				if Globals.streak % 20 == 0: Globals.add_score(100, global_position)
			if Globals.artifacts.has("pinkbow"): mult += 0.5
			if Globals.artifacts.has("friendlysmile"): mult += (Globals.board.get_neighbors(grid_pos).size() - neighbors) * 0.1
			if Globals.artifacts.has("minefield"): mult += Globals.cells["mines"].size() * 0.1
			if Globals.artifacts.has("wirecutter"):
				if has_mine and randi_range(0,1) == 1:
					has_mine = false
					money_worth = 0
			@warning_ignore("narrowing_conversion")
			if !has_mine:
				if Globals.artifacts.has("slotmachine") and neighbors == 0: mult *= 2.0 if randi_range(0, 1) == 1 else 0.5
				@warning_ignore("narrowing_conversion")
				if Globals.artifacts.has("grandmaster"): if !has_mine: money_worth *= 1.5
				@warning_ignore("narrowing_conversion")
				Globals.add_score(money_worth * mult, global_position)
			else:
				@warning_ignore("narrowing_conversion")
				var penalty : int = int(money_worth * mult * 1.5) + int(maxi(0, Globals.curent_score) * 0.125)
				Globals.add_score(-penalty, global_position)
				explode_chain()

var neighbors : int = 0:
	set(new):
		if neighbors != new:
			neighbors = new
			if neighbors > 0: 
				count.text = str(neighbors)
				match neighbors:
					1:
						count.add_theme_color_override("font_color", Color(0.278, 0.682, 0.898))
					2:
						count.add_theme_color_override("font_color", Color(0.216, 0.608, 0.451))
					3:
						count.add_theme_color_override("font_color", Color(0.929, 0.271, 0.208))
					4:
						count.add_theme_color_override("font_color", Color(0.929, 0.392, 0.173))
					5:
						count.add_theme_color_override("font_color", Color(0.49, 0.0, 0.196))
					6:
						count.add_theme_color_override("font_color", Color(0.443, 0.506, 0.737))
					7:
						count.add_theme_color_override("font_color", Color(0.525, 0.192, 0.627))
					8:
						count.add_theme_color_override("font_color", Color(0.196, 0.133, 0.227))

func _ready() -> void:
	money_worth += Globals.round_number * 2
	if Globals.artifacts.has("goldbar"): money_worth += 30

func explode_chain():
	explosion_collision.set_deferred("disabled", false)
	await get_tree().create_timer(randf_range(0.01,0.25)).timeout
	explosion.flip_h = randi_range(0,1)
	explosion.play("boom")
	boom.play()
	for m in explosion_area.get_overlapping_areas():
		var chain_mine : Cell = m.get_parent()
		if !chain_mine.revealed and chain_mine.has_mine:
			chain_mine.revealed = true
		
	await explosion.animation_finished
	explosion_collision.set_deferred("disabled", true)

func _on_explosion_area_body_entered(body: Node2D) -> void:
	if body is not Player: return
	var player : Player = body
	player.explode()
