class_name WeaponItem
extends ItemDefinition
## A gun: what HitscanWeapon fires while this is worn.

@export var damage := 25.0
## Shots per second while the trigger is held.
@export var fire_rate := 9.0
@export var magazine_size := 30
@export var reload_time := 1.6


func worn_slot() -> StringName:
	return &"weapon"


func category_name() -> String:
	return "Weapon"


func summary() -> String:
	return "%d damage · %s/s · %d rounds · %ss reload" % [damage, _num(fire_rate), magazine_size, _num(reload_time)]


static func _num(x: float) -> String:
	return str(snappedf(x, 0.1)).trim_suffix(".0")
