class_name GameMap
extends Node3D
## The root of a map: the world raids are played in. It says where the party
## enters and what to show between raids, and wires the map's own raid
## features to the raid: nodes in the "raid_features" group, each with an
## attach(raid: Raid, map: GameMap) method.

## A line for everyone in the raid to read, e.g. that the pod is ready.
signal announced(text: String)

const FEATURE_GROUP := &"raid_features"

## What the party is told about the map in the lobby.
@export var title := ""
@export_multiline var blurb := ""
@export var spawn_layout: SpawnLayout
## Shown between raids, while this machine has no player in the world.
@export var overview_camera: Camera3D
## Whether players come back after dying in a raid (the test range), or
## are out of it for good (real maps).
@export var respawns_in_raids := false


## Gives the map's raid features the raid they belong to.
func attach(raid: Raid) -> void:
	for feature in get_tree().get_nodes_in_group(FEATURE_GROUP):
		if is_ancestor_of(feature):
			feature.attach(raid, self)


## Tells everyone on this machine something about the raid.
func announce(text: String) -> void:
	announced.emit(text)
