extends Control
class_name CreditsScreen
## PAMANA — Heritage & Harvest V2.0 Credits Screen
## Built exclusively with res://art/credits_ui/*.png artwork, Heritage Serif typography,
## smooth auto-scrolling running credits, interactive custom scrollbar, and wheel/key navigation.

signal closed

const CR_DIR := "res://art/credits_ui/"
const FONT_DIR := "res://art/fonts/"
const FALLBACK_BG := "res://art/menu_bg/foundation/clean_landscape_foundation.png"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_BODY := Color("#4b2f1a")
const COLOR_FOREST_GREEN := Color("#234d26")
const COLOR_GOLD_HIGHLIGHT := Color("#8a5d1c")
const COLOR_GOLD_RULE := Color(0.71, 0.52, 0.18, 0.45)

const BACKDROP_BLUR_DIM_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 5.0) = 1.4;
uniform vec4 dim_color : source_color = vec4(0.05, 0.09, 0.07, 0.16);
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec4 sum = texture(screen_tex, SCREEN_UV) * 0.227027;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0)) * 0.121622;
	sum += texture(screen_tex, SCREEN_UV - vec2(px.x, 0.0)) * 0.121622;
	sum += texture(screen_tex, SCREEN_UV + vec2(0.0, px.y)) * 0.121622;
	sum += texture(screen_tex, SCREEN_UV - vec2(0.0, px.y)) * 0.121622;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, px.y)) * 0.071771;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x, px.y)) * 0.071771;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, -px.y)) * 0.071771;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x, -px.y)) * 0.071771;
	COLOR = vec4(mix(sum.rgb, dim_color.rgb, dim_color.a), 1.0);
}
"""


class HeritageBulletIcon extends Control:
	## Ornate 4-point gold rosette bullet matching the Heritage & Harvest credits motif.
	func _init() -> void:
		custom_minimum_size = Vector2(12, 12)
		size = Vector2(12, 12)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(6.0, 6.0)
		var petal_pts: Array[Vector2] = [
			Vector2(c.x, 1.2),
			Vector2(10.8, c.y),
			Vector2(c.x, 10.8),
			Vector2(1.2, c.y),
		]
		# Diagonal smaller accents
		for angle_deg: float in [45.0, 135.0, 225.0, 315.0]:
			var dir := Vector2.RIGHT.rotated(deg_to_rad(angle_deg))
			draw_line(c, c + dir * 3.1, Color("#6b4111"), 1.6)
			draw_line(c, c + dir * 2.6, Color("#eab844"), 1.0)
		# Main 4-point star petals
		for pt: Vector2 in petal_pts:
			var perp := (pt - c).normalized().rotated(PI * 0.5) * 1.9
			var poly := PackedVector2Array([c + perp, pt, c - perp, c - (pt - c).normalized() * 0.8])
			draw_colored_polygon(poly, Color("#e4ae34"))
			draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2]]), Color("#5c350d"), 0.8)
		# Center gold-emerald jewel
		draw_circle(c, 1.8, Color("#5c350d"))
		draw_circle(c, 1.2, Color("#ffdf73"))


class HeritageCreditsScrollbar extends Control:
	## Interactive vertical scrollbar using extracted Credits scrollbar track & thumb PNGs.
	signal scroll_ratio_requested(new_ratio: float)

	const PAD_Y := 6.0
	const THUMB_W := 8.0
	const THUMB_H := 44.0

	var _track_rect: TextureRect
	var _thumb_rect: TextureRect
	var _ratio: float = 0.0
	var _dragging: bool = false
	var _hovering: bool = false
	var _drag_grab_offset: float = 0.0

	func _init(track_tex: Texture2D, thumb_tex: Texture2D) -> void:
		custom_minimum_size = Vector2(14.0, 186.0)
		size = Vector2(14.0, 186.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_track_rect = TextureRect.new()
		_track_rect.name = "ScrollbarTrack"
		_track_rect.position = Vector2(1.5, 0.0)
		_track_rect.size = Vector2(11.0, 186.0)
		_track_rect.texture = track_tex
		_track_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_track_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_track_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_track_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_track_rect)

		_thumb_rect = TextureRect.new()
		_thumb_rect.name = "ScrollbarThumb"
		_thumb_rect.position = Vector2(3.0, PAD_Y)
		_thumb_rect.size = Vector2(THUMB_W, THUMB_H)
		_thumb_rect.texture = thumb_tex
		_thumb_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_thumb_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_thumb_rect)

		mouse_entered.connect(func():
			_hovering = true
			_refresh_tint()
		)
		mouse_exited.connect(func():
			_hovering = false
			_refresh_tint()
		)

	func set_ratio(r: float) -> void:
		_ratio = clampf(r, 0.0, 1.0)
		var travel := maxf(1.0, size.y - PAD_Y * 2.0 - THUMB_H)
		_thumb_rect.position.y = PAD_Y + _ratio * travel

	func get_thumb_y() -> float:
		return _thumb_rect.position.y

	func _refresh_tint() -> void:
		if _dragging:
			_thumb_rect.modulate = Color(1.14, 1.09, 1.02, 1.0)
		elif _hovering:
			_thumb_rect.modulate = Color(1.08, 1.05, 1.00, 1.0)
		else:
			_thumb_rect.modulate = Color.WHITE

	func _ratio_from_thumb_top(top_y: float) -> float:
		var travel := maxf(1.0, size.y - PAD_Y * 2.0 - THUMB_H)
		return clampf((top_y - PAD_Y) / travel, 0.0, 1.0)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_dragging = true
					var ty := _thumb_rect.position.y
					if mb.position.y >= ty and mb.position.y <= ty + THUMB_H:
						_drag_grab_offset = mb.position.y - ty
					else:
						_drag_grab_offset = THUMB_H * 0.5
						scroll_ratio_requested.emit(_ratio_from_thumb_top(mb.position.y - _drag_grab_offset))
					_refresh_tint()
					accept_event()
				elif _dragging:
					_dragging = false
					PamanaUITheme.play_sfx("click")
					_refresh_tint()
					accept_event()
		elif event is InputEventMouseMotion and _dragging:
			var mm := event as InputEventMouseMotion
			scroll_ratio_requested.emit(_ratio_from_thumb_top(mm.position.y - _drag_grab_offset))
			accept_event()


var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _tex_cache: Dictionary = {}

var _fallback_bg: TextureRect
var _blur_dim_rect: ColorRect
var _stage: Control
var _panel_rect: TextureRect
var _header_rect: TextureRect
var _thank_you_rect: TextureRect
var _plaque_rect: TextureRect

var _back_btn: Button
var _back_sprite: TextureRect
var _back_normal_tex: Texture2D
var _back_hover_tex: Texture2D

var _scroll_viewport: Control
var _content_box: VBoxContainer
var _scrollbar: HeritageCreditsScrollbar

var _scroll_pos: float = 0.0
var _max_scroll: float = 0.0
var _auto_pause_timer: float = 1.2
var _bottom_hold_timer: float = 0.0
var _suppress_hover_sfx: bool = true


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_assets()
	_build_ui()
	_suppress_hover_sfx = false


func _load_tex(fname: String) -> Texture2D:
	if _tex_cache.has(fname):
		return _tex_cache[fname] as Texture2D
	var tex := PamanaUITheme.load_tex(CR_DIR + fname)
	_tex_cache[fname] = tex
	return tex


func _load_font_with_fallback(path: String, fallback_font: FontFile) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback_font != null:
			f.fallbacks = [fallback_font]
		return f
	return ThemeDB.fallback_font


func _load_assets() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_DIR + "heritage_serif_peso_fallback.ttf") != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_DIR + "heritage_serif_regular.ttf", fb)
	_font_bold = _load_font_with_fallback(FONT_DIR + "heritage_serif_bold.ttf", fb)
	_font_italic = _load_font_with_fallback(FONT_DIR + "heritage_serif_italic.ttf", fb)

	for fname: String in [
		"credits_panel.png",
		"credits_header.png",
		"credits_back_normal.png",
		"credits_back_hovered.png",
		"credits_gamedev_plaque.png",
		"credits_thank_you.png",
		"credits_scrollbar_track.png",
		"credits_scrollbar_thumb.png",
	]:
		_load_tex(fname)


func _make_prop_rect(parent: Node, name_str: String, tex: Texture2D, pos: Vector2, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.name = name_str
	tr.position = pos
	tr.size = sz
	tr.texture = tex
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


func _build_ui() -> void:
	_fallback_bg = TextureRect.new()
	_fallback_bg.name = "FallbackBackdrop"
	_fallback_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fallback_bg.texture = PamanaUITheme.load_tex(FALLBACK_BG)
	_fallback_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fallback_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fallback_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fallback_bg.visible = false
	_fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fallback_bg)

	_blur_dim_rect = ColorRect.new()
	_blur_dim_rect.name = "BackdropBlurDim"
	_blur_dim_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blur_dim_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = BACKDROP_BLUR_DIM_SHADER
	sm.shader = sh
	sm.set_shader_parameter("blur_radius", 1.4)
	sm.set_shader_parameter("dim_color", Color(0.05, 0.09, 0.07, 0.16))
	_blur_dim_rect.material = sm
	add_child(_blur_dim_rect)

	_stage = Control.new()
	_stage.name = "CreditsStage"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage.offset_left = -320
	_stage.offset_top = -180
	_stage.offset_right = 320
	_stage.offset_bottom = 180
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# 1. Master Parchment Frame (1024x637 ar=1.6075 -> 484x300 centered at x=78, y=36)
	_panel_rect = _make_prop_rect(
		_stage, "CreditsMasterPanel",
		_load_tex("credits_panel.png"),
		Vector2(78, 36), Vector2(484, 300)
	)

	# 2. Clipped Running Credits Viewport (inner parchment clear of header tassels, Back button, scrollbar & bottom crest)
	_scroll_viewport = Control.new()
	_scroll_viewport.name = "CreditsScrollViewport"
	_scroll_viewport.position = Vector2(124, 91)
	_scroll_viewport.size = Vector2(378, 189)
	_scroll_viewport.clip_contents = true
	_scroll_viewport.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll_viewport.gui_input.connect(_on_viewport_gui_input)
	_stage.add_child(_scroll_viewport)

	_content_box = VBoxContainer.new()
	_content_box.name = "CreditsContentBox"
	_content_box.position = Vector2.ZERO
	_content_box.size = Vector2(378, 189)
	_content_box.custom_minimum_size = Vector2(378, 0)
	_content_box.add_theme_constant_override("separation", 6)
	_content_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content_box.resized.connect(_update_scroll_bounds)
	_scroll_viewport.add_child(_content_box)

	_populate_credits_content(_content_box)

	# 3. Interactive Custom Scrollbar along right inner parchment rail
	_scrollbar = HeritageCreditsScrollbar.new(
		_load_tex("credits_scrollbar_track.png"),
		_load_tex("credits_scrollbar_thumb.png")
	)
	_scrollbar.name = "CreditsScrollbar"
	_scrollbar.position = Vector2(510, 94)
	_scrollbar.size = Vector2(14, 186)
	_scrollbar.scroll_ratio_requested.connect(_on_scrollbar_ratio_requested)
	_stage.add_child(_scrollbar)

	# 4. Ornate Top Header & Top-Right Back Button (rendered cleanly above scroll viewport clip)
	_header_rect = _make_prop_rect(
		_stage, "CreditsHeaderBanner",
		_load_tex("credits_header.png"),
		Vector2(200, 4), Vector2(240, 87)
	)

	_build_back_button()

	# 5. Bottom "Thank you for playing" Heritage Banner straddling lower frame border
	_thank_you_rect = _make_prop_rect(
		_stage, "ThankYouRibbon",
		_load_tex("credits_thank_you.png"),
		Vector2(215, 282), Vector2(210, 62)
	)


func _build_back_button() -> void:
	_back_normal_tex = _load_tex("credits_back_normal.png")
	_back_hover_tex = _load_tex("credits_back_hovered.png")

	_back_btn = Button.new()
	_back_btn.name = "CreditsBackButton"
	_back_btn.text = ""
	_back_btn.flat = true
	_back_btn.position = Vector2(445, 62)
	_back_btn.size = Vector2(82, 26)
	_back_btn.custom_minimum_size = Vector2(82, 26)
	_back_btn.focus_mode = Control.FOCUS_ALL
	_back_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_back_btn.add_theme_stylebox_override(st, empty)

	_back_sprite = TextureRect.new()
	_back_sprite.name = "Sprite"
	_back_sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_back_sprite.texture = _back_normal_tex
	_back_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_back_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_back_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_back_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_btn.add_child(_back_sprite)

	_back_btn.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		close_screen()
	)
	_back_btn.mouse_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_back_visual()
	)
	_back_btn.mouse_exited.connect(_refresh_back_visual)
	_back_btn.focus_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_back_visual()
	)
	_back_btn.focus_exited.connect(_refresh_back_visual)
	_back_btn.button_down.connect(_refresh_back_visual)
	_back_btn.button_up.connect(_refresh_back_visual)
	_stage.add_child(_back_btn)


func _refresh_back_visual() -> void:
	if not _back_btn or not _back_sprite:
		return
	if _back_btn.button_pressed:
		_back_sprite.texture = _back_hover_tex
		_back_sprite.modulate = Color(0.92, 0.90, 0.86, 1.0)
	elif _back_btn.is_hovered() or _back_btn.has_focus():
		_back_sprite.texture = _back_hover_tex
		_back_sprite.modulate = Color.WHITE
	else:
		_back_sprite.texture = _back_normal_tex
		_back_sprite.modulate = Color.WHITE


func _populate_credits_content(container: VBoxContainer) -> void:
	var top_spc := Control.new()
	top_spc.custom_minimum_size = Vector2(0, 2)
	top_spc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(top_spc)

	# Center GameDev Acknowledgement Plaque (720x492 ar=1.4634 -> 170x116)
	var plaque_wrap := CenterContainer.new()
	plaque_wrap.custom_minimum_size = Vector2(378, 118)
	plaque_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(plaque_wrap)

	_plaque_rect = TextureRect.new()
	_plaque_rect.name = "GameDevPlaque"
	_plaque_rect.custom_minimum_size = Vector2(170, 116)
	_plaque_rect.texture = _load_tex("credits_gamedev_plaque.png")
	_plaque_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_plaque_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plaque_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_plaque_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque_wrap.add_child(_plaque_rect)

	var sections := [
		[
			"World & Maps",
			"Design and creation of environments and farm areas: [b][color=#234d26]MAP\u00A001A Family Farm[/color][/b], [b][color=#234d26]MAP\u00A001B Free Farming[/color][/b], [b][color=#234d26]MAP\u00A002 Barangay[/color][/b], [b][color=#234d26]MAP\u00A003 Riverside[/color][/b], and [b][color=#234d26]MAP\u00A004 NewDawn[/color][/b]."
		],
		[
			"Character & Systems",
			"Protagonists [b][color=#234d26]Mateo / Marco[/color][/b] & [b][color=#234d26]Clara / Lia[/color][/b], guides [b][color=#234d26]Maya[/color][/b] & [b][color=#234d26]Miko[/color][/b], [b][color=#234d26]Kuya Elias[/color][/b], the [b]33-character[/b] ensemble, farming, crafting, and investigation journal."
		],
		[
			"Heritage & Harvest UI",
			"Illustrated menus, animated dawn title backdrop, heirloom parchment panels, custom audio & settings controls, and [b][color=#234d26]Godot\u00A04.7[/color][/b] pixel-crisp interface design."
		],
		[
			"Story, Audio & Direction",
			"Branching mystery narrative, multi-period day and twilight ambience, expressive portraits, and adaptive countryside soundscapes."
		],
		[
			"Academic Development",
			"Created by [b][color=#234d26]Group\u00A07[/color][/b] ([i]Louie Bonghanoy, John Michael Paypa, Austin Brady Piamonte[/i]) for [b][color=#8a5d1c]ITE 312 • IT Elective 2[/color][/b]."
		],
		[
			"Special Appreciation",
			"To our families, friends, mentors, and everyone who supported [i][b][color=#234d26]PAMANA: Fields of Promise[/color][/b][/i] — and to every steward tending living soil and honest memory."
		],
	]

	for i: int in range(sections.size()):
		var sec := sections[i] as Array
		_add_credit_section(container, str(sec[0]), str(sec[1]), i < sections.size() - 1)

	var tail_spc := Control.new()
	tail_spc.custom_minimum_size = Vector2(0, 14)
	tail_spc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(tail_spc)


func _add_credit_section(container: VBoxContainer, heading_txt: String, body_bbcode: String, with_rule: bool) -> void:
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(pad)

	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 2)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(block)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	hdr_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(hdr_row)

	var icon_wrap := CenterContainer.new()
	icon_wrap.custom_minimum_size = Vector2(12, 13)
	icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_wrap.add_child(HeritageBulletIcon.new())
	hdr_row.add_child(icon_wrap)

	var hdr_lbl := Label.new()
	hdr_lbl.text = heading_txt
	hdr_lbl.add_theme_font_override("font", _font_bold)
	hdr_lbl.add_theme_font_size_override("font_size", 11)
	hdr_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	hdr_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr_row.add_child(hdr_lbl)

	var body_indent := MarginContainer.new()
	body_indent.add_theme_constant_override("margin_left", 18)
	body_indent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(body_indent)

	var rtl := RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.fit_content = true
	rtl.scroll_active = false
	rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rtl.custom_minimum_size = Vector2(340, 0)
	rtl.add_theme_font_override("normal_font", _font_regular)
	rtl.add_theme_font_override("bold_font", _font_bold)
	rtl.add_theme_font_override("italics_font", _font_italic)
	rtl.add_theme_font_override("bold_italics_font", _font_bold)
	rtl.add_theme_font_size_override("normal_font_size", 9)
	rtl.add_theme_font_size_override("bold_font_size", 9)
	rtl.add_theme_font_size_override("italics_font_size", 9)
	rtl.add_theme_font_size_override("bold_italics_font_size", 9)
	rtl.add_theme_color_override("default_color", COLOR_WALNUT_BODY)
	rtl.text = body_bbcode
	rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_indent.add_child(rtl)

	if with_rule:
		var rule_wrap := MarginContainer.new()
		rule_wrap.add_theme_constant_override("margin_top", 3)
		rule_wrap.add_theme_constant_override("margin_left", 18)
		rule_wrap.add_theme_constant_override("margin_right", 6)
		rule_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(rule_wrap)

		var rule := ColorRect.new()
		rule.custom_minimum_size = Vector2(0, 1)
		rule.color = COLOR_GOLD_RULE
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule_wrap.add_child(rule)


func _update_scroll_bounds() -> void:
	if not _content_box or not _scroll_viewport:
		return
	_max_scroll = maxf(0.0, _content_box.size.y - _scroll_viewport.size.y)
	_apply_scroll(_scroll_pos)


func _apply_scroll(pos_px: float) -> void:
	_scroll_pos = clampf(pos_px, 0.0, maxf(0.0, _max_scroll))
	if _content_box:
		_content_box.position.y = -roundf(_scroll_pos)
	if _scrollbar:
		var r := (_scroll_pos / _max_scroll) if _max_scroll > 0.001 else 0.0
		_scrollbar.set_ratio(r)


func set_scroll_ratio(ratio: float) -> void:
	_auto_pause_timer = 1.5
	_update_scroll_bounds()
	_apply_scroll(clampf(ratio, 0.0, 1.0) * _max_scroll)


func _on_scrollbar_ratio_requested(new_ratio: float) -> void:
	_auto_pause_timer = 3.5
	_bottom_hold_timer = 0.0
	set_scroll_ratio(new_ratio)


func _on_viewport_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_auto_pause_timer = 3.5
			_apply_scroll(_scroll_pos + 26.0)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_auto_pause_timer = 3.5
			_apply_scroll(_scroll_pos - 26.0)
			accept_event()


func _process(delta: float) -> void:
	if not visible:
		return
	_update_scroll_bounds()
	if _max_scroll <= 1.0 or PamanaUITheme._is_reduced_motion():
		return
	if _auto_pause_timer > 0.0:
		_auto_pause_timer = maxf(0.0, _auto_pause_timer - delta)
		return
	if _scroll_pos >= _max_scroll - 0.5:
		_bottom_hold_timer += delta
		if _bottom_hold_timer >= 2.5:
			_bottom_hold_timer = 0.0
			_auto_pause_timer = 1.2
			_apply_scroll(0.0)
	else:
		_apply_scroll(_scroll_pos + delta * 15.0)


func open_credits() -> void:
	open_ending("credits")


func open_ending(_kind: String = "credits") -> void:
	var has_menu_bg := get_parent() != null and get_parent().find_child("MainMenuBackground", true, false) != null
	if _fallback_bg:
		_fallback_bg.visible = not has_menu_bg
	_scroll_pos = 0.0
	_auto_pause_timer = 1.2
	_bottom_hold_timer = 0.0
	visible = true
	call_deferred("_update_scroll_bounds")
	_apply_scroll(0.0)
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	if _back_btn:
		_back_btn.grab_focus()
	_refresh_back_visual()
	_suppress_hover_sfx = prev_sup


func close_modal() -> void:
	close_screen()


func close_screen() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		PamanaUITheme.play_sfx("close")
		close_screen()
	elif event.is_action_pressed("ui_down"):
		_auto_pause_timer = 3.5
		_apply_scroll(_scroll_pos + 24.0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_auto_pause_timer = 3.5
		_apply_scroll(_scroll_pos - 24.0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_page_down"):
		_auto_pause_timer = 3.5
		_apply_scroll(_scroll_pos + 110.0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_page_up"):
		_auto_pause_timer = 3.5
		_apply_scroll(_scroll_pos - 110.0)
		get_viewport().set_input_as_handled()
