class_name RaidHud
extends Control
## Shows the raid while this machine's player is in it: the time left, and
## progress while extracting.

var raid: Raid

@onready var _timer_label: Label = %TimerLabel
@onready var _extract_chip: Control = %ExtractChip
@onready var _extract_bar: StatBar = %ExtractBar


func _ready() -> void:
	_extract_chip.hide()


## Shows how far along this machine's player is in an extraction zone.
func show_extraction_progress(fraction: float) -> void:
	_extract_chip.visible = fraction > 0.0
	_extract_bar.show_value(fraction, 1.0)


func _process(_delta: float) -> void:
	if raid == null:
		return
	_timer_label.visible = raid.is_running()
	var seconds := ceili(raid.time_left)
	_timer_label.text = "%d:%02d" % [seconds / 60, seconds % 60]
	if not raid.is_running():
		_extract_chip.hide()
