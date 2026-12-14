class_name PlayerLook
extends Node
## Points a player's view: yaw turns the body, pitch tilts the head.

@export var body: Node3D
@export var head: Node3D


func apply(view: Vector2) -> void:
	body.rotation.y = view.x
	head.rotation.x = view.y
