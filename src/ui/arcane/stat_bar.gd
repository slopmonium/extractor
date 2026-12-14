@tool
class_name StatBar
extends VBoxContainer
## Arcane's StatBar: a caption with the value in mono on the right, over a
## rounded meter. `bar_style` is a ProgressBar variation of the theme
## (HealthBar, ManaBar, SuccessBar; empty for gold).

@export var caption := "":
	set(value):
		caption = value
		if _caption != null:
			_caption.text = value
## Show the value as "68%" rather than "68 / 100".
@export var percent := false
@export var bar_style: StringName = &"":
	set(value):
		bar_style = value
		if _bar != null:
			_bar.theme_type_variation = value

var _caption: Label
var _value: Label
var _bar: ProgressBar


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 6)
	var header := HBoxContainer.new()
	_caption = Label.new()
	_caption.add_theme_font_size_override(&"font_size", 12)
	_caption.add_theme_color_override(&"font_color", ArcanePalette.MUTED_FOREGROUND)
	_caption.size_flags_horizontal = SIZE_EXPAND_FILL
	_value = Label.new()
	_value.theme_type_variation = &"MonoLabel"
	_value.add_theme_font_size_override(&"font_size", 12)
	header.add_child(_caption)
	header.add_child(_value)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = 8
	add_child(header, false, INTERNAL_MODE_FRONT)
	add_child(_bar, false, INTERNAL_MODE_FRONT)


func _ready() -> void:
	_caption.text = caption
	_bar.theme_type_variation = bar_style


func show_value(current: float, maximum: float) -> void:
	_bar.max_value = maxf(maximum, 0.001)
	_bar.value = current
	if percent:
		_value.text = "%d%%" % roundi(_bar.ratio * 100.0)
	else:
		_value.text = "%d / %d" % [ceili(current), ceili(maximum)]
