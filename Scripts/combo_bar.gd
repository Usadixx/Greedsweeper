extends TextureProgressBar

@onready var timer: Timer = %Timer
@onready var combo_label: RichTextLabel = %ComboLabel

var combo_level : int = 0

func _ready() -> void:
	Globals.round_clear.connect(func():
		timer.paused = true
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
			timer.wait_time -= 0.25
			timer.wait_time = clamp(timer.wait_time, 2.5, timer.wait_time)
			print(timer.wait_time)
		timer.start()
	else:
		end_combo()

func _on_timer_timeout() -> void:
	end_combo()

func update_timer():
	value = timer.time_left
	combo_label.text = "Combo " + str(combo_level) + "X"

func end_combo():
	set_process(false)
	combo_level = 0
	Globals.combo_level = combo_level
	value = 0
	combo_label.text = "Combo 0X"
