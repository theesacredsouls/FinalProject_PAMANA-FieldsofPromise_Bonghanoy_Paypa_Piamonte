extends Control
class_name PauseSettingsModal
## PAMANA Heritage & Harvest V3.0 Pause Menu Hub & Return-to-Title Modal
## Uses aspect-locked mipmapped V3.0 frames (res://art/pause_ui/), bundled Heritage Serif
## typography (res://art/fonts/), and routes Settings to SettingsScreen V2.0 and Quit to
## QuitConfirmDialog V2.0 (two-step confirmation).

signal closed
signal resume_requested
signal open_inventory_requested
signal open_journal_requested
signal open_save_load_requested
signal return_to_title_requested

const PAUSE_DIR := "res://art/pause_ui/"
const FONT_DIR := "res://art/fonts/"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_GOLD_BRIGHT := Color("#ffe27a")
const COLOR_GOLD_LINE := Color(0.71, 0.52, 0.18, 0.85)
const COLOR_DIVIDER_FILL := Color("#d7a948")
const COLOR_OUTLINE_DARK := Color("#132016")


class GoldDiamondDivider extends Control:
	## Thin Heritage golden rule with centered diamond ornament.
	func _init(min_w: float = 184.0) -> void:
		custom_minimum_size = Vector2(min_w, 6)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var cy := floorf(size.y * 0.5)
		var cx := floorf(w * 0.5)
		var gap := 6.0
		draw_line(Vector2(2.0, cy), Vector2(cx - gap, cy), COLOR_GOLD_LINE, 1.0)
		draw_line(Vector2(cx + gap, cy), Vector2(w - 2.0, cy), COLOR_GOLD_LINE, 1.0)
		draw_rect(Rect2(2.0, cy - 2.0, 4.0, 2.0), COLOR_GOLD_LINE, false, 1.0)
		draw_rect(Rect2(w - 6.0, cy - 2.0, 4.0, 2.0), COLOR_GOLD_LINE, false, 1.0)
		var r := 2.6
		var diamond := PackedVector2Array([
			Vector2(cx, cy - r),
			Vector2(cx + r, cy),
			Vector2(cx, cy + r),
			Vector2(cx - r, cy),
		])
		draw_colored_polygon(diamond, COLOR_DIVIDER_FILL)
		draw_polyline(PackedVector2Array([
			diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]
		]), COLOR_WALNUT_DARK, 1.0)


var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _scrim: ColorRect
var _pause_box: Control
var _settings_box: Control
var _v2_settings: SettingsScreen
var _v2_quit: QuitConfirmDialog
var _confirm_box: Control
var _confirm_frame_box: Control
var _confirm_lbl: Label
var _confirm_ok_btn: Button
var _confirm_cancel_btn: Button
var _confirm_cb: Callable

var _standalone_settings: bool = false


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	z_index = 150
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_fonts()
	_build_ui()


func _load_font_with_fallback(path: String, fallback_font: FontFile) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback_font != null:
			f.fallbacks = [fallback_font]
		return f
	return ThemeDB.fallback_font


func _load_fonts() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_DIR + "heritage_serif_peso_fallback.ttf") != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_DIR + "heritage_serif_regular.ttf", fb)
	_font_bold = _load_font_with_fallback(FONT_DIR + "heritage_serif_bold.ttf", fb)
	_font_italic = _load_font_with_fallback(FONT_DIR + "heritage_serif_italic.ttf", fb)


func _style_label(lbl: Label, font: Font, font_size: int, color: Color, outline_size: int = 0) -> void:
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	if outline_size > 0:
		lbl.add_theme_color_override("font_outline_color", COLOR_OUTLINE_DARK)
		lbl.add_theme_constant_override("outline_size", outline_size)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.position = Vector2.ZERO
	_scrim.size = Vector2(640, 360)
	_scrim.color = PamanaUITheme.COLOR_SCRIM
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_scrim)

	_build_pause_panel()
	_build_confirm_overlay()

	_v2_settings = SettingsScreen.new()
	_v2_settings.name = "InGameSettingsScreen"
	_v2_settings.z_index = 155
	_v2_settings.closed.connect(_on_settings_back)
	add_child(_v2_settings)
	_settings_box = _v2_settings

	_v2_quit = QuitConfirmDialog.new()
	_v2_quit.name = "InGameQuitConfirmDialog"
	_v2_quit.z_index = 165
	_v2_quit.quit_confirmed.connect(_confirm_quit_game)
	_v2_quit.stay_requested.connect(_on_v2_quit_cancelled)
	add_child(_v2_quit)


func _build_pause_panel() -> void:
	# V3.0 Pause Menu Outer Frame (847x1024, ar=0.827 -> 268x324, ar=0.8272, dead-centered on 640x360)
	_pause_box = Control.new()
	_pause_box.name = "PauseHubBox"
	_pause_box.position = Vector2(186, 18)
	_pause_box.size = Vector2(268, 324)
	_pause_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.add_child(_pause_box)

	var frame := TextureRect.new()
	frame.name = "PauseFrameTex"
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.texture = PamanaUITheme.load_tex(PAUSE_DIR + "pause_outer_frame.png")
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_box.add_child(frame)

	# Dark-Emerald Header Band: "PAUSED"
	var frame_lbl := Label.new()
	frame_lbl.position = Vector2(64, 31)
	frame_lbl.size = Vector2(140, 22)
	frame_lbl.text = "PAUSED"
	frame_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frame_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(frame_lbl, _font_bold, 12, COLOR_GOLD_BRIGHT, 2)
	_pause_box.add_child(frame_lbl)

	# Warm Parchment Button Column (x=43..225, y=70..286)
	var vbox := VBoxContainer.new()
	vbox.position = Vector2(43, 70)
	vbox.size = Vector2(182, 216)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 5)
	_pause_box.add_child(vbox)

	var main_specs := [
		["Resume Farm", "primary", "continue", _on_pause_resume],
		["Satchel [I]", "secondary", "backpack", _on_pause_inv],
		["Journal [J]", "secondary", "journal", _on_pause_journal],
		["Save / Load", "secondary", "save", _on_pause_save],
		["Settings", "secondary", "settings", _show_settings],
	]
	for sp: Array in main_specs:
		vbox.add_child(_make_pause_button(str(sp[0]), str(sp[1]), str(sp[2]), sp[3] as Callable))

	vbox.add_child(GoldDiamondDivider.new(182.0))

	var exit_specs := [
		["Return to Title", "minimal", "back", _on_pause_title],
		["Quit Game", "danger", "close", _on_pause_quit],
	]
	for sp: Array in exit_specs:
		vbox.add_child(_make_pause_button(str(sp[0]), str(sp[1]), str(sp[2]), sp[3] as Callable))


func _make_pause_panel_style(bg: Color, border: Color, shadow_alpha: float = 0.34, pressed_shift: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2 if not pressed_shift else 1
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	sb.content_margin_left = 10
	sb.content_margin_right = 18
	sb.content_margin_top = 4 if pressed_shift else 3
	sb.content_margin_bottom = 2 if pressed_shift else 3
	sb.shadow_color = Color(0.11, 0.05, 0.02, shadow_alpha)
	sb.shadow_size = 1 if pressed_shift else 2
	sb.shadow_offset = Vector2(0, 1)
	return sb


func _make_pause_button(label_txt: String, variant: String, icon_name: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label_txt
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(182, 23)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	var bg_norm := Color("#5b3119")
	var bg_hov := Color("#734022")
	var bg_prs := Color("#432210")
	var bd_norm := Color("#c49543")
	var bd_hov := Color("#fae08a")
	var bd_prs := Color("#9d722c")
	var txt_norm := Color("#fbf3df")
	var txt_hov := Color("#fff8dc")

	if variant == "primary":
		bg_norm = Color("#1b4a2e")
		bg_hov = Color("#24613c")
		bg_prs = Color("#133621")
		bd_norm = Color("#cfa148")
		bd_hov = Color("#ffe58c")
		bd_prs = Color("#a87d2f")
		txt_norm = Color("#fff7dc")
		txt_hov = Color("#fffbe8")
	elif variant == "minimal":
		bg_norm = Color("#244234")
		bg_hov = Color("#305745")
		bg_prs = Color("#192f24")
		bd_norm = Color("#b88f46")
		bd_hov = Color("#f5d77f")
		bd_prs = Color("#8f6c30")
	elif variant == "danger":
		bg_norm = Color("#5c231e")
		bg_hov = Color("#772e27")
		bg_prs = Color("#451814")
		bd_norm = Color("#c08f43")
		bd_hov = Color("#f6d57c")
		bd_prs = Color("#966c2d")

	var sb_norm := _make_pause_panel_style(bg_norm, bd_norm, 0.36, false)
	var sb_hov := _make_pause_panel_style(bg_hov, bd_hov, 0.44, false)
	var sb_prs := _make_pause_panel_style(bg_prs, bd_prs, 0.22, true)
	b.add_theme_stylebox_override("normal", sb_norm)
	b.add_theme_stylebox_override("hover", sb_hov)
	b.add_theme_stylebox_override("pressed", sb_prs)
	b.add_theme_stylebox_override("focus", sb_hov)

	b.add_theme_color_override("font_color", txt_norm)
	b.add_theme_color_override("font_hover_color", txt_hov)
	b.add_theme_color_override("font_pressed_color", Color("#ffe896"))
	b.add_theme_color_override("font_focus_color", txt_hov)
	b.add_theme_color_override("font_outline_color", Color("#1b1008"))
	b.add_theme_constant_override("outline_size", 2)
	if _font_bold != null:
		b.add_theme_font_override("font", _font_bold)
	b.add_theme_font_size_override("font_size", 9)

	if not icon_name.is_empty():
		var ic := PamanaUITheme.get_icon(icon_name)
		if ic:
			b.icon = ic
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.add_theme_constant_override("icon_max_width", 14)
			b.add_theme_constant_override("h_separation", 6)

	PamanaUITheme.wire_button_motion(b)
	PamanaUITheme.attach_focus_corners(b, true)
	b.pressed.connect(cb)
	return b


func _on_pause_resume() -> void:
	close_modal()
	resume_requested.emit()


func _on_pause_inv() -> void:
	close_modal()
	open_inventory_requested.emit()


func _on_pause_journal() -> void:
	close_modal()
	open_journal_requested.emit()


func _on_pause_save() -> void:
	close_modal()
	open_save_load_requested.emit()


func _on_pause_title() -> void:
	_ask_confirm("Return to Title Screen?\nAny unsaved progress since your last save will be lost.", _confirm_return_title)


func _confirm_return_title() -> void:
	close_modal()
	return_to_title_requested.emit()


func _on_pause_quit() -> void:
	if _v2_quit:
		_v2_quit.open_dialog(true)


func _on_v2_quit_cancelled() -> void:
	if _v2_quit:
		_v2_quit.close_dialog()


func _confirm_quit_game() -> void:
	get_tree().quit()


func _build_confirm_overlay() -> void:
	# Full-screen overlay scrim over Pause Hub when Return-to-Title confirmation is active
	_confirm_box = Control.new()
	_confirm_box.name = "ReturnTitleConfirmOverlay"
	_confirm_box.position = Vector2.ZERO
	_confirm_box.size = Vector2(640, 360)
	_confirm_box.z_index = 160
	_confirm_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_box.visible = false
	_scrim.add_child(_confirm_box)

	var sub_scrim := ColorRect.new()
	sub_scrim.position = Vector2.ZERO
	sub_scrim.size = Vector2(640, 360)
	sub_scrim.color = Color(0.04, 0.07, 0.05, 0.52)
	sub_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_box.add_child(sub_scrim)

	# V3.0 Return to Title Frame (1024x329, ar=3.112 -> 408x131, ar=3.115, dead-centered on 640x360)
	_confirm_frame_box = Control.new()
	_confirm_frame_box.name = "ReturnTitleFrameBox"
	_confirm_frame_box.position = Vector2(116, 114)
	_confirm_frame_box.size = Vector2(408, 131)
	_confirm_frame_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_box.add_child(_confirm_frame_box)

	var cframe := TextureRect.new()
	cframe.name = "ReturnTitleFrameTex"
	cframe.set_anchors_preset(Control.PRESET_FULL_RECT)
	cframe.texture = PamanaUITheme.load_tex(PAUSE_DIR + "return_title_frame.png")
	cframe.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	cframe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cframe.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cframe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_frame_box.add_child(cframe)

	# Top Dark-Emerald Header Band: "RETURN TO TITLE"
	var hdr := Label.new()
	hdr.position = Vector2(108, 9)
	hdr.size = Vector2(192, 22)
	hdr.text = "RETURN TO TITLE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(hdr, _font_bold, 10, COLOR_GOLD_BRIGHT, 2)
	_confirm_frame_box.add_child(hdr)

	# Warm Parchment Body Message
	_confirm_lbl = Label.new()
	_confirm_lbl.position = Vector2(26, 39)
	_confirm_lbl.size = Vector2(356, 32)
	_confirm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_confirm_lbl, _font_regular, 9, COLOR_WALNUT_DARK)
	_confirm_frame_box.add_child(_confirm_lbl)

	var div := GoldDiamondDivider.new(240.0)
	div.position = Vector2(84, 73)
	div.size = Vector2(240, 6)
	_confirm_frame_box.add_child(div)

	var row := HBoxContainer.new()
	row.position = Vector2(84, 84)
	row.size = Vector2(240, 24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	_confirm_frame_box.add_child(row)

	_confirm_ok_btn = Button.new()
	_confirm_ok_btn.text = "Confirm"
	_confirm_ok_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	PamanaUITheme.style_button(_confirm_ok_btn, "primary", Vector2(106, 24))
	if _font_bold != null:
		_confirm_ok_btn.add_theme_font_override("font", _font_bold)
	_confirm_ok_btn.add_theme_font_size_override("font_size", 9)
	PamanaUITheme.wire_button_motion(_confirm_ok_btn)
	_confirm_ok_btn.pressed.connect(func():
		_confirm_box.visible = false
		if _confirm_cb.is_valid():
			_confirm_cb.call()
	)
	row.add_child(_confirm_ok_btn)

	_confirm_cancel_btn = Button.new()
	_confirm_cancel_btn.text = "Cancel"
	_confirm_cancel_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	PamanaUITheme.style_button(_confirm_cancel_btn, "secondary", Vector2(106, 24))
	if _font_bold != null:
		_confirm_cancel_btn.add_theme_font_override("font", _font_bold)
	_confirm_cancel_btn.add_theme_font_size_override("font_size", 9)
	PamanaUITheme.wire_button_motion(_confirm_cancel_btn)
	_confirm_cancel_btn.pressed.connect(func(): _confirm_box.visible = false)
	row.add_child(_confirm_cancel_btn)


func open_pause() -> void:
	_standalone_settings = false
	_confirm_box.visible = false
	if _v2_settings:
		_v2_settings.visible = false
	if _v2_quit:
		_v2_quit.close_dialog()
	_scrim.visible = true
	_pause_box.visible = true
	visible = true
	var tm := _get_time_manager()
	if tm:
		tm.call("add_pause_reason", "pause_menu")
	PamanaUITheme.animate_modal_open(_scrim, _pause_box)


func open_settings_only() -> void:
	_standalone_settings = true
	_confirm_box.visible = false
	if _v2_quit:
		_v2_quit.close_dialog()
	_scrim.visible = false
	_pause_box.visible = false
	visible = true
	if _v2_settings:
		_v2_settings.open_ingame_settings()


func close_modal() -> void:
	if not visible:
		return
	_confirm_box.visible = false
	if _v2_settings:
		_v2_settings.visible = false
	if _v2_quit:
		_v2_quit.close_dialog()
	visible = false
	if not _standalone_settings:
		var tm := _get_time_manager()
		if tm:
			tm.call("remove_pause_reason", "pause_menu")
	closed.emit()


func _get_time_manager() -> Node:
	return get_tree().root.get_node_or_null("TimeManager") if get_tree() else null


func _show_settings() -> void:
	_scrim.visible = false
	_pause_box.visible = false
	_confirm_box.visible = false
	if _v2_settings:
		_v2_settings.open_ingame_settings()


func _on_settings_back() -> void:
	if _standalone_settings:
		close_modal()
		return
	if _v2_settings:
		_v2_settings.visible = false
	_scrim.visible = true
	_pause_box.visible = true


func _ask_confirm(msg: String, cb: Callable) -> void:
	_confirm_lbl.text = msg
	_confirm_cb = cb
	_confirm_box.visible = true
	PamanaUITheme.animate_modal_open(_confirm_box, _confirm_frame_box)
