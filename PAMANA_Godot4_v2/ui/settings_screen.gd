extends Control
class_name SettingsScreen
## PAMANA — Heritage & Harvest V2.0 Settings Screen
## Uses extracted SG-01 master frame, SG-02 navigation tabs & Done button, and
## SG-03 audio slider track/fill/knob artwork inside a responsive 640x360 stage.
## Provides styled interim Heritage UI controls for Display, Gameplay, and Controls
## wired directly to SettingsManager until dedicated SG-04/05/06 art packs are added.

signal closed

const ST_DIR := "res://art/settings_ui/"
const FONT_DIR := "res://art/fonts/"
const FALLBACK_BG := "res://art/menu_bg/foundation/clean_landscape_foundation.png"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_MID := Color("#5a3d24")
const COLOR_FOREST_GREEN := Color("#234d26")
const COLOR_CREAM_TEXT := Color("#f7ebd0")
const COLOR_GOLD_LINE := Color(0.71, 0.52, 0.18, 0.85)
const COLOR_GOLD_BORDER := Color("#c89635")
const COLOR_DIVIDER_FILL := Color("#d7a948")

const BACKDROP_BLUR_DIM_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 5.0) = 1.9;
uniform vec4 dim_color : source_color = vec4(0.05, 0.09, 0.07, 0.22);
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


class GoldDiamondDivider extends Control:
	## Thin Heritage golden rule with a centered diamond ornament (SG-03 motif).
	var show_end_hooks: bool = true

	func _init(hooks: bool = true) -> void:
		show_end_hooks = hooks
		custom_minimum_size = Vector2(360, 5)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var cy := floorf(size.y * 0.5)
		var cx := floorf(w * 0.5)
		var margin := 4.0
		var gap := 7.0
		draw_line(Vector2(margin, cy), Vector2(cx - gap, cy), COLOR_GOLD_LINE, 1.0)
		draw_line(Vector2(cx + gap, cy), Vector2(w - margin, cy), COLOR_GOLD_LINE, 1.0)
		if show_end_hooks:
			draw_rect(Rect2(margin, cy - 2.0, 4.0, 2.0), COLOR_GOLD_LINE, false, 1.0)
			draw_rect(Rect2(w - margin - 4.0, cy - 2.0, 4.0, 2.0), COLOR_GOLD_LINE, false, 1.0)
		var r := 2.8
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


class HeritageAudioSlider extends Control:
	## Ornate wood-and-emerald volume slider built from SG-03 extracted PNG layers.
	signal value_changed(new_value: float)

	const TRACK_W := 146.0
	const TRACK_H := 19.0
	const GROOVE_X := 6.0
	const GROOVE_Y := 4.0
	const GROOVE_W := 134.0
	const GROOVE_H := 11.0
	const KNOB_W := 22.0
	const KNOB_H := 23.0
	const KNOB_MIN_X := 15.0
	const KNOB_MAX_X := 131.0

	var min_value: float = 0.0
	var max_value: float = 1.0
	var step: float = 0.05
	var value: float = 0.85

	var _track_rect: TextureRect
	var _fill_clip: Control
	var _fill_rect: TextureRect
	var _knob_rect: TextureRect
	var _dragging: bool = false
	var _hovering: bool = false

	func _init(track_tex: Texture2D, fill_tex: Texture2D, knob_tex: Texture2D) -> void:
		custom_minimum_size = Vector2(TRACK_W, 24.0)
		size = Vector2(TRACK_W, 24.0)
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_track_rect = TextureRect.new()
		_track_rect.name = "SliderTrack"
		_track_rect.position = Vector2(0.0, 2.5)
		_track_rect.size = Vector2(TRACK_W, TRACK_H)
		_track_rect.texture = track_tex
		_track_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_track_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_track_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_track_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_track_rect)

		_fill_clip = Control.new()
		_fill_clip.name = "SliderFillClip"
		_fill_clip.position = Vector2(GROOVE_X, 2.5 + GROOVE_Y)
		_fill_clip.size = Vector2(GROOVE_W, GROOVE_H)
		_fill_clip.clip_contents = true
		_fill_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_fill_clip)

		_fill_rect = TextureRect.new()
		_fill_rect.name = "SliderFill"
		_fill_rect.position = Vector2.ZERO
		_fill_rect.size = Vector2(GROOVE_W, GROOVE_H)
		_fill_rect.texture = fill_tex
		_fill_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_fill_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_fill_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fill_clip.add_child(_fill_rect)

		_knob_rect = TextureRect.new()
		_knob_rect.name = "SliderKnob"
		_knob_rect.size = Vector2(KNOB_W, KNOB_H)
		_knob_rect.texture = knob_tex
		_knob_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_knob_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_knob_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_knob_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_knob_rect)

		mouse_entered.connect(func():
			_hovering = true
			_refresh_knob_tint()
		)
		mouse_exited.connect(func():
			_hovering = false
			_refresh_knob_tint()
		)
		focus_entered.connect(_refresh_knob_tint)
		focus_exited.connect(_refresh_knob_tint)
		_apply_visual()

	func set_value_no_signal(new_val: float) -> void:
		value = _quantize(new_val)
		_apply_visual()

	func set_value_and_notify(new_val: float) -> void:
		var snapped := _quantize(new_val)
		if is_equal_approx(snapped, value):
			_apply_visual()
			return
		value = snapped
		_apply_visual()
		value_changed.emit(value)

	func _quantize(raw_val: float) -> float:
		var clamped := clampf(raw_val, min_value, max_value)
		if step > 0.0:
			clamped = clampf(roundf(clamped / step) * step, min_value, max_value)
		return snappedf(clamped, 0.01)

	func _apply_visual() -> void:
		var denom := maxf(0.0001, max_value - min_value)
		var ratio := clampf((value - min_value) / denom, 0.0, 1.0)
		var knob_cx := lerpf(KNOB_MIN_X, KNOB_MAX_X, ratio)
		_knob_rect.position = Vector2(knob_cx - KNOB_W * 0.5, 0.5)
		_fill_clip.visible = ratio > 0.001
		if ratio >= 0.999:
			_fill_clip.size.x = GROOVE_W
		elif ratio > 0.001:
			_fill_clip.size.x = clampf(knob_cx - GROOVE_X, 0.0, GROOVE_W)
		_refresh_knob_tint()

	func _refresh_knob_tint() -> void:
		if not _knob_rect:
			return
		if _dragging:
			_knob_rect.modulate = Color(1.12, 1.08, 1.02, 1.0)
		elif _hovering or has_focus():
			_knob_rect.modulate = Color(1.08, 1.05, 1.0, 1.0)
		else:
			_knob_rect.modulate = Color.WHITE

	func is_hovered() -> bool:
		return _hovering

	func _update_from_local_x(lx: float) -> void:
		var ratio := clampf((lx - KNOB_MIN_X) / (KNOB_MAX_X - KNOB_MIN_X), 0.0, 1.0)
		set_value_and_notify(lerpf(min_value, max_value, ratio))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					grab_focus()
					_dragging = true
					_update_from_local_x(mb.position.x)
					_refresh_knob_tint()
					accept_event()
				elif _dragging:
					_dragging = false
					PamanaUITheme.play_sfx("click")
					_refresh_knob_tint()
					accept_event()
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				set_value_and_notify(value + step)
				accept_event()
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				set_value_and_notify(value - step)
				accept_event()
		elif event is InputEventMouseMotion and _dragging:
			var mm := event as InputEventMouseMotion
			_update_from_local_x(mm.position.x)
			accept_event()
		elif event.is_action_pressed("ui_left"):
			set_value_and_notify(value - step)
			accept_event()
		elif event.is_action_pressed("ui_right"):
			set_value_and_notify(value + step)
			accept_event()


class HeritagePillToggle extends Button:
	## Tactile walnut/emerald ON-OFF switch styled in the Heritage & Harvest palette.
	var is_on: bool = false
	var label_font: Font = null

	func _init(font_override: Font = null) -> void:
		label_font = font_override
		custom_minimum_size = Vector2(78, 22)
		size = Vector2(78, 22)
		flat = true
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty := StyleBoxEmpty.new()
		for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			add_theme_stylebox_override(st, empty)
		pressed.connect(_on_toggle_pressed)
		mouse_entered.connect(func():
			PamanaUITheme.play_sfx("hover")
			queue_redraw()
		)
		mouse_exited.connect(queue_redraw)
		focus_entered.connect(func():
			PamanaUITheme.play_sfx("hover")
			queue_redraw()
		)
		focus_exited.connect(queue_redraw)

	func set_state_no_signal(on_val: bool) -> void:
		is_on = on_val
		queue_redraw()

	func _on_toggle_pressed() -> void:
		is_on = not is_on
		PamanaUITheme.play_sfx("click")
		queue_redraw()
		toggled.emit(is_on)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var hot := is_hovered() or has_focus()
		var bg := Color("#235c2a") if is_on else Color("#5e361a")
		if hot:
			bg = bg.lightened(0.10)
		draw_rect(r, bg)
		draw_rect(Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0), Color("#e0ad42") if (is_on or hot) else COLOR_GOLD_BORDER, false, 1.5)
		draw_rect(Rect2(0.0, 0.0, size.x, size.y), Color("#2d180c"), false, 1.0)

		# Sliding brass/cream thumb
		var thumb_w := 14.0
		var thumb_h := size.y - 6.0
		var thumb_x := size.x - thumb_w - 4.0 if is_on else 4.0
		var thumb_rect := Rect2(thumb_x, 3.0, thumb_w, thumb_h)
		draw_rect(thumb_rect, Color("#f4e2b8"))
		draw_rect(thumb_rect, Color("#966418"), false, 1.0)
		var gem_c := Color("#2ea43f") if is_on else Color("#8f5932")
		draw_rect(Rect2(thumb_x + 4.0, 6.0, 6.0, thumb_h - 6.0), gem_c)

		# State label inside the open side of the switch
		var font := label_font if label_font else ThemeDB.fallback_font
		var txt := "ON" if is_on else "OFF"
		var tx := 14.0 if is_on else 32.0
		draw_string(font, Vector2(tx, 14.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#fff3d4"))


var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _tex_cache: Dictionary = {}

var _fallback_bg: TextureRect
var _blur_dim_rect: ColorRect
var _stage: Control
var _master_frame: TextureRect
var _top_div: GoldDiamondDivider

var _tab_btns: Array[Button] = []
var _tab_pages: Array[Control] = []
var _tab_visuals: Dictionary = {}
var _current_tab: int = 0
var _done_btn: Button
var _done_sprite: TextureRect
var _suppress_hover_sfx: bool = true

var _master_sl: HeritageAudioSlider
var _master_val: Label
var _bgm_sl: HeritageAudioSlider
var _bgm_val: Label
var _sfx_sl: HeritageAudioSlider
var _sfx_val: Label

var _fullscreen_toggle: HeritagePillToggle
var _vsync_toggle: HeritagePillToggle
var _text_speed_btns: Dictionary = {}
var _reduced_motion_toggle: HeritagePillToggle
var _tutorials_toggle: HeritagePillToggle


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
	var tex := PamanaUITheme.load_tex(ST_DIR + fname)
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
		"settings_master_frame.png",
		"settings_done_button.png",
		"tab_audio_normal.png", "tab_audio_selected.png",
		"tab_display_normal.png", "tab_display_selected.png",
		"tab_gameplay_normal.png", "tab_gameplay_selected.png",
		"tab_controls_normal.png", "tab_controls_selected.png",
		"audio_slider_track.png", "audio_slider_fill.png", "audio_slider_knob.png",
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
	sm.set_shader_parameter("blur_radius", 1.9)
	sm.set_shader_parameter("dim_color", Color(0.05, 0.09, 0.07, 0.22))
	_blur_dim_rect.material = sm
	add_child(_blur_dim_rect)

	_stage = Control.new()
	_stage.name = "SettingsStage"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage.offset_left = -320
	_stage.offset_top = -180
	_stage.offset_right = 320
	_stage.offset_bottom = 180
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# SG-01 Master Frame centered on 640x360 stage (840x523 ratio=1.6061 -> 506x315)
	_master_frame = _make_prop_rect(
		_stage, "SettingsMasterFrame",
		_load_tex("settings_master_frame.png"),
		Vector2(67, 4), Vector2(506, 315)
	)

	# SG-02 Four Ornate Navigation Tabs centered inside upper parchment zone (y=95..126)
	var tab_row := HBoxContainer.new()
	tab_row.name = "SettingsTabBar"
	tab_row.position = Vector2(130, 95)
	tab_row.size = Vector2(380, 31)
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 5)
	_stage.add_child(tab_row)

	var tab_specs := [
		["Audio", "tab_audio_normal.png", "tab_audio_selected.png"],
		["Display", "tab_display_normal.png", "tab_display_selected.png"],
		["Gameplay", "tab_gameplay_normal.png", "tab_gameplay_selected.png"],
		["Controls", "tab_controls_normal.png", "tab_controls_selected.png"],
	]
	for i: int in range(tab_specs.size()):
		var spec := tab_specs[i] as Array
		var tb := _make_tab_button(i, str(spec[0]), str(spec[1]), str(spec[2]))
		tab_row.add_child(tb)
		_tab_btns.append(tb)

	for i: int in range(_tab_btns.size()):
		var prev_tb := _tab_btns[(_tab_btns.size() + i - 1) % _tab_btns.size()]
		var next_tb := _tab_btns[(i + 1) % _tab_btns.size()]
		_tab_btns[i].focus_neighbor_left = prev_tb.get_path()
		_tab_btns[i].focus_neighbor_right = next_tb.get_path()

	# Thin Heritage golden divider directly under navigation tabs across all tabs
	_top_div = GoldDiamondDivider.new(true)
	_top_div.position = Vector2(142, 128)
	_top_div.size = Vector2(356, 4)
	_stage.add_child(_top_div)

	# Tab Content Host strictly inside flat beige parchment for Audio/Display/Gameplay/Controls (y=134..242)
	var pages_host := Control.new()
	pages_host.name = "SettingsPagesHost"
	pages_host.position = Vector2(144, 134)
	pages_host.size = Vector2(352, 108)
	pages_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(pages_host)

	_build_audio_page(pages_host)
	_build_display_page(pages_host)
	_build_gameplay_page(pages_host)
	_build_controls_page(pages_host)

	# SG-02 Done Button centered cleanly below Master Frame (654x180 ratio=3.6333 -> 118x32)
	_build_done_button()


func _make_tab_button(idx: int, tab_key: String, normal_file: String, selected_file: String) -> Button:
	var n_tex := _load_tex(normal_file)
	var s_tex := _load_tex(selected_file)

	var b := Button.new()
	b.name = tab_key + "TabBtn"
	b.text = ""
	b.flat = true
	b.custom_minimum_size = Vector2(91, 31)
	b.size = Vector2(91, 31)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)

	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sprite.texture = n_tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sprite)

	_tab_visuals[b] = {
		"idx": idx,
		"sprite": sprite,
		"normal": n_tex,
		"selected": s_tex,
	}

	b.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		select_tab(idx)
	)
	b.mouse_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_tab_visuals()
	)
	b.mouse_exited.connect(_refresh_tab_visuals)
	b.focus_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_tab_visuals()
	)
	b.focus_exited.connect(_refresh_tab_visuals)
	b.button_down.connect(_refresh_tab_visuals)
	b.button_up.connect(_refresh_tab_visuals)
	return b


func _refresh_tab_visuals() -> void:
	for b: Button in _tab_btns:
		var info := _tab_visuals[b] as Dictionary
		var idx := int(info["idx"])
		var sprite := info["sprite"] as TextureRect
		var active := (idx == _current_tab)
		sprite.texture = (info["selected"] if active else info["normal"]) as Texture2D
		if b.button_pressed:
			sprite.modulate = Color(0.92, 0.90, 0.86, 1.0)
		elif b.is_hovered() or b.has_focus():
			sprite.modulate = Color(1.06, 1.04, 1.00, 1.0) if active else Color(1.12, 1.08, 1.02, 1.0)
		else:
			sprite.modulate = Color.WHITE


func _build_done_button() -> void:
	_done_btn = Button.new()
	_done_btn.name = "DoneButton"
	_done_btn.text = ""
	_done_btn.flat = true
	_done_btn.position = Vector2(261, 322)
	_done_btn.size = Vector2(118, 32)
	_done_btn.custom_minimum_size = Vector2(118, 32)
	_done_btn.focus_mode = Control.FOCUS_ALL
	_done_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_done_btn.add_theme_stylebox_override(st, empty)

	_done_sprite = TextureRect.new()
	_done_sprite.name = "Sprite"
	_done_sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_done_sprite.texture = _load_tex("settings_done_button.png")
	_done_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_done_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_done_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_done_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_done_btn.add_child(_done_sprite)

	_done_btn.pressed.connect(func():
		PamanaUITheme.play_sfx("confirm")
		close_modal()
	)
	var refresh_done := func():
		if not _done_sprite:
			return
		if _done_btn.button_pressed:
			_done_sprite.modulate = Color(0.88, 0.86, 0.82, 1.0)
		elif _done_btn.is_hovered() or _done_btn.has_focus():
			_done_sprite.modulate = Color(1.12, 1.08, 1.02, 1.0)
		else:
			_done_sprite.modulate = Color.WHITE
	_done_btn.mouse_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		refresh_done.call()
	)
	_done_btn.mouse_exited.connect(refresh_done)
	_done_btn.focus_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		refresh_done.call()
	)
	_done_btn.focus_exited.connect(refresh_done)
	_done_btn.button_down.connect(refresh_done)
	_done_btn.button_up.connect(refresh_done)
	_stage.add_child(_done_btn)


func _make_setting_label_col(title_text: String, subtitle_text: String, col_width: float = 172.0) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(col_width, 28)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 0)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var title_lbl := Label.new()
	title_lbl.text = title_text
	title_lbl.add_theme_font_override("font", _font_bold)
	title_lbl.add_theme_font_size_override("font_size", 11)
	title_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = subtitle_text
	sub_lbl.add_theme_font_override("font", _font_italic)
	sub_lbl.add_theme_font_size_override("font_size", 8)
	sub_lbl.add_theme_color_override("font_color", COLOR_WALNUT_MID)
	sub_lbl.clip_text = true
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(sub_lbl)
	return vb


func _build_audio_page(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.name = "AudioPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 2)
	parent.add_child(page)
	_tab_pages.append(page)

	var m := _make_audio_slider_row("Master Volume", "Adjust overall game volume.", func(v: float):
		_get_settings().set_setting("master_volume", v)
		_master_val.text = "%d%%" % int(round(v * 100.0))
	)
	_master_sl = m["slider"] as HeritageAudioSlider
	_master_val = m["value_lbl"] as Label
	page.add_child(m["row"] as Control)
	page.add_child(GoldDiamondDivider.new(true))

	var b := _make_audio_slider_row("Music (BGM) Volume", "Adjust background music volume.", func(v: float):
		_get_settings().set_setting("bgm_volume", v)
		_bgm_val.text = "%d%%" % int(round(v * 100.0))
	)
	_bgm_sl = b["slider"] as HeritageAudioSlider
	_bgm_val = b["value_lbl"] as Label
	page.add_child(b["row"] as Control)
	page.add_child(GoldDiamondDivider.new(true))

	var s := _make_audio_slider_row("Effects (SFX) Volume", "Adjust sound effects volume.", func(v: float):
		_get_settings().set_setting("sfx_volume", v)
		_sfx_val.text = "%d%%" % int(round(v * 100.0))
	)
	_sfx_sl = s["slider"] as HeritageAudioSlider
	_sfx_val = s["value_lbl"] as Label
	page.add_child(s["row"] as Control)


func _make_audio_slider_row(title_txt: String, sub_txt: String, on_changed: Callable) -> Dictionary:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(352, 29)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)

	var lbl_col := _make_setting_label_col(title_txt, sub_txt, 170.0)
	row.add_child(lbl_col)

	var sl_wrap := CenterContainer.new()
	sl_wrap.custom_minimum_size = Vector2(146, 24)
	var sl := HeritageAudioSlider.new(
		_load_tex("audio_slider_track.png"),
		_load_tex("audio_slider_fill.png"),
		_load_tex("audio_slider_knob.png")
	)
	sl.value_changed.connect(on_changed)
	sl_wrap.add_child(sl)
	row.add_child(sl_wrap)

	var val_lbl := Label.new()
	val_lbl.custom_minimum_size = Vector2(28, 22)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.add_theme_font_override("font", _font_bold)
	val_lbl.add_theme_font_size_override("font_size", 10)
	val_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	row.add_child(val_lbl)
	return {"row": row, "slider": sl, "value_lbl": val_lbl}


func _build_display_page(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.name = "DisplayPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 2)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	var r_fs := HBoxContainer.new()
	r_fs.custom_minimum_size = Vector2(352, 29)
	r_fs.add_theme_constant_override("separation", 8)
	r_fs.add_child(_make_setting_label_col("Fullscreen Window Mode", "Switch between fullscreen and windowed view.", 264.0))
	_fullscreen_toggle = HeritagePillToggle.new(_font_bold)
	_fullscreen_toggle.toggled.connect(func(on: bool): _get_settings().set_setting("fullscreen", on))
	var fs_wrap := CenterContainer.new()
	fs_wrap.add_child(_fullscreen_toggle)
	r_fs.add_child(fs_wrap)
	page.add_child(r_fs)
	page.add_child(GoldDiamondDivider.new(true))

	var r_vs := HBoxContainer.new()
	r_vs.custom_minimum_size = Vector2(352, 29)
	r_vs.add_theme_constant_override("separation", 8)
	r_vs.add_child(_make_setting_label_col("Vertical Sync (VSync)", "Synchronize frame output to reduce tearing.", 264.0))
	_vsync_toggle = HeritagePillToggle.new(_font_bold)
	_vsync_toggle.toggled.connect(func(on: bool): _get_settings().set_setting("vsync", on))
	var vs_wrap := CenterContainer.new()
	vs_wrap.add_child(_vsync_toggle)
	r_vs.add_child(vs_wrap)
	page.add_child(r_vs)
	page.add_child(GoldDiamondDivider.new(true))

	var r_res := HBoxContainer.new()
	r_res.custom_minimum_size = Vector2(352, 29)
	r_res.add_theme_constant_override("separation", 8)
	r_res.add_child(_make_setting_label_col("Canvas Resolution", "Crisp pixel-snapped base viewport.", 212.0))

	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(130, 21)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color("#e7d1a4")
	bsb.border_color = COLOR_GOLD_BORDER
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(3)
	bsb.content_margin_left = 6
	bsb.content_margin_right = 6
	badge.add_theme_stylebox_override("panel", bsb)
	var blbl := Label.new()
	blbl.text = "640 x 360 • Scaled"
	blbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	blbl.add_theme_font_override("font", _font_bold)
	blbl.add_theme_font_size_override("font_size", 9)
	blbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	badge.add_child(blbl)
	var badge_wrap := CenterContainer.new()
	badge_wrap.add_child(badge)
	r_res.add_child(badge_wrap)
	page.add_child(r_res)


func _build_gameplay_page(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.name = "GameplayPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 2)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	var r_spd := HBoxContainer.new()
	r_spd.custom_minimum_size = Vector2(352, 29)
	r_spd.add_theme_constant_override("separation", 6)
	r_spd.add_child(_make_setting_label_col("Dialogue Speed", "Choose how fast story text reveals.", 142.0))

	var pills_row := HBoxContainer.new()
	pills_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pills_row.alignment = BoxContainer.ALIGNMENT_END
	pills_row.add_theme_constant_override("separation", 3)
	for spd_id: String in ["slow", "normal", "fast", "instant"]:
		var pb := Button.new()
		pb.text = spd_id.capitalize()
		pb.custom_minimum_size = Vector2(48, 20)
		pb.focus_mode = Control.FOCUS_ALL
		pb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pb.add_theme_font_override("font", _font_bold)
		pb.add_theme_font_size_override("font_size", 8)
		var key := spd_id
		pb.pressed.connect(func():
			PamanaUITheme.play_sfx("click")
			_get_settings().set_setting("text_speed", key)
			_refresh_values()
		)
		pills_row.add_child(pb)
		_text_speed_btns[spd_id] = pb
	var pw := CenterContainer.new()
	pw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pw.add_child(pills_row)
	r_spd.add_child(pw)
	page.add_child(r_spd)
	page.add_child(GoldDiamondDivider.new(true))

	var r_rm := HBoxContainer.new()
	r_rm.custom_minimum_size = Vector2(352, 29)
	r_rm.add_theme_constant_override("separation", 8)
	r_rm.add_child(_make_setting_label_col("Reduced Motion", "Freeze ambient sway & menu loops.", 264.0))
	_reduced_motion_toggle = HeritagePillToggle.new(_font_bold)
	_reduced_motion_toggle.toggled.connect(func(on: bool): _get_settings().set_setting("reduced_motion", on))
	var rm_wrap := CenterContainer.new()
	rm_wrap.add_child(_reduced_motion_toggle)
	r_rm.add_child(rm_wrap)
	page.add_child(r_rm)
	page.add_child(GoldDiamondDivider.new(true))

	var r_tut := HBoxContainer.new()
	r_tut.custom_minimum_size = Vector2(352, 29)
	r_tut.add_theme_constant_override("separation", 8)
	r_tut.add_child(_make_setting_label_col("Contextual Tutorials", "Show farming & exploration hints.", 264.0))
	_tutorials_toggle = HeritagePillToggle.new(_font_bold)
	_tutorials_toggle.toggled.connect(func(on: bool): _get_settings().set_setting("show_tutorials", on))
	var tut_wrap := CenterContainer.new()
	tut_wrap.add_child(_tutorials_toggle)
	r_tut.add_child(tut_wrap)
	page.add_child(r_tut)


func _build_controls_page(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.name = "ControlsPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 3)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 3)
	page.add_child(grid)

	var bindings := [
		["WASD / Arrows", "Move Protagonist"],
		["E / Space", "Interact, Till, Water"],
		["1 - 6", "Select Tool or Seed"],
		["I", "Open Satchel"],
		["J", "Open Journal"],
		["F5", "Save / Checkpoint"],
		["Z", "Full-Map Overview"],
		["Esc", "Pause / Back"],
	]
	for pair: Array in bindings:
		var cell := HBoxContainer.new()
		cell.custom_minimum_size = Vector2(172, 18)
		cell.add_theme_constant_override("separation", 5)

		var kpanel := PanelContainer.new()
		kpanel.custom_minimum_size = Vector2(68, 16)
		var ksb := StyleBoxFlat.new()
		ksb.bg_color = Color("#4a2d18")
		ksb.border_color = COLOR_GOLD_BORDER
		ksb.set_border_width_all(1)
		ksb.set_corner_radius_all(3)
		ksb.content_margin_left = 4
		ksb.content_margin_right = 4
		kpanel.add_theme_stylebox_override("panel", ksb)
		var klbl := Label.new()
		klbl.text = str(pair[0])
		klbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		klbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		klbl.add_theme_font_override("font", _font_bold)
		klbl.add_theme_font_size_override("font_size", 8)
		klbl.add_theme_color_override("font_color", COLOR_CREAM_TEXT)
		kpanel.add_child(klbl)
		cell.add_child(kpanel)

		var dlbl := Label.new()
		dlbl.text = str(pair[1])
		dlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dlbl.add_theme_font_override("font", _font_regular)
		dlbl.add_theme_font_size_override("font_size", 9)
		dlbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
		dlbl.clip_text = true
		cell.add_child(dlbl)

		grid.add_child(cell)

	page.add_child(GoldDiamondDivider.new(false))

	var hint_lbl := Label.new()
	hint_lbl.text = "Left Click — Aim Tool / Advance Dialogue   •   Esc — Close Settings"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_override("font", _font_italic)
	hint_lbl.add_theme_font_size_override("font_size", 8)
	hint_lbl.add_theme_color_override("font_color", COLOR_WALNUT_MID)
	page.add_child(hint_lbl)


func _style_pill_choice(b: Button, selected: bool) -> void:
	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = COLOR_FOREST_GREEN if selected else Color("#5e361a")
	normal_sb.border_color = Color("#e4b348") if selected else COLOR_GOLD_BORDER
	normal_sb.set_border_width_all(1)
	normal_sb.set_corner_radius_all(3)
	var hover_sb := normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = normal_sb.bg_color.lightened(0.10)
	var press_sb := normal_sb.duplicate() as StyleBoxFlat
	press_sb.bg_color = normal_sb.bg_color.darkened(0.12)
	b.add_theme_stylebox_override("normal", normal_sb)
	b.add_theme_stylebox_override("hover", hover_sb)
	b.add_theme_stylebox_override("focus", hover_sb)
	b.add_theme_stylebox_override("pressed", press_sb)
	b.add_theme_color_override("font_color", Color("#fff5d8") if selected else COLOR_CREAM_TEXT)
	b.add_theme_color_override("font_hover_color", Color("#ffffff"))
	b.add_theme_color_override("font_focus_color", Color("#ffffff"))


func select_tab(idx: int) -> void:
	_current_tab = clampi(idx, 0, _tab_pages.size() - 1)
	for i: int in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _current_tab)
	_refresh_tab_visuals()


func _refresh_values() -> void:
	var sm := _get_settings()
	if not sm:
		return
	var mv := float(sm.get("master_volume"))
	var bv := float(sm.get("bgm_volume"))
	var sv := float(sm.get("sfx_volume"))
	_master_sl.set_value_no_signal(mv)
	_master_val.text = "%d%%" % int(round(mv * 100.0))
	_bgm_sl.set_value_no_signal(bv)
	_bgm_val.text = "%d%%" % int(round(bv * 100.0))
	_sfx_sl.set_value_no_signal(sv)
	_sfx_val.text = "%d%%" % int(round(sv * 100.0))

	_fullscreen_toggle.set_state_no_signal(bool(sm.get("fullscreen")))
	_vsync_toggle.set_state_no_signal(bool(sm.get("vsync")))
	_reduced_motion_toggle.set_state_no_signal(bool(sm.get("reduced_motion")))
	_tutorials_toggle.set_state_no_signal(bool(sm.get("show_tutorials")))

	var cur_spd := str(sm.get("text_speed"))
	for spd_id: String in _text_speed_btns.keys():
		var pb := _text_speed_btns[spd_id] as Button
		_style_pill_choice(pb, spd_id == cur_spd)


func _sync_layout_bounds(in_game: bool) -> void:
	if in_game:
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2.ZERO
		size = Vector2(640, 360)
		_blur_dim_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_blur_dim_rect.position = Vector2.ZERO
		_blur_dim_rect.size = Vector2(640, 360)
		_stage.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_stage.position = Vector2.ZERO
		_stage.size = Vector2(640, 360)
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_blur_dim_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_stage.offset_left = -320
		_stage.offset_top = -180
		_stage.offset_right = 320
		_stage.offset_bottom = 180


func open_settings_only() -> void:
	_sync_layout_bounds(false)
	var has_menu_bg := get_parent() != null and get_parent().find_child("MainMenuBackground", true, false) != null
	if _fallback_bg:
		_fallback_bg.visible = not has_menu_bg
	_refresh_values()
	select_tab(0)
	visible = true
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	if not _tab_btns.is_empty():
		_tab_btns[0].grab_focus()
	_suppress_hover_sfx = prev_sup


func open_ingame_settings() -> void:
	_sync_layout_bounds(true)
	if _fallback_bg:
		_fallback_bg.visible = false
	_refresh_values()
	select_tab(0)
	visible = true
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	if not _tab_btns.is_empty():
		_tab_btns[0].grab_focus()
	_suppress_hover_sfx = prev_sup


func open_modal() -> void:
	open_settings_only()


func close_modal() -> void:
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
		close_modal()


func _get_settings() -> Node:
	return get_tree().root.get_node_or_null("SettingsManager")
