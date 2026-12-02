extends Control
class_name Map01AHud
## PAMANA Heritage & Harvest V3.0 Core Gameplay HUD & End-of-Day Sleep Summary
## Uses aspect-locked mipmapped V3.0 HUD artwork (res://art/hud_ui/), bundled Heritage Serif
## typography (res://art/fonts/), crisp pixel item sprites in hotbar slots, and hosts all
## functional in-game modals with clean TimeManager pause-reason ref-counting.

signal sleep_confirmed

const HUD_DIR := "res://art/hud_ui/"
const FONT_DIR := "res://art/fonts/"

const COLOR_WALNUT_DARK := Color("#361f12")
const COLOR_WALNUT_BODY := Color("#4b2f1a")
const COLOR_WALNUT_MUTED := Color("#5a3d24")
const COLOR_FOREST_TEXT := Color("#234d26")
const COLOR_CREAM_BRIGHT := Color("#f8f0da")
const COLOR_CREAM_SOFT := Color("#e8dcc0")
const COLOR_GOLD_BRIGHT := Color("#ffe27a")
const COLOR_OUTLINE_DARK := Color("#132016")

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _tex_cache: Dictionary = {}

var _top_lbl: Label
var _obj_header_lbl: Label
var _obj_count_lbl: Label
var _obj_desc_lbl: Label
var _obj_progress_lbl: Label
var _obj_marker_rect: TextureRect
var _obj_tracker: Control
var _subquest_panel: Panel
var _subquest_vbox: VBoxContainer
var _upcoming_rule: ColorRect
var _upcoming_lbl: Label
var _tools_row: HBoxContainer
var _active_row_arrow: Label = null
var _obj_pulse_t: float = 0.0
var _mq_complete_banner: Panel
var _mq_banner_title: Label
var _mq_banner_sub: Label
var _mq_banner_tween: Tween = null
var _pesos_lbl: Label
var _level_lbl: Label
var _level_xp_lbl: Label
var _hud_xp_clip: Control
var _hud_xp_max_w: float = 61.0
var _clock_day_lbl: Label
var _clock_time_lbl: Label
var _clock_period_lbl: Label
var _clock_icon_rect: TextureRect
var _toast_lbl: Label
var _toast_timer: float = 0.0
var _slot_panels: Array[PanelContainer] = []
var _slot_bgs: Array[TextureRect] = []
var _slot_icons: Array[TextureRect] = []
var _slot_counts: Array[Label] = []
var _util_buttons: Array[Button] = []

var _sleep_modal: Control
var _sleep_box: Control
var _sleep_lv_lbl: Label
var _sleep_day_lbl: Label
var _sleep_xp_lbl: Label
var _sleep_xp_bar: ProgressBar
var _sleep_xp_clip: Control
var _sleep_xp_max_w: float = 195.0
var _sleep_summary_lbl: Label

var _setup_modal: CharacterSetupModal
var _prologue: CutscenePrologueOverlay
var _inventory_modal: InventoryModal
var _journal_modal: JournalModal
var _pause_modal: PauseSettingsModal
var _save_modal: SaveLoadModal
var _mercado_modal: MercadoShopModal
var _pandayan_modal: PandayanModal
var _ending_screen: EndingCreditsScreen
var _notifications: NotificationToastManager
var _hotbar_tooltip: PanelContainer

var _sleep_cb: Callable = Callable()

# Pre-cached textures (zero per-tick allocations)
var _tex_slot_normal: Texture2D
var _tex_slot_selected: Texture2D
var _tex_btn_normal: Texture2D
var _tex_btn_hover: Texture2D
var _tex_obj_active: Texture2D
var _tex_obj_completed: Texture2D
var _period_icons: Dictionary = {}
var _last_slot_ids: Array[String] = []
var _last_clock_text: String = ""
var _last_clock_day: String = ""
var _last_clock_period: String = ""


func setup(sleep_callback: Callable) -> void:
	_sleep_cb = sleep_callback


func _load_hud_tex(fname: String) -> Texture2D:
	if _tex_cache.has(fname):
		return _tex_cache[fname] as Texture2D
	var tex := PamanaUITheme.load_tex(HUD_DIR + fname)
	_tex_cache[fname] = tex
	return tex


func _load_font_with_fallback(path: String, fallback_font: FontFile) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback_font != null:
			f.fallbacks = [fallback_font]
		return f
	return ThemeDB.fallback_font


func _load_fonts_and_textures() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_DIR + "heritage_serif_peso_fallback.ttf") != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_DIR + "heritage_serif_regular.ttf", fb)
	_font_bold = _load_font_with_fallback(FONT_DIR + "heritage_serif_bold.ttf", fb)
	_font_italic = _load_font_with_fallback(FONT_DIR + "heritage_serif_italic.ttf", fb)

	_tex_slot_normal = _load_hud_tex("hud_hotbar_slot_normal.png")
	_tex_slot_selected = _load_hud_tex("hud_hotbar_slot_selected.png")
	_tex_btn_normal = _load_hud_tex("hud_btn_frame_normal.png")
	_tex_btn_hover = _load_hud_tex("hud_btn_frame_hover.png")
	_tex_obj_active = _load_hud_tex("hud_objective_active.png")
	_tex_obj_completed = _load_hud_tex("hud_objective_completed.png")


func _make_hud_tex_rect(fname: String, rect_pos: Vector2, rect_size: Vector2, keep_aspect: bool = true) -> TextureRect:
	var tr := TextureRect.new()
	tr.position = rect_pos
	tr.size = rect_size
	tr.texture = _load_hud_tex(fname)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _style_label(lbl: Label, font: Font, font_size: int, color: Color, outline_size: int = 0, outline_col: Color = COLOR_OUTLINE_DARK) -> void:
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	if outline_size > 0:
		lbl.add_theme_color_override("font_outline_color", outline_col)
		lbl.add_theme_constant_override("outline_size", outline_size)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_load_fonts_and_textures()
	_build_period_icons()
	_build_clock_widget()
	_build_top_bar()
	_build_hotbar()
	_build_toast()
	_build_sleep_modal()
	_build_modals()

	InventoryManager.inventory_changed.connect(refresh)
	InventoryManager.hotbar_selection_changed.connect(_on_refresh_int)
	InventoryManager.pesos_changed.connect(_on_refresh_int)
	InventoryManager.xp_changed.connect(_on_refresh_xp)
	InventoryManager.evidence_logged.connect(_on_evidence_logged)
	QuestManager.quest_updated.connect(_on_quest_updated)
	if QuestManager.has_signal("subquest_completed"):
		QuestManager.subquest_completed.connect(_on_subquest_completed)
	if QuestManager.has_signal("chapter_completed"):
		QuestManager.chapter_completed.connect(_on_chapter_completed)
	if QuestManager.has_signal("objective_flag_changed"):
		QuestManager.objective_flag_changed.connect(_on_objective_flag_changed)
	if TimeManager.has_signal("ten_minute_changed"):
		TimeManager.ten_minute_changed.connect(_on_refresh_clock)
	if TimeManager.has_signal("day_changed"):
		TimeManager.day_changed.connect(_on_day_changed)
	if TimeManager.has_signal("phase_changed"):
		TimeManager.phase_changed.connect(_on_period_changed)

	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	if gsm and gsm.has_signal("protagonist_changed"):
		if not gsm.protagonist_changed.is_connected(_on_refresh_protagonist):
			gsm.protagonist_changed.connect(_on_refresh_protagonist)
	if gsm and gsm.has_signal("deduction_solved"):
		if not gsm.deduction_solved.is_connected(_on_deduction_solved):
			gsm.deduction_solved.connect(_on_deduction_solved)
	if InventoryManager.has_signal("tool_upgraded"):
		InventoryManager.tool_upgraded.connect(_on_tool_upgraded)
	if WorldRouter and WorldRouter.has_signal("travel_blocked"):
		if not WorldRouter.travel_blocked.is_connected(_on_travel_blocked):
			WorldRouter.travel_blocked.connect(_on_travel_blocked)
	refresh()


func _exit_tree() -> void:
	if InventoryManager.inventory_changed.is_connected(refresh):
		InventoryManager.inventory_changed.disconnect(refresh)
	if InventoryManager.hotbar_selection_changed.is_connected(_on_refresh_int):
		InventoryManager.hotbar_selection_changed.disconnect(_on_refresh_int)
	if InventoryManager.pesos_changed.is_connected(_on_refresh_int):
		InventoryManager.pesos_changed.disconnect(_on_refresh_int)
	if InventoryManager.xp_changed.is_connected(_on_refresh_xp):
		InventoryManager.xp_changed.disconnect(_on_refresh_xp)
	if InventoryManager.evidence_logged.is_connected(_on_evidence_logged):
		InventoryManager.evidence_logged.disconnect(_on_evidence_logged)
	if QuestManager.quest_updated.is_connected(_on_quest_updated):
		QuestManager.quest_updated.disconnect(_on_quest_updated)
	if QuestManager.has_signal("subquest_completed") and QuestManager.subquest_completed.is_connected(_on_subquest_completed):
		QuestManager.subquest_completed.disconnect(_on_subquest_completed)
	if QuestManager.has_signal("chapter_completed") and QuestManager.chapter_completed.is_connected(_on_chapter_completed):
		QuestManager.chapter_completed.disconnect(_on_chapter_completed)
	if QuestManager.has_signal("objective_flag_changed") and QuestManager.objective_flag_changed.is_connected(_on_objective_flag_changed):
		QuestManager.objective_flag_changed.disconnect(_on_objective_flag_changed)
	if TimeManager.has_signal("ten_minute_changed") and TimeManager.ten_minute_changed.is_connected(_on_refresh_clock):
		TimeManager.ten_minute_changed.disconnect(_on_refresh_clock)
	if TimeManager.has_signal("day_changed") and TimeManager.day_changed.is_connected(_on_day_changed):
		TimeManager.day_changed.disconnect(_on_day_changed)
	if TimeManager.has_signal("phase_changed") and TimeManager.phase_changed.is_connected(_on_period_changed):
		TimeManager.phase_changed.disconnect(_on_period_changed)
	if InventoryManager.has_signal("tool_upgraded") and InventoryManager.tool_upgraded.is_connected(_on_tool_upgraded):
		InventoryManager.tool_upgraded.disconnect(_on_tool_upgraded)
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	if gsm and gsm.has_signal("deduction_solved") and gsm.deduction_solved.is_connected(_on_deduction_solved):
		gsm.deduction_solved.disconnect(_on_deduction_solved)
	if WorldRouter and WorldRouter.has_signal("travel_blocked") and WorldRouter.travel_blocked.is_connected(_on_travel_blocked):
		WorldRouter.travel_blocked.disconnect(_on_travel_blocked)


func _build_modals() -> void:
	_notifications = NotificationToastManager.new()
	add_child(_notifications)

	_inventory_modal = InventoryModal.new()
	_inventory_modal.closed.connect(refresh)
	add_child(_inventory_modal)

	_journal_modal = JournalModal.new()
	_journal_modal.closed.connect(refresh)
	add_child(_journal_modal)

	_save_modal = SaveLoadModal.new()
	_save_modal.closed.connect(refresh)
	_save_modal.save_completed.connect(func(is_cp: bool):
		show_toast("Protected MQ6 Checkpoint saved!" if is_cp else "Story progress saved!")
	)
	add_child(_save_modal)

	_pause_modal = PauseSettingsModal.new()
	_pause_modal.closed.connect(refresh)
	_pause_modal.open_inventory_requested.connect(open_inventory)
	_pause_modal.open_journal_requested.connect(func(): open_journal(0))
	_pause_modal.open_save_load_requested.connect(open_save_load)
	_pause_modal.return_to_title_requested.connect(func():
		get_tree().change_scene_to_file("res://ui/main_menu.tscn")
	)
	add_child(_pause_modal)

	_mercado_modal = MercadoShopModal.new()
	_mercado_modal.closed.connect(refresh)
	_mercado_modal.transaction_completed.connect(func(msg: String):
		if _notifications:
			_notifications.push_toast(msg, "pesos")
	)
	add_child(_mercado_modal)

	_pandayan_modal = PandayanModal.new()
	_pandayan_modal.closed.connect(refresh)
	_pandayan_modal.supplies_crafted.connect(func(msg: String):
		if _notifications:
			_notifications.push_toast(msg, "quest")
	)
	add_child(_pandayan_modal)

	_ending_screen = EndingCreditsScreen.new()
	_ending_screen.closed.connect(refresh)
	_ending_screen.continue_farming_requested.connect(func():
		GameStateManager.save_to_slot(GameStateManager.active_save_slot)
		WorldRouter.travel_to("map01a_farm", "default")
	)
	_ending_screen.retry_checkpoint_requested.connect(func():
		if GameStateManager.has_checkpoint_file():
			GameStateManager.load_game(true)
		else:
			WorldRouter.travel_to("map02_barangay", "default")
	)
	_ending_screen.return_to_title_requested.connect(func():
		get_tree().change_scene_to_file("res://ui/main_menu.tscn")
	)
	add_child(_ending_screen)

	_setup_modal = CharacterSetupModal.new()
	_setup_modal.closed.connect(refresh)
	_setup_modal.replay_prologue_requested.connect(play_prologue)
	add_child(_setup_modal)

	_prologue = CutscenePrologueOverlay.new()
	_prologue.cutscene_finished.connect(_on_prologue_finished)
	add_child(_prologue)


func _on_prologue_finished(_skipped: bool) -> void:
	refresh()


func _on_refresh_int(_v: int) -> void:
	refresh()


func _on_refresh_str(_s: String) -> void:
	refresh()


func _on_refresh_xp(_l: int, _x: int, _n: int) -> void:
	refresh()


func _on_evidence_logged(_ev_id: String, title_str: String) -> void:
	refresh()
	if _notifications:
		_notifications.push_toast("Evidence Logged: %s" % title_str, "evidence")


func _on_quest_updated(_subq: String) -> void:
	refresh()


func _on_objective_flag_changed(_flag_key: String, _value: Variant) -> void:
	refresh()


func _on_subquest_completed(subq_id: String) -> void:
	refresh()
	if not QuestManager.consume_subquest_completion_notification(subq_id):
		return
	PamanaUITheme.play_sfx("confirm")
	_pulse_objective_tracker(Color(1.08, 1.05, 0.92, 1.0))
	if _notifications:
		var qd: Dictionary = QuestManager.QUESTS.get(subq_id, {}) as Dictionary
		var sq_title := str(qd.get("title", subq_id))
		_notifications.push_toast("Completed %s — %s" % [subq_id, sq_title], "success")


func _on_chapter_completed(chapter_num: int) -> void:
	refresh()
	if not QuestManager.consume_chapter_completion_notification(chapter_num):
		return
	var ch_title := QuestManager.get_chapter_title(chapter_num)
	PamanaUITheme.play_sfx("success")
	_pulse_objective_tracker(Color(1.16, 1.10, 0.84, 1.0))
	if _notifications:
		_notifications.push_toast("Main Quest %d — %s Completed!" % [chapter_num, ch_title], "success")
	_show_main_quest_completed_banner(chapter_num, ch_title)


func _pulse_objective_tracker(tint: Color) -> void:
	if not _obj_tracker or not is_instance_valid(_obj_tracker) or PamanaUITheme._is_reduced_motion():
		return
	var tw := create_tween()
	tw.tween_property(_obj_tracker, "modulate", tint, 0.14).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_obj_tracker, "modulate", Color.WHITE, 0.34).set_trans(Tween.TRANS_SINE)


func _show_main_quest_completed_banner(chapter_num: int, ch_title: String) -> void:
	if not _mq_complete_banner or not is_instance_valid(_mq_complete_banner):
		return
	if _mq_banner_tween and _mq_banner_tween.is_valid():
		_mq_banner_tween.kill()
	_mq_banner_title.text = "Main Quest %d — %s Completed!" % [chapter_num, ch_title]
	if chapter_num < 5:
		var next_ch := chapter_num + 1
		_mq_banner_sub.text = "Archived to Journal  •  Next: MQ %d — %s" % [next_ch, QuestManager.get_chapter_title(next_ch)]
	elif chapter_num == 5:
		_mq_banner_sub.text = "Archived to Journal  •  MQ 6 Ready (Confirm in Barangay Hall)"
	else:
		_mq_banner_sub.text = "Archived to Journal  •  Final Story Chapter Completed"

	_mq_complete_banner.visible = true
	if PamanaUITheme._is_reduced_motion():
		_mq_complete_banner.modulate.a = 1.0
		_mq_complete_banner.scale = Vector2.ONE
		_mq_banner_tween = create_tween()
		_mq_banner_tween.tween_interval(2.6)
		_mq_banner_tween.tween_callback(func():
			if _mq_complete_banner and is_instance_valid(_mq_complete_banner):
				_mq_complete_banner.visible = false
		)
	else:
		_mq_complete_banner.pivot_offset = _mq_complete_banner.size * 0.5
		_mq_complete_banner.modulate.a = 0.0
		_mq_complete_banner.scale = Vector2(0.92, 0.92)
		_mq_banner_tween = create_tween()
		_mq_banner_tween.set_parallel(true)
		_mq_banner_tween.tween_property(_mq_complete_banner, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_mq_banner_tween.tween_property(_mq_complete_banner, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_mq_banner_tween.chain().tween_interval(2.5)
		_mq_banner_tween.chain().tween_property(_mq_complete_banner, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE)
		_mq_banner_tween.chain().tween_callback(func():
			if _mq_complete_banner and is_instance_valid(_mq_complete_banner):
				_mq_complete_banner.visible = false
		)


func _on_refresh_clock(_d: int, _h: int, _m: int) -> void:
	refresh_clock()


func _on_day_changed(_new_day: int) -> void:
	refresh_clock()


func _on_period_changed(_period: String) -> void:
	refresh_clock()


func _on_refresh_protagonist(_gender: String, _name: String) -> void:
	refresh()


func _on_deduction_solved(_ded_id: String, title_str: String) -> void:
	refresh()
	if _notifications:
		_notifications.push_toast("Deduction Proven: %s" % title_str, "evidence")


func _on_tool_upgraded(tool_key: String, new_tier: int) -> void:
	refresh()
	if _notifications:
		_notifications.push_toast("Tool Upgraded: %s -> Lv.%d!" % [tool_key.capitalize(), new_tier], "quest")


func _on_travel_blocked(_area_id: String, reason: String) -> void:
	PamanaUITheme.play_sfx("error")
	show_toast(reason)


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_lbl:
			_toast_lbl.visible = false
	if not PamanaUITheme._is_reduced_motion():
		_obj_pulse_t += delta * 4.2
		var pulse := 0.5 + 0.5 * sin(_obj_pulse_t)
		if _obj_marker_rect and _obj_marker_rect.visible:
			_obj_marker_rect.position.y = 26.0 + sin(_obj_pulse_t) * 1.1
		if _active_row_arrow and is_instance_valid(_active_row_arrow):
			_active_row_arrow.modulate = Color(1.0, 0.94 + pulse * 0.06, 0.72 + pulse * 0.28, 0.76 + pulse * 0.24)
	else:
		if _obj_marker_rect:
			_obj_marker_rect.position.y = 26.0
		if _active_row_arrow and is_instance_valid(_active_row_arrow):
			_active_row_arrow.modulate = Color.WHITE


func _unhandled_input(event: InputEvent) -> void:
	var cc := get_node_or_null("/root/CinematicCoordinator")
	if cc and cc.has_method("is_active") and bool(cc.call("is_active")):
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var kc := (event as InputEventKey).keycode
	if kc == KEY_ESCAPE:
		if close_top_modal():
			get_viewport().set_input_as_handled()
			return
		# Only open Pause Menu if Dialogue is NOT currently active
		var dlg := get_parent().get_node_or_null("PamanaDialogueBox") if get_parent() else null
		if dlg and dlg.has_method("is_dialogue_active") and bool(dlg.call("is_dialogue_active")):
			return
		open_pause()
		get_viewport().set_input_as_handled()
	elif kc == KEY_I:
		if _inventory_modal and _inventory_modal.visible:
			_inventory_modal.close_modal()
			get_viewport().set_input_as_handled()
		elif not is_modal_open():
			open_inventory()
			get_viewport().set_input_as_handled()
	elif kc == KEY_J:
		if _journal_modal and _journal_modal.visible:
			_journal_modal.close_modal()
			get_viewport().set_input_as_handled()
		elif not is_modal_open():
			open_journal(0)
			get_viewport().set_input_as_handled()
	elif kc == KEY_F5:
		if _save_modal and _save_modal.visible:
			_save_modal.close_modal()
			get_viewport().set_input_as_handled()
		elif not is_modal_open():
			open_save_load()
			get_viewport().set_input_as_handled()


func close_top_modal() -> bool:
	if _setup_modal and _setup_modal.visible:
		_setup_modal.close_modal(); return true
	if _save_modal and _save_modal.visible:
		_save_modal.close_modal(); return true
	if _inventory_modal and _inventory_modal.visible:
		_inventory_modal.close_modal(); return true
	if _journal_modal and _journal_modal.visible:
		_journal_modal.close_modal(); return true
	if _mercado_modal and _mercado_modal.visible:
		_mercado_modal.close_modal(); return true
	if _pandayan_modal and _pandayan_modal.visible:
		_pandayan_modal.close_modal(); return true
	if _pause_modal and _pause_modal.visible:
		_pause_modal.close_modal(); return true
	if _sleep_modal and _sleep_modal.visible:
		close_sleep_modal(); return true
	if _ending_screen and _ending_screen.visible:
		_ending_screen.close_screen(); return true
	return false


func is_modal_open() -> bool:
	return (
		(_sleep_modal != null and _sleep_modal.visible)
		or (_setup_modal != null and _setup_modal.visible)
		or (_prologue != null and _prologue.is_active())
		or (_inventory_modal != null and _inventory_modal.visible)
		or (_journal_modal != null and _journal_modal.visible)
		or (_pause_modal != null and _pause_modal.visible)
		or (_save_modal != null and _save_modal.visible)
		or (_mercado_modal != null and _mercado_modal.visible)
		or (_pandayan_modal != null and _pandayan_modal.visible)
		or (_ending_screen != null and _ending_screen.visible)
	)


func open_character_setup() -> void:
	if _setup_modal:
		_setup_modal.open_modal()


func open_inventory() -> void:
	if _inventory_modal:
		_inventory_modal.open_modal()


func open_journal(tab_idx: int = 0) -> void:
	if _journal_modal:
		_journal_modal.open_modal(tab_idx)


func open_pause() -> void:
	if _pause_modal:
		_pause_modal.open_pause()


func open_save_load() -> void:
	if _save_modal:
		_save_modal.open_modal("ingame")


func open_mercado(initial_tab: String = "buy") -> void:
	if _mercado_modal:
		_mercado_modal.open_modal(initial_tab)


func open_pandayan() -> void:
	if _pandayan_modal:
		_pandayan_modal.open_modal()


func open_ending(kind: String) -> void:
	if _ending_screen:
		_ending_screen.open_ending(kind)


func play_prologue() -> void:
	if _prologue:
		_prologue.play_prologue()


func show_tutorial(tutorial_id: String, title_txt: String, body_txt: String) -> bool:
	if _notifications:
		return _notifications.show_tutorial(tutorial_id, title_txt, body_txt)
	return false


func open_sleep_modal() -> void:
	if not _sleep_modal or _sleep_modal.visible:
		return
	var xp_cur: int = InventoryManager.farming_xp
	var xp_req: int = maxi(1, InventoryManager.get_xp_for_next_level())
	var xp_ratio: float = clampf(float(xp_cur) / float(xp_req), 0.0, 1.0)
	if _sleep_lv_lbl:
		_sleep_lv_lbl.text = "Lv.%d" % InventoryManager.farming_level
	if _sleep_day_lbl:
		_sleep_day_lbl.text = "Day %d" % TimeManager.current_day
	if _sleep_xp_lbl:
		_sleep_xp_lbl.text = "%d / %d XP" % [xp_cur, xp_req]
	if _sleep_xp_bar:
		_sleep_xp_bar.max_value = float(xp_req)
		_sleep_xp_bar.value = float(xp_cur)
	if _sleep_xp_clip:
		_sleep_xp_clip.size.x = floorf(_sleep_xp_max_w * xp_ratio)
	if _sleep_summary_lbl:
		_sleep_summary_lbl.text = "Day %d  •  ₱%d  •  Evidence: %d\nWatered crops on the farm will grow overnight and a new day begins at 6:00 AM." % [
			TimeManager.current_day,
			InventoryManager.pesos,
			InventoryManager.evidence.size(),
		]
	_sleep_modal.visible = true
	TimeManager.add_pause_reason("sleep_modal")
	PamanaUITheme.animate_modal_open(_sleep_modal, _sleep_box)


func close_sleep_modal() -> void:
	if _sleep_modal:
		_sleep_modal.visible = false
	TimeManager.remove_pause_reason("sleep_modal")


func show_toast(msg: String) -> void:
	if _toast_lbl:
		_toast_lbl.text = msg
		_toast_lbl.visible = true
		_toast_timer = 3.5
	if _notifications:
		var kind := "info"
		if msg.contains("₱") or msg.contains("Sold") or msg.contains("Bought"):
			kind = "pesos"
		elif msg.contains("Evidence"):
			kind = "evidence"
		elif msg.contains("Quest") or msg.contains("Repaired") or msg.contains("Restored"):
			kind = "quest"
		elif msg.contains("Saved") or msg.contains("Checkpoint"):
			kind = "save"
		elif msg.contains("Planted") or msg.contains("Harvest") or msg.contains("Water"):
			kind = "crop"
		_notifications.push_toast(msg, kind)


func refresh_clock() -> void:
	var day_txt := TimeManager.get_formatted_day()
	var time_txt := TimeManager.get_formatted_time()
	var period_txt := TimeManager.get_period_label()
	if day_txt == _last_clock_day and time_txt == _last_clock_text and period_txt == _last_clock_period:
		return
	_last_clock_day = day_txt
	_last_clock_text = time_txt
	_last_clock_period = period_txt

	if _clock_day_lbl:
		_clock_day_lbl.text = day_txt
	if _clock_time_lbl:
		_clock_time_lbl.text = time_txt
	if _clock_period_lbl:
		_clock_period_lbl.text = period_txt
		var p_id := TimeManager.get_period_id()
		match p_id:
			"dawn": _clock_period_lbl.add_theme_color_override("font_color", Color("#F5C38A"))
			"morning", "midday", "afternoon": _clock_period_lbl.add_theme_color_override("font_color", Color("#F8E69E"))
			"sunset": _clock_period_lbl.add_theme_color_override("font_color", Color("#F59B6B"))
			"evening": _clock_period_lbl.add_theme_color_override("font_color", Color("#BFAEEB"))
			_: _clock_period_lbl.add_theme_color_override("font_color", Color("#9EC4F0"))
	if _clock_icon_rect:
		var kind := TimeManager.get_period_icon_kind()
		_clock_icon_rect.texture = _period_icons.get(kind, _period_icons.get("sun")) as Texture2D


func refresh() -> void:
	refresh_clock()
	if _pesos_lbl:
		_pesos_lbl.text = "₱%d" % InventoryManager.pesos
	var xp_cur: int = InventoryManager.farming_xp
	var xp_req: int = maxi(1, InventoryManager.get_xp_for_next_level())
	var xp_ratio: float = clampf(float(xp_cur) / float(xp_req), 0.0, 1.0)
	if _level_lbl:
		_level_lbl.text = "Lv.%d" % InventoryManager.farming_level
	if _level_xp_lbl:
		_level_xp_lbl.text = "%d/%d" % [xp_cur, xp_req]
	if _hud_xp_clip:
		_hud_xp_clip.size.x = floorf(_hud_xp_max_w * xp_ratio)

	if _top_lbl or _obj_header_lbl or _obj_desc_lbl:
		var q := QuestManager.get_active_quest()
		var is_completed := false
		if WorldRouter.current_area_id == "map01b_free_farm":
			if _obj_header_lbl:
				_obj_header_lbl.text = "FREE FARMING  •  MAP 01B"
			if _obj_count_lbl:
				_obj_count_lbl.text = "Lv.%d" % InventoryManager.farming_level
			if _top_lbl:
				_top_lbl.text = "Expanded Homestead"
			if _obj_desc_lbl:
				_obj_desc_lbl.text = "Grow crops, orchard trees & livestock."
			if _obj_progress_lbl:
				_obj_progress_lbl.text = "Farming Rank Lv.%d / %d" % [InventoryManager.farming_level, InventoryManager.MAX_FARMING_LEVEL]
			if _subquest_panel:
				_subquest_panel.visible = false
			if _tools_row:
				_tools_row.position = Vector2(510, 76)
			is_completed = InventoryManager.farming_level >= InventoryManager.MAX_FARMING_LEVEL
		else:
			var sq_id := QuestManager.current_subquest_id
			var display_sq_id := sq_id
			var display_q := q
			# Before CS_INTRO_02 activates 1.1, preview upcoming SubQuest 1.1 cleanly without mutating QuestManager state
			if display_sq_id.is_empty() and not QuestManager.is_subquest_completed("1.1") and QuestManager.QUESTS.has("1.1"):
				display_sq_id = "1.1"
				display_q = QuestManager.QUESTS["1.1"] as Dictionary
			var ch_num := QuestManager.get_active_chapter()
			var ch_title := QuestManager.get_chapter_title(ch_num)
			var counts := QuestManager.get_chapter_completion_counts(ch_num)
			if _obj_header_lbl:
				_obj_header_lbl.text = "MQ %d — %s" % [ch_num, ch_title]
			if _obj_count_lbl:
				_obj_count_lbl.text = "%d/%d" % [int(counts["done"]), int(counts["total"])]
			var q_title := str(display_q.get("title", ""))
			if q_title.is_empty():
				q_title = ch_title
			var q_obj := str(display_q.get("objective", ""))
			if _top_lbl:
				_top_lbl.text = ("▸ %s  %s" % [display_sq_id, q_title]) if not display_sq_id.is_empty() else ("▸ %s" % q_title)
			if _obj_desc_lbl:
				_obj_desc_lbl.text = q_obj
			if _obj_progress_lbl:
				var prog_txt := QuestManager.get_active_subquest_progress(display_sq_id if not sq_id.is_empty() else "")
				_obj_progress_lbl.text = prog_txt
				_obj_progress_lbl.visible = not prog_txt.is_empty()
				if _obj_desc_lbl:
					_obj_desc_lbl.size.y = 14 if _obj_progress_lbl.visible else 25
			is_completed = (not sq_id.is_empty() and QuestManager.completed_subquests.has(sq_id)) or QuestManager.is_chapter_completed(6)
			_rebuild_subquest_list(ch_num, display_sq_id)
		if _obj_marker_rect:
			_obj_marker_rect.texture = _tex_obj_completed if is_completed else _tex_obj_active

	if _last_slot_ids.size() != _slot_panels.size():
		_last_slot_ids.resize(_slot_panels.size())
	for i in range(_slot_panels.size()):
		var entry: Dictionary = InventoryManager.hotbar[i]
		var selected := (i == InventoryManager.selected_slot)
		if i < _slot_bgs.size() and _slot_bgs[i] != null:
			_slot_bgs[i].texture = _tex_slot_selected if selected else _tex_slot_normal
		var eid := str(entry.get("id", ""))
		if _last_slot_ids[i] != eid:
			_last_slot_ids[i] = eid
			_slot_icons[i].texture = PamanaUITheme.resolve_item_icon(eid)
		if str(entry.get("kind", "")) == "seed":
			_slot_counts[i].text = str(InventoryManager.get_item_count(eid))
		else:
			_slot_counts[i].text = ""


func _build_clock_widget() -> void:
	# 1. Top-Left Clock & Day/Time Frame (800x221, ar=3.620 -> 180x50, ar=3.600, ZERO stretch)
	var cw := Control.new()
	cw.name = "ClockWidget"
	cw.position = Vector2(8, 6)
	cw.size = Vector2(180, 50)
	cw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cw)

	cw.add_child(_make_hud_tex_rect("hud_clock_frame.png", Vector2.ZERO, cw.size, true))

	# Circular diorama period medallion inside left golden ring
	_clock_icon_rect = TextureRect.new()
	_clock_icon_rect.name = "PeriodIcon"
	_clock_icon_rect.position = Vector2(8, 7)
	_clock_icon_rect.size = Vector2(36, 36)
	_clock_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_clock_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_clock_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_clock_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cw.add_child(_clock_icon_rect)

	# Upper band above horizontal golden rule: DAY 01 + Period label
	_clock_day_lbl = Label.new()
	_clock_day_lbl.position = Vector2(51, 9)
	_clock_day_lbl.size = Vector2(40, 13)
	_clock_day_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_clock_day_lbl, _font_bold, 8, Color("#ffe68a"), 2)
	cw.add_child(_clock_day_lbl)

	_clock_period_lbl = Label.new()
	_clock_period_lbl.position = Vector2(91, 9)
	_clock_period_lbl.size = Vector2(56, 13)
	_clock_period_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_clock_period_lbl, _font_italic, 8, Color("#F8E69E"), 2)
	cw.add_child(_clock_period_lbl)

	# Lower band below horizontal golden rule: Crisp clock readout
	_clock_time_lbl = Label.new()
	_clock_time_lbl.position = Vector2(51, 26)
	_clock_time_lbl.size = Vector2(96, 17)
	_clock_time_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_clock_time_lbl, _font_bold, 11, Color("#fbf3df"), 2)
	cw.add_child(_clock_time_lbl)

	# 2. Peso Currency Indicator beside ClockWidget (640x136, ar=4.706 -> 118x25, ar=4.720)
	var pw := Control.new()
	pw.name = "PesoWidget"
	pw.position = Vector2(192, 6)
	pw.size = Vector2(118, 25)
	pw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pw)

	pw.add_child(_make_hud_tex_rect("hud_peso_frame.png", Vector2.ZERO, pw.size, true))
	pw.add_child(_make_hud_tex_rect("hud_peso_coin.png", Vector2(12, 5), Vector2(16, 16), true))

	_pesos_lbl = Label.new()
	_pesos_lbl.position = Vector2(34, 4)
	_pesos_lbl.size = Vector2(64, 17)
	_pesos_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pesos_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_pesos_lbl, _font_bold, 10, Color("#ffe68a"), 2)
	pw.add_child(_pesos_lbl)

	# 3. Farming Level & Live XP Progression Pill directly below PesoWidget (640x128, ar=5.000 -> 120x24, bottom y=56 matches ClockWidget!)
	var lw := Control.new()
	lw.name = "FarmingLevelWidget"
	lw.position = Vector2(192, 32)
	lw.size = Vector2(120, 24)
	lw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lw)

	# Sprout emblem seated cleanly behind the circular cutout ring of hud_level_frame.png
	lw.add_child(_make_hud_tex_rect("hud_sprout_emblem.png", Vector2(6, 2), Vector2(20, 20), true))
	lw.add_child(_make_hud_tex_rect("hud_level_frame.png", Vector2.ZERO, lw.size, true))

	# Level badge on the left (full height centered), XP counter + bar stacked cleanly on the right
	_level_lbl = Label.new()
	_level_lbl.position = Vector2(28, 3)
	_level_lbl.size = Vector2(25, 17)
	_level_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_level_lbl, _font_bold, 8, Color("#ffe68a"), 2)
	lw.add_child(_level_lbl)

	_level_xp_lbl = Label.new()
	_level_xp_lbl.position = Vector2(54, 1)
	_level_xp_lbl.size = Vector2(51, 10)
	_level_xp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_level_xp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_level_xp_lbl, _font_regular, 6, Color("#f5ead0"), 1)
	lw.add_child(_level_xp_lbl)

	# Live HUD XP Progress Bar cleanly beside Lv.X and below XP counter (52x4, ar=13.000 vs 13.061)
	var xp_host := Control.new()
	xp_host.name = "HudXpBar"
	xp_host.position = Vector2(53, 14)
	xp_host.size = Vector2(52, 4)
	xp_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lw.add_child(xp_host)

	xp_host.add_child(_make_hud_tex_rect("hud_xp_track.png", Vector2.ZERO, xp_host.size, true))
	_hud_xp_max_w = 48.0
	_hud_xp_clip = Control.new()
	_hud_xp_clip.position = Vector2(2, 1)
	_hud_xp_clip.size = Vector2(0, 2)
	_hud_xp_clip.clip_contents = true
	_hud_xp_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_host.add_child(_hud_xp_clip)

	var hud_xp_fill := _make_hud_tex_rect("hud_xp_fill.png", Vector2.ZERO, Vector2(_hud_xp_max_w, 2), false)
	_hud_xp_clip.add_child(hud_xp_fill)


func _build_top_bar() -> void:
	# 1. Top-Right Objective Tracker Frame (840x266, ar=3.158 -> 208x66, ar=3.152, right edge=632)
	var tracker := Control.new()
	tracker.name = "ObjectiveTracker"
	tracker.position = Vector2(424, 6)
	tracker.size = Vector2(208, 66)
	tracker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tracker)
	_obj_tracker = tracker

	tracker.add_child(_make_hud_tex_rect("hud_objective_frame.png", Vector2.ZERO, tracker.size, true))

	# Emerald Header Band: Quest Scroll Emblem + Active Main Quest Title + Progress Fraction
	tracker.add_child(_make_hud_tex_rect("hud_quest_scroll.png", Vector2(9, 5), Vector2(13, 14), true))

	_obj_header_lbl = Label.new()
	_obj_header_lbl.position = Vector2(24, 4)
	_obj_header_lbl.size = Vector2(146, 14)
	_obj_header_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_obj_header_lbl.clip_text = true
	_obj_header_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_style_label(_obj_header_lbl, _font_bold, 8, Color("#ffe68a"), 2)
	tracker.add_child(_obj_header_lbl)

	_obj_count_lbl = Label.new()
	_obj_count_lbl.name = "ObjectiveCountLabel"
	_obj_count_lbl.position = Vector2(170, 4)
	_obj_count_lbl.size = Vector2(30, 14)
	_obj_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_obj_count_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_obj_count_lbl, _font_bold, 7, Color("#dff5ba"), 2)
	tracker.add_child(_obj_count_lbl)

	# Warm Parchment Body: Active/Completed Marker + Current Focus Objective + Live Progress Counter
	_obj_marker_rect = _make_hud_tex_rect("hud_objective_active.png", Vector2(10, 26), Vector2(12, 16), true)
	tracker.add_child(_obj_marker_rect)

	_top_lbl = Label.new()
	_top_lbl.position = Vector2(25, 20)
	_top_lbl.size = Vector2(174, 13)
	_top_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top_lbl.clip_text = true
	_top_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_style_label(_top_lbl, _font_bold, 8, Color("#174728"))
	tracker.add_child(_top_lbl)

	_obj_desc_lbl = Label.new()
	_obj_desc_lbl.position = Vector2(25, 32)
	_obj_desc_lbl.size = Vector2(174, 12)
	_obj_desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_obj_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_obj_desc_lbl.clip_text = true
	_obj_desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_obj_desc_lbl.add_theme_constant_override("line_spacing", -1)
	_style_label(_obj_desc_lbl, _font_italic, 7, COLOR_WALNUT_MUTED)
	tracker.add_child(_obj_desc_lbl)

	_obj_progress_lbl = Label.new()
	_obj_progress_lbl.name = "ObjectiveProgressLabel"
	_obj_progress_lbl.position = Vector2(25, 44)
	_obj_progress_lbl.size = Vector2(174, 11)
	_obj_progress_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_obj_progress_lbl.clip_text = true
	_obj_progress_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_style_label(_obj_progress_lbl, _font_bold, 7, Color("#1f5a30"))
	tracker.add_child(_obj_progress_lbl)

	# 1b. Attached Heritage Subquest Checklist Panel directly beneath ObjectiveTracker
	_subquest_panel = Panel.new()
	_subquest_panel.name = "ObjectiveSubquestPanel"
	_subquest_panel.position = Vector2(428, 70)
	_subquest_panel.size = Vector2(200, 74)
	_subquest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sq_sb := StyleBoxFlat.new()
	sq_sb.bg_color = Color(0.96, 0.91, 0.80, 0.94)
	sq_sb.border_color = Color("#b58438")
	sq_sb.border_width_left = 1
	sq_sb.border_width_right = 1
	sq_sb.border_width_bottom = 1
	sq_sb.border_width_top = 0
	sq_sb.corner_radius_bottom_left = 4
	sq_sb.corner_radius_bottom_right = 4
	sq_sb.shadow_color = Color(0.05, 0.10, 0.06, 0.32)
	sq_sb.shadow_size = 2
	sq_sb.shadow_offset = Vector2(0, 1)
	_subquest_panel.add_theme_stylebox_override("panel", sq_sb)
	add_child(_subquest_panel)

	_subquest_vbox = VBoxContainer.new()
	_subquest_vbox.name = "SubquestList"
	_subquest_vbox.position = Vector2(5, 4)
	_subquest_vbox.size = Vector2(190, 52)
	_subquest_vbox.add_theme_constant_override("separation", 1)
	_subquest_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subquest_panel.add_child(_subquest_vbox)

	_upcoming_rule = ColorRect.new()
	_upcoming_rule.position = Vector2(6, 58)
	_upcoming_rule.size = Vector2(188, 1)
	_upcoming_rule.color = Color(0.71, 0.53, 0.24, 0.45)
	_upcoming_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subquest_panel.add_child(_upcoming_rule)

	_upcoming_lbl = Label.new()
	_upcoming_lbl.name = "UpcomingMainQuestLabel"
	_upcoming_lbl.position = Vector2(6, 60)
	_upcoming_lbl.size = Vector2(188, 12)
	_upcoming_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_upcoming_lbl.clip_text = true
	_upcoming_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_style_label(_upcoming_lbl, _font_italic, 6, Color("#735c42"))
	_subquest_panel.add_child(_upcoming_lbl)

	# 1c. Main Quest Completion Celebration Banner (centered upper-band, non-blocking)
	_mq_complete_banner = Panel.new()
	_mq_complete_banner.name = "MainQuestCompleteBanner"
	_mq_complete_banner.position = Vector2(170, 62)
	_mq_complete_banner.size = Vector2(300, 44)
	_mq_complete_banner.z_index = 45
	_mq_complete_banner.visible = false
	_mq_complete_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ban_sb := StyleBoxFlat.new()
	ban_sb.bg_color = Color(0.08, 0.20, 0.13, 0.96)
	ban_sb.border_color = Color("#e0b152")
	ban_sb.set_border_width_all(2)
	ban_sb.set_corner_radius_all(5)
	ban_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	ban_sb.shadow_size = 4
	ban_sb.shadow_offset = Vector2(0, 2)
	_mq_complete_banner.add_theme_stylebox_override("panel", ban_sb)
	add_child(_mq_complete_banner)

	var ban_rule := ColorRect.new()
	ban_rule.position = Vector2(16, 23)
	ban_rule.size = Vector2(268, 1)
	ban_rule.color = Color(0.88, 0.69, 0.32, 0.55)
	ban_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mq_complete_banner.add_child(ban_rule)

	_mq_banner_title = Label.new()
	_mq_banner_title.position = Vector2(10, 4)
	_mq_banner_title.size = Vector2(280, 18)
	_mq_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mq_banner_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mq_banner_title.clip_text = true
	_style_label(_mq_banner_title, _font_bold, 10, Color("#ffe68a"), 2)
	_mq_complete_banner.add_child(_mq_banner_title)

	_mq_banner_sub = Label.new()
	_mq_banner_sub.position = Vector2(10, 25)
	_mq_banner_sub.size = Vector2(280, 15)
	_mq_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mq_banner_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mq_banner_sub.clip_text = true
	_style_label(_mq_banner_sub, _font_italic, 7, Color("#f5ebd2"), 1)
	_mq_complete_banner.add_child(_mq_banner_sub)

	# 2. Quick-Action Toolbar right under Objective Panel (4 x 26px + 3 x 6px = 122px, right edge=632)
	var tools_row := HBoxContainer.new()
	tools_row.name = "QuickActionToolbar"
	tools_row.position = Vector2(510, 148)
	tools_row.size = Vector2(122, 26)
	tools_row.alignment = BoxContainer.ALIGNMENT_END
	tools_row.add_theme_constant_override("separation", 6)
	add_child(tools_row)
	_tools_row = tools_row

	var empty_sb := StyleBoxEmpty.new()
	var actions := [
		["hud_icon_bag.png", "Satchel [I]", open_inventory],
		["hud_icon_journal.png", "Journal [J]", func(): open_journal(0)],
		["hud_icon_save.png", "Save / Load [F5]", open_save_load],
		["hud_icon_pause.png", "Pause [Esc]", open_pause],
	]
	_util_buttons.clear()
	for act: Array in actions:
		var b := Button.new()
		b.tooltip_text = str(act[1])
		b.custom_minimum_size = Vector2(26, 26)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, empty_sb)

		var bg := TextureRect.new()
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.texture = _tex_btn_normal
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bg)

		var ic := _make_hud_tex_rect(str(act[0]), Vector2(5, 5), Vector2(16, 16), true)
		b.add_child(ic)

		var update_vis := func(active_hi: bool, pressed_down: bool) -> void:
			bg.texture = _tex_btn_hover if active_hi else _tex_btn_normal
			ic.position = Vector2(5, 6) if pressed_down else Vector2(5, 5)
			ic.modulate = Color(1.08, 1.05, 0.98) if active_hi else Color.WHITE

		b.mouse_entered.connect(func():
			update_vis.call(true, b.button_pressed)
			PamanaUITheme.play_sfx("hover")
		)
		b.mouse_exited.connect(func():
			update_vis.call(b.has_focus(), false)
		)
		b.focus_entered.connect(func():
			update_vis.call(true, b.button_pressed)
		)
		b.focus_exited.connect(func():
			update_vis.call(b.is_hovered(), false)
		)
		b.button_down.connect(func():
			update_vis.call(true, true)
		)
		b.button_up.connect(func():
			update_vis.call(b.is_hovered() or b.has_focus(), false)
		)
		b.pressed.connect(func():
			PamanaUITheme.play_sfx("click")
			(act[2] as Callable).call()
		)
		tools_row.add_child(b)
		_util_buttons.append(b)


func _rebuild_subquest_list(ch_num: int, active_sq_id: String) -> void:
	if not _subquest_panel or not _subquest_vbox:
		return
	for ch in _subquest_vbox.get_children():
		_subquest_vbox.remove_child(ch)
		ch.queue_free()
	_active_row_arrow = null

	var subqs := QuestManager.get_chapter_subquests(ch_num)
	for qid: String in subqs:
		var qd: Dictionary = QuestManager.QUESTS.get(qid, {}) as Dictionary
		var sq_title := str(qd.get("title", qid))
		var is_done := QuestManager.completed_subquests.has(qid)
		var is_active := (not is_done) and (qid == active_sq_id)

		var row := Control.new()
		row.name = "SubquestRow_" + qid.replace(".", "_")
		row.custom_minimum_size = Vector2(190, 13)
		row.size = Vector2(190, 13)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		if is_active:
			var hi := ColorRect.new()
			hi.position = Vector2(0, 0)
			hi.size = Vector2(190, 13)
			hi.color = Color(0.95, 0.82, 0.42, 0.46)
			hi.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(hi)

			var accent := ColorRect.new()
			accent.position = Vector2(0, 0)
			accent.size = Vector2(2, 13)
			accent.color = Color("#c88a22")
			accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(accent)

			var arrow := Label.new()
			arrow.position = Vector2(4, 0)
			arrow.size = Vector2(10, 13)
			arrow.text = "▸"
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_style_label(arrow, _font_bold, 8, Color("#144d27"))
			row.add_child(arrow)
			_active_row_arrow = arrow

			var lbl := Label.new()
			lbl.position = Vector2(14, 0)
			lbl.size = Vector2(174, 13)
			lbl.text = "%s  %s" % [qid, sq_title]
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.clip_text = true
			lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			_style_label(lbl, _font_bold, 7, Color("#143d22"))
			row.add_child(lbl)
		elif is_done:
			var done_bg := ColorRect.new()
			done_bg.position = Vector2(0, 0)
			done_bg.size = Vector2(190, 13)
			done_bg.color = Color(0.84, 0.78, 0.65, 0.28)
			done_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(done_bg)

			var rtl := RichTextLabel.new()
			rtl.name = "CompletedStrikeText"
			rtl.position = Vector2(4, 1)
			rtl.size = Vector2(184, 12)
			rtl.bbcode_enabled = true
			rtl.scroll_active = false
			rtl.fit_content = false
			rtl.autowrap_mode = TextServer.AUTOWRAP_OFF
			rtl.clip_contents = true
			rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if _font_regular != null:
				rtl.add_theme_font_override("normal_font", _font_regular)
			rtl.add_theme_font_size_override("normal_font_size", 7)
			rtl.add_theme_color_override("default_color", Color(0.49, 0.43, 0.34, 0.72))
			rtl.text = "[color=#4c7a52]✓[/color]  [s]%s  %s[/s]" % [qid, sq_title]
			row.add_child(rtl)
		else:
			var circ := Label.new()
			circ.position = Vector2(3, 0)
			circ.size = Vector2(10, 13)
			circ.text = "○"
			circ.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_style_label(circ, _font_regular, 7, Color(0.55, 0.46, 0.35, 0.68))
			row.add_child(circ)

			var lbl := Label.new()
			lbl.position = Vector2(14, 0)
			lbl.size = Vector2(174, 13)
			lbl.text = "%s  %s" % [qid, sq_title]
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.clip_text = true
			lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			_style_label(lbl, _font_regular, 7, Color(0.42, 0.34, 0.25, 0.74))
			row.add_child(lbl)

		_subquest_vbox.add_child(row)

	var list_h := subqs.size() * 13 + maxi(0, subqs.size() - 1) * 1
	_subquest_vbox.size = Vector2(190, list_h)
	_upcoming_rule.position = Vector2(6, 4 + list_h + 3)
	_upcoming_lbl.position = Vector2(6, 4 + list_h + 5)
	_subquest_panel.size = Vector2(200, 4 + list_h + 5 + 12 + 3)
	_subquest_panel.visible = true

	if QuestManager.is_chapter_completed(6):
		_upcoming_lbl.text = "All Main Quests Completed — Archived in Journal"
	elif ch_num < 5:
		_upcoming_lbl.text = "Next: MQ %d — %s (Locked)" % [ch_num + 1, QuestManager.get_chapter_title(ch_num + 1)]
	elif ch_num == 5:
		_upcoming_lbl.text = "Next: MQ 6 — %s (Readiness Gate)" % QuestManager.get_chapter_title(6)
	else:
		_upcoming_lbl.text = "Final Chapter: MQ 6 — %s" % QuestManager.get_chapter_title(6)

	if _tools_row:
		_tools_row.position = Vector2(510, _subquest_panel.position.y + _subquest_panel.size.y + 4)


func _build_period_icons() -> void:
	_period_icons["sunrise"] = _load_hud_tex("hud_period_sunrise.png")
	_period_icons["sun"] = _load_hud_tex("hud_period_sun.png")
	_period_icons["sunset"] = _load_hud_tex("hud_period_sunset.png")
	_period_icons["moon"] = _load_hud_tex("hud_period_moon.png")


func _build_hotbar() -> void:
	# Bottom Hotbar Outer Frame (960x136, ar=7.059 -> 296x42, ar=7.048, centered horizontally)
	var bar := Control.new()
	bar.name = "HotbarBar"
	bar.position = Vector2(172, 312)
	bar.size = Vector2(296, 42)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)

	bar.add_child(_make_hud_tex_rect("hud_hotbar_frame.png", Vector2.ZERO, bar.size, true))

	# 6 slots cleanly centered inside the emerald inner recess (x=28..268, w=240):
	# 6 * 32px + 5 * 6px = 222px -> pos.x = 37 (9px margin inside inner emerald left & right)
	var hb := HBoxContainer.new()
	hb.position = Vector2(37, 6)
	hb.size = Vector2(222, 30)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	bar.add_child(hb)

	_hotbar_tooltip = PamanaUITheme.make_tooltip_popup(self)
	if _hotbar_tooltip:
		var tip_t := _hotbar_tooltip.find_child("TipTitle", true, false) as Label
		var tip_b := _hotbar_tooltip.find_child("TipBody", true, false) as Label
		if tip_t and _font_bold:
			tip_t.add_theme_font_override("font", _font_bold)
		if tip_b and _font_regular:
			tip_b.add_theme_font_override("font", _font_regular)

	var empty_sb := StyleBoxEmpty.new()
	_slot_panels.clear()
	_slot_bgs.clear()
	_slot_icons.clear()
	_slot_counts.clear()

	for i in range(InventoryManager.hotbar.size()):
		# Each slot keeps PanelContainer type for full backward compatibility (32x30, ar=1.067 vs 1.080)
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(32, 30)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.add_theme_stylebox_override("panel", empty_sb)
		var idx := i
		slot.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				PamanaUITheme.play_sfx("click")
				InventoryManager.select_slot(idx)
		)
		slot.mouse_entered.connect(func(): _on_hotbar_hover(idx, slot))
		slot.mouse_exited.connect(func():
			if _hotbar_tooltip:
				_hotbar_tooltip.visible = false
		)
		hb.add_child(slot)
		_slot_panels.append(slot)

		var cell := Control.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(cell)

		var bg := TextureRect.new()
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.texture = _tex_slot_normal
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(bg)
		_slot_bgs.append(bg)

		var num := Label.new()
		num.position = Vector2(3, 1)
		num.size = Vector2(10, 10)
		num.text = str(i + 1)
		_style_label(num, _font_bold, 7, Color("#2e190d"))
		cell.add_child(num)

		var icon := TextureRect.new()
		icon.position = Vector2(7, 6)
		icon.size = Vector2(18, 18)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(icon)
		_slot_icons.append(icon)

		var cnt := Label.new()
		cnt.position = Vector2(12, 18)
		cnt.size = Vector2(17, 10)
		cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_style_label(cnt, _font_bold, 7, COLOR_CREAM_BRIGHT, 2, COLOR_WALNUT_DARK)
		cell.add_child(cnt)
		_slot_counts.append(cnt)


func _on_hotbar_hover(idx: int, slot_ctrl: Control) -> void:
	if not _hotbar_tooltip or idx < 0 or idx >= InventoryManager.hotbar.size():
		return
	var entry: Dictionary = InventoryManager.hotbar[idx]
	var eid := str(entry.get("id", ""))
	var lbl := str(entry.get("label", eid))
	var desc := "Press [%d] to select." % (idx + 1)
	if eid == "tool_hoe":
		desc = "Iron Hoe (Lv.%d) • Tills soil plots." % InventoryManager.get_tool_tier("hoe")
	elif eid == "tool_watering_can":
		desc = "Watering Can (Lv.%d) • Waters tilled soil." % InventoryManager.get_tool_tier("watering_can")
	elif eid == "tool_harvest":
		desc = "Harvest Sickle (Lv.%d) • Harvests crops." % InventoryManager.get_tool_tier("sickle")
	elif str(entry.get("kind", "")) == "seed":
		desc = "Seeds in Satchel: %d • Press [E] on tilled soil." % InventoryManager.get_item_count(eid)
	PamanaUITheme.show_styled_tooltip(_hotbar_tooltip, "[%d] %s" % [idx + 1, lbl], desc, slot_ctrl.global_position + Vector2(-72, -64))


func _build_toast() -> void:
	# Kept invisible/minimal fallback label for automated test compatibility while NotificationToastManager displays rich C14 banner
	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(60, 294)
	_toast_lbl.size = Vector2(520, 14)
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_toast_lbl, _font_bold, 8, COLOR_GOLD_BRIGHT, 2)
	_toast_lbl.modulate.a = 0.0
	_toast_lbl.visible = false
	add_child(_toast_lbl)


func _build_sleep_modal() -> void:
	# Full-screen 640x360 scrim overlay hosting the V3.0 End-of-Day Sleep Summary Modal
	_sleep_modal = Control.new()
	_sleep_modal.name = "SleepModal"
	_sleep_modal.position = Vector2.ZERO
	_sleep_modal.size = Vector2(640, 360)
	_sleep_modal.z_index = 120
	_sleep_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_sleep_modal.visible = false
	add_child(_sleep_modal)

	var scrim := ColorRect.new()
	scrim.position = Vector2.ZERO
	scrim.size = Vector2(640, 360)
	scrim.color = Color(0.04, 0.07, 0.05, 0.56)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_sleep_modal.add_child(scrim)

	# Main Frame (1024x505, ar=2.028 -> 373x184, ar=2.027, centered on 640x360)
	_sleep_box = Control.new()
	_sleep_box.name = "SleepModalBox"
	_sleep_box.position = Vector2(133, 94)
	_sleep_box.size = Vector2(373, 184)
	_sleep_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_sleep_modal.add_child(_sleep_box)

	_sleep_box.add_child(_make_hud_tex_rect("hud_sleep_frame.png", Vector2.ZERO, _sleep_box.size, true))

	# Top Header Ornament crowning the top woven border (640x144, ar=4.444 -> 124x28, ar=4.429)
	var header_orn := _make_hud_tex_rect("hud_sleep_header_ornament.png", Vector2(124, -15), Vector2(124, 28), true)
	header_orn.name = "HeaderOrnament"
	_sleep_box.add_child(header_orn)

	# Top Dark-Emerald Header Band Title
	var title := Label.new()
	title.position = Vector2(64, 17)
	title.size = Vector2(245, 24)
	title.text = "REST UNTIL MORNING"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(title, _font_bold, 11, COLOR_GOLD_BRIGHT, 2)
	_sleep_box.add_child(title)

	# Left Column (x=14..115): Farming Level Medallion (320x306, ar=1.046 -> 75x72, ar=1.042)
	var med_host := Control.new()
	med_host.name = "LevelMedallion"
	med_host.position = Vector2(27, 57)
	med_host.size = Vector2(75, 72)
	med_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sleep_box.add_child(med_host)

	med_host.add_child(_make_hud_tex_rect("hud_level_medallion.png", Vector2.ZERO, med_host.size, true))

	var lv_cap := Label.new()
	lv_cap.position = Vector2(15, 19)
	lv_cap.size = Vector2(45, 10)
	lv_cap.text = "LEVEL"
	lv_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv_cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(lv_cap, _font_bold, 6, COLOR_CREAM_SOFT, 1)
	med_host.add_child(lv_cap)

	_sleep_lv_lbl = Label.new()
	_sleep_lv_lbl.position = Vector2(12, 29)
	_sleep_lv_lbl.size = Vector2(51, 20)
	_sleep_lv_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sleep_lv_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_sleep_lv_lbl, _font_bold, 12, COLOR_GOLD_BRIGHT, 2)
	med_host.add_child(_sleep_lv_lbl)

	var rank_lbl := Label.new()
	rank_lbl.position = Vector2(16, 134)
	rank_lbl.size = Vector2(96, 13)
	rank_lbl.text = "Farming Rank"
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(rank_lbl, _font_italic, 7, COLOR_WALNUT_MUTED)
	_sleep_box.add_child(rank_lbl)

	_sleep_day_lbl = Label.new()
	_sleep_day_lbl.position = Vector2(16, 148)
	_sleep_day_lbl.size = Vector2(96, 14)
	_sleep_day_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_sleep_day_lbl, _font_bold, 8, COLOR_FOREST_TEXT)
	_sleep_box.add_child(_sleep_day_lbl)

	# Right Column (x=128..354): End of Day Summary, V3.0 XP Bar, Content Divider, Summary & Actions
	var sum_head := Label.new()
	sum_head.position = Vector2(128, 52)
	sum_head.size = Vector2(132, 15)
	sum_head.text = "End of Day Summary"
	_style_label(sum_head, _font_bold, 9, COLOR_WALNUT_DARK)
	_sleep_box.add_child(sum_head)

	_sleep_xp_lbl = Label.new()
	_sleep_xp_lbl.position = Vector2(256, 54)
	_sleep_xp_lbl.size = Vector2(94, 13)
	_sleep_xp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_style_label(_sleep_xp_lbl, _font_italic, 7, COLOR_WALNUT_MUTED)
	_sleep_box.add_child(_sleep_xp_lbl)

	# V3.0 XP Bar (hud_xp_track 640x49 ar=13.061 -> 209x16 ar=13.063)
	var sxp_host := Control.new()
	sxp_host.name = "SleepXpBar"
	sxp_host.position = Vector2(128, 69)
	sxp_host.size = Vector2(209, 16)
	sxp_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sleep_box.add_child(sxp_host)

	sxp_host.add_child(_make_hud_tex_rect("hud_xp_track.png", Vector2.ZERO, sxp_host.size, true))
	_sleep_xp_max_w = 195.0
	_sleep_xp_clip = Control.new()
	_sleep_xp_clip.position = Vector2(7, 2)
	_sleep_xp_clip.size = Vector2(0, 12)
	_sleep_xp_clip.clip_contents = true
	_sleep_xp_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sxp_host.add_child(_sleep_xp_clip)

	var sxp_fill := _make_hud_tex_rect("hud_xp_fill.png", Vector2.ZERO, Vector2(_sleep_xp_max_w, 12), false)
	_sleep_xp_clip.add_child(sxp_fill)

	# Hidden ProgressBar kept synchronized for automated test backward compatibility
	_sleep_xp_bar = ProgressBar.new()
	_sleep_xp_bar.visible = false
	_sleep_xp_bar.show_percentage = false
	_sleep_box.add_child(_sleep_xp_bar)

	# Ornate Palay Content Divider (800x36, ar=22.222 -> 222x10, ar=22.200)
	var div_rect := _make_hud_tex_rect("hud_sleep_divider.png", Vector2(126, 89), Vector2(222, 10), true)
	div_rect.name = "ContentDivider"
	_sleep_box.add_child(div_rect)

	_sleep_summary_lbl = Label.new()
	_sleep_summary_lbl.position = Vector2(128, 102)
	_sleep_summary_lbl.size = Vector2(222, 38)
	_sleep_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_label(_sleep_summary_lbl, _font_regular, 8, COLOR_WALNUT_BODY)
	_sleep_box.add_child(_sleep_summary_lbl)

	var row := HBoxContainer.new()
	row.position = Vector2(124, 144)
	row.size = Vector2(230, 24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	_sleep_box.add_child(row)

	var yes_btn := Button.new()
	yes_btn.text = "Sleep Until 6:00 AM"
	PamanaUITheme.style_button(yes_btn, "primary", Vector2(138, 24))
	if _font_bold:
		yes_btn.add_theme_font_override("font", _font_bold)
	yes_btn.add_theme_font_size_override("font_size", 8)
	PamanaUITheme.wire_button_motion(yes_btn)
	yes_btn.pressed.connect(func():
		close_sleep_modal()
		sleep_confirmed.emit()
		if _sleep_cb.is_valid():
			_sleep_cb.call()
	)
	row.add_child(yes_btn)

	var no_btn := Button.new()
	no_btn.text = "Stay Awake"
	PamanaUITheme.style_button(no_btn, "secondary", Vector2(84, 24))
	if _font_bold:
		no_btn.add_theme_font_override("font", _font_bold)
	no_btn.add_theme_font_size_override("font_size", 8)
	PamanaUITheme.wire_button_motion(no_btn)
	no_btn.pressed.connect(close_sleep_modal)
	row.add_child(no_btn)
