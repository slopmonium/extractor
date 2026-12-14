@tool
class_name StarfieldBackdrop
extends Control
## Arcane's page background: Obsidian with its `arcane-stars` dot grid, a
## faint parchment grid with a sparser gold one offset over it.

const _GRIDS := [
	# spacing, offset, colour
	[48.0, Vector2.ZERO, Color(ArcanePalette.FOREGROUND, 0.09)],
	[97.0, Vector2(23, 41), Color(ArcanePalette.PRIMARY, 0.07)],
]

@export var background := ArcanePalette.BACKGROUND:
	set(value):
		background = value
		queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), background)
	for grid: Array in _GRIDS:
		var spacing: float = grid[0]
		var offset: Vector2 = grid[1]
		var dot: Color = grid[2]
		var y := offset.y
		while y < size.y:
			var x := offset.x
			while x < size.x:
				draw_rect(Rect2(x, y, 1.0, 1.0), dot)
				x += spacing
			y += spacing
