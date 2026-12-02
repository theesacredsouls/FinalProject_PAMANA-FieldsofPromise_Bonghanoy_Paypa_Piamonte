extends Control
class_name PandayanModal
## PAMANA Barangay Pandayan Blacksmith & Tool Upgrade Workshop — Category 7 V3.0 Heritage UI
## Uses aspect-locked V3.0 timber & forged-iron Pandayan frame, emerald signboard title,
## Mang Arturo framed portrait, bundled Heritage Serif typography, and full upgrade/crafting flows.

signal closed
signal supplies_crafted(msg: String)

const T_PANDAYAN := "res://art/trading_ui/pandayan_outer_frame.png"
const HUD_PESO_COIN := "res://art/hud_ui/hud_peso_coin.png"
const D_PORTRAIT_FRAME := "res://art/dialogue_ui/dialogue_portrait_frame.png"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Exact natural aspect ratio of pandayan_outer_frame.png: 1610x977 (ar=1.6479) -> 544x330 (ar=1.6485, err 0.04%)
const MODAL_SIZE := Vector2(544, 330)

const COL_GOLD := Color("#ffe68a")
const COL_CREAM := Color("#fbf3df")
const COL_WALNUT := Color("#2b180c")
const COL_SEPIA := Color("#5c3f24")
const COL_EMERALD_INK := Color("#1b5528")
const COL_AMBER_INK := Color("#7a470c")
const COL_OUTLINE := Color("#101e13")

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _scrim: ColorRect
var _box: Control
var _outer_frame: TextureRect
var _title_lbl: Label
var _pesos_lbl: Label
var _tab_btns: Array[Button] = []
var _supplies_pane: Control
var _upgrades_pane: VBoxContainer
var _status_lbl: Label
var _supplies_lbl: Label
var _restoration_lbl: Label
var _craft_btn: Button
var _tin_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_fonts()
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


func _apply_lbl(lbl: Label, font: Font, sz: int, col: Color, outline: int = 0) -> void:
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", col)
	if outline > 0:
		lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
		lbl.add_theme_constant_override("outline_size", outline)


func _make_pill(bg: Color, border: Color, border_w: int = 1, radius: int = 4, pad_h: int = 6, pad_v: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _style_btn(btn: Button, bg: Color, hover_bg: Color, border: Color, txt_col: Color, sz: int = 8, outline: int = 1) -> void:
	btn.add_theme_stylebox_override("normal", _make_pill(bg, border, 1, 4))
	btn.add_theme_stylebox_override("hover", _make_pill(hover_bg, COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("pressed", _make_pill(bg.darkened(0.16), COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("disabled", _make_pill(bg.darkened(0.28), Color("#7a6f5b", 0.65), 1, 4))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if _font_bold != null:
		btn.add_theme_font_override("font", _font_bold)
	btn.add_theme_font_size_override("font_size", sz)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", COL_CREAM)
	btn.add_theme_color_override("font_disabled_color", Color("#a29987"))
	if outline > 0:
		btn.add_theme_color_override("font_outline_color", COL_OUTLINE)
		btn.add_theme_constant_override("outline_size", outline)
	else:
		btn.add_theme_constant_override("outline_size", 0)


func _style_tab(btn: Button, active: bool) -> void:
	if active:
		_style_btn(btn, Color("#22562b"), Color("#2c6c37"), Color("#d4a446"), COL_GOLD, 8, 1)
	else:
		_style_btn(btn, Color("#e4d2aa", 0.94), Color("#efe0bd"), Color("#9c7946"), COL_WALNUT, 8, 0)
		btn.add_theme_color_override("font_hover_color", COL_EMERALD_INK)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "PandayanScrim"
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = PamanaUITheme.COLOR_SCRIM
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.visible = false
	add_child(_scrim)

	_box = Control.new()
	_box.name = "PandayanModalBox"
	_box.size = MODAL_SIZE
	_box.position = ((Vector2(640, 360) - MODAL_SIZE) * 0.5).floor() # (48, 15)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.add_child(_box)

	_outer_frame = TextureRect.new()
	_outer_frame.name = "PandayanOuterFrame"
	_outer_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_outer_frame.texture = PamanaUITheme.load_tex(T_PANDAYAN)
	_outer_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_outer_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outer_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_outer_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_outer_frame)

	# Forged Emerald Header Signboard Title (below hammer shield crest at Y=67..88)
	_title_lbl = Label.new()
	_title_lbl.name = "PandayanSignTitle"
	_title_lbl.position = Vector2(150, 67)
	_title_lbl.size = Vector2(244, 21)
	_title_lbl.text = "PANDAYAN — MANG ARTURO"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl(_title_lbl, _font_bold, 10, COL_GOLD, 2)
	_box.add_child(_title_lbl)

	# Row 1: Workshop Tabs + Purse + Close
	var top := HBoxContainer.new()
	top.position = Vector2(52, 98)
	top.size = Vector2(440, 22)
	top.add_theme_constant_override("separation", 6)
	_box.add_child(top)

	for i in range(2):
		var tb := Button.new()
		tb.text = "Supplies" if i == 0 else "Tool Upgrades"
		_style_tab(tb, i == 0)
		tb.custom_minimum_size = Vector2(96 if i == 0 else 112, 22)
		var idx := i
		tb.pressed.connect(func():
			PamanaUITheme.play_sfx("click")
			_switch_tab(idx)
		)
		top.add_child(tb)
		_tab_btns.append(tb)

	var spc := Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spc)

	var coin_ic := TextureRect.new()
	coin_ic.custom_minimum_size = Vector2(14, 14)
	coin_ic.texture = PamanaUITheme.load_tex(HUD_PESO_COIN)
	coin_ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(coin_ic)

	_pesos_lbl = Label.new()
	_pesos_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl(_pesos_lbl, _font_bold, 9, COL_AMBER_INK, 0)
	top.add_child(_pesos_lbl)

	var close_b := Button.new()
	close_b.text = "Close"
	_style_btn(close_b, Color("#4b2116"), Color("#672e1e"), Color("#c89342"), COL_CREAM, 8, 1)
	close_b.custom_minimum_size = Vector2(56, 22)
	PamanaUITheme.wire_button_motion(close_b, "close")
	close_b.pressed.connect(close_modal)
	top.add_child(close_b)

	var rule := ColorRect.new()
	rule.position = Vector2(52, 125)
	rule.size = Vector2(440, 1)
	rule.color = Color("#b88c3e", 0.55)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(rule)

	# Tab 0: Repair Supplies & Toolshed Roofing Kit
	_supplies_pane = Control.new()
	_supplies_pane.position = Vector2(52, 132)
	_supplies_pane.size = Vector2(440, 124)
	_box.add_child(_supplies_pane)

	var card_bg := PanelContainer.new()
	card_bg.position = Vector2(0, 0)
	card_bg.size = Vector2(440, 74)
	card_bg.add_theme_stylebox_override("panel", _make_pill(Color("#efe1be", 0.92), Color("#b99252", 0.72), 1, 5, 8, 6))
	_supplies_pane.add_child(card_bg)

	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 10)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	card_bg.add_child(mid)

	var port_wrap := Control.new()
	port_wrap.custom_minimum_size = Vector2(58, 58)
	mid.add_child(port_wrap)

	var p_fill := ColorRect.new()
	p_fill.position = Vector2(5, 5)
	p_fill.size = Vector2(48, 48)
	p_fill.color = Color("#f3e3bd")
	port_wrap.add_child(p_fill)

	var arturo_rect := TextureRect.new()
	arturo_rect.position = Vector2(5, 5)
	arturo_rect.size = Vector2(48, 48)
	arturo_rect.texture = CharacterLibrary.get_portrait("PAM-MANG-ARTURO", "happy")
	arturo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arturo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arturo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port_wrap.add_child(arturo_rect)

	var p_frame := TextureRect.new()
	p_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_frame.texture = PamanaUITheme.load_tex(D_PORTRAIT_FRAME)
	p_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_wrap.add_child(p_frame)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 3)
	mid.add_child(info_col)

	var stock_hdr := Label.new()
	stock_hdr.text = "Homestead Materials & Restoration Status"
	_apply_lbl(stock_hdr, _font_bold, 9, COL_WALNUT, 0)
	info_col.add_child(stock_hdr)

	_supplies_lbl = Label.new()
	_supplies_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_apply_lbl(_supplies_lbl, _font_regular, 8, COL_SEPIA, 0)
	info_col.add_child(_supplies_lbl)

	_restoration_lbl = Label.new()
	_restoration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_apply_lbl(_restoration_lbl, _font_bold, 8, COL_EMERALD_INK, 0)
	info_col.add_child(_restoration_lbl)

	var act_row := HBoxContainer.new()
	act_row.position = Vector2(0, 84)
	act_row.size = Vector2(440, 28)
	act_row.add_theme_constant_override("separation", 12)
	_supplies_pane.add_child(act_row)

	_craft_btn = Button.new()
	_craft_btn.text = "Forge +4 Iron Nails (₱20)"
	_style_btn(_craft_btn, Color("#245a2d"), Color("#31753d"), COL_GOLD, COL_CREAM, 9, 1)
	_craft_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_btn.custom_minimum_size = Vector2(210, 28)
	PamanaUITheme.wire_button_motion(_craft_btn, "")
	_craft_btn.pressed.connect(_on_forge_nails)
	act_row.add_child(_craft_btn)

	_tin_btn = Button.new()
	_tin_btn.text = "Toolshed Repair Kit (₱50)"
	_style_btn(_tin_btn, Color("#4e2c18"), Color("#693b20"), Color("#d4a446"), COL_CREAM, 9, 1)
	_tin_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tin_btn.custom_minimum_size = Vector2(210, 28)
	PamanaUITheme.wire_button_motion(_tin_btn, "")
	_tin_btn.pressed.connect(_on_buy_toolshed_kit)
	act_row.add_child(_tin_btn)

	# Tab 1: Real Tool Upgrades
	_upgrades_pane = VBoxContainer.new()
	_upgrades_pane.position = Vector2(52, 132)
	_upgrades_pane.size = Vector2(440, 126)
	_upgrades_pane.add_theme_constant_override("separation", 6)
	_upgrades_pane.visible = false
	_box.add_child(_upgrades_pane)

	# Bottom Workshop Quote / Confirmation Footer
	_status_lbl = Label.new()
	_status_lbl.position = Vector2(52, 264)
	_status_lbl.size = Vector2(440, 18)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.clip_text = true
	_apply_lbl(_status_lbl, _font_italic, 8, COL_EMERALD_INK, 0)
	_box.add_child(_status_lbl)


func open_modal(initial_tab: int = 0) -> void:
	_status_lbl.text = "\"Strong timber and honest iron keep the homestead thriving.\""
	_switch_tab(initial_tab)
	visible = true
	TimeManager.add_pause_reason("pandayan_modal")
	PamanaUITheme.animate_modal_open(_scrim, _box)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	TimeManager.remove_pause_reason("pandayan_modal")
	closed.emit()


func _switch_tab(tab_idx: int) -> void:
	for i in range(_tab_btns.size()):
		_style_tab(_tab_btns[i], i == tab_idx)
	_supplies_pane.visible = (tab_idx == 0)
	_upgrades_pane.visible = (tab_idx == 1)
	refresh()


func refresh() -> void:
	_pesos_lbl.text = "₱%d" % InventoryManager.pesos
	_supplies_lbl.text = "Wood: %d  •  Bamboo: %d  •  Iron Nails: %d  •  Roofing Tin: %d" % [
		InventoryManager.get_item_count("wood"),
		InventoryManager.get_item_count("bamboo"),
		InventoryManager.get_item_count("nails"),
		InventoryManager.get_item_count("corrugated_tin"),
	]
	var fence_done := QuestManager.completed_subquests.has("1.2")
	var shed_done := QuestManager.is_toolshed_repaired()
	_restoration_lbl.text = "Fence: %s  •  Toolshed (MQ2.3): %s" % [
		"Repaired [OK]" if fence_done else "Needs Repair",
		"Restored [OK]" if shed_done else "Needs Kit",
	]
	_craft_btn.disabled = (InventoryManager.pesos < 20)
	_tin_btn.disabled = (InventoryManager.pesos < 50)
	_rebuild_upgrade_rows()


func _rebuild_upgrade_rows() -> void:
	for c in _upgrades_pane.get_children():
		c.queue_free()
	var defs := [
		{"key": "hoe", "icon": "tool_hoe", "name": "Iron Hoe", "perk": "+1 Farming XP per till  •  Lv.3 double till", "cost_base": 80},
		{"key": "watering_can", "icon": "tool_watering_can", "name": "Watering Can", "perk": "Waters 2 tilled plots per pour", "cost_base": 90},
		{"key": "sickle", "icon": "tool_harvest", "name": "Harvest Sickle", "perk": "+1 bonus crop yield & +2 Farming XP", "cost_base": 100},
	]
	for d: Dictionary in defs:
		var tkey := str(d["key"])
		var tier := InventoryManager.get_tool_tier(tkey)
		var is_max := (tier >= InventoryManager.MAX_TOOL_TIER)
		var cost := int(d["cost_base"]) * tier

		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", _make_pill(Color("#efe1be", 0.92), Color("#b99252", 0.72), 1, 4, 8, 5))
		_upgrades_pane.add_child(pc)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		pc.add_child(row)

		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(24, 24)
		ic.texture = PamanaUITheme.resolve_item_icon(str(d["icon"]))
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(ic)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		row.add_child(v)

		var t_lbl := Label.new()
		t_lbl.text = "%s  •  Lv.%d" % [str(d["name"]), tier]
		_apply_lbl(t_lbl, _font_bold, 9, COL_WALNUT, 0)
		v.add_child(t_lbl)

		var p_lbl := Label.new()
		p_lbl.text = str(d["perk"])
		_apply_lbl(p_lbl, _font_italic, 7, COL_SEPIA, 0)
		v.add_child(p_lbl)

		var btn := Button.new()
		btn.text = "MAXED" if is_max else ("Upgrade Lv.%d (₱%d)" % [tier + 1, cost])
		if is_max:
			_style_btn(btn, Color("#3a372f"), Color("#3a372f"), Color("#8c7c5c"), Color("#c9c0ad"), 8, 0)
		else:
			_style_btn(btn, Color("#245a2d"), Color("#31753d"), COL_GOLD, COL_CREAM, 8, 1)
		btn.custom_minimum_size = Vector2(118, 24)
		PamanaUITheme.wire_button_motion(btn, "")
		btn.disabled = is_max or (InventoryManager.pesos < cost)
		var nm := str(d["name"])
		btn.pressed.connect(func(): _on_upgrade_tool(tkey, nm, cost))
		row.add_child(btn)


func _on_upgrade_tool(tkey: String, tool_name: String, cost: int) -> void:
	if InventoryManager.pesos < cost:
		PamanaUITheme.play_sfx("error")
		return
	if InventoryManager.upgrade_tool(tkey):
		InventoryManager.add_pesos(-cost)
		PamanaUITheme.play_sfx("forge")
		var msg := "Forged %s to Lv.%d (-₱%d)!" % [tool_name, InventoryManager.get_tool_tier(tkey), cost]
		_status_lbl.text = msg
		supplies_crafted.emit(msg)
		refresh()


func _on_forge_nails() -> void:
	if InventoryManager.pesos < 20:
		PamanaUITheme.play_sfx("error")
		return
	InventoryManager.add_pesos(-20)
	InventoryManager.add_item("nails", 4)
	PamanaUITheme.play_sfx("forge")
	var msg := "Forged +4 Iron Nails at Barangay Pandayan (-₱20)."
	_status_lbl.text = msg
	supplies_crafted.emit(msg)
	refresh()


func _on_buy_toolshed_kit() -> void:
	if InventoryManager.pesos < 50:
		PamanaUITheme.play_sfx("error")
		return
	InventoryManager.add_pesos(-50)
	InventoryManager.add_item("corrugated_tin", 2)
	InventoryManager.add_item("nails", 4)
	PamanaUITheme.play_sfx("forge")
	var msg := "Prepared Toolshed Repair Kit (+2 Roofing, +4 Nails)!"
	_status_lbl.text = msg
	supplies_crafted.emit(msg)
	refresh()
