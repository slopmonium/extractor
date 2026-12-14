class_name RaidHud
extends Control
## Shows the raid: time left, progress while extracting, and how the raid
## went for this machine's player.

var raid: Raid

@onready var _timer_label: Label = %TimerLabel
@onready var _extract_label: Label = %ExtractLabel
@onready var _banner: Label = %Banner


## Shows how far along this machine's player is in an extraction zone.
func show_extraction_progress(fraction: float) -> void:
	_extract_label.text = "EXTRACTING %d%%" % roundi(fraction * 100.0) if fraction > 0.0 else ""


func _process(_delta: float) -> void:
	if raid == null:
		return
	var seconds := ceili(raid.time_left)
	var clock := "%d:%02d" % [seconds / 60, seconds % 60]
	var extracted := raid.has_extracted(multiplayer.get_unique_id())
	match raid.phase:
		Raid.Phase.WAITING:
			_timer_label.text = ""
			_banner.text = "WAITING FOR THE HOST"
		Raid.Phase.RUNNING:
			_timer_label.text = clock
			_banner.text = "EXTRACTED\nWaiting for the others" if extracted else ""
		Raid.Phase.OVER:
			_timer_label.text = ""
			_banner.text = "%s\nNext raid in %d" % ["EXTRACTED" if extracted else "LEFT BEHIND", seconds]
	if not raid.is_running() or extracted:
		_extract_label.text = ""
