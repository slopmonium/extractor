class_name Interactable
extends Area3D
## Something a player uses by looking at it, within reach, and pressing
## interact (E, or USE on touch screens). It only says that this machine's
## player used it; what that means is up to whoever listens. Players aim at
## its collision shape, which is on the "interactables" physics layer.

## This machine's player used it.
signal used(player: Player)
## The prompt or whether it can be used changed.
signal changed

## Physics layer 4, "interactables".
const LAYER := 1 << 3

## What using it does, e.g. "Restore power".
@export var prompt := "":
	set(value):
		prompt = value
		changed.emit()
## Whether this machine's player can use it now.
@export var usable := true:
	set(value):
		usable = value
		changed.emit()
## Shown instead of the prompt while it can't be used, e.g. what it needs.
## When empty, it can't even be looked at then.
@export var unusable_prompt := "":
	set(value):
		unusable_prompt = value
		changed.emit()


func _ready() -> void:
	collision_layer = LAYER
	collision_mask = 0
	monitoring = false


## Whether looking at it shows anything.
func is_focusable() -> bool:
	return usable or not unusable_prompt.is_empty()


## What to tell a player looking at it.
func shown_prompt() -> String:
	return prompt if usable else unusable_prompt


func use(player: Player) -> void:
	if usable:
		used.emit(player)
