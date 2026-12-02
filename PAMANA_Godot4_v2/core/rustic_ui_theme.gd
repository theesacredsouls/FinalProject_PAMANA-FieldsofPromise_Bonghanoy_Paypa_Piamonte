extends RefCounted
class_name RusticUITheme
## PAMANA MAP 01A: Rustic Heritage UI Styling Helpers

const COLOR_DARK_WOOD := Color("#2b1c12")
const COLOR_WARM_WOOD := Color("#7a5230")
const COLOR_PARCHMENT := Color("#f5ebd0")
const COLOR_RICE_GOLD := Color("#ffe27a")
const COLOR_FOREST := Color("#162920")


static func make_wood_panel(selected: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#3a2617", 0.94) if selected else Color("#1c140e", 0.88)
	sb.border_color = COLOR_RICE_GOLD if selected else COLOR_WARM_WOOD
	sb.set_border_width_all(2 if selected else 1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


static func make_parchment_panel() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#f3e6c8", 0.97)
	sb.border_color = COLOR_DARK_WOOD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb
