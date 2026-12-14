class_name KillVolume
extends Area3D
## Kills anything with Health that enters it, e.g. below the map.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	var health := Health.find_on(body)
	if health != null:
		health.take_damage(health.current)
