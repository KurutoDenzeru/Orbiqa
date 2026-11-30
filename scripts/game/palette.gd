class_name Palette
extends RefCounted

## Colors for the game. The palette follows the reference screenshot.

const COLORS := [
	Color(0.90, 0.25, 0.23),
	Color(1.00, 0.54, 0.00),
	Color(1.00, 0.77, 0.00),
	Color(0.23, 0.78, 0.29),
	Color(0.20, 0.83, 0.83),
	Color(0.18, 0.48, 1.00),
	Color(0.60, 0.30, 1.00),
	Color(1.00, 0.35, 0.65),
]

const SCREEN_BG := Color(0.24, 0.37, 0.75)
const BG_TOP := Color(0.20, 0.28, 0.68)
const BG_BOTTOM := Color(0.035, 0.055, 0.16)
const BG_GLOW := Color(0.25, 0.50, 1.00)
const GLASS := Color(0.06, 0.10, 0.25, 0.82)
const RIM := Color(0.40, 0.65, 1.00, 0.35)
const BOARD_BG := Color(0.10, 0.15, 0.34)
const BOARD_BORDER := Color(0.20, 0.29, 0.60)
const CELL_BG := Color(0.13, 0.20, 0.44)
const PANEL_BG := Color(0.10, 0.15, 0.32)
const TEXT := Color(1.0, 1.0, 1.0)
const TEXT_DIM := Color(0.78, 0.84, 1.0)
const GOLD := Color(1.0, 0.78, 0.10)
const PREVIEW_OK := Color(0.40, 1.0, 0.50)
const PREVIEW_BAD := Color(1.0, 0.35, 0.30)

const COLORBLIND := [
	Color(0.90, 0.62, 0.00),
	Color(0.34, 0.71, 0.91),
	Color(0.00, 0.62, 0.45),
	Color(0.94, 0.89, 0.26),
	Color(0.00, 0.45, 0.70),
	Color(0.84, 0.37, 0.00),
	Color(0.80, 0.47, 0.65),
	Color(0.95, 0.95, 0.95),
]

static var colorblind := false


static func color_for(index: int) -> Color:
	if index < 1 or index > COLORS.size():
		return Color(1.0, 1.0, 1.0)
	if colorblind:
		return COLORBLIND[index - 1]
	return COLORS[index - 1]
