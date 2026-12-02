extends Control
class_name PamanaDialogueBox
## PAMANA Heritage Dialogue Panel — V3.0 Category 5 Assets + CharacterLibrary Portraits
## Renders aspect-locked V3.0 mahogany frame, antique parchment backing, dark velvet narration panel,
## palay-crested emerald speaker nameplate (for all characters), 1:1 portrait frame, and continue triangle
## with surface-matched bundled Heritage Serif typography (Regular/Bold/Italic + Peso fallback).

signal dialogue_finished
signal choice_selected(index: int, choice_id: String)

const D_DIR := "res://art/dialogue_ui/"
const D_FRAME := D_DIR + "dialogue_frame.png"
const D_BACKING := D_DIR + "dialogue_reading_backing.png"
const D_NARRATION := D_DIR + "dialogue_narration_panel.png"
const D_NAMEPLATE := D_DIR + "dialogue_nameplate.png"
const D_PORTRAIT_FRAME := D_DIR + "dialogue_portrait_frame.png"
const D_CONTINUE := D_DIR + "dialogue_continue_icon.png"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Exact 1/3 super-sampled proportions from Category 5 PNGs (0.00% aspect error):
# dialogue_frame.png           : 1584x360 (ar=4.400) -> 528x120
# dialogue_reading_backing.png : 1512x300 (ar=5.040) -> 504x100
# dialogue_narration_panel.png : 1536x312 (ar=4.923) -> 512x104
# dialogue_portrait_frame.png  : 256x256  (ar=1.000) -> 76x76
# dialogue_continue_icon.png   : 96x96    (ar=1.000) -> 12x12
const PANEL_SIZE := Vector2(528, 120)
const COL_WALNUT := Color("#2b180c")
const COL_SEPIA_HINT := Color("#734d2a")
const COL_CREAM := Color("#fbf3df")
const COL_GOLD := Color("#ffe68a")
const COL_NARR_HINT := Color("#d4c59e")
const COL_OUTLINE := Color("#121e14")

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _panel: PanelContainer
var _bg_tex: TextureRect
var _frame_tex: TextureRect
var _narration_tex: TextureRect
var _hbox: HBoxContainer
var _speaker_tab: PanelContainer
var _speaker_lbl: Label
var _portrait_frame: PanelContainer
var _portrait_border_rect: TextureRect
var _portrait_rect: TextureRect
var _text_lbl: Label
var _hint_lbl: Label
var _continue_rect: TextureRect
var _choices_box: VBoxContainer

var _queue: Array[Dictionary] = []
var _active: bool = false
var _pause_reason := "dialogue"

var _full_text: String = ""
var _shown_chars: float = 0.0
var _is_typing: bool = false
var _current_choices: Array = []
var _selected_choice: int = 0
var _choice_buttons: Array[Button] = []
var _bob_t: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_fonts()
	_build_ui()


func _exit_tree() -> void:
	if TimeManager:
		TimeManager.remove_pause_reason(_pause_reason)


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


func _make_choice_style(bg: Color, border: Color, border_w: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _style_choice_btn(btn: Button, selected: bool) -> void:
	if selected:
		btn.add_theme_stylebox_override("normal", _make_choice_style(Color("#245a2d", 0.96), COL_GOLD, 1))
		btn.add_theme_stylebox_override("hover", _make_choice_style(Color("#2e7039", 0.98), COL_GOLD, 1))
		btn.add_theme_stylebox_override("pressed", _make_choice_style(Color("#1b4522", 0.98), COL_GOLD, 1))
		btn.add_theme_color_override("font_color", COL_GOLD)
	else:
		btn.add_theme_stylebox_override("normal", _make_choice_style(Color("#142719", 0.93), Color("#b88c3e", 0.85), 1))
		btn.add_theme_stylebox_override("hover", _make_choice_style(Color("#1f3d26", 0.96), COL_GOLD, 1))
		btn.add_theme_stylebox_override("pressed", _make_choice_style(Color("#102014", 0.96), COL_GOLD, 1))
		btn.add_theme_color_override("font_color", COL_CREAM)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if _font_bold != null:
		btn.add_theme_font_override("font", _font_bold)
	btn.add_theme_font_size_override("font_size", 9)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", COL_CREAM)
	btn.add_theme_color_override("font_outline_color", COL_OUTLINE)
	btn.add_theme_constant_override("outline_size", 1)


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "DialoguePanelRoot"
	_panel.position = Vector2(56, 226)
	_panel.size = PANEL_SIZE
	var flat := StyleBoxFlat.new()
	flat.bg_color = Color(0, 0, 0, 0)
	flat.content_margin_left = 0
	flat.content_margin_right = 0
	flat.content_margin_top = 0
	flat.content_margin_bottom = 0
	_panel.add_theme_stylebox_override("panel", flat)
	add_child(_panel)

	var host := Control.new()
	host.custom_minimum_size = PANEL_SIZE
	_panel.add_child(host)

	# 1. Warm Antique Parchment Reading Backing (504x100 exact 1/3 of 1512x300)
	_bg_tex = TextureRect.new()
	_bg_tex.name = "DialogueReadingBacking"
	_bg_tex.position = Vector2(12, 10)
	_bg_tex.size = Vector2(504, 100)
	_bg_tex.texture = PamanaUITheme.load_tex(D_BACKING)
	_bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.add_child(_bg_tex)

	# 2. Dedicated Velvet Dark-Emerald Narration Panel (512x104 exact 1/3 of 1536x312)
	_narration_tex = TextureRect.new()
	_narration_tex.name = "DialogueNarrationPanel"
	_narration_tex.position = Vector2(8, 8)
	_narration_tex.size = Vector2(512, 104)
	_narration_tex.texture = PamanaUITheme.load_tex(D_NARRATION)
	_narration_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_narration_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_narration_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_narration_tex.visible = false
	host.add_child(_narration_tex)

	# 3. Inner Content Row (centered vertically at y=22, height=76 clear of mahogany rails & corner plates)
	_hbox = HBoxContainer.new()
	_hbox.position = Vector2(26, 22)
	_hbox.size = Vector2(476, 76)
	_hbox.add_theme_constant_override("separation", 12)
	host.add_child(_hbox)

	# Left Portrait Container (exact 1:1 76x76, transparent outer so zero beige halo behind ornate corners)
	_portrait_frame = PanelContainer.new()
	_portrait_frame.name = "DialoguePortraitFrame"
	_portrait_frame.custom_minimum_size = Vector2(76, 76)
	var p_sb := StyleBoxEmpty.new()
	_portrait_frame.add_theme_stylebox_override("panel", p_sb)
	_hbox.add_child(_portrait_frame)

	var p_host := Control.new()
	p_host.custom_minimum_size = Vector2(76, 76)
	p_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.add_child(p_host)

	var p_fill := ColorRect.new()
	p_fill.position = Vector2(7, 7)
	p_fill.size = Vector2(62, 62)
	p_fill.color = Color("#f3e3bd", 1.0)
	p_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_host.add_child(p_fill)

	_portrait_rect = TextureRect.new()
	_portrait_rect.position = Vector2(7, 7)
	_portrait_rect.size = Vector2(62, 62)
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_host.add_child(_portrait_rect)

	_portrait_border_rect = TextureRect.new()
	_portrait_border_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_border_rect.texture = PamanaUITheme.load_tex(D_PORTRAIT_FRAME)
	_portrait_border_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_portrait_border_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_border_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_border_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_host.add_child(_portrait_border_rect)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	_hbox.add_child(vbox)

	# Slight top breathing pad so first line sits gracefully below the overlapping nameplate rail
	var top_pad := Control.new()
	top_pad.custom_minimum_size = Vector2(0, 2)
	vbox.add_child(top_pad)

	_text_lbl = Label.new()
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_lbl.clip_text = true
	if _font_regular != null:
		_text_lbl.add_theme_font_override("font", _font_regular)
	_text_lbl.add_theme_font_size_override("font_size", 10)
	_text_lbl.add_theme_color_override("font_color", COL_WALNUT)
	_text_lbl.add_theme_constant_override("line_spacing", 2)
	vbox.add_child(_text_lbl)

	var bot_bar := HBoxContainer.new()
	bot_bar.alignment = BoxContainer.ALIGNMENT_END
	bot_bar.add_theme_constant_override("separation", 6)
	vbox.add_child(bot_bar)

	_hint_lbl = Label.new()
	_hint_lbl.text = "[E / Space / Click] Continue"
	_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font_italic != null:
		_hint_lbl.add_theme_font_override("font", _font_italic)
	_hint_lbl.add_theme_font_size_override("font_size", 8)
	_hint_lbl.add_theme_color_override("font_color", COL_SEPIA_HINT)
	bot_bar.add_child(_hint_lbl)

	var cont_wrap := Control.new()
	cont_wrap.custom_minimum_size = Vector2(12, 12)
	bot_bar.add_child(cont_wrap)

	_continue_rect = TextureRect.new()
	_continue_rect.name = "DialogueContinueIcon"
	_continue_rect.position = Vector2.ZERO
	_continue_rect.size = Vector2(12, 12)
	_continue_rect.texture = PamanaUITheme.load_tex(D_CONTINUE)
	_continue_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_continue_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_continue_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cont_wrap.add_child(_continue_rect)

	# 4. Ornate Mahogany & Palay Dialogue Outer Frame (528x120 exact 1/3 of 1584x360)
	_frame_tex = TextureRect.new()
	_frame_tex.name = "DialogueOuterFrame"
	_frame_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame_tex.texture = PamanaUITheme.load_tex(D_FRAME)
	_frame_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_frame_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_frame_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(_frame_tex)

	# 5. Overlapping Dark-Emerald Speaker Nameplate Ribbon seated flush atop mahogany rail (all characters)
	_speaker_tab = PanelContainer.new()
	_speaker_tab.name = "DialogueNameplate"
	_speaker_tab.position = Vector2(166, 218)
	_speaker_tab.custom_minimum_size = Vector2(174, 27)
	var np_tex := PamanaUITheme.load_scaled_tex(D_NAMEPLATE, 0.28)
	if np_tex:
		_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_9slice(np_tex, 25, 25, 6, 6, 28, 28, 4, 4))
	else:
		_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("tooltip"))
	add_child(_speaker_tab)

	_speaker_lbl = Label.new()
	_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font_bold != null:
		_speaker_lbl.add_theme_font_override("font", _font_bold)
	_speaker_lbl.add_theme_font_size_override("font_size", 10)
	_speaker_lbl.add_theme_color_override("font_color", COL_GOLD)
	_speaker_lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
	_speaker_lbl.add_theme_constant_override("outline_size", 2)
	_speaker_tab.add_child(_speaker_lbl)

	# 6. Interactive Response Choice Stack floating cleanly above nameplate (y=72..198)
	_choices_box = VBoxContainer.new()
	_choices_box.position = Vector2(298, 72)
	_choices_box.size = Vector2(276, 124)
	_choices_box.alignment = BoxContainer.ALIGNMENT_END
	_choices_box.add_theme_constant_override("separation", 5)
	_choices_box.visible = false
	add_child(_choices_box)


func start_dialogue(lines: Array[Dictionary]) -> void:
	if lines.is_empty():
		return
	_queue = lines.duplicate(true)
	_active = true
	visible = true
	TimeManager.add_pause_reason(_pause_reason)
	_show_next_line()


func is_dialogue_active() -> bool:
	return _active


func close_dialogue() -> void:
	_queue.clear()
	_close()


func complete_typing_immediately() -> void:
	if _is_typing:
		_is_typing = false
		_text_lbl.visible_characters = -1
		_update_continue_hint()


func _resolve_display_speaker(raw_speaker: String, char_id: String) -> String:
	var trimmed := raw_speaker.strip_edges()
	if not trimmed.is_empty():
		return trimmed
	if not char_id.is_empty() and CharacterLibrary.has_character(char_id):
		var meta := CharacterLibrary.get_character_meta(char_id)
		var dn := str(meta.get("display_name", "")).strip_edges()
		if not dn.is_empty():
			return dn
	return ""


func _show_next_line() -> void:
	if _queue.is_empty():
		_close()
		return
	var entry: Dictionary = _queue.pop_front()
	var style_kind := str(entry.get("style", "dialogue"))
	var raw_speaker := str(entry.get("speaker", ""))
	var explicit_id := str(entry.get("char_id", ""))
	var emo := str(entry.get("emotion", "neutral"))
	var cid := CharacterLibrary.resolve_speaker_char_id(raw_speaker, explicit_id)
	var speaker := _resolve_display_speaker(raw_speaker, cid)
	var portrait: Texture2D = CharacterLibrary.get_portrait(cid, emo) if not cid.is_empty() else null

	var is_narration := (style_kind == "narration" or style_kind == "caption")
	_narration_tex.visible = is_narration
	_bg_tex.visible = not is_narration
	_frame_tex.visible = not is_narration

	# Set portrait visibility BEFORE sizing _hbox so its 76px min-height does not clamp narration height
	if portrait != null and not is_narration:
		_portrait_rect.texture = portrait
		_portrait_frame.visible = true
		_speaker_tab.position = Vector2(166, 218)
	else:
		_portrait_rect.texture = null
		_portrait_frame.visible = false
		_speaker_tab.position = Vector2(78, 218)

	# Surface-matched Heritage Serif ink & styling
	if is_narration:
		if _font_italic != null:
			_text_lbl.add_theme_font_override("font", _font_italic)
		_text_lbl.add_theme_color_override("font_color", COL_CREAM)
		_text_lbl.add_theme_color_override("font_outline_color", Color("#0c170f"))
		_text_lbl.add_theme_constant_override("outline_size", 1)
		_text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_text_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_hint_lbl.add_theme_color_override("font_color", COL_NARR_HINT)
		_hint_lbl.add_theme_color_override("font_outline_color", Color("#0c170f"))
		_hint_lbl.add_theme_constant_override("outline_size", 1)
		# Keep narration text & continue hint strictly inside the emerald velvet cavity (clear of top/bottom gold rims & corner sprigs)
		_hbox.position = Vector2(48, 28)
		_hbox.size = Vector2(432, 60)
	else:
		if _font_regular != null:
			_text_lbl.add_theme_font_override("font", _font_regular)
		_text_lbl.add_theme_color_override("font_color", COL_WALNUT)
		_text_lbl.add_theme_constant_override("outline_size", 0)
		_text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_text_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_hint_lbl.add_theme_color_override("font_color", COL_SEPIA_HINT)
		_hint_lbl.add_theme_constant_override("outline_size", 0)
		_hbox.position = Vector2(26, 22)
		_hbox.size = Vector2(476, 76)

	# Apply emerald-gold nameplate to every named character (hidden only in narration or blank speaker)
	_speaker_tab.visible = (not speaker.is_empty()) and (not is_narration)
	_speaker_lbl.text = speaker
	_speaker_tab.size = Vector2.ZERO # Re-fit width cleanly to current speaker name
	_full_text = str(entry.get("text", ""))
	_text_lbl.text = _full_text

	# Choices on final/current line
	_current_choices = entry.get("choices", []) as Array
	_rebuild_choices()

	# Typewriter setup
	var cps := _get_cps()
	if cps >= 1000.0 or PamanaUITheme._is_reduced_motion() or _full_text.is_empty():
		_is_typing = false
		_text_lbl.visible_characters = -1
	else:
		_is_typing = true
		_shown_chars = 0.0
		_text_lbl.visible_characters = 0
	_update_continue_hint()


func _rebuild_choices() -> void:
	for c in _choices_box.get_children():
		c.queue_free()
	_choice_buttons.clear()
	_selected_choice = 0
	_choices_box.visible = false

	if _current_choices.is_empty():
		return
	for i in range(_current_choices.size()):
		var ch: Dictionary = _current_choices[i] as Dictionary
		var b := Button.new()
		var base_lbl := str(ch.get("label", "Option %d" % (i + 1)))
		b.set_meta("base_label", base_lbl)
		b.text = ("▸ " + base_lbl) if i == 0 else base_lbl
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_style_choice_btn(b, i == 0)
		b.custom_minimum_size = Vector2(268, 24)
		PamanaUITheme.wire_button_motion(b, "click")
		var idx := i
		b.pressed.connect(func(): _pick_choice(idx))
		_choices_box.add_child(b)
		_choice_buttons.append(b)


func _update_continue_hint() -> void:
	var has_choices := not _current_choices.is_empty()
	if _is_typing:
		_hint_lbl.text = "[E / Space / Click] Complete"
		_continue_rect.visible = false
		_choices_box.visible = false
	elif has_choices:
		_hint_lbl.text = "Select a response ▲"
		_continue_rect.visible = false
		_choices_box.visible = true
		_refresh_choice_highlight()
	else:
		_hint_lbl.text = "[E / Space / Click] Continue"
		_continue_rect.visible = true
		_choices_box.visible = false


func _refresh_choice_highlight() -> void:
	for i in range(_choice_buttons.size()):
		var b := _choice_buttons[i]
		var base_lbl := str(b.get_meta("base_label", b.text))
		var is_sel := (i == _selected_choice)
		b.text = ("▸ " + base_lbl) if is_sel else ("   " + base_lbl)
		_style_choice_btn(b, is_sel)


func _pick_choice(idx: int) -> void:
	if idx < 0 or idx >= _current_choices.size():
		return
	PamanaUITheme.play_sfx("click")
	var ch: Dictionary = _current_choices[idx] as Dictionary
	var cid := str(ch.get("id", str(idx)))
	_current_choices.clear()
	_choices_box.visible = false
	if ch.has("follow_up") and ch["follow_up"] is Array:
		var fu := ch["follow_up"] as Array
		for f_idx in range(fu.size() - 1, -1, -1):
			_queue.push_front(fu[f_idx] as Dictionary)
	if ch.has("callback") and ch["callback"] is Callable:
		var cb := ch["callback"] as Callable
		if cb.is_valid():
			cb.call()
	choice_selected.emit(idx, cid)
	_show_next_line()


func _process(delta: float) -> void:
	if not _active:
		return
	if _is_typing:
		_shown_chars += delta * _get_cps()
		var cnt := int(_shown_chars)
		if cnt != _text_lbl.visible_characters and cnt % 3 == 0:
			PamanaUITheme.play_sfx("blip")
		if cnt >= _full_text.length():
			complete_typing_immediately()
		else:
			_text_lbl.visible_characters = cnt
	elif _continue_rect.visible and not PamanaUITheme._is_reduced_motion():
		_bob_t += delta * 5.0
		_continue_rect.position.y = sin(_bob_t) * 1.5


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if not _is_typing and not _current_choices.is_empty():
			if event.keycode in [KEY_UP, KEY_W]:
				get_viewport().set_input_as_handled()
				_selected_choice = (_selected_choice - 1 + _choice_buttons.size()) % _choice_buttons.size()
				_refresh_choice_highlight()
				return
			elif event.keycode in [KEY_DOWN, KEY_S]:
				get_viewport().set_input_as_handled()
				_selected_choice = (_selected_choice + 1) % _choice_buttons.size()
				_refresh_choice_highlight()
				return
			elif event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
				get_viewport().set_input_as_handled()
				_pick_choice(_selected_choice)
				return

		if event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			if event.keycode == KEY_ESCAPE:
				_queue.clear()
				_current_choices.clear()
				_close()
				return
			if _is_typing:
				complete_typing_immediately()
			else:
				_show_next_line()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not _is_typing and not _current_choices.is_empty():
			return # Wait for player to click one of the rendered choice buttons cleanly
		get_viewport().set_input_as_handled()
		if _is_typing:
			complete_typing_immediately()
		else:
			_show_next_line()


func _get_cps() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm and sm.has_method("get_text_cps"):
		return float(sm.call("get_text_cps"))
	return 38.0


func _close() -> void:
	_active = false
	_is_typing = false
	_current_choices.clear()
	_choices_box.visible = false
	visible = false
	TimeManager.remove_pause_reason(_pause_reason)
	dialogue_finished.emit()
