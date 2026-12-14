class_name StashStore
extends RefCounted
## Where a player's stash is saved: a JSON file under user://, one per
## profile. Pass --profile=NAME after -- to keep separate stashes on one
## machine (e.g. several copies of the game for testing).

var path: String


static func for_profile(profile: String) -> StashStore:
	var store := StashStore.new()
	store.path = "user://stash.json" if profile.is_empty() else "user://stash-%s.json" % profile.validate_filename()
	return store


static func from_arguments(args: PackedStringArray) -> StashStore:
	for arg in args:
		if arg.begins_with("--profile="):
			return for_profile(arg.trim_prefix("--profile="))
	return for_profile("")


## Fills stash from the file; false when there is no saved stash yet.
func load_into(stash: Stash, catalog: ItemCatalog) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_warning("Unreadable stash at %s; starting over" % path)
		return false
	stash.load_dict(data, catalog)
	return true


func save(stash: Stash) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Couldn't save the stash to %s (%s)" % [path, error_string(FileAccess.get_open_error())])
		return
	file.store_string(JSON.stringify(stash.to_dict(), "\t"))
