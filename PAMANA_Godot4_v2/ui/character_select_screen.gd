extends Control
class_name CharacterSelectScreen
## PAMANA — New Journey Screen V3.0 (Protagonist Selection & Editable Naming)
## Uses the 16 clean V3.0 RGBA Heritage & Harvest assets framed over a subtly blurred
## and gently dimmed countryside backdrop, preserving full selection, validation, and navigation logic.

signal confirmed(gender: String, player_name: String)
signal cancelled

const NJ_DIR := "res://art/new_journey_ui/"
const C04_BG := "res://art/menu_bg/foundation/clean_landscape_foundation.png"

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

var _selected_gender: String = "male"
var _is_new_game_flow: bool = true

var _fallback_bg: TextureRect
var _blur_dim_rect: ColorRect
var _content_root: Control

var _header_banner: TextureRect
var _title_lbl: Label

var _male_card_rect: TextureRect
var _female_card_rect: TextureRect
var _male_card_frame: TextureRect
var _female_card_frame: TextureRect
var _male_portrait: TextureRect
var _female_portrait: TextureRect

var _male_btn: Button
var _female_btn: Button
var _naming_heading: TextureRect
var _naming_panel: TextureRect
var _naming_field_bg: TextureRect
var _name_edit: LineEdit
var _error_pill: PanelContainer
var _error_lbl: Label
var _confirm_btn: Button
var _back_btn: Button

var _card_textures: Dictionary = {}
var _button_visuals: Dictionary = {}
var _hovered_card_gender: String = ""
var _suppress_hover_sfx: bool = true


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_v3_textures()
	_build_ui()
	_suppress_hover_sfx = false


func _load_v3_textures() -> void:
	_card_textures = {
		"male_normal": PamanaUITheme.load_tex(NJ_DIR + "card_male_normal.png"),
		"male_selected": PamanaUITheme.load_tex(NJ_DIR + "card_male_selected.png"),
		"female_normal": PamanaUITheme.load_tex(NJ_DIR + "card_female_normal.png"),
		"female_selected": PamanaUITheme.load_tex(NJ_DIR + "card_female_selected.png"),
	}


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


func _make_sprite_button(
	parent: Node,
	name_str: String,
	pos: Vector2,
	sz: Vector2,
	normal_tex: Texture2D,
	hover_tex: Texture2D,
	disabled_tex: Texture2D,
	cb: Callable,
	selected_tex: Texture2D = null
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

	var empty_sb := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty_sb)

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
		"hovered": hover_tex,
		"disabled": disabled_tex if disabled_tex else normal_tex,
		"selected": selected_tex,
		"is_selected": false,
	}

	b.pressed.connect(func():
		if b.disabled:
			return
		PamanaUITheme.play_sfx("click")
		cb.call()
	)
	b.mouse_entered.connect(func():
		if not b.disabled and not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_update_button_visual(b)
	)
	b.mouse_exited.connect(func(): _update_button_visual(b))
	b.focus_entered.connect(func():
		if not b.disabled and not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_update_button_visual(b)
	)
	b.focus_exited.connect(func(): _update_button_visual(b))
	b.button_down.connect(func(): _update_button_visual(b))
	b.button_up.connect(func(): _update_button_visual(b))

	parent.add_child(b)
	return b


func _update_button_visual(b: Button) -> void:
	if not b or not _button_visuals.has(b):
		return
	var info := _button_visuals[b] as Dictionary
	var sprite := info["sprite"] as TextureRect
	var n_tex := info["normal"] as Texture2D
	var h_tex := info["hovered"] as Texture2D
	var d_tex := info["disabled"] as Texture2D
	var s_tex := info["selected"] as Texture2D
	var is_sel := bool(info.get("is_selected", false))

	if b.disabled:
		sprite.texture = d_tex
		sprite.modulate = Color.WHITE
	elif is_sel and s_tex:
		sprite.texture = s_tex
		sprite.modulate = Color.WHITE
	elif b.button_pressed and h_tex:
		sprite.texture = h_tex
		sprite.modulate = Color(0.93, 0.93, 0.90, 1.0)
	elif (b.is_hovered() or b.has_focus()) and h_tex:
		sprite.texture = h_tex
		sprite.modulate = Color.WHITE
	else:
		sprite.texture = n_tex
		sprite.modulate = Color.WHITE


func _build_ui() -> void:
	# Standalone fallback countryside layer (hidden when mounted over live MainMenuBackground)
	_fallback_bg = TextureRect.new()
	_fallback_bg.name = "FallbackBackground"
	_fallback_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fallback_bg.texture = PamanaUITheme.load_tex(C04_BG)
	_fallback_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fallback_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fallback_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fallback_bg.visible = false
	add_child(_fallback_bg)

	# Slight blur + gentle dim overlay separating foreground UI hierarchy from countryside scenery
	_blur_dim_rect = ColorRect.new()
	_blur_dim_rect.name = "BackdropBlurDim"
	_blur_dim_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blur_dim_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var blur_shader := Shader.new()
	blur_shader.code = BACKDROP_BLUR_DIM_SHADER
	var blur_mat := ShaderMaterial.new()
	blur_mat.shader = blur_shader
	blur_mat.set_shader_parameter("blur_radius", 1.9)
	blur_mat.set_shader_parameter("dim_color", Color(0.05, 0.09, 0.07, 0.22))
	_blur_dim_rect.material = blur_mat
	add_child(_blur_dim_rect)

	# Responsive dead-centered 640x360 composition root
	_content_root = Control.new()
	_content_root.name = "NewJourneyContent"
	_content_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_content_root.offset_left = -320.0
	_content_root.offset_right = 320.0
	_content_root.offset_top = -180.0
	_content_root.offset_bottom = 180.0
	_content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content_root)

	# 1. NJ-01 Header Banner ("New Journey") — centered top
	_header_banner = _make_prop_rect(
		_content_root,
		"NewJourneyHeader",
		PamanaUITheme.load_tex(NJ_DIR + "header_new_journey.png"),
		Vector2(250.5, 2),
		Vector2(139, 38)
	)

	# Clean subtitle cleanly seated beneath the header banner with soft emerald drop shadow
	_title_lbl = Label.new()
	_title_lbl.name = "SubtitleLabel"
	_title_lbl.position = Vector2(200, 40)
	_title_lbl.size = Vector2(240, 14)
	_title_lbl.text = "Choose Your Protagonist"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 8)
	_title_lbl.add_theme_color_override("font_color", Color("#fbf0d6"))
	_title_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.11, 0.08, 0.92))
	_title_lbl.add_theme_constant_override("outline_size", 2)
	_title_lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.05, 0.03, 0.72))
	_title_lbl.add_theme_constant_override("shadow_offset_x", 0)
	_title_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_content_root.add_child(_title_lbl)

	# 2. NJ-02 Protagonist Selection Cards (110x161, 32px gap) + NJ-03 Embedded Select/Selected Buttons
	var male_pair := _make_character_card(Vector2(194, 54), "male")
	_male_card_rect = male_pair["card_rect"] as TextureRect
	_male_card_frame = _male_card_rect
	_male_portrait = _male_card_rect
	_male_btn = male_pair["btn"] as Button

	var female_pair := _make_character_card(Vector2(336, 54), "female")
	_female_card_rect = female_pair["card_rect"] as TextureRect
	_female_card_frame = _female_card_rect
	_female_portrait = _female_card_rect
	_female_btn = female_pair["btn"] as Button

	# 3. NJ-04 Bold Scaled Character Naming Heading + Panel Frame + Compact Input Field Box
	_naming_heading = _make_prop_rect(
		_content_root,
		"CharacterNameHeading",
		PamanaUITheme.load_tex(NJ_DIR + "heading_character_name.png"),
		Vector2(258, 219),
		Vector2(124, 30)
	)

	_naming_panel = _make_prop_rect(
		_content_root,
		"NamingPanelFrame",
		PamanaUITheme.load_tex(NJ_DIR + "naming_panel_frame.png"),
		Vector2(186, 250),
		Vector2(268, 69)
	)

	# Scaled smaller (154x30) to fit strictly inside the panel's clear dark-green interior
	_naming_field_bg = _make_prop_rect(
		_content_root,
		"NamingFieldBox",
		PamanaUITheme.load_tex(NJ_DIR + "naming_field_box.png"),
		Vector2(243, 272),
		Vector2(154, 30)
	)

	# Native Godot editable LineEdit centered horizontally & vertically inside NamingFieldBox
	_name_edit = LineEdit.new()
	_name_edit.name = "CharacterNameEdit"
	_name_edit.max_length = 18
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_edit.placeholder_text = "Enter your name..."
	_name_edit.caret_blink = true
	_name_edit.focus_mode = Control.FOCUS_ALL
	var empty_le := StyleBoxEmpty.new()
	empty_le.content_margin_left = 4
	empty_le.content_margin_right = 4
	empty_le.content_margin_top = 0
	empty_le.content_margin_bottom = 0
	_name_edit.add_theme_stylebox_override("normal", empty_le)
	_name_edit.add_theme_stylebox_override("focus", empty_le)
	_name_edit.add_theme_stylebox_override("read_only", empty_le)
	_name_edit.add_theme_font_size_override("font_size", 10)
	_name_edit.add_theme_color_override("font_color", Color("#3b2314"))
	_name_edit.add_theme_color_override("font_selected_color", Color("#24140a"))
	_name_edit.add_theme_color_override("font_placeholder_color", Color(0.45, 0.34, 0.22, 0.72))
	_name_edit.add_theme_color_override("caret_color", Color("#5e3612"))
	_name_edit.add_theme_color_override("selection_color", Color(0.84, 0.65, 0.28, 0.42))
	_name_edit.text_changed.connect(_on_name_changed)
	_name_edit.text_submitted.connect(func(_t: String): _on_confirm())
	_content_root.add_child(_name_edit)
	var edit_min_h := _name_edit.get_combined_minimum_size().y
	var box_cy := _naming_field_bg.position.y + _naming_field_bg.size.y * 0.509
	_name_edit.position = Vector2(254.0, roundf(box_cy - edit_min_h * 0.5))
	_name_edit.size = Vector2(132.0, edit_min_h)

	# Crisp heritage validation pill centered strictly in the gap between panel & action bar
	_error_pill = PanelContainer.new()
	_error_pill.name = "NameValidationPill"
	_error_pill.z_index = 5
	_error_pill.visible = false
	_error_pill.position = Vector2(250, 315)
	_error_pill.size = Vector2(140, 14)
	_error_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_error_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.32, 0.08, 0.08, 0.92)
	pill_sb.border_color = Color("#d69b3a")
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(3)
	pill_sb.content_margin_left = 8
	pill_sb.content_margin_right = 8
	pill_sb.content_margin_top = 1
	pill_sb.content_margin_bottom = 1
	_error_pill.add_theme_stylebox_override("panel", pill_sb)
	_content_root.add_child(_error_pill)

	_error_lbl = Label.new()
	_error_lbl.name = "NameValidationError"
	_error_lbl.text = "Please enter a character name."
	_error_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_error_lbl.visible = false
	_error_lbl.add_theme_font_size_override("font_size", 7)
	_error_lbl.add_theme_color_override("font_color", Color("#fff1e8"))
	_error_pill.add_child(_error_lbl)

	# 4. NJ-05 Back & Begin Journey Action Buttons (matched 25px height, symmetric around x=320)
	_back_btn = _make_sprite_button(
		_content_root,
		"BackBtn",
		Vector2(200, 331),
		Vector2(94, 25),
		PamanaUITheme.load_tex(NJ_DIR + "btn_back_normal.png"),
		PamanaUITheme.load_tex(NJ_DIR + "btn_back_hover.png"),
		null,
		_on_back
	)

	_confirm_btn = _make_sprite_button(
		_content_root,
		"BeginJourneyBtn",
		Vector2(310, 331),
		Vector2(129, 25),
		PamanaUITheme.load_tex(NJ_DIR + "btn_begin_normal.png"),
		PamanaUITheme.load_tex(NJ_DIR + "btn_begin_hover.png"),
		PamanaUITheme.load_tex(NJ_DIR + "btn_begin_disabled.png"),
		_on_confirm
	)

	# Keyboard & controller navigation ring
	_male_btn.focus_neighbor_right = _female_btn.get_path()
	_male_btn.focus_neighbor_left = _female_btn.get_path()
	_male_btn.focus_neighbor_bottom = _name_edit.get_path()
	_female_btn.focus_neighbor_left = _male_btn.get_path()
	_female_btn.focus_neighbor_right = _male_btn.get_path()
	_female_btn.focus_neighbor_bottom = _name_edit.get_path()
	_name_edit.focus_neighbor_top = _male_btn.get_path()
	_name_edit.focus_neighbor_bottom = _confirm_btn.get_path()
	_back_btn.focus_neighbor_top = _name_edit.get_path()
	_back_btn.focus_neighbor_right = _confirm_btn.get_path()
	_confirm_btn.focus_neighbor_top = _name_edit.get_path()
	_confirm_btn.focus_neighbor_left = _back_btn.get_path()


func _make_character_card(pos: Vector2, gender: String) -> Dictionary:
	var card_root := Control.new()
	card_root.name = "MaleCard" if gender == "male" else "FemaleCard"
	card_root.position = pos
	card_root.size = Vector2(110, 161)
	card_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content_root.add_child(card_root)

	var card_tex_key := "male_selected" if gender == "male" else "female_normal"
	var card_rect := _make_prop_rect(
		card_root,
		"CardArtwork",
		_card_textures.get(card_tex_key) as Texture2D,
		Vector2.ZERO,
		Vector2(110, 161)
	)

	# Invisible clickable area over the upper portrait section so clicking or hovering gives tactile feedback
	var hit := Button.new()
	hit.name = "CardSelectArea"
	hit.text = ""
	hit.flat = true
	hit.position = Vector2(6, 6)
	hit.size = Vector2(98, 115)
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty_hit := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		hit.add_theme_stylebox_override(st, empty_hit)
	hit.pressed.connect(func():
		PamanaUITheme.play_sfx("click")
		select_gender(gender)
	)
	hit.mouse_entered.connect(func():
		_hovered_card_gender = gender
		_refresh_card_modulates()
	)
	hit.mouse_exited.connect(func():
		if _hovered_card_gender == gender:
			_hovered_card_gender = ""
			_refresh_card_modulates()
	)
	card_root.add_child(hit)

	# Select / Selected button dead-centered horizontally & vertically inside card's bottom parchment recess
	var btn := _make_sprite_button(
		card_root,
		"SelectBtn",
		Vector2(22, 125),
		Vector2(66, 15),
		PamanaUITheme.load_tex(NJ_DIR + "btn_select_normal.png"),
		PamanaUITheme.load_tex(NJ_DIR + "btn_select_hover.png"),
		null,
		func(): select_gender(gender),
		PamanaUITheme.load_tex(NJ_DIR + "btn_selected.png")
	)

	return {"root": card_root, "card_rect": card_rect, "btn": btn}


func open_screen(new_game_flow: bool = true) -> void:
	_is_new_game_flow = new_game_flow
	var has_live_bg := (get_parent() != null and get_parent().get("_bg_stage") != null)
	if _fallback_bg:
		_fallback_bg.visible = not has_live_bg
	_hovered_card_gender = ""
	_selected_gender = GameStateManager.mc_gender if GameStateManager else "male"
	_name_edit.text = GameStateManager.mc_name if GameStateManager else "Marco"
	_refresh_selection_ui()
	PamanaUITheme.animate_modal_open(self)
	_name_edit.grab_focus()
	_name_edit.caret_column = _name_edit.text.length()


func close_screen() -> void:
	visible = false


func select_gender(gender: String) -> void:
	var norm := "female" if gender.to_lower() == "female" else "male"
	_selected_gender = norm
	var cur := _name_edit.text.strip_edges()
	if cur.is_empty() or cur == "Marco" or cur == "Lia":
		_name_edit.text = "Lia" if norm == "female" else "Marco"
	_name_edit.caret_column = _name_edit.text.length()
	_refresh_selection_ui()


func _refresh_card_modulates() -> void:
	var is_m := (_selected_gender == "male")
	if _male_card_rect:
		if is_m:
			_male_card_rect.modulate = Color.WHITE
		elif _hovered_card_gender == "male":
			_male_card_rect.modulate = Color(1.04, 1.02, 0.99, 1.0)
		else:
			_male_card_rect.modulate = Color(0.94, 0.95, 0.96, 1.0)
	if _female_card_rect:
		if not is_m:
			_female_card_rect.modulate = Color.WHITE
		elif _hovered_card_gender == "female":
			_female_card_rect.modulate = Color(1.04, 1.02, 0.99, 1.0)
		else:
			_female_card_rect.modulate = Color(0.94, 0.95, 0.96, 1.0)


func _refresh_selection_ui() -> void:
	var is_m := (_selected_gender == "male")
	_male_card_rect.texture = _card_textures["male_selected" if is_m else "male_normal"] as Texture2D
	_female_card_rect.texture = _card_textures["female_selected" if not is_m else "female_normal"] as Texture2D
	_refresh_card_modulates()

	(_button_visuals[_male_btn] as Dictionary)["is_selected"] = is_m
	(_button_visuals[_female_btn] as Dictionary)["is_selected"] = not is_m
	_update_button_visual(_male_btn)
	_update_button_visual(_female_btn)

	_validate_name(_name_edit.text)


func _on_name_changed(new_text: String) -> void:
	_validate_name(new_text)


func _validate_name(raw_name: String) -> bool:
	var trimmed := raw_name.strip_edges()
	if trimmed.is_empty():
		_error_lbl.text = "Please enter a character name."
		_error_lbl.visible = true
		if _error_pill:
			_error_pill.visible = true
		_confirm_btn.disabled = true
		_update_button_visual(_confirm_btn)
		return false
	_error_lbl.text = ""
	_error_lbl.visible = false
	if _error_pill:
		_error_pill.visible = false
	_confirm_btn.disabled = false
	_update_button_visual(_confirm_btn)
	return true


func _on_confirm() -> void:
	if not _validate_name(_name_edit.text):
		return
	var clean_name := _name_edit.text.strip_edges()
	confirmed.emit(_selected_gender, clean_name)


func _on_back() -> void:
	close_screen()
	cancelled.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		PamanaUITheme.play_sfx("click")
		_on_back()
