@tool
class_name CornerFrame
extends Node
## Draws Arcane's gold L-brackets in the corners of its parent Control, over
## the parent's own panel. Add it as a child of the one or two featured cards
## of a view; it takes no space in a container.

@export var length := 12.0
@export var inset := 8.0
@export var color := Color(ArcanePalette.PRIMARY, 0.7)

var _target: Control


func _enter_tree() -> void:
	_target = get_parent() as Control
	if _target != null:
		_target.draw.connect(_draw_on_target)
		_target.queue_redraw()


func _exit_tree() -> void:
	if _target != null and _target.draw.is_connected(_draw_on_target):
		_target.draw.disconnect(_draw_on_target)
		_target.queue_redraw()
	_target = null


func _draw_on_target() -> void:
	var box := Rect2(Vector2.ONE * inset, _target.size - Vector2.ONE * inset * 2.0)
	for corner in [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]:
		var toward_x := signf(box.get_center().x - corner.x)
		var toward_y := signf(box.get_center().y - corner.y)
		_target.draw_polyline(PackedVector2Array([
			corner + Vector2(length * toward_x, 0), corner, corner + Vector2(0, length * toward_y),
		]), color, 1.0, true)
