extends TextureProgressBar

@onready var timer: Timer = %Timer
@onready var combo_label: RichTextLabel = %ComboLabel

var combo_level : int = 0

func _ready() -> void:
	Globals.board_start.connect(timer_pause.bind(false))
	Globals.board_clear.connect(timer_pause.bind(true))
	Globals.round_start.connect(timer_pause.bind(false))
	Globals.round_clear.connect(timer_pause.bind(true))
	max_value = timer.wait_time

func _process(_delta: float) -> void:
	update_timer()

func _on_board_cell_revealed(cell: Cell) -> void:
	if !cell.has_mine:
		set_process(true)
		combo_level += 1
		Globals.combo_level = combo_level
		if combo_level % 10 == 0:
			timer.wait_time -= 0.25
			timer.wait_time = maxf(2.5, timer.wait_time - 0.25)
			max_value = timer.wait_time
		timer.start()
	else:
		combo_level -= combo_level / 2.5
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
	timer.wait_time = 25
	max_value = timer.wait_time
	combo_level = 0
	Globals.combo_level = combo_level
	value = 0
	combo_label.text = "Combo 0X"
