extends Control
class_name InventoryModal
## PAMANA Farmer's Satchel (Inventory) Modal — V3.0 Heritage UI
## Uses aspect-locked V3.0 satchel frames, V3.0 hotbar slots, bundled Heritage Serif typography,
## Category tabs, Sort controls (Default/Name/Qty/Value), Styled Hover Tooltips,
## real Seed Drag-and-Drop to Hotbar Slots [3]/[4], protected tool badges, and UISfx.

signal closed

const SATCHEL_OUTER := "res://art/satchel_ui/satchel_outer_frame.png"
const SATCHEL_GRID := "res://art/satchel_ui/satchel_grid_frame.png"
const SATCHEL_PREVIEW := "res://art/satchel_ui/satchel_preview_frame.png"
const HUD_ICON_BAG := "res://art/hud_ui/hud_icon_bag.png"
const HUD_PESO_COIN := "res://art/hud_ui/hud_peso_coin.png"
const HUD_SLOT_NORMAL := "res://art/hud_ui/hud_hotbar_slot_normal.png"
const HUD_SLOT_SELECTED := "res://art/hud_ui/hud_hotbar_slot_selected.png"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Exact natural aspect ratios from trimmed V3.0 PNGs:
# satchel_outer_frame.png   : 1314x1113 (ar=1.1806) -> 404x342 (ar=1.1813, err 0.06%)
# satchel_grid_frame.png    : 1116x1102 (ar=1.0127) -> 162x160 (ar=1.0125, err 0.02%)
# satchel_preview_frame.png : 1092x1094 (ar=0.9982) -> 160x160 (ar=1.0000, err 0.18%)
const MODAL_SIZE := Vector2(404, 342)
const CONTENT_INSETS := Rect2(33, 26, 338, 290)

const COL_GOLD := Color("#ffe68a")
const COL_CREAM := Color("#fbf3df")
const COL_PARCHMENT_MUTED := Color("#d8cbb0")
const COL_WALNUT := Color("#2e190d")
const COL_OUTLINE := Color("#121e14")
const COL_GOLD_LINE := Color("#d4a446", 0.50)

const ITEM_META := {
	"tool_hoe": {"name": "Iron Hoe", "cat": "tools", "protected": true, "desc": "Trusted family hoe for tilling dry farm soil."},
	"tool_watering_can": {"name": "Watering Can", "cat": "tools", "protected": true, "desc": "Waters tilled plots so crops grow overnight. Refill at the well."},
	"tool_harvest": {"name": "Harvest Sickle", "cat": "tools", "protected": true, "desc": "Gathers mature Palay, Pechay, Kamatis, Talong, and Mais."},
	"tool_hammer": {"name": "Repair Hammer", "cat": "tools", "protected": true, "desc": "Repairs fences, roof beams, and weathered timber."},
	"wood": {"name": "Seasoned Timber", "cat": "materials", "protected": false, "desc": "Collected wood & bamboo used for fence and farmhouse repairs."},
	"bamboo": {"name": "Split Bamboo", "cat": "materials", "protected": false, "desc": "Flexible bamboo poles for trellises and fencing."},
	"nails": {"name": "Forged Nails", "cat": "materials", "protected": true, "desc": "Crafted at Barangay Pandayan for toolshed restoration (MQ2.3)."},
	"rope": {"name": "Abaca Rope", "cat": "materials", "protected": false, "desc": "Heavy-duty natural rope for lashing beams."},
	"corrugated_tin": {"name": "Roofing Sheet", "cat": "materials", "protected": true, "desc": "Weathertight roofing material from Pandayan for the West Toolshed."},
	"sapling_banana": {"name": "Banana Sapling (Saging)", "cat": "materials", "protected": false, "desc": "Plant in Map 01B Eastern Orchard for harvestable bananas (Lv.11+)."},
	"sapling_papaya": {"name": "Papaya Sapling", "cat": "materials", "protected": false, "desc": "Plant in Map 01B Eastern Orchard for harvestable papayas (Lv.11+)."},
	"sapling_mango": {"name": "Mango Sapling (Mangga)", "cat": "materials", "protected": false, "desc": "Plant in Map 01B Eastern Orchard for prized golden mangoes (Lv.13+)."},
	"produce_banana": {"name": "Saging Harvest", "cat": "produce", "protected": false, "value": 160, "desc": "Sweet orchard bananas. Sell at Nelson's Mercado stall for ₱160 each."},
	"produce_papaya": {"name": "Papaya Harvest", "cat": "produce", "protected": false, "value": 175, "desc": "Ripe orchard papaya. Sell at Nelson's Mercado stall for ₱175 each."},
	"produce_mango": {"name": "Mangga Harvest", "cat": "produce", "protected": false, "value": 220, "desc": "Sweet golden mango. Sell at Nelson's Mercado stall for ₱220 each."},
	"produce_egg": {"name": "Fresh Chicken Egg", "cat": "produce", "protected": false, "value": 40, "desc": "Daily egg from Map 01B Chicken Coop. Sell at Mercado for ₱40."},
	"produce_duck_egg": {"name": "Fresh Duck Egg", "cat": "produce", "protected": false, "value": 60, "desc": "Rich duck egg from Map 01B Duck Pen. Sell at Mercado for ₱60."},
	"produce_goat_milk": {"name": "Fresh Goat Milk", "cat": "produce", "protected": false, "value": 95, "desc": "Fresh milk from Map 01B Goat Shed. Sell at Mercado for ₱95."},
}

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _scrim: ColorRect
var _box: Control
var _outer_frame: TextureRect
var _content: Control
var _grid_wrap: Control
var _det_card: Control
var _tab_btns: Array[Button] = []
var _filter_cat: String = "all"
var _sort_mode: String = "default" # "default" | "name" | "qty" | "value"
var _sort_btn: Button
var _grid_slots: Array[Button] = []
var _slot_icons: Array[TextureRect] = []
var _slot_badges: Array[Label] = []
var _displayed_items: Array[Dictionary] = []
var _selected_id: String = ""

var _drop_slots: Array[Button] = [] # [0] -> Hotbar index 2 (Slot 3), [1] -> Hotbar index 3 (Slot 4)
var _drop_icons: Array[TextureRect] = []
var _dragging_item: Dictionary = {}
var _drag_ghost: TextureRect
var _tooltip: PanelContainer

var _prev_icon: TextureRect
var _prev_name: Label
var _prev_cat: Label
var _prev_desc: Label
var _prev_hint: Label
var _prev_prot_icon: TextureRect
var _equip_btn: Button
var _pesos_lbl: Label
var _hotbar_lbl: Label
var _status_lbl: Label

var _slot_sb_normal: StyleBoxTexture
var _slot_sb_selected: StyleBoxTexture
var _slot_sb_hover: StyleBoxTexture
var _slot_sb_empty: StyleBoxTexture


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_fonts()
	_init_slot_styles()
	_build_ui()


func _load_fonts() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_PESO_FALLBACK_PATH) != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_REGULAR_PATH, fb)
	_font_bold = _load_font_with_fallback(FONT_BOLD_PATH, fb)
	_font_italic = _load_font_with_fallback(FONT_ITALIC_PATH, fb)


func _load_font_with_fallback(path: String, fallback: Font) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback != null:
			f.fallbacks = [fallback]
		return f
	return ThemeDB.fallback_font


func _apply_lbl_style(lbl: Label, font: Font, sz: int, col: Color, outline: int = 0) -> void:
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", col)
	if outline > 0:
		lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
		lbl.add_theme_constant_override("outline_size", outline)


func _make_pill_style(bg: Color, border: Color, border_w: int = 1, radius: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _style_heritage_btn(btn: Button, bg: Color, hover_bg: Color, border: Color, txt_col: Color, sz: int = 8) -> void:
	btn.add_theme_stylebox_override("normal", _make_pill_style(bg, border, 1, 4))
	btn.add_theme_stylebox_override("hover", _make_pill_style(hover_bg, COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("pressed", _make_pill_style(bg.darkened(0.18), COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if _font_bold != null:
		btn.add_theme_font_override("font", _font_bold)
	btn.add_theme_font_size_override("font_size", sz)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", COL_CREAM)
	btn.add_theme_color_override("font_outline_color", COL_OUTLINE)
	btn.add_theme_constant_override("outline_size", 1)


func _style_tab(btn: Button, active: bool) -> void:
	if active:
		_style_heritage_btn(btn, Color("#2c5b34"), Color("#366c3f"), COL_GOLD, COL_GOLD, 8)
	else:
		_style_heritage_btn(btn, Color("#112416", 0.92), Color("#1d3c24"), Color("#7c683d"), COL_PARCHMENT_MUTED, 8)


func _init_slot_styles() -> void:
	var t_norm := PamanaUITheme.load_tex(HUD_SLOT_NORMAL)
	var t_sel := PamanaUITheme.load_tex(HUD_SLOT_SELECTED)
	if t_norm:
		_slot_sb_normal = StyleBoxTexture.new()
		_slot_sb_normal.texture = t_norm
		_slot_sb_normal.modulate_color = Color(1.0, 1.0, 1.0, 1.0)

		_slot_sb_hover = StyleBoxTexture.new()
		_slot_sb_hover.texture = t_norm
		_slot_sb_hover.modulate_color = Color(1.12, 1.08, 0.98, 1.0)

		_slot_sb_empty = StyleBoxTexture.new()
		_slot_sb_empty.texture = t_norm
		_slot_sb_empty.modulate_color = Color(0.84, 0.84, 0.80, 0.88)
	if t_sel:
		_slot_sb_selected = StyleBoxTexture.new()
		_slot_sb_selected.texture = t_sel
		_slot_sb_selected.modulate_color = Color(1.0, 1.0, 1.0, 1.0)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "SatchelScrim"
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = PamanaUITheme.COLOR_SCRIM
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.visible = false
	add_child(_scrim)

	_box = Control.new()
	_box.name = "SatchelModalBox"
	_box.size = MODAL_SIZE
	_box.position = ((Vector2(640, 360) - MODAL_SIZE) * 0.5).floor()
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.add_child(_box)

	_outer_frame = TextureRect.new()
	_outer_frame.name = "SatchelOuterFrame"
	_outer_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_outer_frame.texture = PamanaUITheme.load_tex(SATCHEL_OUTER)
	_outer_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_outer_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outer_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_outer_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_outer_frame)

	_content = Control.new()
	_content.name = "SatchelContent"
	_content.position = CONTENT_INSETS.position
	_content.size = CONTENT_INSETS.size
	_content.mouse_filter = Control.MOUSE_FILTER_PASS
	_box.add_child(_content)

	# 1. Header Row (clear of top leather corner straps)
	var header := HBoxContainer.new()
	header.position = Vector2(10, 10)
	header.size = Vector2(318, 22)
	header.add_theme_constant_override("separation", 6)
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_child(header)

	var h_ic := TextureRect.new()
	h_ic.custom_minimum_size = Vector2(18, 18)
	h_ic.texture = PamanaUITheme.load_tex(HUD_ICON_BAG)
	h_ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	h_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	h_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(h_ic)

	var title := Label.new()
	title.text = "FARMER'S SATCHEL"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl_style(title, _font_bold, 10, COL_GOLD, 2)
	header.add_child(title)

	var coin_ic := TextureRect.new()
	coin_ic.custom_minimum_size = Vector2(13, 13)
	coin_ic.texture = PamanaUITheme.load_tex(HUD_PESO_COIN)
	coin_ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(coin_ic)

	_pesos_lbl = Label.new()
	_pesos_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl_style(_pesos_lbl, _font_bold, 8, COL_CREAM, 2)
	header.add_child(_pesos_lbl)

	var close_b := Button.new()
	close_b.text = "Close [I]"
	close_b.custom_minimum_size = Vector2(58, 20)
	_style_heritage_btn(close_b, Color("#4b2116"), Color("#672e1e"), Color("#c89342"), COL_CREAM, 8)
	PamanaUITheme.wire_button_motion(close_b, "close")
	close_b.pressed.connect(close_modal)
	header.add_child(close_b)

	# Antique gold hairline rule
	var header_rule := ColorRect.new()
	header_rule.position = Vector2(10, 35)
	header_rule.size = Vector2(318, 1)
	header_rule.color = COL_GOLD_LINE
	header_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(header_rule)

	# 2. Category Tabs + Sort Control (single HBoxContainer ensures flush 21px height & right-edge alignment)
	var tab_bar := HBoxContainer.new()
	tab_bar.position = Vector2(10, 40)
	tab_bar.size = Vector2(318, 21)
	tab_bar.add_theme_constant_override("separation", 4)
	_content.add_child(tab_bar)

	var tabs := [["All", "all"], ["Tools", "tools"], ["Produce", "produce"], ["Supplies", "materials"]]
	for i in range(tabs.size()):
		var tb := Button.new()
		tb.text = str(tabs[i][0])
		_style_tab(tb, i == 0)
		tb.custom_minimum_size = Vector2(54, 21)
		var ckey := str(tabs[i][1])
		var tidx := i
		tb.pressed.connect(func():
			PamanaUITheme.play_sfx("click")
			_filter_cat = ckey
			for j in range(_tab_btns.size()):
				_style_tab(_tab_btns[j], j == tidx)
			refresh()
		)
		tab_bar.add_child(tb)
		_tab_btns.append(tb)

	var tab_spacer := Control.new()
	tab_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_bar.add_child(tab_spacer)

	_sort_btn = Button.new()
	_sort_btn.text = "Sort: Default"
	_style_heritage_btn(_sort_btn, Color("#2a1c12", 0.92), Color("#3d291a"), Color("#b88c3e"), COL_CREAM, 7)
	_sort_btn.custom_minimum_size = Vector2(82, 21)
	PamanaUITheme.wire_button_motion(_sort_btn)
	_sort_btn.pressed.connect(_cycle_sort_mode)
	tab_bar.add_child(_sort_btn)

	# 3. Left Recessed 4x4 Inventory Grid (162x160 -> exact ar=1.0125 matching satchel_grid_frame.png 1.0127)
	_grid_wrap = Control.new()
	_grid_wrap.name = "SatchelGridWrap"
	_grid_wrap.position = Vector2(6, 68)
	_grid_wrap.size = Vector2(162, 160)
	_content.add_child(_grid_wrap)

	var grid_bg := TextureRect.new()
	grid_bg.name = "SatchelGridFrame"
	grid_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	grid_bg.texture = PamanaUITheme.load_tex(SATCHEL_GRID)
	grid_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	grid_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grid_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	grid_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grid_wrap.add_child(grid_bg)

	var grid := GridContainer.new()
	grid.position = Vector2(11, 10)
	grid.size = Vector2(140, 140)
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	_grid_wrap.add_child(grid)

	for i in range(16):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(32, 32)
		slot.text = ""
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		slot.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var idx := i
		slot.pressed.connect(func(): _on_slot_clicked(idx))
		slot.gui_input.connect(func(ev: InputEvent): _on_slot_gui_input(ev, idx))
		slot.mouse_entered.connect(func(): _on_slot_hover(idx, slot))
		slot.mouse_exited.connect(func(): _hide_tooltip())
		grid.add_child(slot)
		_grid_slots.append(slot)

		var ic := TextureRect.new()
		ic.position = Vector2(6, 6)
		ic.size = Vector2(20, 20)
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(ic)
		_slot_icons.append(ic)

		var bdg_sb := StyleBoxFlat.new()
		bdg_sb.bg_color = Color("#122216", 0.94)
		bdg_sb.border_color = Color("#d4a446", 0.88)
		bdg_sb.set_border_width_all(1)
		bdg_sb.set_corner_radius_all(3)
		var bdg_bg := Panel.new()
		bdg_bg.position = Vector2(14, 18)
		bdg_bg.size = Vector2(16, 12)
		bdg_bg.add_theme_stylebox_override("panel", bdg_sb)
		bdg_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bdg_bg.visible = false
		slot.add_child(bdg_bg)

		var qty_lbl := Label.new()
		qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		qty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_apply_lbl_style(qty_lbl, _font_bold, 7, COL_CREAM, 1)
		qty_lbl.set_meta("bg_node", bdg_bg)
		bdg_bg.add_child(qty_lbl)
		qty_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		qty_lbl.offset_left = 0
		qty_lbl.offset_top = -1
		qty_lbl.offset_right = 0
		qty_lbl.offset_bottom = 0
		_slot_badges.append(qty_lbl)

	# 4. Right Item Detail Preview Card (160x160 -> exact ar=1.0000 matching satchel_preview_frame.png 0.9982)
	_det_card = Control.new()
	_det_card.name = "SatchelPreviewCard"
	_det_card.position = Vector2(172, 68)
	_det_card.size = Vector2(160, 160)
	_content.add_child(_det_card)

	var det_bg := TextureRect.new()
	det_bg.name = "SatchelPreviewFrame"
	det_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	det_bg.texture = PamanaUITheme.load_tex(SATCHEL_PREVIEW)
	det_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	det_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	det_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	det_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_det_card.add_child(det_bg)

	# Framed Thumbnail Showcase (38x38 1:1 square using clean satchel_preview_frame behind item icon)
	var pframe := TextureRect.new()
	pframe.name = "ItemThumbFrame"
	pframe.position = Vector2(13, 14)
	pframe.size = Vector2(38, 38)
	pframe.texture = PamanaUITheme.load_tex(SATCHEL_PREVIEW)
	pframe.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pframe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pframe.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pframe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_det_card.add_child(pframe)

	_prev_icon = TextureRect.new()
	_prev_icon.position = Vector2(20, 21)
	_prev_icon.size = Vector2(24, 24)
	_prev_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prev_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prev_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_det_card.add_child(_prev_icon)

	_prev_prot_icon = TextureRect.new()
	_prev_prot_icon.position = Vector2(135, 14)
	_prev_prot_icon.size = Vector2(12, 12)
	_prev_prot_icon.texture = PamanaUITheme.get_icon("lock")
	_prev_prot_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prev_prot_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prev_prot_icon.visible = false
	_det_card.add_child(_prev_prot_icon)

	_prev_name = Label.new()
	_prev_name.position = Vector2(55, 14)
	_prev_name.size = Vector2(80, 24)
	_prev_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prev_name.clip_text = true
	_prev_name.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(_prev_name, _font_bold, 8, COL_GOLD, 1)
	_det_card.add_child(_prev_name)

	_prev_cat = Label.new()
	_prev_cat.position = Vector2(55, 39)
	_prev_cat.size = Vector2(92, 13)
	_prev_cat.clip_text = true
	_apply_lbl_style(_prev_cat, _font_italic, 7, COL_PARCHMENT_MUTED, 1)
	_det_card.add_child(_prev_cat)

	var det_rule := ColorRect.new()
	det_rule.position = Vector2(14, 55)
	det_rule.size = Vector2(132, 1)
	det_rule.color = Color("#d4a446", 0.42)
	det_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_det_card.add_child(det_rule)

	_prev_desc = Label.new()
	_prev_desc.position = Vector2(14, 58)
	_prev_desc.size = Vector2(132, 34)
	_prev_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prev_desc.clip_text = true
	_prev_desc.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(_prev_desc, _font_regular, 7, COL_CREAM, 1)
	_det_card.add_child(_prev_desc)

	# Drop targets for Hotbar Slot 3 & Slot 4
	var drop_lbl := Label.new()
	drop_lbl.position = Vector2(14, 96)
	drop_lbl.size = Vector2(72, 24)
	drop_lbl.text = "Drag seed to\nHotbar [3] / [4]:"
	drop_lbl.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(drop_lbl, _font_italic, 7, COL_PARCHMENT_MUTED, 1)
	_det_card.add_child(drop_lbl)

	for s_offset in range(2):
		var slot_btn := Button.new()
		slot_btn.position = Vector2(88 + s_offset * 30, 95)
		slot_btn.size = Vector2(26, 26)
		slot_btn.text = ""
		slot_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		slot_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var target_idx := 2 + s_offset
		slot_btn.pressed.connect(func():
			if not _selected_id.is_empty():
				drop_item_to_hotbar(_selected_id, target_idx)
		)
		_det_card.add_child(slot_btn)
		_drop_slots.append(slot_btn)

		var dic := TextureRect.new()
		dic.position = Vector2(4, 4)
		dic.size = Vector2(18, 18)
		dic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		dic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(dic)
		_drop_icons.append(dic)

		var num := Label.new()
		num.position = Vector2(3, 2)
		num.size = Vector2(10, 9)
		num.text = str(target_idx + 1)
		_apply_lbl_style(num, _font_bold, 6, COL_WALNUT, 0)
		slot_btn.add_child(num)

	_equip_btn = Button.new()
	_equip_btn.position = Vector2(14, 125)
	_equip_btn.size = Vector2(132, 20)
	_equip_btn.text = "Equip Seed to [4]"
	_style_heritage_btn(_equip_btn, Color("#2c6234"), Color("#397a43"), COL_GOLD, COL_CREAM, 8)
	PamanaUITheme.wire_button_motion(_equip_btn)
	_equip_btn.pressed.connect(_on_equip_pressed)
	_det_card.add_child(_equip_btn)

	_prev_hint = Label.new()
	_prev_hint.position = Vector2(14, 127)
	_prev_hint.size = Vector2(132, 16)
	_prev_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prev_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prev_hint.clip_text = true
	_apply_lbl_style(_prev_hint, _font_italic, 7, Color("#c7d4be"), 1)
	_det_card.add_child(_prev_hint)

	# 5. Bottom Recessed Footer Strip (clear of bottom chamfered leather corners)
	var footer_bg := Panel.new()
	footer_bg.position = Vector2(10, 238)
	footer_bg.size = Vector2(318, 24)
	footer_bg.add_theme_stylebox_override("panel", _make_pill_style(Color("#0c1c10", 0.80), Color("#c99d45", 0.45), 1, 4))
	footer_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(footer_bg)

	_hotbar_lbl = Label.new()
	_hotbar_lbl.position = Vector2(18, 241)
	_hotbar_lbl.size = Vector2(194, 18)
	_hotbar_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hotbar_lbl.clip_text = true
	_apply_lbl_style(_hotbar_lbl, _font_regular, 8, COL_CREAM, 1)
	_content.add_child(_hotbar_lbl)

	_status_lbl = Label.new()
	_status_lbl.position = Vector2(214, 241)
	_status_lbl.size = Vector2(106, 18)
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.clip_text = true
	_apply_lbl_style(_status_lbl, _font_italic, 7, COL_GOLD, 1)
	_content.add_child(_status_lbl)

	# Floating Drag Ghost + Styled Tooltip (with Heritage Serif typography)
	_drag_ghost = TextureRect.new()
	_drag_ghost.size = Vector2(24, 24)
	_drag_ghost.visible = false
	_drag_ghost.z_index = 99
	_drag_ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_drag_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_drag_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drag_ghost)

	_tooltip = PamanaUITheme.make_tooltip_popup(self)
	if _tooltip:
		var tl := _tooltip.find_child("TipTitle", true, false) as Label
		var bl := _tooltip.find_child("TipBody", true, false) as Label
		if tl and _font_bold:
			tl.add_theme_font_override("font", _font_bold)
		if bl and _font_regular:
			bl.add_theme_font_override("font", _font_regular)


func open_modal() -> void:
	_status_lbl.text = "Select slot or drag seed"
	_dragging_item.clear()
	_drag_ghost.visible = false
	_hide_tooltip()
	refresh()
	visible = true
	TimeManager.add_pause_reason("inventory_modal")
	PamanaUITheme.animate_modal_open(_scrim, _box)


func close_modal() -> void:
	if not visible:
		return
	_dragging_item.clear()
	_drag_ghost.visible = false
	_hide_tooltip()
	visible = false
	TimeManager.remove_pause_reason("inventory_modal")
	closed.emit()


func _cycle_sort_mode() -> void:
	var order := ["default", "name", "qty", "value"]
	var i := (order.find(_sort_mode) + 1) % order.size()
	_sort_mode = order[i]
	_sort_btn.text = "Sort: %s" % _sort_mode.capitalize()
	refresh()


func drop_item_to_hotbar(item_id: String, target_slot: int) -> bool:
	if not item_id.begins_with("seed_") or target_slot < 2 or target_slot > 3:
		PamanaUITheme.play_sfx("error")
		return false
	var cid := item_id.trim_prefix("seed_")
	var catalog := CropData.create_full_catalog()
	var cd: CropData = catalog.get(cid, null)
	var lbl := ("%s Seed" % cd.local_name) if cd else item_id
	var ok := InventoryManager.equip_seed_on_slot(target_slot, cid, lbl)
	if ok:
		PamanaUITheme.play_sfx("confirm")
		_status_lbl.text = "Equipped to Slot [%d]!" % (target_slot + 1)
		refresh()
	return ok


func refresh() -> void:
	var catalog := CropData.create_full_catalog()
	var entries: Array[Dictionary] = []

	for hb: Dictionary in InventoryManager.hotbar:
		if str(hb.get("kind", "")) == "tool":
			var iid := str(hb.get("id", ""))
			var meta: Dictionary = ITEM_META.get(iid, {}) as Dictionary
			var tier := 1
			if iid == "tool_hoe": tier = InventoryManager.get_tool_tier("hoe")
			elif iid == "tool_watering_can": tier = InventoryManager.get_tool_tier("watering_can")
			elif iid == "tool_harvest": tier = InventoryManager.get_tool_tier("sickle")
			var base_name := str(meta.get("name", hb.get("label", iid)))
			var disp_name := "%s (Lv.%d)" % [base_name, tier] if tier > 1 else base_name
			entries.append({
				"id": iid, "name": disp_name, "cat": "tools", "qty": 1, "value": 0,
				"is_tool": true, "protected": true, "desc": str(meta.get("desc", "Essential farm implement.")),
			})

	for k: String in InventoryManager.items.keys():
		var qty := int(InventoryManager.items[k])
		if qty <= 0:
			continue
		if k.begins_with("seed_"):
			var cid := k.trim_prefix("seed_")
			var cd: CropData = catalog.get(cid, null)
			var nm := ("%s Seed (%s)" % [cd.display_name, cd.local_name]) if cd else k.capitalize()
			var desc := ("Grows in %d watered nights. Sell harvest: ₱%d." % [cd.watered_nights_to_mature, cd.sell_price]) if cd else "Farm seed."
			entries.append({"id": k, "crop_id": cid, "name": nm, "cat": "tools", "qty": qty, "value": cd.seed_price if cd else 0, "is_seed": true, "protected": false, "desc": desc})
		elif k.begins_with("produce_"):
			var cid := k.trim_prefix("produce_")
			var cd: CropData = catalog.get(cid, null)
			if cd:
				var nm := "%s Harvest" % cd.local_name
				var desc := "Fresh farm produce. Sell at Nelson's Mercado stall for ₱%d each." % cd.sell_price
				entries.append({"id": k, "crop_id": cid, "name": nm, "cat": "produce", "qty": qty, "value": cd.sell_price, "protected": false, "desc": desc})
			else:
				var pmeta: Dictionary = ITEM_META.get(k, {}) as Dictionary
				entries.append({
					"id": k, "name": str(pmeta.get("name", k.capitalize())), "cat": "produce",
					"qty": qty, "value": int(pmeta.get("value", 0)), "protected": false,
					"desc": str(pmeta.get("desc", "Fresh farm product.")),
				})
		else:
			var meta: Dictionary = ITEM_META.get(k, {}) as Dictionary
			entries.append({
				"id": k, "name": str(meta.get("name", k.capitalize())), "cat": str(meta.get("cat", "materials")),
				"qty": qty, "value": 0, "protected": bool(meta.get("protected", false)),
				"desc": str(meta.get("desc", "Stored supply item.")),
			})

	_displayed_items.clear()
	for e: Dictionary in entries:
		if _filter_cat == "all" or str(e["cat"]) == _filter_cat:
			_displayed_items.append(e)

	if _sort_mode == "name":
		_displayed_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["name"]) < str(b["name"]))
	elif _sort_mode == "qty":
		_displayed_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["qty"]) > int(b["qty"]))
	elif _sort_mode == "value":
		_displayed_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["value"]) > int(b["value"]))

	if not _displayed_items.is_empty():
		var found := false
		for e: Dictionary in _displayed_items:
			if str(e["id"]) == _selected_id:
				found = true
				break
		if not found:
			_selected_id = str(_displayed_items[0]["id"])
	else:
		_selected_id = ""

	for i in range(_grid_slots.size()):
		var btn := _grid_slots[i]
		var ic := _slot_icons[i]
		var lbl := _slot_badges[i]
		var bdg_bg := lbl.get_meta("bg_node") as Control
		if i < _displayed_items.size():
			var item: Dictionary = _displayed_items[i]
			var is_sel := (str(item["id"]) == _selected_id)
			if is_sel and _slot_sb_selected:
				btn.add_theme_stylebox_override("normal", _slot_sb_selected)
				btn.add_theme_stylebox_override("hover", _slot_sb_selected)
				btn.add_theme_stylebox_override("pressed", _slot_sb_selected)
			elif _slot_sb_normal:
				btn.add_theme_stylebox_override("normal", _slot_sb_normal)
				btn.add_theme_stylebox_override("hover", _slot_sb_hover)
				btn.add_theme_stylebox_override("pressed", _slot_sb_selected if _slot_sb_selected else _slot_sb_normal)
			ic.texture = PamanaUITheme.resolve_item_icon(str(item["id"]))
			ic.visible = true
			var q := int(item.get("qty", 1))
			var show_q := not bool(item.get("is_tool", false))
			lbl.visible = show_q
			bdg_bg.visible = show_q
			lbl.text = str(q)
			btn.disabled = false
		else:
			if _slot_sb_empty:
				btn.add_theme_stylebox_override("normal", _slot_sb_empty)
				btn.add_theme_stylebox_override("disabled", _slot_sb_empty)
			ic.texture = null
			ic.visible = false
			lbl.visible = false
			bdg_bg.visible = false
			btn.disabled = true

	_refresh_drop_strip()
	_pesos_lbl.text = "₱%d  •  Lv.%d" % [InventoryManager.pesos, InventoryManager.farming_level]
	_hotbar_lbl.text = "Hotbar [3]: %s  •  [4]: %s" % [
		str(InventoryManager.hotbar[2].get("label", "-")).split(" ")[0],
		str(InventoryManager.hotbar[3].get("label", "-")).split(" ")[0],
	]
	_refresh_preview()


func _refresh_drop_strip() -> void:
	var dragging_seed := not _dragging_item.is_empty() and bool(_dragging_item.get("is_seed", false))
	for s_off in range(_drop_slots.size()):
		var hb_idx := 2 + s_off
		var btn := _drop_slots[s_off]
		var highlight := dragging_seed or (InventoryManager.selected_slot == hb_idx)
		if highlight and _slot_sb_selected:
			btn.add_theme_stylebox_override("normal", _slot_sb_selected)
			btn.add_theme_stylebox_override("hover", _slot_sb_selected)
		elif _slot_sb_normal:
			btn.add_theme_stylebox_override("normal", _slot_sb_normal)
			btn.add_theme_stylebox_override("hover", _slot_sb_hover)
		var hb := InventoryManager.hotbar[hb_idx]
		_drop_icons[s_off].texture = PamanaUITheme.resolve_item_icon(str(hb.get("id", "")))


func _refresh_preview() -> void:
	var sel: Dictionary = {}
	for e: Dictionary in _displayed_items:
		if str(e["id"]) == _selected_id:
			sel = e
			break
	if sel.is_empty():
		_prev_icon.texture = null
		_prev_name.text = "Empty Category"
		_prev_cat.text = "No items in this filter."
		_prev_desc.text = "Gather seeds, produce, or repair supplies across MAP 01A & Barangay Masigla."
		_prev_prot_icon.visible = false
		_equip_btn.visible = false
		_prev_hint.text = "Switch tabs to browse satchel"
		_prev_hint.visible = true
		return

	_prev_icon.texture = PamanaUITheme.resolve_item_icon(str(sel["id"]))
	_prev_name.text = str(sel["name"])
	_prev_cat.text = "%s  •  Qty: %d" % [str(sel["cat"]).capitalize(), int(sel["qty"])]
	_prev_desc.text = str(sel["desc"])
	_prev_prot_icon.visible = bool(sel.get("protected", false))
	var is_seed := bool(sel.get("is_seed", false))
	_equip_btn.visible = is_seed
	_prev_hint.visible = not is_seed
	if is_seed:
		_equip_btn.text = "Equip %s → [4]" % str(sel["name"]).split(" ")[0]
	elif bool(sel.get("protected", false)):
		_prev_hint.text = "Protected family equipment"
	elif str(sel.get("cat", "")) == "produce":
		_prev_hint.text = "Sell at Nelson's Mercado stall"
	else:
		_prev_hint.text = "Used for homestead repairs"


func _on_slot_clicked(idx: int) -> void:
	if idx < 0 or idx >= _displayed_items.size():
		return
	PamanaUITheme.play_sfx("click")
	_selected_id = str(_displayed_items[idx]["id"])
	refresh()


func _on_slot_hover(idx: int, slot_btn: Button) -> void:
	if idx < 0 or idx >= _displayed_items.size() or not _dragging_item.is_empty():
		return
	var item := _displayed_items[idx]
	PamanaUITheme.show_styled_tooltip(
		_tooltip,
		"%s (x%d)" % [str(item["name"]), int(item["qty"])],
		str(item["desc"]),
		slot_btn.global_position + Vector2(0, -54)
	)


func _hide_tooltip() -> void:
	if _tooltip:
		_tooltip.visible = false


func _on_slot_gui_input(ev: InputEvent, idx: int) -> void:
	if idx < 0 or idx >= _displayed_items.size():
		return
	var item := _displayed_items[idx]
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if mb.pressed and bool(item.get("is_seed", false)):
			_dragging_item = item
			_drag_ghost.texture = PamanaUITheme.resolve_item_icon(str(item["id"]))
			_drag_ghost.position = get_viewport().get_mouse_position() - Vector2(12, 12)
			_drag_ghost.visible = true
			_hide_tooltip()
			_refresh_drop_strip()


func _input(ev: InputEvent) -> void:
	if not visible or _dragging_item.is_empty():
		return
	if ev is InputEventMouseMotion:
		_drag_ghost.position = (ev as InputEventMouseMotion).position - Vector2(12, 12)
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not (ev as InputEventMouseButton).pressed:
		var mpos := (ev as InputEventMouseButton).position
		var dropped := false
		for s_off in range(_drop_slots.size()):
			var b := _drop_slots[s_off]
			if b.get_global_rect().grow(6.0).has_point(mpos):
				dropped = drop_item_to_hotbar(str(_dragging_item["id"]), 2 + s_off)
				break
		if not dropped:
			PamanaUITheme.play_sfx("click")
		_dragging_item.clear()
		_drag_ghost.visible = false
		_refresh_drop_strip()


func _on_equip_pressed() -> void:
	if not _selected_id.is_empty():
		drop_item_to_hotbar(_selected_id, 3)
