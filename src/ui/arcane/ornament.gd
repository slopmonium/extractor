@tool
class_name Ornament
extends Control
## Arcane's chapter divider: hairlines fading in from the edges, then an
## outlined diamond, a solid larger one and another outlined one.

const _GAP := 14.0

@export var color := ArcanePalette.PRIMARY:
	set(value):
		color = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(160, 12)
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var middle := size * 0.5
	var reach := 7.0 + _GAP + 3.0 + _GAP  # half the diamonds' row
	var hairline := ArcanePalette.BORDER
	_hairline(Vector2(0, middle.y), Vector2(middle.x - reach, middle.y), Color(hairline, 0.0), hairline)
	_hairline(Vector2(middle.x + reach, middle.y), Vector2(size.x, middle.y), hairline, Color(hairline, 0.0))
	_diamond(middle, 5.0, true)
	_diamond(middle - Vector2(5.0 + _GAP + 3.0, 0), 3.0, false)
	_diamond(middle + Vector2(5.0 + _GAP + 3.0, 0), 3.0, false)


func _hairline(from: Vector2, to: Vector2, from_color: Color, to_color: Color) -> void:
	draw_polyline_colors(PackedVector2Array([from, to]), PackedColorArray([from_color, to_color]), 1.0, true)


func _diamond(centre: Vector2, radius: float, filled: bool) -> void:
	var points := PackedVector2Array([
		centre + Vector2(0, -radius), centre + Vector2(radius, 0),
		centre + Vector2(0, radius), centre + Vector2(-radius, 0),
	])
	if filled:
		draw_colored_polygon(points, color)
	else:
		points.append(points[0])
		draw_polyline(points, color, 1.0, true)
