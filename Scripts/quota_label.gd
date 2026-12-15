extends RichTextLabel

var quota : int = 0

func _ready() -> void:
	Globals.round_start.connect(change_quota)
	change_quota.call_deferred()

func change_quota():
	var round_target : int = int(500 * pow(1.85, Globals.round_number))
	var score_target : int = Globals.curent_score + 500 + (Globals.round_number * 250)
	quota = maxi(round_target, score_target)
	if Globals.artifacts.has("chocolate"): quota = int(quota * 0.9)
	Globals.quota_needed = quota
	text = "[wave amp=5.0 freq=5.0 connected=1]Money needed: " + str(quota) + "$" 
