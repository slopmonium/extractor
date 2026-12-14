class_name LoadoutScreen
extends Control
## Readies this player's kit from their stash between raids: tap a stash
## item to wear or carry it, tap a slot in the kit to put it back. Reads and
## calls the GearKeeper; reports when the player is done.

signal closed

const SLOT_NAMES := {&"weapon": "Weapon", &"armor": "Armor", &"pack": "Pack"}

var _keeper: GearKeeper

@onready var _worn: VBoxContainer = %Worn
@onready var _carried_title: Label = %CarriedTitle
@onready var _carried: GridContainer = %Carried
@onready var _kit_value: Badge = %KitValue
@onready var _stash_value: Badge = %StashValue
@onready var _stash_list: VBoxContainer = %StashList
@onready var _empty_stash: Label = %EmptyStash
@onready var _done_button: Button = %DoneButton


func _ready() -> void:
	_done_button.pressed.connect(closed.emit)


## Shows and edits keeper's stash from now on.
func bind(keeper: GearKeeper) -> void:
	_keeper = keeper
	keeper.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if _keeper == null or not is_node_ready():
		return
	var kit := _keeper.kit()
	_clear(_worn)
	for slot in Kit.WORN_SLOTS:
		var button := _add_button(_worn, kit.worn(slot), SLOT_NAMES[slot], true)
		button.pressed.connect(_keeper.take_off.bind(slot))
	_clear(_carried)
	var carried := kit.carried()
	var used := carried.size() - carried.count(null)
	_carried_title.text = "Carried · %d / %d slots" % [used, carried.size()]
	for index in carried.size():
		var button := _add_button(_carried, carried[index], "", false)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 48
		button.pressed.connect(_keeper.uncarry.bind(index))
	_kit_value.text = "%d marks at stake" % kit.value()
	_clear(_stash_list)
	var items := _keeper.stash.items
	for index in items.size():
		var stack := items[index]
		var button := _add_button(_stash_list, stack, "", true)
		var worn := not stack.definition.worn_slot().is_empty()
		button.tooltip_text = "Wear" if worn else "Carry"
		button.pressed.connect((_keeper.wear_from_stash if worn else _keeper.carry_from_stash).bind(index))
	_empty_stash.visible = items.is_empty()
	_stash_value.text = "%d marks" % (_keeper.stash.value() - kit.value())


func _add_button(parent: Container, stack: ItemStack, caption: String, detail: bool) -> ItemButton:
	var button := ItemButton.new()
	parent.add_child(button)
	button.show_stack(stack, caption, detail)
	return button


static func _clear(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
