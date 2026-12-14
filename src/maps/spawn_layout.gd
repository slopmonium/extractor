class_name SpawnLayout
extends Node3D
## Where players enter the world. Each child that has Node3D children of its
## own is an entry: a party enters together at one, chosen for each raid, and
## its children are the spawn points. A layout without such children is one
## entry whose spawn points are its children. A spawn point's position and
## yaw are used.


func entry_count() -> int:
	return _entries().size()


## The spawn point at index (wrapping around) of entry (wrapping around).
func point(entry: int, index: int) -> Transform3D:
	var entries := _entries()
	var points: Array[Node3D] = entries[entry % entries.size()]
	if points.is_empty():
		return global_transform
	return points[index % points.size()].global_transform


func _entries() -> Array[Array]:
	var entries: Array[Array] = []
	for child in get_children():
		var points := _points_of(child)
		if not points.is_empty():
			entries.append(points)
	if entries.is_empty():
		entries.append(_points_of(self))
	return entries


static func _points_of(node: Node) -> Array[Node3D]:
	var points: Array[Node3D] = []
	for child in node.get_children():
		if child is Node3D:
			points.append(child)
	return points
