class_name MapCatalog
extends RefCounted
## The maps there are, by id, and which one to play. Every machine in a
## session must load the same map. Pick one with the command-line argument
## that comes after "--":
##
##     --map=ID    play map ID instead of the default (e.g. test_range)

const DEFAULT := &"foundry_7"
const PATHS: Dictionary[StringName, String] = {
	&"foundry_7": "res://src/maps/foundry_7/foundry_7.tscn",
	&"test_range": "res://src/maps/test_range/test_range.tscn",
}


## The map id given on the command line, else the default.
static func from_arguments(args: PackedStringArray) -> StringName:
	for arg in args:
		if arg.begins_with("--map="):
			var id := StringName(arg.trim_prefix("--map="))
			if PATHS.has(id):
				return id
			push_warning("Unknown map \"%s\"; playing %s." % [id, DEFAULT])
	return DEFAULT


static func instantiate(id: StringName) -> GameMap:
	return (load(PATHS[id]) as PackedScene).instantiate()
