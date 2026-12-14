class_name Hud
extends Control
## Shows the local player's health, ammo, hits and what they can use. Bind it
## to a player; it only listens to that player's components, and hides them
## once that player leaves the world.

@onready var _crosshair: Crosshair = %Crosshair
@onready var _health_chip: Control = %HealthChip
@onready var _health_bar: StatBar = %HealthBar
@onready var _ammo_chip: Control = %AmmoChip
@onready var _ammo_label: Label = %AmmoLabel
@onready var _status_label: Label = %StatusLabel
@onready var _prompt_label: Label = %PromptLabel

## The key that uses things, shown in prompts.
var use_key := "E":
	set(value):
		use_key = value
		_show_focus(_focus)

var _health: Health
var _weapon: HitscanWeapon
var _focus: Interactable


func bind(health: Health, weapon: HitscanWeapon, interactor: Interactor) -> void:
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
	interactor.focus_changed.connect(_show_focus)
	_show_focus(interactor.focus)
	_on_health_changed(health.current, health.max_health)
	_on_ammo_changed(weapon.ammo, weapon.held_magazine)


func _ready() -> void:
	_set_player_shown(false)


func _set_player_shown(shown: bool) -> void:
	for control: Control in [_crosshair, _health_chip, _ammo_chip, _status_label]:
		control.visible = shown
	if not shown:
		_show_focus(null)


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.show_value(current, maximum)
	if current > 0.0 and _status_label.text == "Dead":
		_clear_status()


func _on_ammo_changed(in_magazine: int, magazine_size: int) -> void:
	_ammo_label.text = "%d / %d" % [in_magazine, magazine_size] if magazine_size > 0 else "No weapon"


func _on_reload_started(_duration: float) -> void:
	_status_label.text = "Reloading"


func _on_died() -> void:
	_status_label.text = "Dead"


func _show_focus(interactable: Interactable) -> void:
	_focus = interactable
	if _prompt_label == null:
		return
	_prompt_label.visible = interactable != null
	if interactable == null:
		return
	var text := interactable.shown_prompt()
	_prompt_label.text = "%s · %s" % [use_key, text] if interactable.usable else text
	_prompt_label.theme_type_variation = &"ReadoutLabel" if interactable.usable else &"MonoLabel"


func _clear_status() -> void:
	_status_label.text = ""
