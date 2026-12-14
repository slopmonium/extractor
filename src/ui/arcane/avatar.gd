@tool
class_name Avatar
extends Control
## A round avatar with a name's initials, like Arcane's Avatar fallback.

@export var display_name := "":
	set(value):
		display_name = value
		queue_redraw()
@export var ring := ArcanePalette.BORDER:
	set(value):
		ring = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(36, 36)
	mouse_filter = MOUSE_FILTER_IGNORE


static func initials_of(text: String) -> String:
	var words := text.strip_edges().split(" ", false)
	if words.is_empty():
		return "?"
	if words.size() == 1:
		return words[0].left(2).to_upper()
	return (words[0].left(1) + words[-1].left(1)).to_upper()


func _draw() -> void:
	var centre := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	draw_circle(centre, radius, ArcanePalette.SECONDARY, true, -1.0, true)
	draw_circle(centre, radius - 0.5, ring, false, 1.0, true)
	var font := get_theme_font(&"font", &"Button")
	var font_size := roundi(radius * 0.7)
	var text := initials_of(display_name)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := centre.y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	draw_string(font, Vector2(centre.x - width * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ArcanePalette.FOREGROUND)
