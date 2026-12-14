class_name Hud
extends Control
## Shows the local player's health, ammo and hits. Bind it to a player; it
## only listens to that player's components, and hides them once that
## player leaves the world.

@onready var _crosshair: Crosshair = %Crosshair
@onready var _health_label: Label = %HealthLabel
@onready var _ammo_label: Label = %AmmoLabel
@onready var _status_label: Label = %StatusLabel
@onready var _session_label: Label = %SessionLabel

var _health: Health
var _weapon: HitscanWeapon


func bind(health: Health, weapon: HitscanWeapon) -> void:
	_health = health
	_weapon = weapon
	_set_player_shown(true)
	health.tree_exiting.connect(_set_player_shown.bind(false), CONNECT_ONE_SHOT)
	health.changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	weapon.ammo_changed.connect(_on_ammo_changed)
	weapon.reload_started.connect(_on_reload_started)
	weapon.reload_finished.connect(_clear_status)
	weapon.hit_confirmed.connect(_crosshair.show_hit)
	_on_health_changed(health.current, health.max_health)
	_on_ammo_changed(weapon.ammo, weapon.magazine_size)


## Shows how this instance is playing (offline, hosting...).
func set_session_text(text: String) -> void:
	_session_label.text = text


func _ready() -> void:
	_set_player_shown(false)


func _set_player_shown(shown: bool) -> void:
	for control: Control in [_crosshair, _health_label, _ammo_label, _status_label]:
		control.visible = shown


func _on_health_changed(current: float, maximum: float) -> void:
	_health_label.text = "HP %d / %d" % [ceili(current), ceili(maximum)]
	if current > 0.0 and _status_label.text == "DEAD":
		_clear_status()


func _on_ammo_changed(in_magazine: int, magazine_size: int) -> void:
	_ammo_label.text = "%d / %d" % [in_magazine, magazine_size]


func _on_reload_started(_duration: float) -> void:
	_status_label.text = "RELOADING"


func _on_died() -> void:
	_status_label.text = "DEAD"


func _clear_status() -> void:
	_status_label.text = ""
