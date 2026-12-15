class_name BodyArmor
extends Node
## Puts the worn armor between the player and each hit: the armor takes its
## share out of its durability and only the rest reaches Health. Worn-out
## armor stays on but stops nothing. Acts where the kit is (the owner's
## machine, which also owns the hit points).

## The worn armor changed or wore down; maximum is 0 with none worn.
signal changed(durability: float, maximum: float)

@export var inventory: Inventory
@export var health: Health


func _ready() -> void:
	health.add_damage_filter(absorb)
	inventory.changed.connect(_report)


## The damage that gets past the worn armor, wearing it down by the rest.
func absorb(amount: float) -> float:
	var stack := worn()
	if stack == null or stack.durability <= 0.0:
		return amount
	var taken := minf(amount * (stack.definition as ArmorItem).share, stack.durability)
	stack.durability -= taken
	inventory.kit.touch()
	return amount - taken


## The worn armor's stack, or null.
func worn() -> ItemStack:
	return inventory.kit.worn(&"armor") if inventory.kit != null else null


func _report() -> void:
	var stack := worn()
	if stack == null:
		changed.emit(0.0, 0.0)
	else:
		changed.emit(stack.durability, stack.definition.max_durability())
