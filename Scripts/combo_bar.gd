extends TextureProgressBar

@onready var timer: Timer = %Timer
@onready var combo_label: RichTextLabel = %ComboLabel

var combo_level : int = 0

func _ready() -> void:
	Globals.board_start.connect(func():
		timer_pause.bind(false)
		if Globals.artifacts.has("battery"):
			combo_level += 15
		)
	Globals.board_clear.connect(timer_pause.bind(true))
	Globals.round_start.connect(timer_pause.bind(false))
	Globals.round_clear.connect(timer_pause.bind(true))
	Globals.artifact_bought.connect(func(art):
		if art.function == "clock": timer.wait_time += 5
		)
	max_value = timer.wait_time

func _process(_delta: float) -> void:
	update_timer()

func _on_board_cell_revealed(cell: Cell) -> void:
	if !cell.has_mine:
		set_process(true)
		combo_level += 1
		Globals.combo_level = combo_level
		if combo_level % 10 == 0:
			if Globals.artifacts.has("xray"): Globals.cells["mines"].pick_random().tile.modulate = Color(1.0, 1.0, 1.0, 0.498)
			timer.wait_time = maxf(2.5, timer.wait_time - 0.25)
			max_value = timer.wait_time
		timer.paused = false
		timer.start()
	else:
		@warning_ignore("narrowing_conversion")
		combo_level -= combo_level / 4.0
	combo_level = clamp(combo_level, 0, 999)
	if combo_level == 0: end_combo()

func timer_pause(yesno : bool):
	timer.paused = yesno

func _on_timer_timeout() -> void:
	end_combo()

func update_timer():
	value = timer.time_left
	combo_label.text = "Combo " + str(combo_level) + "X"

func end_combo():
	set_process(false)
	@warning_ignore("incompatible_ternary")
	var final_time : float =  25 + (5 if Globals.artifacts.has("clock") else 0)
	timer.wait_time = final_time
	max_value = timer.wait_time
	combo_level = 0
	Globals.combo_level = combo_level
	value = 0
	combo_label.text = "Combo 0X"
