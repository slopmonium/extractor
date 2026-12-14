class_name ControlsHint
extends RefCounted
## How to play with each input mode, for the menus.

const KEYBOARD := "WASD move · Space jump · Shift sprint · Ctrl/C crouch\nLeft click fire · R reload · Esc pause · F3 network stats"
const TOUCH := "Left thumb moves (push up fully to sprint)\nDrag on the right to look · Drag on FIRE to aim while firing"


static func for_mode(mode: InputModeTracker.Mode) -> String:
	return TOUCH if mode == InputModeTracker.Mode.TOUCH else KEYBOARD
