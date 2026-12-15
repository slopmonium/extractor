class_name ControlsHint
extends RefCounted
## How to play with each input mode, for the menus.

const KEYBOARD := "WASD move · Space jump · Shift sprint · Ctrl/C crouch\nLeft click fire · R reload · E use or search · H use a med · Tab bag · Esc pause · F3 network stats"
const TOUCH := "Left thumb moves (push up fully to sprint)\nDrag on the right to look · Drag on FIRE to aim while firing · MED uses a med · BAG opens your bag"


## The key that uses things, for prompts.
static func use_key(mode: InputModeTracker.Mode) -> String:
	return "USE" if mode == InputModeTracker.Mode.TOUCH else "E"


static func for_mode(mode: InputModeTracker.Mode) -> String:
	return TOUCH if mode == InputModeTracker.Mode.TOUCH else KEYBOARD
