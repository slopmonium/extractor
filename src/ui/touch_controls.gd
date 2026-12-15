class_name TouchControls
extends Control
## On-screen controls for touch screens: a floating stick on the left to
## move, dragging anywhere else to look, and buttons to fire (drag on it to
## aim while firing), jump, crouch (toggle), reload, use, med, bag and pause. Draws itself
## and only reports state; TouchInputSource turns it into player input.

## A finger moved on the look area or the fire button, in pixels.
signal look_dragged(relative: Vector2)
signal pause_pressed
signal bag_pressed

enum Role { NONE, STICK, LOOK, FIRE, JUMP, CROUCH, RELOAD, USE, MED, BAG, PAUSE }

const LABELS: Dictionary[int, String] = {
	Role.FIRE: "FIRE",
	Role.JUMP: "JUMP",
	Role.CROUCH: "CROUCH",
	Role.RELOAD: "RELOAD",
	Role.USE: "USE",
	Role.MED: "MED",
	Role.BAG: "BAG",
	Role.PAUSE: "II",
}

## Touches starting in this fraction of the width, from the left, move.
@export_range(0.1, 0.9) var stick_zone := 0.4
@export var stick_radius := 90.0
## Pushing the stick this far forward (0 to 1) sprints.
@export_range(0.0, 1.0) var sprint_threshold := 0.9
## Outline and label colour; fills are dark so the controls read on any background.
@export var color := Color(ArcanePalette.FOREGROUND, 0.7)
@export var fill_color := Color(ArcanePalette.BACKGROUND, 0.35)
@export var pressed_color := Color(ArcanePalette.PRIMARY, 0.9)

var move := Vector2.ZERO
var sprint := false
var fire := false
var jump := false
var crouch := false
var reload := false
var use := false
var med := false

# Touch index -> Role of each finger on the screen.
var _touches: Dictionary[int, int] = {}
# Touch index -> where that finger was last seen. Movement is worked out from
# this rather than taken from InputEventScreenDrag.relative: Godot 4.8's web
# platform computes relative against the wrong finger when two move at once
# (it keys the previous position by the event's slot, not the finger), which
# made the view jump while moving and looking together.
var _last_positions: Dictionary[int, Vector2] = {}
var _stick_origin := Vector2.ZERO
var _stick_offset := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(_release_all)
	resized.connect(queue_redraw)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var touch := make_input_local(event) as InputEventScreenTouch
		if touch.pressed:
			_press(touch.index, touch.position)
		else:
			_release(touch.index)
	elif event is InputEventScreenDrag:
		var drag := make_input_local(event) as InputEventScreenDrag
		_drag(drag.index, drag.position)
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


## Button layout for the current size: Role -> (centre x, centre y, radius).
func _buttons() -> Dictionary[int, Vector3]:
	var s := size
	return {
		Role.FIRE: Vector3(s.x - 170.0, s.y - 170.0, 80.0),
		Role.JUMP: Vector3(s.x - 335.0, s.y - 95.0, 50.0),
		Role.CROUCH: Vector3(s.x - 330.0, s.y - 250.0, 44.0),
		Role.RELOAD: Vector3(s.x - 180.0, s.y - 345.0, 40.0),
		Role.USE: Vector3(s.x - 330.0, s.y - 390.0, 40.0),
		Role.MED: Vector3(s.x - 470.0, s.y - 330.0, 36.0),
		Role.BAG: Vector3(s.x - 136.0, 56.0, 32.0),
		Role.PAUSE: Vector3(s.x - 56.0, 56.0, 32.0),
	}


func _press(index: int, at: Vector2) -> void:
	var role := _button_at(at)
	if role == Role.NONE:
		var stick_free := not _touches.values().has(Role.STICK)
		role = Role.STICK if at.x < size.x * stick_zone and stick_free else Role.LOOK
	_touches[index] = role
	_last_positions[index] = at
	match role:
		Role.STICK:
			_stick_origin = at
			_stick_offset = Vector2.ZERO
		Role.FIRE:
			fire = true
		Role.JUMP:
			jump = true
		Role.CROUCH:
			crouch = not crouch
		Role.RELOAD:
			reload = true
		Role.USE:
			use = true
		Role.MED:
			med = true
		Role.BAG:
			bag_pressed.emit()
		Role.PAUSE:
			pause_pressed.emit()


func _drag(index: int, at: Vector2) -> void:
	var relative: Vector2 = at - _last_positions.get(index, at)
	_last_positions[index] = at
	match _touches.get(index, Role.NONE):
		Role.STICK:
			_stick_offset = (at - _stick_origin).limit_length(stick_radius)
			var tilt := _stick_offset / stick_radius
			move = Vector2(tilt.x, -tilt.y)
			sprint = move.y >= sprint_threshold
		Role.LOOK, Role.FIRE:
			look_dragged.emit(relative)


func _release(index: int) -> void:
	var role: int = _touches.get(index, Role.NONE)
	_touches.erase(index)
	_last_positions.erase(index)
	match role:
		Role.STICK:
			move = Vector2.ZERO
			sprint = false
		Role.FIRE:
			fire = false
		Role.JUMP:
			jump = false
		Role.RELOAD:
			reload = false
		Role.USE:
			use = false
		Role.MED:
			med = false


func _release_all() -> void:
	_touches.clear()
	_last_positions.clear()
	move = Vector2.ZERO
	sprint = false
	fire = false
	jump = false
	crouch = false
	reload = false
	use = false
	med = false
	queue_redraw()


func _button_at(at: Vector2) -> int:
	var buttons := _buttons()
	for role in buttons:
		var button := buttons[role]
		if at.distance_to(Vector2(button.x, button.y)) <= button.z * 1.15:
			return role
	return Role.NONE


func _draw() -> void:
	var font := get_theme_font(&"font", &"MonoLabel")
	var font_size := 16
	var buttons := _buttons()
	var held := _touches.values()
	for role in buttons:
		var button := buttons[role]
		var center := Vector2(button.x, button.y)
		var lit := held.has(role) or (role == Role.CROUCH and crouch)
		var tint := pressed_color if lit else color
		draw_circle(center, button.z, Color(tint, 0.35) if lit else fill_color, true, -1.0, true)
		draw_arc(center, button.z, 0.0, TAU, 48, tint, 3.0, true)
		draw_string(font, Vector2(center.x - button.z, center.y + font_size * 0.35), LABELS[role],
				HORIZONTAL_ALIGNMENT_CENTER, button.z * 2.0, font_size, color)
	if held.has(Role.STICK):
		draw_circle(_stick_origin, stick_radius, fill_color, true, -1.0, true)
		draw_arc(_stick_origin, stick_radius, 0.0, TAU, 48, color, 3.0, true)
		draw_circle(_stick_origin + _stick_offset, 38.0, pressed_color if sprint else color, true, -1.0, true)
	else:
		# Where to put the thumb, until it is down.
		var hint := Vector2(size.x * stick_zone * 0.45, size.y - 170.0)
		draw_circle(hint, stick_radius, Color(fill_color, fill_color.a * 0.6), true, -1.0, true)
		draw_arc(hint, stick_radius, 0.0, TAU, 48, Color(color, color.a * 0.5), 2.0, true)
		draw_string(font, Vector2(hint.x - stick_radius, hint.y + font_size * 0.35), "MOVE",
				HORIZONTAL_ALIGNMENT_CENTER, stick_radius * 2.0, font_size, Color(color, color.a * 0.7))
