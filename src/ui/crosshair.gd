class_name Crosshair
extends Control
## A simple cross at the centre of the screen that flashes on a hit.

@export var arm_length := 8.0
@export var gap := 4.0
@export var thickness := 2.0
@export var color := Color(1.0, 1.0, 1.0, 0.9)
@export var hit_color := Color(1.0, 0.25, 0.2)

var _hit := 0.0


## Flashes the hit colour; longer for a kill.
func show_hit(killed: bool) -> void:
	_hit = 2.0 if killed else 1.0


func _process(delta: float) -> void:
	if _hit > 0.0:
		_hit = maxf(_hit - delta * 6.0, 0.0)
		queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var current := color.lerp(hit_color, clampf(_hit, 0.0, 1.0))
	var reach := gap + arm_length + _hit * 3.0
	for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(center + direction * gap, center + direction * reach, current, thickness)
