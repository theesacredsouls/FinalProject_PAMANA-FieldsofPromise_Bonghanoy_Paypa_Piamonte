extends Control
class_name QuitConfirmDialog
## PAMANA — Heritage & Harvest V2.0 Quit Confirmation Modal
## Features the ornate Heritage quit parchment frame, mipmapped Quit & Stay sprite buttons,
## bundled Heritage Serif typography, a two-step exit confirmation prompt, and dual layout
## bounds supporting both Main Menu and zero-sized in-game HUD overlays.

signal quit_confirmed
signal stay_requested

const Q_DIR := "res://art/quit_ui/"
const FONT_DIR := "res://art/fonts/"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_BODY := Color("#4b2f1a")
const COLOR_WARN_CRIMSON := Color("#7a221a")
const COLOR_GOLD_LINE := Color(0.71, 0.52, 0.18, 0.85)
const COLOR_DIVIDER_FILL := Color("#d7a948")

const BACKDROP_BLUR_DIM_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 5.0) = 1.6;
uniform vec4 dim_color : source_color = vec4(0.04, 0.07, 0.05, 0.42);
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
	## Thin Heritage golden rule with centered diamond ornament.
	func _init() -> void:
		custom_minimum_size = Vector2(200, 5)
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


var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _tex_cache: Dictionary = {}

var _blur_scrim: ColorRect
var _stage: Control
var _panel_rect: TextureRect
var _heading_lbl: Label
var _body_rtl: RichTextLabel
var _quit_btn: Button
var _stay_btn: Button
var _button_visuals: Dictionary = {}
var _suppress_hover_sfx: bool = true

var _confirm_step: int = 0
var _in_game_mode: bool = false


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 24
	_load_assets()
	_build_ui()
	_suppress_hover_sfx = false


func _load_tex(fname: String) -> Texture2D:
	if _tex_cache.has(fname):
		return _tex_cache[fname] as Texture2D
	var tex := PamanaUITheme.load_tex(Q_DIR + fname)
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
		"quit_panel.png",
		"quit_normal.png",
		"quit_hover.png",
		"stay_normal.png",
		"stay_hover.png",
	]:
		_load_tex(fname)


func _build_ui() -> void:
	_blur_scrim = ColorRect.new()
	_blur_scrim.name = "QuitBlurScrim"
	_blur_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blur_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = BACKDROP_BLUR_DIM_SHADER
	sm.shader = sh
	sm.set_shader_parameter("blur_radius", 1.6)
	sm.set_shader_parameter("dim_color", Color(0.04, 0.07, 0.05, 0.42))
	_blur_scrim.material = sm
	add_child(_blur_scrim)

	_stage = Control.new()
	_stage.name = "QuitStage"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage.offset_left = -320
	_stage.offset_top = -180
	_stage.offset_right = 320
	_stage.offset_bottom = 180
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# Ornate Heritage Quit Panel (960x402 ar=2.3881 -> 362x152 centered at x=139, y=104)
	_panel_rect = TextureRect.new()
	_panel_rect.name = "QuitPanelBg"
	_panel_rect.position = Vector2(139, 104)
	_panel_rect.size = Vector2(362, 152)
	_panel_rect.texture = _load_tex("quit_panel.png")
	_panel_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_panel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_panel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_panel_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.add_child(_panel_rect)

	_heading_lbl = Label.new()
	_heading_lbl.name = "QuitHeadingLabel"
	_heading_lbl.position = Vector2(26, 39)
	_heading_lbl.size = Vector2(310, 17)
	_heading_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_heading_lbl.add_theme_font_override("font", _font_bold)
	_heading_lbl.add_theme_font_size_override("font_size", 13)
	_heading_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	_heading_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_rect.add_child(_heading_lbl)

	var divider := GoldDiamondDivider.new()
	divider.position = Vector2(81, 58)
	divider.size = Vector2(200, 5)
	_panel_rect.add_child(divider)

	_body_rtl = RichTextLabel.new()
	_body_rtl.name = "QuitBodyLabel"
	_body_rtl.position = Vector2(29, 65)
	_body_rtl.size = Vector2(304, 30)
	_body_rtl.bbcode_enabled = true
	_body_rtl.fit_content = true
	_body_rtl.scroll_active = false
	_body_rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_rtl.add_theme_font_override("normal_font", _font_regular)
	_body_rtl.add_theme_font_override("bold_font", _font_bold)
	_body_rtl.add_theme_font_override("italics_font", _font_italic)
	_body_rtl.add_theme_font_override("bold_italics_font", _font_bold)
	_body_rtl.add_theme_font_size_override("normal_font_size", 9)
	_body_rtl.add_theme_font_size_override("bold_font_size", 9)
	_body_rtl.add_theme_font_size_override("italics_font_size", 9)
	_body_rtl.add_theme_font_size_override("bold_italics_font_size", 9)
	_body_rtl.add_theme_color_override("default_color", COLOR_WALNUT_BODY)
	_body_rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_rect.add_child(_body_rtl)

	_quit_btn = _make_sprite_button(
		_panel_rect, "QuitConfirmBtn",
		Vector2(57, 100), Vector2(115, 30),
		_load_tex("quit_normal.png"), _load_tex("quit_hover.png"),
		_on_quit_btn_pressed
	)
	_stay_btn = _make_sprite_button(
		_panel_rect, "StayConfirmBtn",
		Vector2(190, 100), Vector2(115, 30),
		_load_tex("stay_normal.png"), _load_tex("stay_hover.png"),
		_on_stay_btn_pressed
	)

	_quit_btn.focus_neighbor_right = _stay_btn.get_path()
	_quit_btn.focus_neighbor_left = _stay_btn.get_path()
	_stay_btn.focus_neighbor_left = _quit_btn.get_path()
	_stay_btn.focus_neighbor_right = _quit_btn.get_path()
	_apply_step_text()


func _make_sprite_button(
	parent: Node,
	name_str: String,
	pos: Vector2,
	sz: Vector2,
	normal_tex: Texture2D,
	hover_tex: Texture2D,
	cb: Callable
) -> Button:
	var b := Button.new()
	b.name = name_str
	b.text = ""
	b.flat = true
	b.position = pos
	b.size = sz
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)

	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sprite.texture = normal_tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sprite)

	_button_visuals[b] = {
		"sprite": sprite,
		"normal": normal_tex,
		"hover": hover_tex,
	}

	b.pressed.connect(func():
		if cb.is_valid():
			cb.call()
	)
	b.mouse_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_button_visual(b)
	)
	b.mouse_exited.connect(func(): _refresh_button_visual(b))
	b.focus_entered.connect(func():
		if not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_refresh_button_visual(b)
	)
	b.focus_exited.connect(func(): _refresh_button_visual(b))
	b.button_down.connect(func(): _refresh_button_visual(b))
	b.button_up.connect(func(): _refresh_button_visual(b))

	parent.add_child(b)
	return b


func _refresh_button_visual(b: Button) -> void:
	if not b or not _button_visuals.has(b):
		return
	var info := _button_visuals[b] as Dictionary
	var sprite := info["sprite"] as TextureRect
	var n_tex := info["normal"] as Texture2D
	var h_tex := info["hover"] as Texture2D
	if b.button_pressed:
		sprite.texture = h_tex
		sprite.modulate = Color(0.92, 0.90, 0.86, 1.0)
	elif b.is_hovered() or b.has_focus():
		sprite.texture = h_tex
		sprite.modulate = Color.WHITE
	else:
		sprite.texture = n_tex
		sprite.modulate = Color.WHITE


func _refresh_all_visuals() -> void:
	_refresh_button_visual(_quit_btn)
	_refresh_button_visual(_stay_btn)


func _sync_layout_bounds(in_game: bool) -> void:
	var use_fixed := in_game or (get_parent() is Control and (get_parent() as Control).size == Vector2.ZERO)
	if use_fixed:
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2.ZERO
		size = Vector2(640, 360)
		_blur_scrim.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_blur_scrim.position = Vector2.ZERO
		_blur_scrim.size = Vector2(640, 360)
		_stage.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_stage.position = Vector2.ZERO
		_stage.size = Vector2(640, 360)
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_blur_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_stage.offset_left = -320
		_stage.offset_top = -180
		_stage.offset_right = 320
		_stage.offset_bottom = 180


func _apply_step_text() -> void:
	if _confirm_step == 0:
		_heading_lbl.text = "Leave Barangay Masigla?"
		_heading_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
		if _in_game_mode:
			_body_rtl.text = "[center]Are you sure you want to quit [i][b][color=#234d26]PAMANA: Fields of Promise[/color][/b][/i]?\n[color=#6b4b2a][i]Any unsaved progress since your last save will be lost.[/i][/color][/center]"
		else:
			_body_rtl.text = "[center]Are you sure you want to quit [i][b][color=#234d26]PAMANA: Fields of Promise[/color][/b][/i]?\n[color=#6b4b2a][i]Your saved journeys remain safe in your journal.[/i][/color][/center]"
	else:
		_heading_lbl.text = "Confirm Exit Game"
		_heading_lbl.add_theme_color_override("font_color", COLOR_WARN_CRIMSON)
		if _in_game_mode:
			_body_rtl.text = "[center]Final confirmation: exit [i][b][color=#234d26]PAMANA[/color][/b][/i] without saving?\n[color=#7a221a][b]Click Quit again to exit, or Stay to cancel.[/b][/color][/center]"
		else:
			_body_rtl.text = "[center]Final confirmation: close [i][b][color=#234d26]PAMANA: Fields of Promise[/color][/b][/i]?\n[color=#7a221a][b]Click Quit again to exit, or Stay to cancel.[/b][/color][/center]"


func _on_quit_btn_pressed() -> void:
	if _confirm_step == 0:
		PamanaUITheme.play_sfx("click")
		_confirm_step = 1
		_apply_step_text()
		var prev_sup := _suppress_hover_sfx
		_suppress_hover_sfx = true
		if _stay_btn:
			_stay_btn.grab_focus()
		_refresh_all_visuals()
		_suppress_hover_sfx = prev_sup
		return
	PamanaUITheme.play_sfx("confirm")
	quit_confirmed.emit()


func _on_stay_btn_pressed() -> void:
	PamanaUITheme.play_sfx("close")
	_confirm_step = 0
	stay_requested.emit()


func open_dialog(in_game: bool = false) -> void:
	_in_game_mode = in_game
	_confirm_step = 0
	_sync_layout_bounds(in_game)
	_apply_step_text()
	visible = true
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	if _stay_btn:
		_stay_btn.grab_focus()
	_refresh_all_visuals()
	_suppress_hover_sfx = prev_sup


func close_dialog() -> void:
	_confirm_step = 0
	visible = false


func get_confirm_step() -> int:
	return _confirm_step


func get_stay_button() -> Button:
	return _stay_btn


func get_quit_button() -> Button:
	return _quit_btn


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		PamanaUITheme.play_sfx("close")
		_confirm_step = 0
		stay_requested.emit()
