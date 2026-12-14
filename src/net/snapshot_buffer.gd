class_name SnapshotBuffer
extends RefCounted
## The latest timestamped states received from one sender, played back a
## fixed delay behind on this machine's clock. Smooths out network jitter:
## states arrive unevenly but are shown at the pace they were sent.

const CAPACITY := 32

var _times := PackedFloat64Array()
var _states: Array = []
## This machine's clock minus the sender's, as seen by the quickest recent
## packet: the one that best shows the true difference.
var _offset := 0.0


## Adds a state the sender stamped with its own clock (seconds). Late or
## repeated states are dropped.
func push(sent_at: float, state: Variant) -> void:
	if not _times.is_empty() and sent_at <= _times[-1]:
		return
	var offset := _now() - sent_at
	if _times.is_empty() or offset < _offset:
		_offset = offset
	else:
		# Latency went up: follow slowly, so one slow packet changes little.
		_offset = lerpf(_offset, offset, 0.02)
	_times.append(sent_at)
	_states.append(state)
	if _times.size() > CAPACITY:
		_times.remove_at(0)
		_states.pop_front()


## The two states around the moment `delay` seconds behind the sender, and
## how far between them that moment is: [from, to, weight]. Holds the
## newest state when nothing newer has arrived. Empty before any state.
func sample(delay: float) -> Array:
	if _times.is_empty():
		return []
	var at := _now() - _offset - delay
	if at <= _times[0]:
		return [_states[0], _states[0], 0.0]
	for i in range(_times.size() - 1, 0, -1):
		if at >= _times[i - 1] and at < _times[i]:
			return [_states[i - 1], _states[i], inverse_lerp(_times[i - 1], _times[i], at)]
	return [_states[-1], _states[-1], 0.0]


static func _now() -> float:
	return Time.get_ticks_usec() / 1_000_000.0
