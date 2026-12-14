class_name PlayerLook
extends Node
## Points a player's simulated view on physics ticks: yaw turns the body,
## pitch tilts the head. What the screen shows is FirstPersonCamera's job.

@export var body: Node3D
@export var head: Node3D


func apply(view: Vector2) -> void:
	body.rotation.y = view.x
	head.rotation.x = view.y
