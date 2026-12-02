extends Control
class_name NotificationToastManager
## PAMANA Notification Queue & Contextual Tutorial Card — Category 08 V3.0 Heritage UI
## Renders all 5 aspect-locked 280x38 toast variants (info, success, journal, warning, alert)
## and the centered 304x182 tutorial card using mipmapped V3.0 artwork & bundled Heritage Serif fonts.

const N_DIR := "res://art/notifications_ui/"
const N_TOAST_INFO := N_DIR + "PAMANA_C14_toast_info.png"
const N_TOAST_SUCCESS := N_DIR + "PAMANA_C14_toast_success.png"
const N_TOAST_JOURNAL := N_DIR + "PAMANA_C14_toast_journal.png"
const N_TOAST_WARNING := N_DIR + "PAMANA_C14_toast_warning.png"
const N_TOAST_ALERT := N_DIR + "PAMANA_C14_toast_alert.png"
const N_TUTORIAL := N_DIR + "PAMANA_C14_tutorial_outer_frame.png"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Compact aspect-locked proportions on 640x360 base canvas (keeps gameplay & player clear even with 2 stacked):
# Toast banners : 840x114 (ar=7.3684) -> 214x29 (ar=7.3793, 0.15% err — 42% smaller footprint)
# Tutorial card : 912x546 (ar=1.6703) -> 304x182
const TOAST_SIZE := Vector2(214, 29)
const TUTORIAL_SIZE := Vector2(304, 182)
const MAX_VISIBLE := 2

const COL_IVORY := Color("#fbf3df")
const COL_GOLD := Color("#ffe68a")
const COL_WALNUT := Color("#2b180c")
const COL_OUTLINE := Color("#0e1b11")

var _font_regular: Font
var _font_bold: Font

var _toast_stack: VBoxContainer
var _active_toasts: Array[Dictionary] = []
var _last_msg: String = ""
var _last_time_ms: int = 0

var _tut_box: Control
var _tut_card: Control
var _tut_frame: TextureRect
var _tut_title: Label
var _tut_body: Label
var _tut_ok_btn: Button
var _tut_id: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 40
	_load_fonts()
	_build_ui()


func _load_fonts() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_PESO_FALLBACK_PATH) != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_REGULAR_PATH, fb)
	_font_bold = _load_font_with_fallback(FONT_BOLD_PATH, fb)


func _load_font_with_fallback(path: String, fallback: Font) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback != null:
			f.fallbacks = [fallback]
		return f
	return ThemeDB.fallback_font


func _make_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _build_ui() -> void:
	# 1. Compact Toast Stack: tucked neatly under top-left Clock (X=8..222, Y=56..117)
	# Leaves the entire center gameplay viewport & player 100% unobstructed even when 2 toasts appear simultaneously
	_toast_stack = VBoxContainer.new()
	_toast_stack.name = "ToastStack"
	_toast_stack.position = Vector2(8, 56)
	_toast_stack.size = Vector2(TOAST_SIZE.x, 64)
	_toast_stack.add_theme_constant_override("separation", 3)
	_toast_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast_stack)

	# 2. Contextual Tutorial Modal (304x182 centered in 640x360 at (168, 89), above toasts & HUD)
	var scrim := ColorRect.new()
	scrim.name = "TutorialScrim"
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.04, 0.08, 0.06, 0.48)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.z_index = 10
	scrim.visible = false
	add_child(scrim)
	_tut_box = scrim

	_tut_card = Control.new()
	_tut_card.name = "TutorialCardBox"
	_tut_card.size = TUTORIAL_SIZE
	_tut_card.position = ((Vector2(640, 360) - TUTORIAL_SIZE) * 0.5).floor() # (168, 89)
	_tut_card.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.add_child(_tut_card)

	_tut_frame = TextureRect.new()
	_tut_frame.name = "TutorialOuterFrame"
	_tut_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tut_frame.texture = PamanaUITheme.load_tex(N_TUTORIAL)
	_tut_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_tut_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tut_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_tut_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_card.add_child(_tut_frame)

	# Forest-green header title (aligned within green top bar between stitched leather straps)
	_tut_title = Label.new()
	_tut_title.name = "TutorialTitle"
	_tut_title.position = Vector2(44, 6)
	_tut_title.size = Vector2(216, 20)
	_tut_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tut_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tut_title.clip_text = true
	if _font_bold != null:
		_tut_title.add_theme_font_override("font", _font_bold)
	_tut_title.add_theme_font_size_override("font_size", 10)
	_tut_title.add_theme_color_override("font_color", COL_GOLD)
	_tut_title.add_theme_color_override("font_outline_color", COL_OUTLINE)
	_tut_title.add_theme_constant_override("outline_size", 2)
	_tut_card.add_child(_tut_title)

	# Warm parchment instruction area (strictly inside X=26..278, Y=36..142)
	_tut_body = Label.new()
	_tut_body.name = "TutorialBody"
	_tut_body.position = Vector2(26, 38)
	_tut_body.size = Vector2(252, 102)
	_tut_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tut_body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tut_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tut_body.clip_text = true
	if _font_regular != null:
		_tut_body.add_theme_font_override("font", _font_regular)
	_tut_body.add_theme_font_size_override("font_size", 9)
	_tut_body.add_theme_color_override("font_color", COL_WALNUT)
	_tut_body.add_theme_constant_override("line_spacing", 2)
	_tut_card.add_child(_tut_body)

	# Separate Got It CTA button centered at X=104..200, Y=145..169 (96x24)
	_tut_ok_btn = Button.new()
	_tut_ok_btn.name = "TutorialGotItButton"
	_tut_ok_btn.add_theme_stylebox_override("normal", _make_btn_style(Color("#245a2d"), COL_GOLD))
	_tut_ok_btn.add_theme_stylebox_override("hover", _make_btn_style(Color("#31753d"), COL_GOLD))
	_tut_ok_btn.add_theme_stylebox_override("pressed", _make_btn_style(Color("#1a4521"), COL_GOLD))
	_tut_ok_btn.add_theme_stylebox_override("disabled", _make_btn_style(Color("#1d3b22"), Color("#8d7b4a")))
	_tut_ok_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if _font_bold != null:
		_tut_ok_btn.add_theme_font_override("font", _font_bold)
	_tut_ok_btn.add_theme_font_size_override("font_size", 9)
	_tut_ok_btn.add_theme_color_override("font_color", COL_IVORY)
	_tut_ok_btn.add_theme_color_override("font_hover_color", COL_GOLD)
	_tut_ok_btn.add_theme_color_override("font_pressed_color", COL_IVORY)
	_tut_ok_btn.add_theme_color_override("font_outline_color", COL_OUTLINE)
	_tut_ok_btn.add_theme_constant_override("outline_size", 1)
	_tut_ok_btn.text = "Got It"
	_tut_ok_btn.custom_minimum_size = Vector2(96, 24)
	_tut_ok_btn.position = Vector2(104, 145)
	_tut_ok_btn.size = Vector2(96, 24)
	PamanaUITheme.wire_button_motion(_tut_ok_btn, "confirm")
	_tut_ok_btn.pressed.connect(dismiss_tutorial)
	_tut_card.add_child(_tut_ok_btn)
	_tut_ok_btn.size = Vector2(96, 24)


func push_toast(msg: String, kind: String = "info", duration_sec: float = 3.2) -> void:
	var clean_msg := msg.strip_edges()
	if clean_msg.is_empty():
		return
	var now_ms := Time.get_ticks_msec()
	if clean_msg == _last_msg and (now_ms - _last_time_ms) < 900:
		return # Deduplicate rapid identical alerts
	_last_msg = clean_msg
	_last_time_ms = now_ms

	while _active_toasts.size() >= MAX_VISIBLE:
		var oldest: Dictionary = _active_toasts.pop_front()
		var old_node := oldest.get("node") as Control
		if old_node and is_instance_valid(old_node):
			old_node.queue_free()

	var banner := Control.new()
	banner.name = "ToastBanner_" + kind
	banner.custom_minimum_size = TOAST_SIZE
	banner.size = TOAST_SIZE
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_stack.add_child(banner)

	var anim_inner := Control.new()
	anim_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	anim_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(anim_inner)

	var bg := TextureRect.new()
	bg.name = "ToastBackground"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = _banner_for_kind(kind)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anim_inner.add_child(bg)

	# Text strictly inside scaled dark forest-green reading cavity: X=61..180 (width=119), vertically centered
	var lbl := Label.new()
	lbl.name = "ToastMessage"
	lbl.position = Vector2(61, 3)
	lbl.size = Vector2(119, 23)
	lbl.text = clean_msg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.clip_text = true
	if _font_regular != null:
		lbl.add_theme_font_override("font", _font_regular)
	var fsz := 6 if clean_msg.length() > 54 else 7
	lbl.add_theme_font_size_override("font_size", fsz)
	lbl.add_theme_color_override("font_color", COL_IVORY)
	lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.add_theme_constant_override("line_spacing", -1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anim_inner.add_child(lbl)

	if not PamanaUITheme._is_reduced_motion():
		banner.modulate.a = 0.0
		anim_inner.position.y = -5.0
		var tw := banner.create_tween().set_parallel(true)
		tw.tween_property(banner, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(anim_inner, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_active_toasts.append({"node": banner, "ttl": duration_sec, "exiting": false})


func show_tutorial(tutorial_id: String, title_text: String, body_text: String) -> bool:
	var sm := _get_settings()
	if sm:
		if not sm.show_tutorials or sm.has_seen_tutorial(tutorial_id):
			return false
	_tut_id = tutorial_id
	_tut_title.text = title_text
	_tut_body.text = body_text
	if _toast_stack:
		_toast_stack.visible = false
	PamanaUITheme.animate_modal_open(_tut_box, _tut_card)
	return true


func dismiss_tutorial() -> void:
	if not _tut_box.visible:
		return
	var dismissed_id := _tut_id
	_tut_id = ""
	var sm := _get_settings()
	if sm and not dismissed_id.is_empty():
		sm.mark_tutorial_seen(dismissed_id)
	_tut_box.visible = false
	if _toast_stack:
		_toast_stack.visible = true


func _process(delta: float) -> void:
	for i in range(_active_toasts.size() - 1, -1, -1):
		var rec: Dictionary = _active_toasts[i]
		if bool(rec.get("exiting", false)):
			continue
		rec["ttl"] = float(rec["ttl"]) - delta
		if float(rec["ttl"]) <= 0.0:
			rec["exiting"] = true
			var n := rec.get("node") as Control
			_active_toasts.remove_at(i)
			if n and is_instance_valid(n):
				if PamanaUITheme._is_reduced_motion():
					n.queue_free()
				else:
					var tw := n.create_tween()
					tw.tween_property(n, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
					tw.tween_callback(n.queue_free)


func _banner_for_kind(kind: String) -> Texture2D:
	match kind:
		"pesos", "success", "save", "crop":
			return PamanaUITheme.load_tex(N_TOAST_SUCCESS)
		"evidence", "quest", "journal":
			return PamanaUITheme.load_tex(N_TOAST_JOURNAL)
		"warning":
			return PamanaUITheme.load_tex(N_TOAST_WARNING)
		"alert", "error":
			return PamanaUITheme.load_tex(N_TOAST_ALERT)
		_:
			return PamanaUITheme.load_tex(N_TOAST_INFO)


func _icon_for_kind(kind: String) -> Texture2D:
	match kind:
		"quest": return PamanaUITheme.get_icon("quest")
		"evidence": return PamanaUITheme.get_icon("evidence")
		"pesos": return PamanaUITheme.get_icon("currency")
		"save": return PamanaUITheme.get_icon("save")
		"crop": return PamanaUITheme.get_icon("sprout")
		_: return PamanaUITheme.get_icon("journal")


func _get_settings() -> Node:
	return get_tree().root.get_node_or_null("SettingsManager")
