extends SceneTree
## Writes src/ui/theme/arcane_theme.tres, the project's UI theme: Arcane UI
## (https://github.com/slopmonium/arcane-ui) translated to Godot. Colours
## come from ArcanePalette; sizes follow Arcane's (shadcn's) Tailwind classes.
## Run after changing either, with the pinned editor, after --import:
##
##     godot --headless --path . --script res://build/build_theme.gd
##
## Type variations, by Arcane name:
##   Button          outline (the default here: gold is for one action only)
##   PrimaryButton   default (gold), SecondaryButton, GhostButton, DestructiveButton
##   PanelContainer  Card (rounded-xl); InsetPanel (bg-muted tile); FeaturedPanel
##                   (gold-bordered featured card); ChipPanel (HUD readouts)
##   Label           TitleLabel, HeadingLabel, CardTitleLabel (Cinzel),
##                   EyebrowLabel (gold mono, tracked), CaptionLabel (small caps
##                   label), MutedLabel, MonoLabel, StatLabel (big mono number),
##                   ReadoutLabel (mono on a HUD chip)
##   ProgressBar     xp (gold); HealthBar, ManaBar, SuccessBar

const OUTPUT := "res://src/ui/theme/arcane_theme.tres"
const P := preload("res://src/ui/theme/arcane_palette.gd")

var theme := Theme.new()
var sans: Font
var sans_medium: Font
var mono: Font
var display: FontVariation
var tracked_mono: FontVariation


func _init() -> void:
	sans = load("res://assets/fonts/Geist-Regular.woff2")
	sans_medium = load("res://assets/fonts/Geist-Medium.woff2")
	mono = load("res://assets/fonts/GeistMono-Regular.woff2")
	display = FontVariation.new()
	display.base_font = load("res://assets/fonts/Cinzel-Variable.woff2")
	display.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 600}
	tracked_mono = FontVariation.new()
	tracked_mono.base_font = mono
	tracked_mono.spacing_glyph = 2  # tracking-[0.16em] at 12px

	theme.default_font = sans
	theme.default_font_size = 15
	_buttons()
	_inputs()
	_panels()
	_labels()
	_bars()
	_misc()

	var error := ResourceSaver.save(theme, OUTPUT)
	print("Wrote %s: %s" % [OUTPUT, error_string(error)])
	quit(0 if error == OK else 1)


func _box(bg: Color, border := Color.TRANSPARENT, radius := P.RADIUS_MD, margin_x := 16.0, margin_y := 8.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.draw_center = bg.a > 0.0
	if border.a > 0.0:
		box.border_color = border
		box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.corner_detail = 6
	box.content_margin_left = margin_x
	box.content_margin_right = margin_x
	box.content_margin_top = margin_y
	box.content_margin_bottom = margin_y
	box.anti_aliasing = true
	return box


## focus-visible:ring-[3px] ring-ring/50
func _focus_ring(radius := P.RADIUS_MD) -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = P.tint(P.PRIMARY, 0.5)
	ring.set_border_width_all(3)
	ring.set_expand_margin_all(2)
	ring.set_corner_radius_all(radius + 2)
	ring.anti_aliasing = true
	return ring


func _button_type(type: StringName, normal: StyleBoxFlat, hover: StyleBoxFlat, pressed: StyleBoxFlat, ink: Color) -> void:
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color.a *= 0.5
	disabled.border_color.a *= 0.5
	theme.set_stylebox(&"normal", type, normal)
	theme.set_stylebox(&"hover", type, hover)
	theme.set_stylebox(&"pressed", type, pressed)
	theme.set_stylebox(&"hover_pressed", type, pressed)
	theme.set_stylebox(&"disabled", type, disabled)
	theme.set_stylebox(&"focus", type, _focus_ring())
	for state in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		theme.set_color(state, type, ink)
	for state in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color", &"icon_focus_color"]:
		theme.set_color(state, type, ink)
	theme.set_color(&"font_disabled_color", type, P.tint(ink, 0.5))
	theme.set_color(&"icon_disabled_color", type, P.tint(ink, 0.5))


func _buttons() -> void:
	theme.set_font(&"font", &"Button", sans_medium)
	theme.set_font_size(&"font_size", &"Button", 14)
	theme.set_constant(&"h_separation", &"Button", 8)  # gap-2
	theme.set_constant(&"icon_max_width", &"Button", 16)  # size-4

	# outline: border bg-input/30, hover bg-input/50
	_button_type(&"Button",
		_box(P.over(P.INPUT, 0.3), P.INPUT),
		_box(P.over(P.INPUT, 0.5), P.INPUT),
		_box(P.over(P.INPUT, 0.65), P.INPUT),
		P.FOREGROUND)

	# default: bg-primary, hover bg-primary/90
	var gold := _box(P.PRIMARY)
	var gold_hover := gold.duplicate() as StyleBoxFlat
	gold_hover.bg_color = P.over(P.PRIMARY, 0.9)
	var gold_pressed := gold.duplicate() as StyleBoxFlat
	gold_pressed.bg_color = P.over(P.PRIMARY, 0.8)
	_add_variation(&"PrimaryButton", &"Button")
	_button_type(&"PrimaryButton", gold, gold_hover, gold_pressed, P.PRIMARY_FOREGROUND)

	# secondary: bg-secondary, hover bg-secondary/80
	_add_variation(&"SecondaryButton", &"Button")
	_button_type(&"SecondaryButton",
		_box(P.SECONDARY), _box(P.over(P.SECONDARY, 0.8)), _box(P.over(P.SECONDARY, 0.7)),
		P.FOREGROUND)

	# ghost: hover bg-accent/50
	_add_variation(&"GhostButton", &"Button")
	_button_type(&"GhostButton",
		_box(Color.TRANSPARENT), _box(P.tint(P.SECONDARY, 0.5)), _box(P.SECONDARY),
		P.FOREGROUND)

	# destructive: dark:bg-destructive/60
	_add_variation(&"DestructiveButton", &"Button")
	_button_type(&"DestructiveButton",
		_box(P.over(P.DESTRUCTIVE, 0.6)), _box(P.over(P.DESTRUCTIVE, 0.75)), _box(P.over(P.DESTRUCTIVE, 0.85)),
		P.FOREGROUND)


func _inputs() -> void:
	# Input: h-9 rounded-md border bg-input/30 px-3, placeholder #6f687c
	var field := _box(P.over(P.INPUT, 0.3, P.CARD), P.INPUT, P.RADIUS_MD, 12, 8)
	var focused := field.duplicate() as StyleBoxFlat
	focused.border_color = P.PRIMARY
	theme.set_stylebox(&"normal", &"LineEdit", field)
	theme.set_stylebox(&"focus", &"LineEdit", _focus_ring())
	var read_only := field.duplicate() as StyleBoxFlat
	read_only.bg_color = P.MUTED
	theme.set_stylebox(&"read_only", &"LineEdit", read_only)
	theme.set_color(&"font_color", &"LineEdit", P.FOREGROUND)
	theme.set_color(&"font_placeholder_color", &"LineEdit", P.PLACEHOLDER)
	theme.set_color(&"font_uneditable_color", &"LineEdit", P.MUTED_FOREGROUND)
	theme.set_color(&"caret_color", &"LineEdit", P.PRIMARY)
	theme.set_color(&"selection_color", &"LineEdit", P.tint(P.PRIMARY, 0.3))
	theme.set_color(&"font_selected_color", &"LineEdit", P.FOREGROUND)
	theme.set_color(&"clear_button_color", &"LineEdit", P.MUTED_FOREGROUND)
	theme.set_font_size(&"font_size", &"LineEdit", 15)

	# Slider: a 6px track, gold range, parchment thumb with a gold rim
	var track := _box(P.SECONDARY, Color.TRANSPARENT, 3, 0, 3)
	var filled := _box(P.PRIMARY, Color.TRANSPARENT, 3, 0, 3)
	theme.set_stylebox(&"slider", &"HSlider", track)
	theme.set_stylebox(&"grabber_area", &"HSlider", filled)
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", filled)
	theme.set_icon(&"grabber", &"HSlider", load("res://assets/ui/slider_grabber.svg"))
	theme.set_icon(&"grabber_highlight", &"HSlider", load("res://assets/ui/slider_grabber_highlight.svg"))
	theme.set_icon(&"grabber_disabled", &"HSlider", load("res://assets/ui/slider_grabber.svg"))
	theme.set_stylebox(&"focus", &"HSlider", StyleBoxEmpty.new())
	theme.set_constant(&"center_grabber", &"HSlider", 1)


func _panels() -> void:
	# Card: bg-card, border, rounded-xl, p-6, shadow-sm
	var card := _box(P.CARD, P.BORDER, P.RADIUS_XL, 24, 24)
	card.shadow_color = Color(0, 0, 0, 0.25)
	card.shadow_size = 6
	card.shadow_offset = Vector2(0, 2)
	theme.set_stylebox(&"panel", &"PanelContainer", card)
	theme.set_stylebox(&"panel", &"Panel", card)

	# Inset tile (stat tiles, member rows): bg-muted/60, border, rounded-lg, p-3
	_add_variation(&"InsetPanel", &"PanelContainer")
	theme.set_stylebox(&"panel", &"InsetPanel", _box(P.over(P.MUTED, 0.6), P.BORDER, P.RADIUS_LG, 14, 10))

	# Featured card: gold hairline at 35% and a faint glow; pair with CornerFrame
	var featured := card.duplicate() as StyleBoxFlat
	featured.border_color = P.over(P.PRIMARY, 0.55)
	featured.shadow_color = P.tint(P.PRIMARY, 0.08)
	featured.shadow_size = 16
	_add_variation(&"FeaturedPanel", &"PanelContainer")
	theme.set_stylebox(&"panel", &"FeaturedPanel", featured)

	# HUD readouts over the 3D view: a slightly translucent card
	_add_variation(&"ChipPanel", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ChipPanel", _box(P.tint(P.CARD, 0.85), P.BORDER, P.RADIUS_LG, 14, 8))


func _label_type(type: StringName, font: Font, size: int, color: Color) -> void:
	_add_variation(type, &"Label")
	theme.set_font(&"font", type, font)
	theme.set_font_size(&"font_size", type, size)
	theme.set_color(&"font_color", type, color)


func _labels() -> void:
	theme.set_color(&"font_color", &"Label", P.FOREGROUND)
	theme.set_font_size(&"font_size", &"Label", 15)
	theme.set_constant(&"line_spacing", &"Label", 4)
	_label_type(&"TitleLabel", display, 60, P.FOREGROUND)  # hero, sm:text-6xl
	_label_type(&"HeadingLabel", display, 34, P.FOREGROUND)  # section title
	_label_type(&"CardTitleLabel", display, 21, P.FOREGROUND)  # card title
	_label_type(&"EyebrowLabel", tracked_mono, 12, P.PRIMARY)  # "Chapter II"
	_label_type(&"CaptionLabel", sans_medium, 12, P.MUTED_FOREGROUND)  # "VARIANTS"
	_label_type(&"MutedLabel", sans, 14, P.MUTED_FOREGROUND)
	_label_type(&"MonoLabel", mono, 14, P.FOREGROUND)
	_label_type(&"StatLabel", mono, 30, P.FOREGROUND)  # stat tile numbers
	# Mono text on a HUD chip: timers, the net overlay
	_label_type(&"ReadoutLabel", mono, 14, P.FOREGROUND)
	theme.set_stylebox(&"normal", &"ReadoutLabel", _box(P.tint(P.CARD, 0.85), P.BORDER, P.RADIUS_LG, 14, 6))


func _bar_type(type: StringName, fill: Color) -> void:
	if type != &"ProgressBar":
		_add_variation(type, &"ProgressBar")
	theme.set_stylebox(&"background", type, _box(P.SECONDARY, Color.TRANSPARENT, 4, 0, 4))
	theme.set_stylebox(&"fill", type, _box(fill, Color.TRANSPARENT, 4, 0, 4))


func _bars() -> void:
	# StatBar's meter: h-2 rounded-full bg-secondary
	_bar_type(&"ProgressBar", P.PRIMARY)
	_bar_type(&"HealthBar", P.HEALTH)
	_bar_type(&"ManaBar", P.MANA)
	_bar_type(&"SuccessBar", P.SUCCESS)
	theme.set_color(&"font_color", &"ProgressBar", P.FOREGROUND)


func _misc() -> void:
	var line := StyleBoxLine.new()
	line.color = P.BORDER
	line.thickness = 1
	theme.set_stylebox(&"separator", &"HSeparator", line)
	theme.set_constant(&"separation", &"HSeparator", 1)
	var vline := line.duplicate() as StyleBoxLine
	vline.vertical = true
	theme.set_stylebox(&"separator", &"VSeparator", vline)
	theme.set_constant(&"separation", &"VSeparator", 1)

	theme.set_stylebox(&"panel", &"TooltipPanel", _box(P.MUTED, P.INPUT, P.RADIUS_SM, 10, 6))
	theme.set_color(&"font_color", &"TooltipLabel", P.FOREGROUND)
	theme.set_font_size(&"font_size", &"TooltipLabel", 13)

	var thumb := _box(P.INPUT, Color.TRANSPARENT, 4, 3, 3)
	var thumb_hover := _box(P.MUTED_FOREGROUND, Color.TRANSPARENT, 4, 3, 3)
	for bar in [&"VScrollBar", &"HScrollBar"]:
		theme.set_stylebox(&"scroll", bar, StyleBoxEmpty.new())
		theme.set_stylebox(&"grabber", bar, thumb)
		theme.set_stylebox(&"grabber_highlight", bar, thumb_hover)
		theme.set_stylebox(&"grabber_pressed", bar, thumb_hover)
	theme.set_stylebox(&"panel", &"ScrollContainer", StyleBoxEmpty.new())


func _add_variation(type: StringName, base: StringName) -> void:
	theme.add_type(type)
	theme.set_type_variation(type, base)
