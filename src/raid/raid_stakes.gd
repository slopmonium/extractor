class_name RaidStakes
extends Node
## Puts this machine's kit at stake when its player goes into a raid and
## settles it when they come out: kept on extraction, lost otherwise
## (left behind, or the party was left during the raid).

@export var raid: Raid
@export var keeper: GearKeeper

var _staked := false


func _ready() -> void:
	raid.state_changed.connect(_check)


func _check() -> void:
	var me := multiplayer.get_unique_id()
	var inside := raid.is_running() and raid.is_participant(me) and not raid.has_extracted(me)
	if inside and not _staked:
		_staked = true
		keeper.stake()
	elif not inside and _staked:
		_staked = false
		if raid.has_extracted(me) or raid.outcome_of(me) == Raid.Outcome.EXTRACTED:
			keeper.keep()
		else:
			keeper.forfeit()
