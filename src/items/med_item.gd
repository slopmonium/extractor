class_name MedItem
extends ItemDefinition
## Something that heals, carried and used up.

@export var heal := 25.0
## Seconds it takes to use.
@export var use_time := 1.5


func category_name() -> String:
	return "Med"


func summary() -> String:
	return "+%d health · %ss to use" % [heal, str(use_time).trim_suffix(".0")]
