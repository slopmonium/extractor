class_name MedUser
extends Node
## Uses meds from the bag, one at a time. A med takes its use time and heals
## only once that is up; until then the player walks slowly, and firing,
## sprinting or pressing the med key again stops it with nothing used up.
## Acts where the kit is (the owner's machine, which also owns the hit
## points).

## A med is now in use.
signal started(item: MedItem)
## The med in use healed (finished) or was stopped.
signal stopped(finished: bool)
## A med couldn't be started; reason says why, for the player.
signal refused(reason: String)

const NO_MEDS := "No meds in your bag"
const FULL_HEALTH := "Already at full health"
const BUSY := "Already using a med"

@export var inventory: Inventory
@export var health: Health
## How fast the player can move while using a med, as a share of normal.
@export_range(0.0, 1.0) var slow_share := 0.4

var _item: MedItem
var _left := 0.0
var _was_pressed := false


func is_using() -> bool:
	return _item != null


## The med in use, or null.
func item() -> MedItem:
	return _item


## How far the med in use is along, 0 to 1.
func progress() -> float:
	return 1.0 - _left / _item.use_time if _item != null and _item.use_time > 0.0 else 0.0


## Starts using the med carried in slot index, or, with -1, the weakest med
## carried. Returns why it couldn't, or "" when it started.
func start(index := -1) -> String:
	var reason := _start(index)
	if not reason.is_empty():
		refused.emit(reason)
	return reason


## Stops the med in use without healing.
func cancel() -> void:
	if _item != null:
		_item = null
		stopped.emit(false)


## Every physics tick on the owner's machine, before the frame moves the
## player: starts or stops on the med key and slows the player while in use.
func tick(frame: PlayerInputFrame, delta: float) -> void:
	var pressed := frame.use_med and not _was_pressed
	_was_pressed = frame.use_med
	if _item == null:
		if pressed:
			start()
		return
	if pressed or frame.fire or (frame.sprint and frame.move.y > 0.0) or health.is_dead:
		cancel()
		return
	frame.move *= slow_share
	frame.sprint = false
	frame.reload = false
	_left -= delta
	if _left <= 0.0:
		_finish()


func _start(index: int) -> String:
	if _item != null:
		return BUSY
	var kit := inventory.kit
	if kit == null or health.is_dead:
		return NO_MEDS
	var stack := kit.carried_at(index) if index >= 0 else _weakest(kit)
	if stack == null or not stack.definition is MedItem:
		return NO_MEDS
	if health.current >= health.max_health:
		return FULL_HEALTH
	_item = stack.definition as MedItem
	_left = _item.use_time
	started.emit(_item)
	return ""


func _finish() -> void:
	var used := _item
	_item = null
	if inventory.kit != null and inventory.kit.use_up(used):
		health.heal(used.heal)
		stopped.emit(true)
	else:
		stopped.emit(false)  # It left the bag while in use.


## The carried med that heals least, so the key spends bandages first.
static func _weakest(kit: Kit) -> ItemStack:
	var best: ItemStack
	for stack in kit.carried():
		if stack != null and stack.definition is MedItem:
			if best == null or (stack.definition as MedItem).heal < (best.definition as MedItem).heal:
				best = stack
	return best
