class_name RaidHud
extends Control
## Shows the raid while this machine's player is in it: the time left,
## progress while extracting, and the map's announcements.

var raid: Raid

@onready var _timer_label: Label = %TimerLabel
@onready var _extract_chip: Control = %ExtractChip
@onready var _extract_bar: StatBar = %ExtractBar
@onready var _announcement: Label = %AnnouncementLabel

## How long an announcement stays up, in seconds.
@export var announcement_time := 4.0

var _announcement_tween: Tween


func _ready() -> void:
	_extract_chip.hide()
	_announcement.hide()


## Shows text for a while, replacing any announcement still up.
func announce(text: String) -> void:
	if _announcement_tween != null:
		_announcement_tween.kill()
	_announcement.text = text
	_announcement.modulate.a = 1.0
	_announcement.show()
	_announcement_tween = create_tween()
	_announcement_tween.tween_interval(announcement_time)
	_announcement_tween.tween_property(_announcement, ^"modulate:a", 0.0, 0.6)
	_announcement_tween.tween_callback(_announcement.hide)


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
