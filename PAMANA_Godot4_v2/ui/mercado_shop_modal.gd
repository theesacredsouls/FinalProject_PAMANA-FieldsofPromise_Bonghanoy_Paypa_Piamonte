extends Control
class_name MercadoShopModal
## PAMANA Barangay Mercado Trading Modal — Category 6 V3.0 Heritage UI
## Uses aspect-locked V3.0 Mercado awning & signboard frame, gleaming golden Quantity [-]/[+] steppers,
## Nestor/Nelson live portraits, bundled Heritage Serif typography, dynamic totals, and coin SFX.

signal closed
signal transaction_completed(msg: String)

const T_MERCADO := "res://art/trading_ui/mercado_outer_frame.png"
const T_PLUS := "res://art/trading_ui/symbol_plus.png"
const T_MINUS := "res://art/trading_ui/symbol_minus.png"
const HUD_PESO_COIN := "res://art/hud_ui/hud_peso_coin.png"
const D_PORTRAIT_FRAME := "res://art/dialogue_ui/dialogue_portrait_frame.png"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Exact natural aspect ratio of mercado_outer_frame.png: 1619x971 (ar=1.6674) -> 550x330 (ar=1.6667, err 0.04%)
const MODAL_SIZE := Vector2(550, 330)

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
var _buy_tab_btn: Button
var _sell_tab_btn: Button
var _keeper_portrait: TextureRect
var _keeper_quip_lbl: Label
var _list_box: VBoxContainer
var _pesos_lbl: Label
var _status_lbl: Label
var _active_tab: String = "buy"
var _steppers: Dictionary = {} # item_id -> int qty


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
	_scrim.name = "MercadoScrim"
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = PamanaUITheme.COLOR_SCRIM
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.visible = false
	add_child(_scrim)

	_box = Control.new()
	_box.name = "MercadoModalBox"
	_box.size = MODAL_SIZE
	_box.position = ((Vector2(640, 360) - MODAL_SIZE) * 0.5).floor() # (45, 15)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.add_child(_box)

	_outer_frame = TextureRect.new()
	_outer_frame.name = "MercadoOuterFrame"
	_outer_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_outer_frame.texture = PamanaUITheme.load_tex(T_MERCADO)
	_outer_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_outer_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outer_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_outer_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_outer_frame)

	# Hanging Dark-Emerald Signboard Title (centered cleanly inside Y=77..107, X=190..360)
	_title_lbl = Label.new()
	_title_lbl.name = "MercadoSignTitle"
	_title_lbl.position = Vector2(188, 77)
	_title_lbl.size = Vector2(174, 30)
	_title_lbl.text = "BARANGAY MERCADO"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl(_title_lbl, _font_bold, 10, COL_GOLD, 2)
	_box.add_child(_title_lbl)

	# Row 1: Category Tabs + Live Purse + Close (cleanly below signboard on warm parchment)
	var top := HBoxContainer.new()
	top.position = Vector2(48, 114)
	top.size = Vector2(454, 22)
	top.add_theme_constant_override("separation", 6)
	_box.add_child(top)

	_buy_tab_btn = Button.new()
	_buy_tab_btn.text = "Nestor (Buy)"
	_style_tab(_buy_tab_btn, true)
	_buy_tab_btn.custom_minimum_size = Vector2(96, 22)
	_buy_tab_btn.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		_switch_tab("buy")
	)
	top.add_child(_buy_tab_btn)

	_sell_tab_btn = Button.new()
	_sell_tab_btn.text = "Nelson (Sell)"
	_style_tab(_sell_tab_btn, false)
	_sell_tab_btn.custom_minimum_size = Vector2(96, 22)
	_sell_tab_btn.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		_switch_tab("sell")
	)
	top.add_child(_sell_tab_btn)

	var top_spc := Control.new()
	top_spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_spc)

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

	# Row 2: Shopkeeper Greeting Strip
	var keeper_row := HBoxContainer.new()
	keeper_row.position = Vector2(48, 140)
	keeper_row.size = Vector2(454, 30)
	keeper_row.add_theme_constant_override("separation", 8)
	_box.add_child(keeper_row)

	var p_wrap := Control.new()
	p_wrap.custom_minimum_size = Vector2(30, 30)
	keeper_row.add_child(p_wrap)

	var p_fill := ColorRect.new()
	p_fill.position = Vector2(3, 3)
	p_fill.size = Vector2(24, 24)
	p_fill.color = Color("#f3e3bd")
	p_wrap.add_child(p_fill)

	_keeper_portrait = TextureRect.new()
	_keeper_portrait.position = Vector2(3, 3)
	_keeper_portrait.size = Vector2(24, 24)
	_keeper_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_keeper_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_keeper_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_wrap.add_child(_keeper_portrait)

	var p_frame := TextureRect.new()
	p_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_frame.texture = PamanaUITheme.load_tex(D_PORTRAIT_FRAME)
	p_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_wrap.add_child(p_frame)

	_keeper_quip_lbl = Label.new()
	_keeper_quip_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keeper_quip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_keeper_quip_lbl.clip_text = true
	_apply_lbl(_keeper_quip_lbl, _font_italic, 8, COL_EMERALD_INK, 0)
	keeper_row.add_child(_keeper_quip_lbl)

	var rule := ColorRect.new()
	rule.position = Vector2(48, 173)
	rule.size = Vector2(454, 1)
	rule.color = Color("#b88c3e", 0.55)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(rule)

	# Row 3: Scrollable Trading Ledger
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(48, 178)
	scroll.size = Vector2(454, 102)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 4)
	scroll.add_child(_list_box)

	# Row 4: Transaction Confirmation Footer (kept clear of bottom palay corner flourishes)
	_status_lbl = Label.new()
	_status_lbl.position = Vector2(76, 283)
	_status_lbl.size = Vector2(398, 16)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.clip_text = true
	_apply_lbl(_status_lbl, _font_bold, 8, COL_EMERALD_INK, 0)
	_box.add_child(_status_lbl)


func open_modal(initial_tab: String = "buy") -> void:
	_status_lbl.text = ""
	_steppers.clear()
	_switch_tab(initial_tab)
	visible = true
	TimeManager.add_pause_reason("mercado_modal")
	PamanaUITheme.animate_modal_open(_scrim, _box)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	TimeManager.remove_pause_reason("mercado_modal")
	closed.emit()


func _switch_tab(tab_name: String) -> void:
	_active_tab = "sell" if tab_name == "sell" else "buy"
	_style_tab(_buy_tab_btn, _active_tab == "buy")
	_style_tab(_sell_tab_btn, _active_tab == "sell")
	refresh()


func set_item_stepper(item_id: String, qty: int) -> int:
	var c := clampi(qty, 1, 99)
	_steppers[item_id] = c
	return c


func refresh() -> void:
	for c in _list_box.get_children():
		c.queue_free()
	_pesos_lbl.text = "₱%d" % InventoryManager.pesos
	if _active_tab == "buy":
		_keeper_portrait.texture = CharacterLibrary.get_portrait("PAM-NESTOR-MERCADO", "happy")
		_keeper_quip_lbl.text = "Nestor: \"Pick your heirloom seed packs and set your quantity cleanly!\""
	else:
		_keeper_portrait.texture = CharacterLibrary.get_portrait("PAM-NELSON-MERCADO", "happy")
		_keeper_quip_lbl.text = "Nelson: \"Fresh harvest always fetches full barangay market value!\""

	var postgame_open := GameStateManager.is_good_ending_finalized() and InventoryManager.farming_level >= 10
	var catalog := CropData.create_full_catalog() if postgame_open else CropData.create_story_catalog()
	var keys: Array[String] = ["pechay", "tomato", "eggplant", "corn", "rice"]
	if postgame_open:
		keys.append_array(["sitaw", "kalabasa"])

	if _active_tab == "buy":
		for cid: String in keys:
			var cd: CropData = catalog[cid]
			var item_id := "seed_" + cid
			var owned := InventoryManager.get_item_count(item_id)
			var qty := clampi(int(_steppers.get(item_id, 1)), 1, 25)
			_steppers[item_id] = qty
			var total := cd.seed_price * qty
			var row := _make_trade_row(
				PamanaUITheme.resolve_item_icon(item_id),
				"%s (%s)" % [cd.display_name, cd.local_name],
				"₱%d  •  %d nights  •  Owned: %d" % [cd.seed_price, cd.watered_nights_to_mature, owned]
			)
			_add_stepper_controls(row, item_id, qty, 1, 25)

			var b_buy := Button.new()
			b_buy.text = "Buy %d (₱%d)" % [qty, total]
			_style_btn(b_buy, Color("#245a2d"), Color("#31753d"), COL_GOLD, COL_CREAM, 8, 1)
			b_buy.custom_minimum_size = Vector2(92, 22)
			PamanaUITheme.wire_button_motion(b_buy, "")
			b_buy.disabled = (InventoryManager.pesos < total)
			b_buy.pressed.connect(func(): _buy_seed(item_id, cd.local_name, qty, cd.seed_price))
			row.add_child(b_buy)
	else:
		var any_produce := false
		for cid: String in keys:
			var cd: CropData = catalog[cid]
			var prod_id := "produce_" + cid
			var owned := InventoryManager.get_item_count(prod_id)
			if owned <= 0:
				continue
			any_produce = true
			var qty := clampi(int(_steppers.get(prod_id, owned)), 1, owned)
			_steppers[prod_id] = qty
			var gain := cd.sell_price * qty
			var row := _make_trade_row(
				PamanaUITheme.resolve_item_icon(prod_id),
				"%s Harvest" % cd.local_name,
				"₱%d ea  •  Owned: %d" % [cd.sell_price, owned]
			)
			_add_stepper_controls(row, prod_id, qty, 1, owned)

			var s_btn := Button.new()
			s_btn.text = "Sell %d (+₱%d)" % [qty, gain]
			_style_btn(s_btn, Color("#245a2d"), Color("#31753d"), COL_GOLD, COL_CREAM, 8, 1)
			s_btn.custom_minimum_size = Vector2(96, 22)
			PamanaUITheme.wire_button_motion(s_btn, "")
			s_btn.pressed.connect(func(): _sell_produce(prod_id, cd.local_name, qty, cd.sell_price))
			row.add_child(s_btn)

		var extra_sell := [
			["produce_banana", "Saging (Banana)"],
			["produce_papaya", "Papaya"],
			["produce_mango", "Mangga (Mango)"],
			["produce_egg", "Fresh Chicken Egg"],
			["produce_duck_egg", "Duck Egg"],
			["produce_goat_milk", "Fresh Goat Milk"],
		]
		for ex: Array in extra_sell:
			var ex_id := str(ex[0])
			var ex_name := str(ex[1])
			var ex_owned := InventoryManager.get_item_count(ex_id)
			if ex_owned <= 0:
				continue
			any_produce = true
			var ex_price := int(CropData.POSTGAME_SELL_PRICES.get(ex_id, 50))
			var ex_qty := clampi(int(_steppers.get(ex_id, ex_owned)), 1, ex_owned)
			_steppers[ex_id] = ex_qty
			var ex_gain := ex_price * ex_qty
			var ex_row := _make_trade_row(
				PamanaUITheme.resolve_item_icon(ex_id),
				ex_name,
				"₱%d ea  •  Owned: %d" % [ex_price, ex_owned]
			)
			_add_stepper_controls(ex_row, ex_id, ex_qty, 1, ex_owned)
			var ex_btn := Button.new()
			ex_btn.text = "Sell %d (+₱%d)" % [ex_qty, ex_gain]
			_style_btn(ex_btn, Color("#245a2d"), Color("#31753d"), COL_GOLD, COL_CREAM, 8, 1)
			ex_btn.custom_minimum_size = Vector2(96, 22)
			PamanaUITheme.wire_button_motion(ex_btn, "")
			ex_btn.pressed.connect(func(): _sell_produce(ex_id, ex_name, ex_qty, ex_price))
			ex_row.add_child(ex_btn)

		if not any_produce:
			var empty_l := Label.new()
			empty_l.text = "No harvested produce in your satchel yet.\nHarvest mature Pechay, Kamatis, Talong, Mais, or Palay on the farm and bring it to Nelson!"
			empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_apply_lbl(empty_l, _font_italic, 9, COL_SEPIA, 0)
			_list_box.add_child(empty_l)


func _make_stepper_btn(tex_path: String, is_disabled: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(18, 18)
	btn.add_theme_stylebox_override("normal", _make_pill(Color("#193820"), Color("#c89a40"), 1, 3, 2, 2))
	btn.add_theme_stylebox_override("hover", _make_pill(Color("#265230"), COL_GOLD, 1, 3, 2, 2))
	btn.add_theme_stylebox_override("pressed", _make_pill(Color("#102616"), COL_GOLD, 1, 3, 2, 2))
	btn.add_theme_stylebox_override("disabled", _make_pill(Color("#3a372f", 0.55), Color("#8c7c5c", 0.55), 1, 3, 2, 2))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.disabled = is_disabled

	var ic := TextureRect.new()
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 2
	ic.offset_top = 2
	ic.offset_right = -2
	ic.offset_bottom = -2
	ic.texture = PamanaUITheme.load_tex(tex_path)
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = Color(1, 1, 1, 0.45) if is_disabled else Color.WHITE
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(ic)
	return btn


func _add_stepper_controls(row: HBoxContainer, item_id: String, qty: int, min_q: int, max_q: int) -> void:
	var minus_b := _make_stepper_btn(T_MINUS, qty <= min_q)
	minus_b.name = "StepperMinus"
	minus_b.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		_steppers[item_id] = maxi(min_q, qty - 1)
		refresh()
	)
	row.add_child(minus_b)

	var q_lbl := Label.new()
	q_lbl.custom_minimum_size = Vector2(20, 18)
	q_lbl.text = str(qty)
	q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl(q_lbl, _font_bold, 8, COL_WALNUT, 0)
	row.add_child(q_lbl)

	var plus_b := _make_stepper_btn(T_PLUS, qty >= max_q)
	plus_b.name = "StepperPlus"
	plus_b.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		_steppers[item_id] = mini(max_q, qty + 1)
		refresh()
	)
	row.add_child(plus_b)


func _make_trade_row(icon_tex: Texture2D, title_text: String, sub_text: String) -> HBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _make_pill(Color("#efe1be", 0.92), Color("#b99252", 0.72), 1, 4, 6, 4))
	_list_box.add_child(pc)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(h)

	var ic := TextureRect.new()
	ic.custom_minimum_size = Vector2(22, 22)
	ic.texture = icon_tex
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(ic)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)

	var t := Label.new()
	t.text = title_text
	_apply_lbl(t, _font_bold, 8, COL_WALNUT, 0)
	v.add_child(t)

	var s := Label.new()
	s.text = sub_text
	_apply_lbl(s, _font_regular, 7, COL_SEPIA, 0)
	v.add_child(s)

	return h


func _buy_seed(item_id: String, local_name: String, qty: int, unit_price: int) -> void:
	var total := qty * unit_price
	if InventoryManager.pesos < total:
		PamanaUITheme.play_sfx("error")
		_status_lbl.text = "Not enough Pesos!"
		return
	InventoryManager.add_pesos(-total)
	InventoryManager.add_item(item_id, qty)
	PamanaUITheme.play_sfx("coin")
	var msg := "Bought %dx %s Seed for ₱%d." % [qty, local_name, total]
	_status_lbl.text = msg
	transaction_completed.emit(msg)
	refresh()


func _sell_produce(prod_id: String, local_name: String, qty: int, unit_price: int) -> void:
	if not InventoryManager.consume_item(prod_id, qty):
		PamanaUITheme.play_sfx("error")
		return
	var earned := qty * unit_price
	InventoryManager.add_pesos(earned)
	PamanaUITheme.play_sfx("coin")
	var msg := "Sold %dx %s Harvest for +₱%d!" % [qty, local_name, earned]
	_status_lbl.text = msg
	transaction_completed.emit(msg)
	refresh()
