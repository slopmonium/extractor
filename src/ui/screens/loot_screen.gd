class_name LootScreen
extends Control
## The player's bag in a raid, beside a container they opened (or alone).
## The container's items turn up one at a time while it is open. Tap a
## container item to take it, one of yours to put it back; with only the
## bag open, tap carried gear to wear it, worn gear to take it off and a
## med to use it (whoever listens to med_requested uses it).
## Moves follow LootMoves; the screen only shows and asks. While it is
## open the player stands still (PlayerControls is stopped by whoever opens
## it).

## The player closed it (E, Tab, Esc or the button).
signal closed
## With only the bag open, the player tapped the med carried in slot index.
signal med_requested(index: int)

const SLOT_NAMES := {&"weapon": "Weapon", &"armor": "Armor", &"pack": "Pack"}
const NO_ROOM_BAG := "No room in your bag"
const NO_ROOM_HERE := "No room in here"

var _kit: Kit
var _container: LootContainer
var _note_left := 0.0

@onready var _container_card: Control = %ContainerCard
@onready var _bag_card: Control = %BagCard
@onready var _container_title: Label = %ContainerTitle
@onready var _found: VBoxContainer = %Found
@onready var _searching: StatBar = %Searching
@onready var _container_note: Label = %ContainerNote
@onready var _worn: VBoxContainer = %Worn
@onready var _carried_title: Label = %CarriedTitle
@onready var _carried: GridContainer = %Carried
@onready var _kit_value: Badge = %KitValue
@onready var _hint: Label = %Hint
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	_close_button.pressed.connect(close)


## Shows kit, and container when one is open (else null), until closed.
func open(kit: Kit, container: LootContainer) -> void:
	_unbind()
	_kit = kit
	_container = container if container != null and container.cache != null else null
	kit.changed.connect(_refresh)
	if _container != null:
		_container.cache.changed.connect(_refresh)
		_container.searching = true
	_note_left = 0.0
	_refresh()


## Whether a container is open, not just the bag.
func has_container() -> bool:
	return _container != null


func close() -> void:
	if _kit == null:
		return
	_unbind()
	closed.emit()


func _unbind() -> void:
	if _kit != null and _kit.changed.is_connected(_refresh):
		_kit.changed.disconnect(_refresh)
	if _container != null and is_instance_valid(_container):
		_container.searching = false
		if _container.cache != null and _container.cache.changed.is_connected(_refresh):
			_container.cache.changed.disconnect(_refresh)
	_kit = null
	_container = null


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or _kit == null:
		return
	for action: StringName in [&"menu", &"inventory", &"interact"]:
		if event.is_action_pressed(action):
			close()
			get_viewport().set_input_as_handled()
			return


func _process(delta: float) -> void:
	if _kit == null:
		return
	if _note_left > 0.0:
		_note_left -= delta
		if _note_left <= 0.0:
			_show_hint()
	if _container != null:
		var cache := _container.cache
		if cache == null:  # The raid is over.
			close()
			return
		_searching.visible = not cache.is_searched()
		_searching.show_value(cache.progress() * 100.0, 100.0)


func _refresh() -> void:
	if _kit == null or not is_node_ready():
		return
	_container_card.visible = _container != null
	# Alone, the bag sits in the middle at a readable width.
	_bag_card.size_flags_horizontal = SIZE_EXPAND_FILL if _container != null else SIZE_SHRINK_CENTER
	_bag_card.custom_minimum_size.x = 0.0 if _container != null else 640.0
	if _container != null:
		_show_container()
	_clear(_worn)
	for slot in Kit.WORN_SLOTS:
		var button := _add_button(_worn, _kit.worn(slot), SLOT_NAMES[slot], true)
		button.pressed.connect(_take_off.bind(slot))
	_clear(_carried)
	var carried := _kit.carried()
	_carried_title.text = "Bag · %d / %d slots" % [_kit.used_slots(), carried.size()]
	for index in carried.size():
		var button := _add_button(_carried, carried[index], "", false)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 48
		button.pressed.connect(_use_carried.bind(index))
	_kit_value.text = "%d marks" % _kit.value()
	if _note_left <= 0.0:
		_show_hint()


func _show_container() -> void:
	var cache := _container.cache
	_container_title.text = _container.title
	_clear(_found)
	var found := cache.found()
	for index in found.size():
		var button := _add_button(_found, found[index], "", true)
		button.pressed.connect(_take.bind(index))
	_searching.visible = not cache.is_searched()
	if not cache.is_searched():
		_container_note.visible = false
	else:
		_container_note.visible = true
		_container_note.text = "Nothing here." if found.is_empty() else "Nothing else turns up."


func _take(index: int) -> void:
	if _container != null and not LootMoves.take(_container.cache, index, _kit):
		_note(NO_ROOM_BAG)


func _take_off(slot: StringName) -> void:
	if _kit.worn(slot) == null:
		return
	if not LootMoves.take_off(_kit, slot, _container.cache if _container != null else null):
		_note(NO_ROOM_HERE if _container != null else NO_ROOM_BAG)


func _use_carried(index: int) -> void:
	if _kit.carried_at(index) == null:
		return
	if _container != null:
		if not LootMoves.put_back(_kit, index, _container.cache):
			_note("Not until it's searched" if not _container.cache.is_searched() else NO_ROOM_HERE)
	elif _kit.carried_at(index).definition is MedItem:
		med_requested.emit(index)
	elif not _kit.carried_at(index).definition.worn_slot().is_empty():
		if not LootMoves.wear(_kit, index):
			_note(NO_ROOM_BAG)


## Shows text in place of the hint for a moment, e.g. why a move failed.
func note(text: String) -> void:
	_note(text)


func _note(text: String) -> void:
	_hint.text = text
	_hint.add_theme_color_override(&"font_color", ArcanePalette.HEALTH)
	_note_left = 2.0


func _show_hint() -> void:
	_hint.remove_theme_color_override(&"font_color")
	if _container != null:
		_hint.text = "Tap an item to take it, one of yours to put it back."
	else:
		_hint.text = "Tap carried gear to wear it, a med to use it, worn gear to take it off."


func _add_button(parent: Container, stack: ItemStack, caption: String, detail: bool) -> ItemButton:
	var button := ItemButton.new()
	parent.add_child(button)
	button.show_stack(stack, caption, detail)
	return button


static func _clear(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
