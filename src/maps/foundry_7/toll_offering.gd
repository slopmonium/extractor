class_name TollOffering
extends Node
## At one beat of the Toll, stocks a container with items for this
## machine's player, e.g. the Lantern ember in the furnace cradle. Every
## machine hears the Toll and stocks its own player's copy, so each player
## in the raid can take their own.

@export var toll: Toll
## Which beat, counting from 0.
@export var beat := 0
@export var container: LootContainer
@export var items: Array[ItemDefinition] = []


func _ready() -> void:
	toll.rang.connect(_on_rang)


func _on_rang(index: int) -> void:
	if index != beat:
		return
	var stacks: Array[ItemStack] = []
	for item in items:
		stacks.append(ItemStack.of(item))
	container.stock(stacks)
