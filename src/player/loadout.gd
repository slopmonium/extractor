class_name Loadout
extends Node
## Puts the player's worn gear to work: the worn weapon's numbers into the
## gun, or an empty hand without one. Acts only where there is a kit (the
## owner's machine); without one the gun keeps its defaults.

@export var inventory: Inventory
@export var weapon: HitscanWeapon

var _gun: WeaponItem
var _applied := false


func _ready() -> void:
	inventory.changed.connect(_apply)


func _apply() -> void:
	if inventory.kit == null:
		return
	var gun := inventory.kit.weapon()
	if _applied and gun == _gun:
		return  # Something else in the kit changed: keep the magazine.
	_applied = true
	_gun = gun
	if gun == null:
		weapon.unload()
	else:
		weapon.load_gun(gun.damage, gun.fire_rate, gun.magazine_size, gun.reload_time)
