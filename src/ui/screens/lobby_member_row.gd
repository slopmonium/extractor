class_name LobbyMemberRow
extends PanelContainer
## One member of the lobby's party: avatar, name, a crown for the host, and
## badges for their last raid's outcome (and what they brought out) and
## whether they are ready.

const CROWN := preload("res://assets/icons/crown.svg")

var _avatar := Avatar.new()
var _name := Label.new()
var _crown := TextureRect.new()
var _role := Label.new()
var _outcome := Badge.new()
var _ready := Badge.new()


func _init() -> void:
	theme_type_variation = &"InsetPanel"
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	add_child(row)
	row.add_child(_avatar)

	var text := VBoxContainer.new()
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override(&"separation", 0)
	row.add_child(text)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override(&"separation", 6)
	text.add_child(name_row)
	_name.add_theme_font_override(&"font", preload("res://assets/fonts/Geist-Medium.woff2"))
	name_row.add_child(_name)
	_crown.texture = CROWN
	_crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_crown.custom_minimum_size = Vector2(14, 14)
	_crown.modulate = ArcanePalette.PRIMARY
	name_row.add_child(_crown)
	_role.theme_type_variation = &"MutedLabel"
	_role.add_theme_font_size_override(&"font_size", 12)
	text.add_child(_role)

	row.add_child(_outcome)
	row.add_child(_ready)


## haul: marks brought out of the last raid; below 0 when unknown.
func show_member(display_name: String, is_host: bool, is_you: bool, ready: bool, outcome: Raid.Outcome, haul := -1) -> void:
	_avatar.display_name = display_name
	_avatar.ring = ArcanePalette.tint(ArcanePalette.PRIMARY, 0.6) if is_host else ArcanePalette.BORDER
	_name.text = display_name
	_crown.visible = is_host
	var roles := PackedStringArray()
	roles.append("Host" if is_host else "Raider")
	if is_you:
		roles.append("you")
	_role.text = " · ".join(roles)

	_outcome.visible = outcome != Raid.Outcome.NONE
	match outcome:
		Raid.Outcome.EXTRACTED:
			_outcome.text = "Extracted · %d marks" % haul if haul >= 0 else "Extracted"
		Raid.Outcome.KILLED:
			_outcome.text = "Killed"
		_:
			_outcome.text = "Left behind"
	_outcome.tone = ArcanePalette.SUCCESS if outcome == Raid.Outcome.EXTRACTED else ArcanePalette.HEALTH

	_ready.visible = not is_host
	_ready.text = "Ready" if ready else "Not ready"
	_ready.tone = ArcanePalette.PRIMARY if ready else ArcanePalette.MUTED_FOREGROUND
