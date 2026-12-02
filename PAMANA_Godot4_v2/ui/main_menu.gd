extends Control
class_name MainMenuScreen
## PAMANA: Fields of Promise — Title Screen & Main Menu ("A Promise at Dawn")
## Features the calm Stage 02-09 animated MainMenuBackground reconstruction,
## continuous 48-frame @ 8 FPS Living Legacy R02 animated logo, centered Grand Heritage Frame panel,
## six illustrated Normal/Hovered buttons, save state checks, and all secondary subscreens.

const MENU_PANEL_TEX := "res://art/menu_ui/panel/grand_heritage_panel.png"
const MENU_LOGO_DIR := "res://art/menu_ui/logo/"
const MENU_BTN_DIR := "res://art/menu_ui/buttons/"
const LOGO_FRAME_COUNT := 48
const LOGO_FPS := 8.0

var _bg_stage: MainMenuBackground
var _menu_ui_root: Control
var _center_stack: Control
var _logo_rect: TextureRect
var _logo_frames: Array[Texture2D] = []
var _logo_elapsed: float = 0.0
var _logo_frame_idx: int = 0
var _current_time_tint: Color = Color.WHITE
var _is_launching_journey: bool = false

var _menu_panel: TextureRect
var _menu_column: VBoxContainer
var _continue_btn: Button
var _new_btn: Button
var _load_btn: Button
var _settings_btn: Button
var _credits_btn: Button
var _quit_btn: Button
var _status_lbl: Label
var _buttons: Array[Button] = []
var _button_visuals: Dictionary = {}
var _suppress_hover_sfx: bool = true

var _char_select: CharacterSelectScreen
var _save_load: LoadGameScreen
var _pause_settings: SettingsScreen
var _ending_credits: CreditsScreen
var _prologue_cutscene: CutscenePrologueOverlay
var _confirm_quit: QuitConfirmDialog
var _quit_stay_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	WorldRouter.current_area_id = "main_menu"
	_build_animated_backdrop()
	_build_foreground_ui()
	_build_subscreens()
	_refresh_save_availability()
	_suppress_hover_sfx = false


func _build_animated_backdrop() -> void:
	_bg_stage = MainMenuBackground.new()
	add_child(_bg_stage)


func _build_foreground_ui() -> void:
	_menu_ui_root = Control.new()
	_menu_ui_root.name = "MenuUiRoot"
	_menu_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_menu_ui_root)

	# Centered composition stack keeping logo + panel + buttons harmoniously centered across resolutions
	_center_stack = Control.new()
	_center_stack.name = "CenteredMenuStack"
	_center_stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_center_stack.offset_left = -96.0
	_center_stack.offset_right = 96.0
	_center_stack.offset_top = -180.0
	_center_stack.offset_bottom = 180.0
	_center_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_ui_root.add_child(_center_stack)

	# 1. Living Legacy R02 Animated Logo (48 frames @ 8 FPS, seamless 6s loop, immediate full visibility)
	for i in range(1, LOGO_FRAME_COUNT + 1):
		var ftex := PamanaUITheme.load_tex("%slogo_F%02d.png" % [MENU_LOGO_DIR, i])
		if ftex:
			_logo_frames.append(ftex)

	_logo_rect = TextureRect.new()
	_logo_rect.name = "AnimatedLogo"
	_logo_rect.position = Vector2(11, 6)
	_logo_rect.size = Vector2(170, 96) # Preserves exact 762x430 ratio (1.7721), centered on x=320
	_logo_rect.texture = _logo_frames[0] if not _logo_frames.is_empty() else null
	_logo_rect.modulate = Color.WHITE
	_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_stack.add_child(_logo_rect)

	# 2. Grand Heritage Button Background Panel centered directly beneath the separate animated logo
	_menu_panel = TextureRect.new()
	_menu_panel.name = "GrandHeritagePanel"
	_menu_panel.position = Vector2(15, 108)
	_menu_panel.size = Vector2(162, 244) # Preserves exact 1008x1517 ratio (0.6645), centered on x=320
	_menu_panel.texture = PamanaUITheme.load_tex(MENU_PANEL_TEX)
	_menu_panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_menu_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_menu_panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_menu_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_stack.add_child(_menu_panel)

	# 3. Six Ornate Buttons cleanly centered inside the safe emerald interior (clear of top crest & bottom gem)
	_menu_column = VBoxContainer.new()
	_menu_column.name = "MenuButtonsColumn"
	_menu_column.position = Vector2(44, 154)
	_menu_column.size = Vector2(104, 159)
	_menu_column.add_theme_constant_override("separation", 3)
	_center_stack.add_child(_menu_column)

	_continue_btn = _add_menu_button("ContinueJourney", "continue_normal.png", "continue_hovered.png", _on_continue_pressed)
	_new_btn = _add_menu_button("NewGame", "new_game_normal.png", "new_game_hovered.png", _on_new_game_pressed)
	_load_btn = _add_menu_button("LoadGame", "load_game_normal.png", "load_game_hovered.png", _on_load_game_pressed)
	_settings_btn = _add_menu_button("Settings", "settings_normal.png", "settings_hovered.png", _on_settings_pressed)
	_credits_btn = _add_menu_button("Credits", "credits_normal.png", "credits_hovered.png", _on_credits_pressed)
	_quit_btn = _add_menu_button("Quit", "quit_normal.png", "quit_hovered.png", _on_quit_pressed)

	for i in range(_buttons.size()):
		var prev_b := _buttons[(_buttons.size() + i - 1) % _buttons.size()]
		var next_b := _buttons[(i + 1) % _buttons.size()]
		_buttons[i].focus_neighbor_top = prev_b.get_path()
		_buttons[i].focus_neighbor_bottom = next_b.get_path()

	# Dark gold-trimmed footer pill cleanly anchored bottom-right, shrunk-to-fit clear of centered panel
	var status_pill := PanelContainer.new()
	status_pill.name = "StatusPill"
	status_pill.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	status_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	status_pill.grow_vertical = Control.GROW_DIRECTION_BEGIN
	status_pill.offset_left = -8.0
	status_pill.offset_top = -22.0
	status_pill.offset_right = -8.0
	status_pill.offset_bottom = -6.0
	status_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	status_pill.z_index = 2
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.08, 0.14, 0.10, 0.86)
	pill_sb.border_color = PamanaUITheme.COLOR_AMBER
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(3)
	pill_sb.content_margin_left = 7
	pill_sb.content_margin_right = 7
	pill_sb.content_margin_top = 2
	pill_sb.content_margin_bottom = 2
	status_pill.add_theme_stylebox_override("panel", pill_sb)
	_menu_ui_root.add_child(status_pill)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 6)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_CREAM)
	status_pill.add_child(_status_lbl)

	# Heritage & Harvest V2.0 Quit confirmation dialog (centered responsively across resolutions)
	_confirm_quit = QuitConfirmDialog.new()
	_confirm_quit.name = "QuitConfirmDialog"
	_confirm_quit.z_index = 24
	_confirm_quit.quit_confirmed.connect(func(): get_tree().quit())
	_confirm_quit.stay_requested.connect(_close_quit_dialog)
	add_child(_confirm_quit)
	_quit_stay_btn = _confirm_quit.get_stay_button()


func _add_menu_button(btn_key: String, normal_file: String, hovered_file: String, cb: Callable) -> Button:
	var n_tex := PamanaUITheme.load_tex(MENU_BTN_DIR + normal_file)
	var h_tex := PamanaUITheme.load_tex(MENU_BTN_DIR + hovered_file)

	var b := Button.new()
	b.name = btn_key + "Btn"
	b.text = ""
	b.flat = true
	b.custom_minimum_size = Vector2(104, 24) # Preserves exact 750x174 ratio (4.3103) inside safe panel margin
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty_sb := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty_sb)

	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sprite.texture = n_tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sprite)

	_button_visuals[b] = {
		"sprite": sprite,
		"normal": n_tex,
		"hovered": h_tex,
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

	_menu_column.add_child(b)
	_buttons.append(b)
	return b


func _update_button_visual(b: Button) -> void:
	if not b or not _button_visuals.has(b):
		return
	var info := _button_visuals[b] as Dictionary
	var sprite := info["sprite"] as TextureRect
	var n_tex := info["normal"] as Texture2D
	var h_tex := info["hovered"] as Texture2D

	if b.disabled:
		sprite.texture = n_tex
		sprite.modulate = Color(0.56, 0.58, 0.55, 0.72)
	elif b.button_pressed and h_tex:
		sprite.texture = h_tex
		sprite.modulate = Color(0.92, 0.92, 0.88, 1.0)
	elif (b.is_hovered() or b.has_focus()) and h_tex:
		sprite.texture = h_tex
		sprite.modulate = Color.WHITE
	else:
		sprite.texture = n_tex
		sprite.modulate = Color.WHITE


func _refresh_all_button_visuals() -> void:
	for b: Button in _buttons:
		_update_button_visual(b)


func _set_menu_ui_visible(vis: bool) -> void:
	if _menu_ui_root:
		_menu_ui_root.visible = vis
	for b: Button in _buttons:
		b.focus_mode = Control.FOCUS_ALL if vis else Control.FOCUS_NONE


func _build_subscreens() -> void:
	_char_select = CharacterSelectScreen.new()
	_char_select.z_index = 15
	_char_select.confirmed.connect(_on_character_confirmed)
	_char_select.cancelled.connect(func(): _refresh_save_availability())
	add_child(_char_select)

	_save_load = LoadGameScreen.new()
	_save_load.z_index = 15
	_save_load.closed.connect(_refresh_save_availability)
	add_child(_save_load)

	_pause_settings = SettingsScreen.new()
	_pause_settings.z_index = 15
	_pause_settings.closed.connect(_refresh_save_availability)
	add_child(_pause_settings)

	_ending_credits = CreditsScreen.new()
	_ending_credits.z_index = 15
	_ending_credits.closed.connect(_refresh_save_availability)
	add_child(_ending_credits)

	_prologue_cutscene = CutscenePrologueOverlay.new()
	_prologue_cutscene.cutscene_finished.connect(_on_prologue_finished)
	add_child(_prologue_cutscene)


func _process(delta: float) -> void:
	if not _logo_rect or _logo_frames.is_empty():
		return
	if PamanaUITheme._is_reduced_motion():
		if _logo_frame_idx != 0:
			_logo_frame_idx = 0
			_logo_rect.texture = _logo_frames[0]
		return
	_logo_elapsed = fmod(_logo_elapsed + delta, float(LOGO_FRAME_COUNT) / LOGO_FPS)
	var next_idx := clampi(int(floor(_logo_elapsed * LOGO_FPS)), 0, _logo_frames.size() - 1)
	if next_idx != _logo_frame_idx:
		_logo_frame_idx = next_idx
		_logo_rect.texture = _logo_frames[next_idx]


func _refresh_save_availability() -> void:
	_set_menu_ui_visible(true)
	var has_save := GameStateManager.has_save_file()
	_continue_btn.disabled = not has_save
	var ref_minutes := 390.0
	var period_tag := "Dawn"
	if has_save:
		var rec_idx := GameStateManager.get_most_recent_slot_index()
		var m := GameStateManager.get_story_slot_metadata(rec_idx)
		ref_minutes = float(m.get("minutes", 390.0))
		period_tag = _period_for_minutes(ref_minutes)
		_status_lbl.text = "Slot %d (%s) • %s • Day %d" % [
			rec_idx + 1,
			period_tag,
			str(m.get("mc_name", "Marco")),
			int(m.get("day", 1)),
		]
		var prev_sup := _suppress_hover_sfx
		_suppress_hover_sfx = true
		_continue_btn.grab_focus()
		_suppress_hover_sfx = prev_sup
	else:
		var sys := Time.get_time_dict_from_system()
		ref_minutes = float(int(sys.get("hour", 7)) * 60 + int(sys.get("minute", 0)))
		period_tag = _period_for_minutes(ref_minutes)
		_status_lbl.text = "%s Sky • Start a New Journey" % period_tag
		var prev_sup := _suppress_hover_sfx
		_suppress_hover_sfx = true
		_new_btn.grab_focus()
		_suppress_hover_sfx = prev_sup
	_refresh_all_button_visuals()
	_apply_time_of_day_tint(ref_minutes)


func _period_for_minutes(m: float) -> String:
	var w := fposmod(m, 1440.0)
	if w >= 300.0 and w < 420.0: return "Dawn"
	elif w >= 420.0 and w < 660.0: return "Morning"
	elif w >= 660.0 and w < 840.0: return "Midday"
	elif w >= 840.0 and w < 1020.0: return "Afternoon"
	elif w >= 1020.0 and w < 1140.0: return "Sunset"
	elif w >= 1140.0 and w < 1260.0: return "Evening"
	return "Nighttime"


func _apply_time_of_day_tint(minutes_val: float) -> void:
	var tint := Color.WHITE
	var m := fposmod(minutes_val, 1440.0)
	if m < 330.0 or m >= 1230.0:
		tint = Color(0.66, 0.72, 0.92, 1.0) # Soft starlit night
	elif m >= 1020.0 and m < 1230.0:
		tint = Color(1.0, 0.86, 0.74, 1.0)  # Golden-amber sunset
	elif m >= 330.0 and m < 440.0:
		tint = Color(0.98, 0.92, 0.88, 1.0) # Soft dawn warmth
	_current_time_tint = tint
	if _bg_stage:
		_bg_stage.set_time_tint(tint)


func get_transition_visual_state() -> Dictionary:
	return {
		"time_tint": _current_time_tint,
		"logo_elapsed": _logo_elapsed,
	}


func _on_continue_pressed() -> void:
	if _is_launching_journey or WorldRouter.is_transitioning() or LoadingTransition.is_active():
		return
	if not GameStateManager.has_save_file():
		return
	_is_launching_journey = true
	var rec_idx := GameStateManager.get_most_recent_slot_index()
	var ok := GameStateManager.load_from_slot_featured(rec_idx, "Continuing Journey", _current_time_tint, _logo_elapsed)
	if not ok:
		_is_launching_journey = false
		_status_lbl.text = "Could not load saved file — try New Game or Load Game."


func _on_new_game_pressed() -> void:
	_set_menu_ui_visible(false)
	_char_select.open_screen(true)


func _on_load_game_pressed() -> void:
	_set_menu_ui_visible(false)
	_save_load.open_modal("load_only")


func _on_settings_pressed() -> void:
	_set_menu_ui_visible(false)
	_pause_settings.open_settings_only()


func _on_credits_pressed() -> void:
	_set_menu_ui_visible(false)
	_ending_credits.open_ending("credits")


func _on_quit_pressed() -> void:
	for b: Button in _buttons:
		b.focus_mode = Control.FOCUS_NONE
	_confirm_quit.open_dialog()


func _close_quit_dialog() -> void:
	_confirm_quit.close_dialog()
	for b: Button in _buttons:
		b.focus_mode = Control.FOCUS_ALL
	_quit_btn.grab_focus()
	_refresh_all_button_visuals()


func _on_character_confirmed(gender: String, player_name: String) -> void:
	_char_select.close_screen()
	GameStateManager.start_fresh_game(gender, player_name)
	if _prologue_cutscene:
		_prologue_cutscene.play_prologue()
	else:
		_on_prologue_finished(false)


func _on_prologue_finished(_skipped: bool) -> void:
	if _is_launching_journey or WorldRouter.is_transitioning() or LoadingTransition.is_active():
		return
	_is_launching_journey = true
	GameStateManager.mark_cutscene_played("cutscene_01")
	GameStateManager.mark_cutscene_played("CS_INTRO_01")
	GameStateManager.set_intro_part2_pending(true)
	GameStateManager.save_game(false)
	WorldRouter.travel_to_featured("map01a_farm", "intro_north", "Beginning Your Journey — Family Farm", _current_time_tint, _logo_elapsed)
