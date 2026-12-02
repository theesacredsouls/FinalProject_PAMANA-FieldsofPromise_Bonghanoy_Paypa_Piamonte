extends Control
class_name LoadGameScreen
## PAMANA — Load Game Screen V2.0 (Heritage & Harvest V2.0)
## Displays ONLY Journey 1 (Slot 0) and Journey 2 (Slot 1) using the newly prepared
## RGBA Heritage & Harvest V2.0 artwork, bundled Heritage Serif typography, and a
## dedicated Delete Journey? confirmation modal. Preserves Slot 3 and Checkpoint files
## untouched on disk without displaying them on this screen.

signal closed

const LG_DIR := "res://art/load_game_ui/"
const FONT_DIR := "res://art/fonts/"
const FALLBACK_BG := "res://art/menu_bg/foundation/clean_landscape_foundation.png"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_BODY := Color("#472c18")
const COLOR_FOREST_GREEN := Color("#234d26")
const COLOR_EMPTY_SUBTITLE := Color("#6b5036")
const COLOR_DELETE_WARN := Color("#7a221a")
const COLOR_GOLD_ICON := Color("#8a5d1c")
const COLOR_DIVIDER := Color(0.45, 0.31, 0.18, 0.42)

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

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _fallback_bg: TextureRect
var _blur_dim_rect: ColorRect
var _stage: Control

var _main_panel: TextureRect
var _heading_rect: TextureRect
var _close_btn: Button
var _status_pill: PanelContainer
var _status_lbl: Label

var _slot_entries: Array[Dictionary] = []
var _button_visuals: Dictionary = {}

var _delete_overlay: Control
var _delete_panel: TextureRect
var _delete_msg: RichTextLabel
var _delete_cancel_btn: Button
var _delete_confirm_btn: Button
var _pending_delete_slot: int = -1
var _is_deleting: bool = false
var _suppress_hover_sfx: bool = true

var _tex_cache: Dictionary = {}


class HeritageStatIcon extends Control:
	var icon_kind: String = "location"
	var icon_color: Color = Color("#472c18")

	func _init(kind: String = "location", col: Color = Color("#472c18")) -> void:
		icon_kind = kind
		icon_color = col
		custom_minimum_size = Vector2(9, 9)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := icon_color
		match icon_kind:
			"location":
				draw_colored_polygon(PackedVector2Array([Vector2(4.5, 1.0), Vector2(8.0, 4.3), Vector2(1.0, 4.3)]), c)
				draw_rect(Rect2(2.0, 4.3, 5.0, 3.7), c)
				draw_rect(Rect2(3.8, 5.6, 1.4, 2.4), Color("#f0dec0"))
			"day":
				draw_rect(Rect2(1.2, 2.0, 6.6, 5.8), c, false, 1.0)
				draw_rect(Rect2(1.2, 2.0, 6.6, 1.8), c)
				draw_rect(Rect2(2.6, 1.0, 1.0, 1.4), c)
				draw_rect(Rect2(5.4, 1.0, 1.0, 1.4), c)
				draw_rect(Rect2(2.8, 5.0, 1.3, 1.3), c)
				draw_rect(Rect2(4.9, 5.0, 1.3, 1.3), c)
			"level":
				draw_rect(Rect2(1.2, 5.8, 1.8, 2.2), c)
				draw_rect(Rect2(3.6, 4.0, 1.8, 4.0), c)
				draw_rect(Rect2(6.0, 2.0, 1.8, 6.0), c)
				draw_line(Vector2(1.5, 4.5), Vector2(6.5, 1.2), c, 1.0)
			"money":
				draw_circle(Vector2(4.5, 4.8), 3.2, c)
				draw_circle(Vector2(4.5, 4.8), 1.9, Color("#edd8ae"))
				draw_circle(Vector2(4.5, 4.8), 0.9, c)
			"clues":
				draw_arc(Vector2(3.8, 3.8), 2.4, 0.0, TAU, 16, c, 1.2)
				draw_line(Vector2(5.5, 5.5), Vector2(7.9, 7.9), c, 1.4)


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
	var tex := PamanaUITheme.load_tex(LG_DIR + fname)
	_tex_cache[fname] = tex
	return tex


func _load_font_with_fallback(path: String, peso_fallback: FontFile) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if peso_fallback != null:
			f.fallbacks = [peso_fallback]
		return f
	return ThemeDB.fallback_font


func _load_assets() -> void:
	var peso_fb := FontFile.new()
	if peso_fb.load_dynamic_font(FONT_DIR + "heritage_serif_peso_fallback.ttf") != OK:
		peso_fb = null
	_font_regular = _load_font_with_fallback(FONT_DIR + "heritage_serif_regular.ttf", peso_fb)
	_font_bold = _load_font_with_fallback(FONT_DIR + "heritage_serif_bold.ttf", peso_fb)
	_font_italic = _load_font_with_fallback(FONT_DIR + "heritage_serif_italic.ttf", peso_fb)

	for fname: String in [
		"heading_load_game.png", "panel_background.png", "record_panel.png",
		"delete_confirm_panel.png", "btn_cancel.png", "btn_confirm.png",
		"portrait_male.png", "portrait_female.png", "portrait_empty.png",
		"journey_1_normal.png", "journey_1_hover.png", "journey_1_selected.png",
		"journey_2_normal.png", "journey_2_hover.png", "journey_2_selected.png",
		"resume_journey_normal.png", "resume_journey_hover.png", "resume_journey_disabled.png",
		"delete_journey_normal.png", "delete_journey_hover.png", "delete_journey_disabled.png",
		"close_normal.png", "close_hover.png",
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


func _make_sprite_button(
	parent: Node,
	name_str: String,
	pos: Vector2,
	sz: Vector2,
	normal_tex: Texture2D,
	hover_tex: Texture2D,
	disabled_tex: Texture2D,
	cb: Callable,
	slot_idx: int = -1,
	tint_hover: bool = false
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
		"hovered": hover_tex if hover_tex else normal_tex,
		"disabled": disabled_tex if disabled_tex else normal_tex,
		"slot_idx": slot_idx,
		"tint_hover": tint_hover,
	}

	b.pressed.connect(func():
		if b.disabled:
			return
		PamanaUITheme.play_sfx("click")
		cb.call()
	)
	b.mouse_entered.connect(func():
		if not b.disabled:
			if not _suppress_hover_sfx:
				PamanaUITheme.play_sfx("hover")
			if slot_idx >= 0:
				_set_slot_hover(slot_idx, true)
			_update_sprite_button(b)
	)
	b.mouse_exited.connect(func():
		if slot_idx >= 0:
			_set_slot_hover(slot_idx, false)
		_update_sprite_button(b)
	)
	b.focus_entered.connect(func():
		if not b.disabled:
			if not _suppress_hover_sfx:
				PamanaUITheme.play_sfx("hover")
			if slot_idx >= 0:
				_set_slot_focus(slot_idx, true)
			_update_sprite_button(b)
	)
	b.focus_exited.connect(func():
		if slot_idx >= 0:
			_set_slot_focus(slot_idx, false)
		_update_sprite_button(b)
	)
	b.button_down.connect(func(): _update_sprite_button(b))
	b.button_up.connect(func(): _update_sprite_button(b))

	parent.add_child(b)
	return b


func _update_sprite_button(b: Button) -> void:
	if not _button_visuals.has(b):
		return
	var info := _button_visuals[b] as Dictionary
	var sprite := info["sprite"] as TextureRect
	var use_tint := bool(info.get("tint_hover", false))
	if b.disabled:
		sprite.texture = info["disabled"] as Texture2D
		sprite.modulate = Color(0.86, 0.85, 0.82, 0.92) if use_tint else Color.WHITE
	elif b.button_pressed:
		sprite.texture = info["hovered"] as Texture2D
		sprite.modulate = Color(0.91, 0.89, 0.86, 1.0)
	elif b.is_hovered() or b.has_focus():
		sprite.texture = info["hovered"] as Texture2D
		sprite.modulate = Color(1.07, 1.05, 1.01, 1.0) if use_tint else Color.WHITE
	else:
		sprite.texture = info["normal"] as Texture2D
		sprite.modulate = Color.WHITE


func _set_slot_hover(slot_idx: int, hovering: bool) -> void:
	if slot_idx < 0 or slot_idx >= _slot_entries.size():
		return
	var entry := _slot_entries[slot_idx]
	entry["hovered"] = hovering
	_refresh_badge_state(slot_idx)


func _set_slot_focus(slot_idx: int, focused: bool) -> void:
	if slot_idx < 0 or slot_idx >= _slot_entries.size():
		return
	var entry := _slot_entries[slot_idx]
	entry["focused"] = focused
	_refresh_badge_state(slot_idx)


func _refresh_badge_state(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _slot_entries.size():
		return
	var entry := _slot_entries[slot_idx]
	var badge := entry["badge"] as TextureRect
	var jnum := slot_idx + 1
	var is_pending := (_delete_overlay != null and _delete_overlay.visible and _pending_delete_slot == slot_idx)
	var is_selected := is_pending or bool(entry.get("focused", false))
	var is_hovered := bool(entry.get("hovered", false))
	if is_selected:
		badge.texture = _load_tex("journey_%d_selected.png" % jnum)
	elif is_hovered:
		badge.texture = _load_tex("journey_%d_hover.png" % jnum)
	else:
		badge.texture = _load_tex("journey_%d_normal.png" % jnum)


func _build_ui() -> void:
	# Fallback backdrop if tested outside MainMenu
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

	# Soft countryside screen-space blur + gentle dim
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
	_stage.name = "LoadGameStage"
	_stage.set_anchors_preset(Control.PRESET_CENTER)
	_stage.offset_left = -320
	_stage.offset_top = -180
	_stage.offset_right = 320
	_stage.offset_bottom = 180
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# Main Heritage Journal background panel (ar=1.6555 -> 536x324)
	_main_panel = _make_prop_rect(
		_stage, "MainJournalPanel",
		_load_tex("panel_background.png"),
		Vector2(52, 22), Vector2(536, 324)
	)

	# C1 Load Game heading banner sitting atop upper border (ar=3.1597 -> 228x72)
	_heading_rect = _make_prop_rect(
		_stage, "LoadGameHeading",
		_load_tex("heading_load_game.png"),
		Vector2(206, 2), Vector2(228, 72)
	)

	# Build ONLY Journey 1 (slot 0) and Journey 2 (slot 1)
	_slot_entries.clear()
	var slot_positions: Array[Vector2] = [Vector2(134, 70), Vector2(134, 194)]
	for i: int in range(2):
		var rec := _build_record_panel(i, slot_positions[i])
		_slot_entries.append(rec)

	# Bottom center Close button (ar=2.9538 -> 88x30)
	_close_btn = _make_sprite_button(
		_stage, "CloseButton",
		Vector2(276, 321), Vector2(88, 30),
		_load_tex("close_normal.png"),
		_load_tex("close_hover.png"),
		_load_tex("close_normal.png"),
		func(): close_modal()
	)

	# Compact subtle error pill (hidden unless a filesystem error actually occurs)
	_status_pill = PanelContainer.new()
	_status_pill.name = "StatusErrorPill"
	_status_pill.position = Vector2(160, 345)
	_status_pill.size = Vector2(320, 14)
	var err_sb := StyleBoxFlat.new()
	err_sb.bg_color = Color(0.24, 0.08, 0.06, 0.90)
	err_sb.border_color = Color(0.75, 0.42, 0.25, 0.85)
	err_sb.set_border_width_all(1)
	err_sb.set_corner_radius_all(5)
	err_sb.set_content_margin_all(2)
	_status_pill.add_theme_stylebox_override("panel", err_sb)
	_status_pill.visible = false
	_status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_status_pill)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_override("font", _font_regular)
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", Color("#ffebd6"))
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_pill.add_child(_status_lbl)

	_build_delete_modal()
	_wire_focus_chain()


func _make_stat_cell(kind: String, text_color: Color) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ic_wrap := CenterContainer.new()
	ic_wrap.custom_minimum_size = Vector2(9, 11)
	ic_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := HeritageStatIcon.new(kind, COLOR_GOLD_ICON if kind == "money" else text_color)
	ic_wrap.add_child(ic)
	row.add_child(ic_wrap)

	var lbl := Label.new()
	lbl.add_theme_font_override("font", _font_regular)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", text_color)
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lbl)

	return {"row": row, "label": lbl}


func _build_record_panel(slot_idx: int, pos: Vector2) -> Dictionary:
	# record_panel.png ar=3.0284 -> 372x123
	var panel := TextureRect.new()
	panel.name = "RecordSlot%d" % slot_idx
	panel.position = pos
	panel.size = Vector2(372, 123)
	panel.texture = _load_tex("record_panel.png")
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(panel)

	# Upper-left Journey N badge (ar=3.3725 -> 84x25)
	var badge := _make_prop_rect(
		panel, "JourneyBadge%d" % (slot_idx + 1),
		_load_tex("journey_%d_normal.png" % (slot_idx + 1)),
		Vector2(16, 2), Vector2(84, 25)
	)

	# Left framed portrait (ar=1.0130 -> 66x65)
	var portrait := _make_prop_rect(
		panel, "Portrait%d" % slot_idx,
		_load_tex("portrait_empty.png"),
		Vector2(21, 37), Vector2(66, 65)
	)

	# Center dynamic heritage serif info container strictly clear of upper 'Saved Journey' crest
	var info_area := Control.new()
	info_area.name = "InfoArea%d" % slot_idx
	info_area.position = Vector2(98, 42)
	info_area.size = Vector2(142, 60)
	info_area.clip_contents = true
	info_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(info_area)

	# Occupied state container
	var occ_box := VBoxContainer.new()
	occ_box.name = "OccupiedBox"
	occ_box.position = Vector2(0, 0)
	occ_box.size = Vector2(142, 60)
	occ_box.add_theme_constant_override("separation", 1)
	occ_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_area.add_child(occ_box)

	var name_lbl := Label.new()
	name_lbl.name = "CharacterNameLabel"
	name_lbl.add_theme_font_override("font", _font_bold)
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	occ_box.add_child(name_lbl)

	var loc_row := HBoxContainer.new()
	loc_row.add_theme_constant_override("separation", 4)
	loc_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	occ_box.add_child(loc_row)

	var loc_ic_wrap := CenterContainer.new()
	loc_ic_wrap.custom_minimum_size = Vector2(9, 12)
	loc_ic_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_ic_wrap.add_child(HeritageStatIcon.new("location", COLOR_FOREST_GREEN))
	loc_row.add_child(loc_ic_wrap)

	var loc_lbl := Label.new()
	loc_lbl.name = "LocationLabel"
	loc_lbl.add_theme_font_override("font", _font_italic)
	loc_lbl.add_theme_font_size_override("font_size", 9)
	loc_lbl.add_theme_color_override("font_color", COLOR_FOREST_GREEN)
	loc_lbl.clip_text = true
	loc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	loc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_row.add_child(loc_lbl)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 1)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	occ_box.add_child(spacer)

	# Clean 2x2 aligned stats grid
	var stats_r1 := HBoxContainer.new()
	stats_r1.add_theme_constant_override("separation", 5)
	stats_r1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	occ_box.add_child(stats_r1)
	var c_day := _make_stat_cell("day", COLOR_WALNUT_BODY)
	var c_lvl := _make_stat_cell("level", COLOR_WALNUT_BODY)
	var div1 := ColorRect.new()
	div1.custom_minimum_size = Vector2(1, 10)
	div1.color = COLOR_DIVIDER
	div1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_r1.add_child(c_day["row"] as Control)
	stats_r1.add_child(div1)
	stats_r1.add_child(c_lvl["row"] as Control)

	var stats_r2 := HBoxContainer.new()
	stats_r2.add_theme_constant_override("separation", 5)
	stats_r2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	occ_box.add_child(stats_r2)
	var c_money := _make_stat_cell("money", COLOR_WALNUT_BODY)
	var c_clues := _make_stat_cell("clues", COLOR_WALNUT_BODY)
	var div2 := ColorRect.new()
	div2.custom_minimum_size = Vector2(1, 10)
	div2.color = COLOR_DIVIDER
	div2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_r2.add_child(c_money["row"] as Control)
	stats_r2.add_child(div2)
	stats_r2.add_child(c_clues["row"] as Control)

	# Empty state container
	var empty_box := CenterContainer.new()
	empty_box.name = "EmptyBox"
	empty_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	empty_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_area.add_child(empty_box)

	var empty_col := VBoxContainer.new()
	empty_col.custom_minimum_size = Vector2(140, 0)
	empty_col.add_theme_constant_override("separation", 3)
	empty_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_box.add_child(empty_col)

	var empty_title := Label.new()
	empty_title.name = "EmptyTitleLabel"
	empty_title.text = "An Unwritten Journey"
	empty_title.add_theme_font_override("font", _font_bold)
	empty_title.add_theme_font_size_override("font_size", 11)
	empty_title.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	empty_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_col.add_child(empty_title)

	var empty_sub := Label.new()
	empty_sub.name = "EmptySubtitleLabel"
	empty_sub.text = "No saved journey in this slot."
	empty_sub.add_theme_font_override("font", _font_italic)
	empty_sub.add_theme_font_size_override("font_size", 8)
	empty_sub.add_theme_color_override("font_color", COLOR_EMPTY_SUBTITLE)
	empty_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_col.add_child(empty_sub)

	# Right action buttons inside record panel (strictly inside compartment)
	# Resume Journey (ar=3.9541 -> 103x26), Delete Journey (ar=3.2338 -> 103x32)
	var resume_btn := _make_sprite_button(
		panel, "ResumeButton%d" % slot_idx,
		Vector2(244, 42), Vector2(103, 26),
		_load_tex("resume_journey_normal.png"),
		_load_tex("resume_journey_hover.png"),
		_load_tex("resume_journey_disabled.png"),
		func(): _on_resume_pressed(slot_idx),
		slot_idx
	)

	var delete_btn := _make_sprite_button(
		panel, "DeleteButton%d" % slot_idx,
		Vector2(244, 70), Vector2(103, 32),
		_load_tex("delete_journey_normal.png"),
		_load_tex("delete_journey_hover.png"),
		_load_tex("delete_journey_disabled.png"),
		func(): _on_delete_requested(slot_idx),
		slot_idx
	)

	return {
		"slot_idx": slot_idx,
		"panel": panel,
		"badge": badge,
		"portrait": portrait,
		"occ_box": occ_box,
		"empty_box": empty_box,
		"name_lbl": name_lbl,
		"loc_lbl": loc_lbl,
		"day_lbl": c_day["label"],
		"lvl_lbl": c_lvl["label"],
		"money_lbl": c_money["label"],
		"clues_lbl": c_clues["label"],
		"resume_btn": resume_btn,
		"delete_btn": delete_btn,
		"hovered": false,
		"focused": false,
	}


func _build_delete_modal() -> void:
	_delete_overlay = Control.new()
	_delete_overlay.name = "DeleteConfirmOverlay"
	_delete_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_delete_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_delete_overlay.z_index = 40
	_delete_overlay.visible = false
	add_child(_delete_overlay)

	var scrim := ColorRect.new()
	scrim.name = "DeleteScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.05, 0.04, 0.58)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_delete_overlay.add_child(scrim)

	var modal_stage := Control.new()
	modal_stage.name = "DeleteModalStage"
	modal_stage.set_anchors_preset(Control.PRESET_CENTER)
	modal_stage.offset_left = -320
	modal_stage.offset_top = -180
	modal_stage.offset_right = 320
	modal_stage.offset_bottom = 180
	modal_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_delete_overlay.add_child(modal_stage)

	# Delete Confirmation Panel (ar=1.4118 -> 340x241, centered at (150, 58))
	_delete_panel = _make_prop_rect(
		modal_stage, "DeleteConfirmPanel",
		_load_tex("delete_confirm_panel.png"),
		Vector2(150, 58), Vector2(340, 241)
	)
	_delete_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	# Centered confirmation text strictly between top and bottom wheat dividers
	var msg_center := CenterContainer.new()
	msg_center.position = Vector2(40, 96)
	msg_center.size = Vector2(260, 76)
	msg_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_delete_panel.add_child(msg_center)

	_delete_msg = RichTextLabel.new()
	_delete_msg.name = "DeleteConfirmMessage"
	_delete_msg.bbcode_enabled = true
	_delete_msg.fit_content = true
	_delete_msg.scroll_active = false
	_delete_msg.custom_minimum_size = Vector2(256, 0)
	_delete_msg.add_theme_font_override("normal_font", _font_regular)
	_delete_msg.add_theme_font_override("bold_font", _font_bold)
	_delete_msg.add_theme_font_override("italics_font", _font_italic)
	_delete_msg.add_theme_font_size_override("normal_font_size", 9)
	_delete_msg.add_theme_font_size_override("bold_font_size", 9)
	_delete_msg.add_theme_font_size_override("italics_font_size", 9)
	_delete_msg.add_theme_color_override("default_color", COLOR_WALNUT_DARK)
	_delete_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	msg_center.add_child(_delete_msg)

	# Cancel (ar=3.1906 -> 96x30) and Confirm (ar=3.2400 -> 97x30) aligned horizontally around bottom emerald gem
	_delete_cancel_btn = _make_sprite_button(
		_delete_panel, "DeleteCancelButton",
		Vector2(54, 188), Vector2(96, 30),
		_load_tex("btn_cancel.png"),
		_load_tex("btn_cancel.png"),
		_load_tex("btn_cancel.png"),
		func(): _close_delete_modal(true),
		-1, true
	)

	_delete_confirm_btn = _make_sprite_button(
		_delete_panel, "DeleteConfirmButton",
		Vector2(190, 188), Vector2(97, 30),
		_load_tex("btn_confirm.png"),
		_load_tex("btn_confirm.png"),
		_load_tex("btn_confirm.png"),
		func(): _on_confirm_delete(),
		-1, true
	)

	_delete_cancel_btn.focus_neighbor_right = _delete_cancel_btn.get_path_to(_delete_confirm_btn)
	_delete_cancel_btn.focus_neighbor_left = _delete_cancel_btn.get_path_to(_delete_confirm_btn)
	_delete_confirm_btn.focus_neighbor_left = _delete_confirm_btn.get_path_to(_delete_cancel_btn)
	_delete_confirm_btn.focus_neighbor_right = _delete_confirm_btn.get_path_to(_delete_cancel_btn)


func _wire_focus_chain() -> void:
	var r0 := _slot_entries[0]["resume_btn"] as Button
	var d0 := _slot_entries[0]["delete_btn"] as Button
	var r1 := _slot_entries[1]["resume_btn"] as Button
	var d1 := _slot_entries[1]["delete_btn"] as Button

	r0.focus_neighbor_bottom = r0.get_path_to(d0)
	d0.focus_neighbor_top = d0.get_path_to(r0)
	d0.focus_neighbor_bottom = d0.get_path_to(r1)
	r1.focus_neighbor_top = r1.get_path_to(d0)
	r1.focus_neighbor_bottom = r1.get_path_to(d1)
	d1.focus_neighbor_top = d1.get_path_to(r1)
	d1.focus_neighbor_bottom = d1.get_path_to(_close_btn)
	_close_btn.focus_neighbor_top = _close_btn.get_path_to(d1)


func _format_location_name(area_id: String, raw_title: String) -> String:
	var title := raw_title.strip_edges()
	var dash_idx := title.find("—")
	if dash_idx >= 0:
		title = title.substr(dash_idx + 1).strip_edges()
	if title.is_empty():
		match area_id:
			"map01a_farm": return "Family Farm"
			"map01a_interior": return "Farmhouse Interior"
			"map02_barangay": return "Barangay Village"
			"map02_barangay_interior": return "Barangay Hall"
			"map03_riverside": return "Riverside & Forest"
			"map04_newdawn": return "NewDawn Site"
			_: return area_id.capitalize()
	return title


func _refresh_slots() -> void:
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	for i: int in range(2):
		var entry := _slot_entries[i]
		var meta := GameStateManager.get_story_slot_metadata(i)
		var occupied := bool(meta.get("exists", false)) and bool(meta.get("valid", false))
		var portrait := entry["portrait"] as TextureRect
		var occ_box := entry["occ_box"] as Control
		var empty_box := entry["empty_box"] as Control
		var resume_btn := entry["resume_btn"] as Button
		var delete_btn := entry["delete_btn"] as Button

		if occupied:
			var gender := str(meta.get("mc_gender", "male")).to_lower()
			portrait.texture = _load_tex("portrait_female.png" if gender == "female" else "portrait_male.png")
			var char_name := str(meta.get("mc_name", "Marco")).strip_edges()
			if char_name.is_empty():
				char_name = "Marco"
			var area_id := str(meta.get("area_id", "map01a_farm"))
			var loc_name := _format_location_name(area_id, str(meta.get("area_title", "")))
			var day_num := maxi(1, int(meta.get("day", 1)))
			var lvl_num := maxi(1, int(meta.get("farming_level", 1)))
			var pesos_num := maxi(0, int(meta.get("pesos", 0)))
			var clues_num := maxi(0, int(meta.get("evidence_count", 0)))

			(entry["name_lbl"] as Label).text = char_name
			(entry["loc_lbl"] as Label).text = loc_name
			(entry["day_lbl"] as Label).text = "Day %d" % day_num
			(entry["lvl_lbl"] as Label).text = "Level %d" % lvl_num
			(entry["money_lbl"] as Label).text = "₱%d" % pesos_num
			(entry["clues_lbl"] as Label).text = "1 Clue" if clues_num == 1 else "%d Clues" % clues_num

			occ_box.visible = true
			empty_box.visible = false
			resume_btn.disabled = false
			delete_btn.disabled = false
			resume_btn.focus_mode = Control.FOCUS_ALL
			delete_btn.focus_mode = Control.FOCUS_ALL
			resume_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			delete_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		else:
			portrait.texture = _load_tex("portrait_empty.png")
			occ_box.visible = false
			empty_box.visible = true
			resume_btn.disabled = true
			delete_btn.disabled = true
			resume_btn.focus_mode = Control.FOCUS_NONE
			delete_btn.focus_mode = Control.FOCUS_NONE
			resume_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
			delete_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
			entry["hovered"] = false
			entry["focused"] = false

		_update_sprite_button(resume_btn)
		_update_sprite_button(delete_btn)
		_refresh_badge_state(i)

	_update_sprite_button(_close_btn)
	_suppress_hover_sfx = prev_sup


func _focus_best_control() -> void:
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	var focused := false
	for i: int in range(2):
		var rb := _slot_entries[i]["resume_btn"] as Button
		if not rb.disabled and rb.focus_mode == Control.FOCUS_ALL:
			rb.grab_focus()
			focused = true
			break
	if not focused:
		_close_btn.grab_focus()
	_suppress_hover_sfx = prev_sup


func _set_main_buttons_focusable(can_focus: bool) -> void:
	for i: int in range(2):
		var rb := _slot_entries[i]["resume_btn"] as Button
		var db := _slot_entries[i]["delete_btn"] as Button
		rb.focus_mode = Control.FOCUS_ALL if (can_focus and not rb.disabled) else Control.FOCUS_NONE
		db.focus_mode = Control.FOCUS_ALL if (can_focus and not db.disabled) else Control.FOCUS_NONE
	_close_btn.focus_mode = Control.FOCUS_ALL if can_focus else Control.FOCUS_NONE


func _show_error(msg: String) -> void:
	if msg.is_empty():
		_status_pill.visible = false
		_status_lbl.text = ""
	else:
		_status_lbl.text = msg
		_status_pill.visible = true


func open_modal(_mode: String = "load_only") -> void:
	var has_menu_bg := get_parent() != null and get_parent().find_child("MainMenuBackground", true, false) != null
	if _fallback_bg:
		_fallback_bg.visible = not has_menu_bg
	_pending_delete_slot = -1
	_is_deleting = false
	_delete_overlay.visible = false
	_show_error("")
	visible = true
	_set_main_buttons_focusable(true)
	_refresh_slots()
	_focus_best_control()


func close_modal() -> void:
	_pending_delete_slot = -1
	_is_deleting = false
	_delete_overlay.visible = false
	visible = false
	closed.emit()


func _on_resume_pressed(slot_idx: int) -> void:
	if _delete_overlay.visible or _is_deleting:
		return
	if WorldRouter.is_transitioning() or LoadingTransition.is_active():
		return
	var meta := GameStateManager.get_story_slot_metadata(slot_idx)
	if not bool(meta.get("exists", false)) or not bool(meta.get("valid", false)):
		_refresh_slots()
		_show_error("Journey %d has no valid save data." % (slot_idx + 1))
		return
	var menu_tint := Color.WHITE
	var menu_logo_elapsed := 0.0
	if get_parent() != null and get_parent().has_method("get_transition_visual_state"):
		var vst: Dictionary = get_parent().call("get_transition_visual_state") as Dictionary
		menu_tint = vst.get("time_tint", Color.WHITE) as Color
		menu_logo_elapsed = float(vst.get("logo_elapsed", 0.0))
	var ok := GameStateManager.load_from_slot_featured(slot_idx, "Resuming Journey", menu_tint, menu_logo_elapsed)
	if not ok:
		_show_error("Could not resume Journey %d — save file may be corrupted." % (slot_idx + 1))
		return
	_set_main_buttons_focusable(false)
	visible = false


func _on_delete_requested(slot_idx: int) -> void:
	if _delete_overlay.visible or _is_deleting:
		return
	var meta := GameStateManager.get_story_slot_metadata(slot_idx)
	if not bool(meta.get("exists", false)) or not bool(meta.get("valid", false)):
		_refresh_slots()
		return
	_show_error("")
	_pending_delete_slot = slot_idx
	var jnum := slot_idx + 1
	var char_name := str(meta.get("mc_name", "Traveler")).strip_edges()
	if char_name.is_empty():
		char_name = "Traveler"
	_delete_msg.text = "[center]You are about to permanently delete the saved progress in [b]Journey %d (%s)[/b].\n[color=#7a221a][b]This action cannot be undone.[/b][/color]\n[i]Are you sure you want to continue?[/i][/center]" % [jnum, char_name]

	_set_main_buttons_focusable(false)
	_delete_confirm_btn.disabled = false
	_delete_cancel_btn.disabled = false
	_update_sprite_button(_delete_cancel_btn)
	_update_sprite_button(_delete_confirm_btn)
	_delete_overlay.visible = true
	_refresh_badge_state(slot_idx)

	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	_delete_cancel_btn.grab_focus()
	_suppress_hover_sfx = prev_sup


func _close_delete_modal(restore_focus: bool) -> void:
	var prev_slot := _pending_delete_slot
	_pending_delete_slot = -1
	_delete_overlay.visible = false
	_set_main_buttons_focusable(true)
	if prev_slot >= 0 and prev_slot < _slot_entries.size():
		_refresh_badge_state(prev_slot)
	if restore_focus:
		var prev_sup := _suppress_hover_sfx
		_suppress_hover_sfx = true
		if prev_slot >= 0 and prev_slot < _slot_entries.size():
			var db := _slot_entries[prev_slot]["delete_btn"] as Button
			if not db.disabled:
				db.grab_focus()
			else:
				_focus_best_control()
		else:
			_focus_best_control()
		_suppress_hover_sfx = prev_sup


func _on_confirm_delete() -> void:
	if _is_deleting or _pending_delete_slot < 0 or _pending_delete_slot > 1:
		return
	_is_deleting = true
	_delete_confirm_btn.disabled = true
	_delete_cancel_btn.disabled = true
	var slot_to_delete := _pending_delete_slot
	var ok := GameStateManager.delete_save_slot(slot_to_delete)
	_pending_delete_slot = -1
	_delete_overlay.visible = false
	_set_main_buttons_focusable(true)
	_refresh_slots()
	_focus_best_control()
	_is_deleting = false
	if not ok:
		_show_error("Failed to remove Journey %d save file from disk." % (slot_to_delete + 1))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _delete_overlay.visible:
			_close_delete_modal(true)
		else:
			close_modal()
