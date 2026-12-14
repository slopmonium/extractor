class_name Inventory
extends Node
## What this player has with them in a raid. Only the owner's machine is
## given the kit; copies of the player elsewhere stay empty.

signal changed

var kit: Kit:
	set(value):
		if kit != null:
			kit.changed.disconnect(changed.emit)
		kit = value
		if kit != null:
			kit.changed.connect(changed.emit)
		changed.emit()
