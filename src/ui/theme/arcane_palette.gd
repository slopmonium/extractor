class_name ArcanePalette
extends RefCounted
## Arcane UI's design tokens (https://github.com/slopmonium/arcane-ui,
## app/globals.css), for the theme builder and for controls that draw
## themselves. Use these names, never raw colours.
##
## Rules carried over from Arcane: gold (PRIMARY) marks the one main action
## of a view; highlights are a ~10% tint with a ~35% border of one colour;
## no gradients on surfaces.

# Surfaces
const BACKGROUND := Color("#0e0d12")  ## Obsidian: the page.
const CARD := Color("#15131b")  ## Slate: cards and panels.
const MUTED := Color("#1b1822")  ## Inset tiles, hover rows, popovers.
const SECONDARY := Color("#221f2a")  ## Secondary buttons, quiet dividers.
const BORDER := Color("#2a2633")  ## Iron: hairlines.
const INPUT := Color("#332e3d")  ## Input and outline-button borders.

# Text
const FOREGROUND := Color("#ece6da")  ## Parchment: body text.
const MUTED_FOREGROUND := Color("#9c95a8")  ## Secondary text.
const PLACEHOLDER := Color("#6f687c")  ## Placeholders and decoration only.

# Accents
const PRIMARY := Color("#d6ae5c")  ## Gilded: the main action, focus rings.
const PRIMARY_FOREGROUND := Color("#1b1407")  ## Text on gold.
const DESTRUCTIVE := Color("#c93a3f")  ## Ember.
const MANA := Color("#9b8cf7")
const HEALTH := Color("#e5484d")
const SUCCESS := Color("#4cc38a")  ## Verdant.
const WARNING := Color("#e8a33d")

# Rarity tiers, in order.
const RARITY_COMMON := Color("#b5afa9")
const RARITY_UNCOMMON := Color("#6fcb8e")
const RARITY_RARE := Color("#72a9f2")
const RARITY_EPIC := Color("#b39af7")
const RARITY_LEGENDARY := Color("#e8a33d")

# Shape (Arcane's --radius is 10px)
const RADIUS_SM := 6
const RADIUS_MD := 8  ## Buttons and inputs.
const RADIUS_LG := 10
const RADIUS_XL := 14  ## Cards.


## colour at the given opacity, like Tailwind's `bg-primary/10`.
static func tint(color: Color, alpha: float) -> Color:
	return Color(color, alpha)


## colour at the given opacity laid over `under`, as the browser composites
## `bg-input/30` on a card. Use where Godot draws without blending.
static func over(color: Color, alpha: float, under: Color = CARD) -> Color:
	return under.lerp(color, alpha)
