@tool
class_name Badge
extends PanelContainer
## Arcane's pill badge (RarityBadge, status chips): small medium-weight text
## on a ~10% tint of one colour with a ~30% border of it.

@export var text := "":
	set(value):
		text = value
		if _label != null:
			_label.text = value
@export var tone := ArcanePalette.MUTED_FOREGROUND:
	set(value):
		tone = value
		_restyle()

var _label: Label


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size_flags_vertical = SIZE_SHRINK_CENTER
	_label = Label.new()
	_label.add_theme_font_size_override(&"font_size", 12)
	_label.add_theme_font_override(&"font", preload("res://assets/fonts/Geist-Medium.woff2"))
	add_child(_label, false, INTERNAL_MODE_FRONT)


func _ready() -> void:
	_label.text = text
	_restyle()


func _restyle() -> void:
	if _label == null:
		return
	var pill := StyleBoxFlat.new()
	pill.bg_color = Color(tone, 0.1)
	pill.border_color = Color(tone, 0.3)
	pill.set_border_width_all(1)
	pill.set_corner_radius_all(999)
	pill.content_margin_left = 10
	pill.content_margin_right = 10
	pill.content_margin_top = 2
	pill.content_margin_bottom = 3
	pill.anti_aliasing = true
	add_theme_stylebox_override(&"panel", pill)
	_label.add_theme_color_override(&"font_color", tone)
