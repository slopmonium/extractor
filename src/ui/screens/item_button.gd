class_name ItemButton
extends Button
## One slot or stash entry: the item's name in its rarity's colour, what it
## does, and how many and what they are worth. Shows an empty slot by its
## caption alone. Pressing it is the screen's business.

const RARITY_NAMES: Array[String] = ["Common", "Uncommon", "Rare", "Relic"]

var _caption := Label.new()
var _name := Label.new()
var _detail := Label.new()
var _count := Label.new()
var _value := Label.new()


static func rarity_color(rarity: ItemDefinition.Rarity) -> Color:
	match rarity:
		ItemDefinition.Rarity.UNCOMMON:
			return ArcanePalette.RARITY_UNCOMMON
		ItemDefinition.Rarity.RARE:
			return ArcanePalette.RARITY_RARE
		ItemDefinition.Rarity.RELIC:
			return ArcanePalette.RARITY_LEGENDARY
	return ArcanePalette.RARITY_COMMON


func _init() -> void:
	theme_type_variation = &"SecondaryButton"
	custom_minimum_size = Vector2(0, 58)
	clip_contents = true
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.mouse_filter = MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 10)
	margin.add_child(row)
	var text := VBoxContainer.new()
	text.mouse_filter = MOUSE_FILTER_IGNORE
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override(&"separation", 0)
	row.add_child(text)
	_caption.theme_type_variation = &"EyebrowLabel"
	_caption.add_theme_font_size_override(&"font_size", 10)
	_caption.uppercase = true
	_name.add_theme_font_override(&"font", preload("res://assets/fonts/Geist-Medium.woff2"))
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail.theme_type_variation = &"MutedLabel"
	_detail.add_theme_font_size_override(&"font_size", 12)
	_detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for label in [_caption, _name, _detail]:
		text.add_child(label)
	_count.theme_type_variation = &"MonoLabel"
	_value.theme_type_variation = &"MutedLabel"
	_value.add_theme_font_size_override(&"font_size", 12)
	for label in [_count, _value]:
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
	for label: Label in [_caption, _name, _detail, _count, _value]:
		label.mouse_filter = MOUSE_FILTER_IGNORE


## Shows stack (or an empty slot when null). caption names the slot; detail
## adds what the item does.
func show_stack(stack: ItemStack, caption := "", detail := true) -> void:
	_caption.text = caption
	_caption.visible = not caption.is_empty()
	if stack == null:
		_name.text = "Empty"
		_name.add_theme_color_override(&"font_color", ArcanePalette.PLACEHOLDER)
		_detail.visible = false
		_count.visible = false
		_value.visible = false
		return
	var item := stack.definition
	_name.text = item.display_name
	_name.add_theme_color_override(&"font_color", rarity_color(item.rarity))
	var lines := PackedStringArray([RARITY_NAMES[item.rarity] + " " + item.category_name().to_lower()])
	if not item.summary().is_empty():
		lines.append(item.summary())
	if item.has_durability():
		lines.append("%d/%d wear left" % [ceili(stack.durability), item.max_durability()])
	_detail.text = " · ".join(lines)
	_detail.visible = detail
	_count.text = "×%d" % stack.count
	_count.visible = stack.count > 1
	_value.text = "%d marks" % stack.value()
	_value.visible = detail
