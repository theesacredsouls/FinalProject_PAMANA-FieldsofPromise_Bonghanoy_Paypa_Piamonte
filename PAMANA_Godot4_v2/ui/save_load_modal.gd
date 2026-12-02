extends Control
class_name SaveLoadModal
## PAMANA In-Game 3-Slot Save, Load & Protected MQ6 Checkpoint Screen (Heritage & Harvest V2.0)
## Uses the exact Heritage & Harvest V2.0 visual language from Main Menu Load Game Screen:
## soft screen-space blur+dim backdrop, ornate C1/C2 frames, Record Slot cards, Heritage Serif
## typography, stat glyphs, V2 slot tabs, Resume Checkpoint artwork, and V2 confirmation modal.

signal closed
signal load_completed(from_checkpoint: bool)
signal save_completed(is_checkpoint: bool)

const LG_DIR := "res://art/load_game_ui/"
const IG_DIR := "res://art/save_load_ingame_ui/"
const FONT_DIR := "res://art/fonts/"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_BODY := Color("#472c18")
const COLOR_FOREST_GREEN := Color("#234d26")
const COLOR_EMPTY_SUBTITLE := Color("#6b5036")
const COLOR_CREST_GOLD := Color("#f5e39e")
const COLOR_CREST_SUB := Color("#dfd4ab")
const COLOR_GOLD_ICON := Color("#8a5d1c")
const COLOR_DIVIDER := Color(0.45, 0.31, 0.18, 0.42)

const BACKDROP_BLUR_DIM_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 5.0) = 1.9;
uniform vec4 dim_color : source_color = vec4(0.05, 0.09, 0.07, 0.24);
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

var _mode: String = "ingame" # "load_only" | "ingame"
var _selected_slot: int = 0
var _scrim: ColorRect
var _stage: Control
var _box: TextureRect
var _heading_title: Label
var _heading_sub: Label
var _close_btn: Button
var _status_pill: PanelContainer
var _status_lbl: Label

var _slot_tabs: Array[Button] = []
var _story_card: Dictionary = {}
var _cp_card: Dictionary = {}

# Public/internal aliases preserved cleanly for HUD & regression checks
var _story_title_lbl: Label
var _story_action_save: Button
var _story_action_load: Button
var _story_meta_lbl: Label
var _story_portrait: TextureRect
var _cp_meta_lbl: Label
var _cp_portrait: TextureRect
var _cp_load_btn: Button
var _cp_capture_btn: Button

var _confirm_overlay: Control
var _confirm_panel: TextureRect
var _confirm_heading: Label
var _confirm_lbl: RichTextLabel
var _confirm_yes_btn: Button
var _confirm_no_btn: Button
var _confirm_action: Callable

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _tex_cache: Dictionary = {}
var _btn_visuals: Dictionary = {}
var _suppress_hover_sfx: bool = true


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	z_index = 150
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_assets()
	_build_ui()
	_suppress_hover_sfx = false


func _load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t := PamanaUITheme.load_tex(path)
	_tex_cache[path] = t
	return t


func _load_font(path: String, peso_fb: FontFile) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if peso_fb != null:
			f.fallbacks = [peso_fb]
		return f
	return ThemeDB.fallback_font


func _load_assets() -> void:
	var peso_fb := FontFile.new()
	if peso_fb.load_dynamic_font(FONT_DIR + "heritage_serif_peso_fallback.ttf") != OK:
		peso_fb = null
	_font_regular = _load_font(FONT_DIR + "heritage_serif_regular.ttf", peso_fb)
	_font_bold = _load_font(FONT_DIR + "heritage_serif_bold.ttf", peso_fb)
	_font_italic = _load_font(FONT_DIR + "heritage_serif_italic.ttf", peso_fb)

	for p: String in [
		LG_DIR + "panel_background.png", LG_DIR + "portrait_male.png",
		LG_DIR + "portrait_female.png", LG_DIR + "portrait_empty.png",
		LG_DIR + "close_normal.png", LG_DIR + "close_hover.png",
		LG_DIR + "btn_cancel.png", LG_DIR + "btn_confirm.png",
		LG_DIR + "resume_journey_normal.png", LG_DIR + "resume_journey_hover.png", LG_DIR + "resume_journey_disabled.png",
		IG_DIR + "heading_blank.png", IG_DIR + "record_panel_blank_badge.png",
		IG_DIR + "confirm_panel_blank.png",
		IG_DIR + "pill_plate_normal.png", IG_DIR + "pill_plate_hover.png", IG_DIR + "pill_plate_selected.png",
		IG_DIR + "btn_plate_normal.png", IG_DIR + "btn_plate_hover.png", IG_DIR + "btn_plate_disabled.png",
		IG_DIR + "resume_checkpoint_normal.png", IG_DIR + "resume_checkpoint_hover.png", IG_DIR + "resume_checkpoint_disabled.png",
	]:
		_load_tex(p)


func _make_rect(parent: Node, n: String, tex: Texture2D, pos: Vector2, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.name = n
	tr.position = pos
	tr.size = sz
	tr.texture = tex
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


func _make_sprite_btn(
	parent: Node,
	n: String,
	pos: Vector2,
	sz: Vector2,
	t_norm: Texture2D,
	t_hov: Texture2D,
	t_dis: Texture2D,
	cb: Callable,
	caption: String = "",
	font_px: int = 9,
	tint_hover: bool = false
) -> Button:
	var b := Button.new()
	b.name = n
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

	var sp := TextureRect.new()
	sp.name = "Sprite"
	sp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sp.texture = t_norm
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sp)

	var cap_lbl: Label = null
	if not caption.is_empty():
		cap_lbl = Label.new()
		cap_lbl.name = "Caption"
		cap_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cap_lbl.text = caption
		cap_lbl.add_theme_font_override("font", _font_bold)
		cap_lbl.add_theme_font_size_override("font_size", font_px)
		cap_lbl.add_theme_color_override("font_color", COLOR_CREST_GOLD)
		cap_lbl.add_theme_color_override("font_outline_color", Color("#182112"))
		cap_lbl.add_theme_constant_override("outline_size", 2)
		cap_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(cap_lbl)

	_btn_visuals[b] = {
		"sprite": sp,
		"label": cap_lbl,
		"normal": t_norm,
		"hovered": t_hov if t_hov else t_norm,
		"disabled": t_dis if t_dis else t_norm,
		"selected_tex": null,
		"selected": false,
		"tint_hover": tint_hover,
	}

	b.pressed.connect(func():
		if b.disabled:
			return
		PamanaUITheme.play_sfx("click")
		if cb.is_valid():
			cb.call()
	)
	b.mouse_entered.connect(func():
		if not b.disabled and not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_sync_btn_visual(b)
	)
	b.mouse_exited.connect(func(): _sync_btn_visual(b))
	b.focus_entered.connect(func():
		if not b.disabled and not _suppress_hover_sfx:
			PamanaUITheme.play_sfx("hover")
		_sync_btn_visual(b)
	)
	b.focus_exited.connect(func(): _sync_btn_visual(b))
	b.button_down.connect(func(): _sync_btn_visual(b))
	b.button_up.connect(func(): _sync_btn_visual(b))

	parent.add_child(b)
	return b


func _sync_btn_visual(b: Button) -> void:
	if not b or not _btn_visuals.has(b):
		return
	var info := _btn_visuals[b] as Dictionary
	var sp := info["sprite"] as TextureRect
	var lbl := info.get("label") as Label
	var is_sel := bool(info.get("selected", false))
	var sel_tex := info.get("selected_tex") as Texture2D
	var use_tint := bool(info.get("tint_hover", false))

	if b.disabled:
		sp.texture = info["disabled"] as Texture2D
		sp.modulate = Color(0.86, 0.85, 0.82, 0.92) if use_tint else Color.WHITE
		if lbl:
			lbl.add_theme_color_override("font_color", Color("#a2a090"))
	elif is_sel and sel_tex:
		sp.texture = sel_tex
		sp.modulate = Color.WHITE
		if lbl:
			lbl.add_theme_color_override("font_color", Color("#fff5be"))
	elif b.button_pressed:
		sp.texture = info["hovered"] as Texture2D
		sp.modulate = Color(0.91, 0.89, 0.86, 1.0)
		if lbl:
			lbl.add_theme_color_override("font_color", COLOR_CREST_GOLD)
	elif b.is_hovered() or b.has_focus():
		sp.texture = info["hovered"] as Texture2D
		sp.modulate = Color(1.07, 1.05, 1.01, 1.0) if use_tint else Color.WHITE
		if lbl:
			lbl.add_theme_color_override("font_color", Color("#fff4b8"))
	else:
		sp.texture = info["normal"] as Texture2D
		sp.modulate = Color.WHITE
		if lbl:
			lbl.add_theme_color_override("font_color", COLOR_CREST_GOLD)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "BackdropBlurDim"
	_scrim.position = Vector2.ZERO
	_scrim.size = Vector2(640, 360)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = BACKDROP_BLUR_DIM_SHADER
	sm.shader = sh
	sm.set_shader_parameter("blur_radius", 1.9)
	sm.set_shader_parameter("dim_color", Color(0.05, 0.09, 0.07, 0.24))
	_scrim.material = sm
	add_child(_scrim)

	_stage = Control.new()
	_stage.name = "InGameSaveLoadStage"
	_stage.position = Vector2.ZERO
	_stage.size = Vector2(640, 360)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# Main Heritage panel (ar=1.6555 -> 536x324) matching Menu Load Game Screen identically
	_box = _make_rect(
		_stage, "MainJournalPanel",
		_load_tex(LG_DIR + "panel_background.png"),
		Vector2(52, 22), Vector2(536, 324)
	)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP

	# Top C1 Book Banner scaled slightly cleanly (198x63 at (221, 0)) so 3 Slot Tabs sit cleanly below
	var heading_rect := _make_rect(
		_stage, "SaveLoadHeading",
		_load_tex(IG_DIR + "heading_blank.png"),
		Vector2(221, 0), Vector2(198, 63)
	)

	_heading_title = Label.new()
	_heading_title.position = Vector2(36, 26)
	_heading_title.size = Vector2(126, 16)
	_heading_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading_title.text = "Save & Load"
	_heading_title.add_theme_font_override("font", _font_bold)
	_heading_title.add_theme_font_size_override("font_size", 12)
	_heading_title.add_theme_color_override("font_color", COLOR_CREST_GOLD)
	_heading_title.add_theme_color_override("font_outline_color", Color("#172010"))
	_heading_title.add_theme_constant_override("outline_size", 2)
	heading_rect.add_child(_heading_title)

	_heading_sub = Label.new()
	_heading_sub.position = Vector2(34, 41)
	_heading_sub.size = Vector2(130, 12)
	_heading_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading_sub.text = "Journal Slots & Checkpoint"
	_heading_sub.add_theme_font_override("font", _font_italic)
	_heading_sub.add_theme_font_size_override("font_size", 7)
	_heading_sub.add_theme_color_override("font_color", COLOR_CREST_SUB)
	_heading_sub.add_theme_color_override("font_outline_color", Color("#172010"))
	_heading_sub.add_theme_constant_override("outline_size", 1)
	heading_rect.add_child(_heading_sub)

	# Three V2 Slot Selector Pills (Slot 1, Slot 2, Slot 3) neatly aligned above Card 1
	_slot_tabs.clear()
	for i: int in range(3):
		var idx := i
		var tab_x := 196.0 + float(i) * 86.0
		var tb := _make_sprite_btn(
			_stage, "SlotTab_%d" % (i + 1),
			Vector2(tab_x, 60), Vector2(76, 23),
			_load_tex(IG_DIR + "pill_plate_normal.png"),
			_load_tex(IG_DIR + "pill_plate_hover.png"),
			_load_tex(IG_DIR + "pill_plate_normal.png"),
			func(): select_slot_tab(idx),
			"Slot %d" % (i + 1),
			8
		)
		(_btn_visuals[tb] as Dictionary)["selected_tex"] = _load_tex(IG_DIR + "pill_plate_selected.png")
		_slot_tabs.append(tb)

	# Card 1: Active Story Slot (364x120 at (138, 81))
	_story_card = _build_record_card("StorySlotCard", Vector2(138, 81), "Story Slot 1", false)
	_story_title_lbl = _story_card["crest_lbl"] as Label
	_story_meta_lbl = _story_card["meta_lbl"] as Label
	_story_portrait = _story_card["portrait"] as TextureRect
	_story_action_save = _story_card["btn_top"] as Button
	_story_action_load = _story_card["btn_bot"] as Button
	_story_action_save.pressed.connect(_on_save_story_pressed)
	_story_action_load.pressed.connect(_on_load_story_pressed)

	# Card 2: Protected MQ6 Checkpoint (364x120 at (138, 199))
	_cp_card = _build_record_card("CheckpointCard", Vector2(138, 199), "MQ6 Checkpoint", true)
	_cp_meta_lbl = _cp_card["meta_lbl"] as Label
	_cp_portrait = _cp_card["portrait"] as TextureRect
	_cp_capture_btn = _cp_card["btn_top"] as Button
	_cp_load_btn = _cp_card["btn_bot"] as Button
	_cp_capture_btn.pressed.connect(_on_save_cp_pressed)
	_cp_load_btn.pressed.connect(_on_load_cp_pressed)

	# Bottom center Close button (exact position from Menu Load Game Screen: 88x30 at (276, 321))
	_close_btn = _make_sprite_btn(
		_stage, "CloseButton",
		Vector2(276, 321), Vector2(88, 30),
		_load_tex(LG_DIR + "close_normal.png"),
		_load_tex(LG_DIR + "close_hover.png"),
		_load_tex(LG_DIR + "close_normal.png"),
		func(): close_modal()
	)

	# Compact subtle status pill beside Close button (shown cleanly on save feedback or error)
	_status_pill = PanelContainer.new()
	_status_pill.name = "StatusPill"
	_status_pill.position = Vector2(390, 326)
	_status_pill.size = Vector2(168, 16)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#182c1d", 0.92)
	sb.border_color = Color("#d8b058", 0.88)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(2)
	_status_pill.add_theme_stylebox_override("panel", sb)
	_status_pill.visible = false
	_status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_status_pill)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_override("font", _font_regular)
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", COLOR_CREST_GOLD)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_pill.add_child(_status_lbl)

	_build_confirm_modal()


func _make_stat_cell(kind: String, text_color: Color) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ic_wrap := CenterContainer.new()
	ic_wrap.custom_minimum_size = Vector2(9, 11)
	ic_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_wrap.add_child(LoadGameScreen.HeritageStatIcon.new(kind, COLOR_GOLD_ICON if kind == "money" else text_color))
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


func _build_record_card(node_name: String, pos: Vector2, crest_title: String, is_checkpoint: bool) -> Dictionary:
	# Exact record_panel aspect ratio (3.0284 -> 364x120)
	var panel := TextureRect.new()
	panel.name = node_name
	panel.position = pos
	panel.size = Vector2(364, 120)
	panel.texture = _load_tex(IG_DIR + "record_panel_blank_badge.png")
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(panel)

	var crest_lbl := Label.new()
	crest_lbl.name = "CrestLabel"
	crest_lbl.position = Vector2(132, 9)
	crest_lbl.size = Vector2(100, 17)
	crest_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crest_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crest_lbl.text = crest_title
	crest_lbl.add_theme_font_override("font", _font_bold)
	crest_lbl.add_theme_font_size_override("font_size", 8)
	crest_lbl.add_theme_color_override("font_color", COLOR_CREST_GOLD)
	crest_lbl.add_theme_color_override("font_outline_color", Color("#172010"))
	crest_lbl.add_theme_constant_override("outline_size", 2)
	panel.add_child(crest_lbl)

	# Portrait frame cutout inside record_panel
	var portrait := _make_rect(
		panel, "Portrait",
		_load_tex(LG_DIR + "portrait_empty.png"),
		Vector2(21, 36), Vector2(64, 63)
	)

	var info_area := Control.new()
	info_area.name = "InfoArea"
	info_area.position = Vector2(96, 40)
	info_area.size = Vector2(138, 59)
	info_area.clip_contents = true
	info_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(info_area)

	var occ_box := VBoxContainer.new()
	occ_box.position = Vector2(0, 0)
	occ_box.size = Vector2(138, 59)
	occ_box.add_theme_constant_override("separation", 1)
	occ_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_area.add_child(occ_box)

	var name_lbl := Label.new()
	name_lbl.add_theme_font_override("font", _font_bold)
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	occ_box.add_child(name_lbl)

	var loc_row := HBoxContainer.new()
	loc_row.add_theme_constant_override("separation", 4)
	occ_box.add_child(loc_row)

	var loc_ic := CenterContainer.new()
	loc_ic.custom_minimum_size = Vector2(9, 12)
	loc_ic.add_child(LoadGameScreen.HeritageStatIcon.new("location", COLOR_FOREST_GREEN))
	loc_row.add_child(loc_ic)

	var loc_lbl := Label.new()
	loc_lbl.add_theme_font_override("font", _font_italic)
	loc_lbl.add_theme_font_size_override("font_size", 8)
	loc_lbl.add_theme_color_override("font_color", COLOR_FOREST_GREEN)
	loc_lbl.clip_text = true
	loc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	loc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loc_row.add_child(loc_lbl)

	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 4)
	occ_box.add_child(r1)
	var c_day := _make_stat_cell("day", COLOR_WALNUT_BODY)
	var c_lvl := _make_stat_cell("level", COLOR_WALNUT_BODY)
	var d1 := ColorRect.new(); d1.custom_minimum_size = Vector2(1, 10); d1.color = COLOR_DIVIDER
	r1.add_child(c_day["row"] as Control); r1.add_child(d1); r1.add_child(c_lvl["row"] as Control)

	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 4)
	occ_box.add_child(r2)
	var c_money := _make_stat_cell("money", COLOR_WALNUT_BODY)
	var c_clues := _make_stat_cell("clues", COLOR_WALNUT_BODY)
	var d2 := ColorRect.new(); d2.custom_minimum_size = Vector2(1, 10); d2.color = COLOR_DIVIDER
	r2.add_child(c_money["row"] as Control); r2.add_child(d2); r2.add_child(c_clues["row"] as Control)

	var empty_box := CenterContainer.new()
	empty_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	info_area.add_child(empty_box)

	var empty_col := VBoxContainer.new()
	empty_col.custom_minimum_size = Vector2(136, 0)
	empty_col.add_theme_constant_override("separation", 2)
	empty_box.add_child(empty_col)

	var empty_title := Label.new()
	empty_title.text = "Checkpoint Locked" if is_checkpoint else "Empty Journal Slot"
	empty_title.add_theme_font_override("font", _font_bold)
	empty_title.add_theme_font_size_override("font_size", 10)
	empty_title.add_theme_color_override("font_color", COLOR_WALNUT_DARK)
	empty_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_col.add_child(empty_title)

	var empty_sub := Label.new()
	empty_sub.text = "Advance to MQ6 or lock checkpoint." if is_checkpoint else "Save current journey here."
	empty_sub.add_theme_font_override("font", _font_italic)
	empty_sub.add_theme_font_size_override("font_size", 8)
	empty_sub.add_theme_color_override("font_color", COLOR_EMPTY_SUBTITLE)
	empty_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_col.add_child(empty_sub)

	# Hidden metadata text mirror cleanly updated for automated test parity
	var meta_lbl := Label.new()
	meta_lbl.visible = false
	info_area.add_child(meta_lbl)

	# Right compartment V2 Action Buttons (ar ~ 3.95 -> 103x26)
	var top_caption := "Lock Checkpoint" if is_checkpoint else "Save Slot"
	var btn_top := _make_sprite_btn(
		panel, "TopAction",
		Vector2(238, 39), Vector2(104, 26),
		_load_tex(IG_DIR + "btn_plate_normal.png"),
		_load_tex(IG_DIR + "btn_plate_hover.png"),
		_load_tex(IG_DIR + "btn_plate_disabled.png"),
		Callable(), top_caption, 8
	)

	var btn_bot: Button
	if is_checkpoint:
		btn_bot = _make_sprite_btn(
			panel, "ResumeCheckpointBtn",
			Vector2(238, 69), Vector2(104, 26),
			_load_tex(IG_DIR + "resume_checkpoint_normal.png"),
			_load_tex(IG_DIR + "resume_checkpoint_hover.png"),
			_load_tex(IG_DIR + "resume_checkpoint_disabled.png"),
			Callable(), "", 8
		)
	else:
		btn_bot = _make_sprite_btn(
			panel, "LoadSlotBtn",
			Vector2(238, 69), Vector2(104, 26),
			_load_tex(LG_DIR + "resume_journey_normal.png"),
			_load_tex(LG_DIR + "resume_journey_hover.png"),
			_load_tex(LG_DIR + "resume_journey_disabled.png"),
			Callable(), "", 8
		)

	return {
		"panel": panel,
		"crest_lbl": crest_lbl,
		"portrait": portrait,
		"occ_box": occ_box,
		"empty_box": empty_box,
		"name_lbl": name_lbl,
		"loc_lbl": loc_lbl,
		"day_lbl": c_day["label"],
		"lvl_lbl": c_lvl["label"],
		"money_lbl": c_money["label"],
		"clues_lbl": c_clues["label"],
		"meta_lbl": meta_lbl,
		"btn_top": btn_top,
		"btn_bot": btn_bot,
	}


func _build_confirm_modal() -> void:
	_confirm_overlay = Control.new()
	_confirm_overlay.name = "ConfirmOverlay"
	_confirm_overlay.position = Vector2.ZERO
	_confirm_overlay.size = Vector2(640, 360)
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.z_index = 40
	_confirm_overlay.visible = false
	add_child(_confirm_overlay)

	var scrim := ColorRect.new()
	scrim.position = Vector2.ZERO
	scrim.size = Vector2(640, 360)
	scrim.color = Color(0.03, 0.05, 0.04, 0.58)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.add_child(scrim)

	var mstage := Control.new()
	mstage.position = Vector2.ZERO
	mstage.size = Vector2(640, 360)
	mstage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_overlay.add_child(mstage)

	_confirm_panel = _make_rect(
		mstage, "ConfirmPanel",
		_load_tex(IG_DIR + "confirm_panel_blank.png"),
		Vector2(150, 58), Vector2(340, 241)
	)
	_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	_confirm_heading = Label.new()
	_confirm_heading.position = Vector2(95, 29)
	_confirm_heading.size = Vector2(150, 24)
	_confirm_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_confirm_heading.text = "Confirm Action?"
	_confirm_heading.add_theme_font_override("font", _font_bold)
	_confirm_heading.add_theme_font_size_override("font_size", 11)
	_confirm_heading.add_theme_color_override("font_color", COLOR_CREST_GOLD)
	_confirm_heading.add_theme_color_override("font_outline_color", Color("#260806"))
	_confirm_heading.add_theme_constant_override("outline_size", 2)
	_confirm_panel.add_child(_confirm_heading)

	var msg_center := CenterContainer.new()
	msg_center.position = Vector2(40, 96)
	msg_center.size = Vector2(260, 76)
	msg_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_panel.add_child(msg_center)

	_confirm_lbl = RichTextLabel.new()
	_confirm_lbl.bbcode_enabled = true
	_confirm_lbl.fit_content = true
	_confirm_lbl.scroll_active = false
	_confirm_lbl.custom_minimum_size = Vector2(256, 0)
	_confirm_lbl.add_theme_font_override("normal_font", _font_regular)
	_confirm_lbl.add_theme_font_override("bold_font", _font_bold)
	_confirm_lbl.add_theme_font_override("italics_font", _font_italic)
	_confirm_lbl.add_theme_font_size_override("normal_font_size", 9)
	_confirm_lbl.add_theme_font_size_override("bold_font_size", 9)
	_confirm_lbl.add_theme_font_size_override("italics_font_size", 9)
	_confirm_lbl.add_theme_color_override("default_color", COLOR_WALNUT_DARK)
	_confirm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	msg_center.add_child(_confirm_lbl)

	_confirm_no_btn = _make_sprite_btn(
		_confirm_panel, "ConfirmCancelButton",
		Vector2(54, 188), Vector2(96, 30),
		_load_tex(LG_DIR + "btn_cancel.png"),
		_load_tex(LG_DIR + "btn_cancel.png"),
		_load_tex(LG_DIR + "btn_cancel.png"),
		func(): _confirm_overlay.visible = false,
		"", 9, true
	)

	_confirm_yes_btn = _make_sprite_btn(
		_confirm_panel, "ConfirmOkButton",
		Vector2(190, 188), Vector2(97, 30),
		_load_tex(LG_DIR + "btn_confirm.png"),
		_load_tex(LG_DIR + "btn_confirm.png"),
		_load_tex(LG_DIR + "btn_confirm.png"),
		func():
			_confirm_overlay.visible = false
			if _confirm_action.is_valid():
				_confirm_action.call(),
		"", 9, true
	)


func open_modal(mode: String = "ingame") -> void:
	_mode = mode
	_selected_slot = GameStateManager.active_save_slot
	_confirm_overlay.visible = false
	_set_status("")
	if _heading_title and _heading_sub:
		if _mode == "load_only":
			_heading_title.text = "Load Game"
			_heading_sub.text = "Continue Your Journey"
		else:
			_heading_title.text = "Save & Load"
			_heading_sub.text = "Journal Slots & Checkpoint"
	select_slot_tab(_selected_slot)
	visible = true
	if _mode == "ingame":
		TimeManager.add_pause_reason("save_load_modal")
	PamanaUITheme.play_sfx("click")


func close_modal() -> void:
	if not visible:
		return
	_confirm_overlay.visible = false
	visible = false
	if _mode == "ingame":
		TimeManager.remove_pause_reason("save_load_modal")
	closed.emit()


func select_slot_tab(slot_idx: int) -> void:
	_selected_slot = clampi(slot_idx, 0, 2)
	_set_status("")
	for i: int in range(_slot_tabs.size()):
		var b := _slot_tabs[i]
		(_btn_visuals[b] as Dictionary)["selected"] = (i == _selected_slot)
		_sync_btn_visual(b)
	refresh_records()


func _format_location_name(area_id: String, raw_title: String) -> String:
	var title := raw_title.strip_edges()
	var dash_idx := title.find("—")
	if dash_idx >= 0:
		title = title.substr(dash_idx + 1).strip_edges()
	if title.is_empty():
		match area_id:
			"map01a_farm": return "Family Farm"
			"map01a_interior": return "Farmhouse Interior"
			"map01b_free_farm": return "Expanded Free Farm"
			"map02_barangay": return "Barangay Village"
			"map02_barangay_interior": return "Barangay Hall"
			"map03_riverside": return "Riverside & Forest"
			"map04_newdawn": return "NewDawn Site"
			_: return area_id.capitalize()
	return title


func refresh_records() -> void:
	var prev_sup := _suppress_hover_sfx
	_suppress_hover_sfx = true
	var allow_save := (_mode == "ingame")
	_story_action_save.visible = allow_save
	_cp_capture_btn.visible = allow_save
	if _story_title_lbl:
		_story_title_lbl.text = "Story Slot %d" % (_selected_slot + 1)

	var sm := GameStateManager.get_story_slot_metadata(_selected_slot)
	_populate_card(sm, _story_card, false)

	var cm := GameStateManager.get_slot_metadata(true)
	_populate_card(cm, _cp_card, true)

	_sync_btn_visual(_story_action_save)
	_sync_btn_visual(_story_action_load)
	_sync_btn_visual(_cp_capture_btn)
	_sync_btn_visual(_cp_load_btn)
	_sync_btn_visual(_close_btn)
	_suppress_hover_sfx = prev_sup


func _populate_card(meta: Dictionary, card: Dictionary, is_cp: bool) -> void:
	var port := card["portrait"] as TextureRect
	var occ_box := card["occ_box"] as Control
	var empty_box := card["empty_box"] as Control
	var load_btn := card["btn_bot"] as Button
	var meta_lbl := card["meta_lbl"] as Label

	if not bool(meta.get("exists", false)) or not bool(meta.get("valid", false)):
		port.texture = _load_tex(LG_DIR + "portrait_empty.png")
		occ_box.visible = false
		empty_box.visible = true
		load_btn.disabled = true
		meta_lbl.text = "Not yet created." if is_cp else "Empty Journal Slot %d" % (_selected_slot + 1)
		return

	var g := str(meta.get("mc_gender", "male")).to_lower()
	port.texture = _load_tex(LG_DIR + ("portrait_female.png" if g == "female" else "portrait_male.png"))
	var cname := str(meta.get("mc_name", "Marco")).strip_edges()
	if cname.is_empty():
		cname = "Marco"
	var loc := _format_location_name(str(meta.get("area_id", "map01a_farm")), str(meta.get("area_title", "")))
	var day_n := maxi(1, int(meta.get("day", 1)))
	var lv_n := maxi(1, int(meta.get("farming_level", 1)))
	var pesos_n := maxi(0, int(meta.get("pesos", 0)))
	var ev_n := maxi(0, int(meta.get("evidence_count", 0)))

	(card["name_lbl"] as Label).text = cname
	(card["loc_lbl"] as Label).text = loc
	(card["day_lbl"] as Label).text = "Day %d" % day_n
	(card["lvl_lbl"] as Label).text = "Level %d" % lv_n
	(card["money_lbl"] as Label).text = "₱%d" % pesos_n
	(card["clues_lbl"] as Label).text = "1 Clue" if ev_n == 1 else "%d Clues" % ev_n
	meta_lbl.text = "%s • Day %d • ₱%d • Lv.%d (%d clues)\n%s" % [cname, day_n, pesos_n, lv_n, ev_n, loc]

	occ_box.visible = true
	empty_box.visible = false
	load_btn.disabled = false


func _set_status(msg: String) -> void:
	if not _status_pill or not _status_lbl:
		return
	if msg.is_empty():
		_status_pill.visible = false
		_status_lbl.text = ""
	else:
		_status_lbl.text = msg
		_status_pill.visible = true


func _on_save_story_pressed() -> void:
	var sm := GameStateManager.get_story_slot_metadata(_selected_slot)
	if bool(sm.get("exists", false)):
		_ask_confirm("Overwrite Slot %d?" % (_selected_slot + 1), "[center]Overwrite [b]Story Slot %d[/b] with your current progress?\n[i]Other slots and your Protected Checkpoint stay safe.[/i][/center]" % (_selected_slot + 1), func():
			_execute_save(false)
		)
	else:
		_execute_save(false)


func _on_save_cp_pressed() -> void:
	_ask_confirm("Lock Checkpoint?", "[center]Lock current progress as [b]Protected MQ6 Checkpoint[/b]?\n[i]Normal slot saves never overwrite this checkpoint.[/i][/center]", func():
		_execute_save(true)
	)


func _execute_save(is_cp: bool) -> void:
	var player := get_tree().current_scene.get_node_or_null("MapExplorerPlayer") as Node2D if get_tree() and get_tree().current_scene else null
	var ok := GameStateManager.save_game(true, player) if is_cp else GameStateManager.save_to_slot(_selected_slot, player)
	PamanaUITheme.play_sfx("confirm" if ok else "error")
	_set_status(("Protected MQ6 Checkpoint locked!" if is_cp else "Saved to Story Slot %d!" % (_selected_slot + 1)) if ok else "Failed to write save file.")
	refresh_records()
	if ok:
		save_completed.emit(is_cp)


func _on_load_story_pressed() -> void:
	_ask_confirm("Resume Story Slot?", "[center]Load [b]Story Slot %d[/b]?\n[i]Unsaved changes since your last save will be replaced.[/i][/center]" % (_selected_slot + 1), func():
		var ok := GameStateManager.load_from_slot(_selected_slot, true)
		if ok:
			PamanaUITheme.play_sfx("confirm")
			close_modal()
			load_completed.emit(false)
		else:
			PamanaUITheme.play_sfx("error")
			_set_status("Failed to load Story Slot %d." % (_selected_slot + 1))
	)


func _on_load_cp_pressed() -> void:
	_ask_confirm("Resume Checkpoint?", "[center]Restore [b]Protected MQ6 Checkpoint[/b] state?\n[i]You will resume before the final confrontation.[/i][/center]", func():
		var ok := GameStateManager.load_game(true)
		if ok:
			PamanaUITheme.play_sfx("confirm")
			close_modal()
			load_completed.emit(true)
		else:
			PamanaUITheme.play_sfx("error")
			_set_status("Failed to load Protected Checkpoint.")
	)


func _ask_confirm(title_str: String, bbcode_msg: String, cb: Callable) -> void:
	if _confirm_heading:
		_confirm_heading.text = title_str
	if _confirm_lbl:
		_confirm_lbl.text = bbcode_msg
	_confirm_action = cb
	_confirm_overlay.visible = true
	if _confirm_no_btn:
		var prev := _suppress_hover_sfx
		_suppress_hover_sfx = true
		_confirm_no_btn.grab_focus()
		_suppress_hover_sfx = prev
