extends CanvasLayer
class_name EndingCutsceneDirector
## PAMANA: Fields of Promise — Canonical Ending Cutscene Director
## Orchestrates:
##   - CS_END_GOOD (GDD Cutscene #5 — "Good Ending / A Home Worth Keeping")
##   - CS_END_BAD  (GDD Cutscene #6 — "Bad Ending / Promise Unfulfilled", strictly non-graphic & off-screen)
##
## Uses ONLY canonical PAMANA_Godot4_v2 character portraits, sprites, C16 ending panoramas,
## Heritage C11/C12 UI art, and hands off cleanly to EndingCreditsScreen ("good" / "bad").

signal ending_cutscene_started(kind: String)
signal ending_cutscene_finished(kind: String, skipped: bool)

const VIEW_W := 640.0
const VIEW_H := 360.0
const TOP_BAR_H := 26.0
const BOT_BAR_H := 26.0

const C16_GOOD := "res://art/ui/c16_endings/PAMANA_C16_Source_Restored_Farm_Panorama.png"
const C16_BAD := "res://art/ui/c16_endings/PAMANA_C16_bad_ending_bg.png"
const C11_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_dialogue_frame.png"
const C11_BACKING := "res://art/ui/c11_dialogue/PAMANA_C11_reading_backing.png"
const C11_NAMEPLATE := "res://art/ui/c11_dialogue/PAMANA_C11_nameplate.png"
const C11_PORTRAIT_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_portrait_frame.png"
const C01_CONTINUE := "res://art/ui/c01_core/PAMANA_C01_icon_continue.png"
const C01_PALAY_CREST := "res://art/ui/c01_core/PAMANA_C01_panel_crest_palay.png"
const C01_HEADER_DIV := "res://art/ui/c01_core/PAMANA_C01_header_divider.png"

const PORTRAIT_LIT := Color(1.0, 1.0, 1.0, 1.0)
const PORTRAIT_DIM := Color(0.54, 0.54, 0.62, 0.94)
const LEFT_PORTRAIT_HOME := Vector2(22, 134)
const RIGHT_PORTRAIT_HOME := Vector2(526, 134)
const MUSIC_SAMPLE_RATE := 22050

var _hud: Map01AHud = null
var _on_complete_handoff: Callable = Callable()

var _active_kind: String = "" # "good" | "bad"
var _beats: Array[Dictionary] = []
var _beat_idx: int = -1
var _waiting_for_advance: bool = false
var _is_typing: bool = false
var _full_text: String = ""
var _shown_chars: float = 0.0
var _skip_armed_timer: float = 0.0
var _beat_hold_timer: float = 0.0
var _bob_t: float = 0.0
var _finishing: bool = false
var _hud_was_visible: bool = true
var _active_tweens: Array[Tween] = []

# UI nodes
var _root: Control
var _backdrop_rect: TextureRect
var _dark_veil: ColorRect
var _warm_wash: ColorRect
var _top_bar: ColorRect
var _bot_bar: ColorRect
var _scene_tag_lbl: Label
var _hint_lbl: Label
var _skip_btn: Button

var _left_portrait_box: PanelContainer
var _left_portrait_tex: TextureRect
var _right_portrait_box: PanelContainer
var _right_portrait_tex: TextureRect

var _dlg_panel: Control
var _dlg_speaker_tab: PanelContainer
var _dlg_speaker_lbl: Label
var _dlg_text_lbl: Label
var _dlg_hint_lbl: Label
var _dlg_cont_icon: TextureRect

var _title_card: Control
var _card_title_lbl: Label
var _card_sub_lbl: Label

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _music_gain: float = 0.0
var _music_streams: Dictionary = {}
var _muffled_cue_stream: AudioStreamWAV = null


func _ready() -> void:
	layer = 48
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_build_audio()


func bind_hud(hud: Map01AHud, on_handoff: Callable = Callable()) -> void:
	_hud = hud
	_on_complete_handoff = on_handoff


func is_playing() -> bool:
	return not _active_kind.is_empty()


func get_active_kind() -> String:
	return _active_kind


func request_ending(kind: String) -> bool:
	if is_playing():
		return false
	var norm := "good" if kind.to_lower() == "good" else "bad"
	_active_kind = norm
	_finishing = false
	_skip_armed_timer = 0.0
	_beat_hold_timer = 0.0

	var mc_id := GameStateManager.get_mc_char_id()
	var guide_id := GameStateManager.get_active_guide_id()
	CharacterLibrary.preload_characters([
		mc_id, guide_id, "PAM-ELIAS", "PAM-KAPITANA-TERESA",
		"PAM-ALING-ROSA", "PAM-ROGELIO-VARGAS", "PAM-GUARD-BASE",
	])

	TimeManager.add_pause_reason("ending_cutscene")
	_hud_was_visible = _hud.visible if (_hud and is_instance_valid(_hud)) else true
	if _hud and is_instance_valid(_hud):
		_hud.visible = false

	if norm == "good":
		_scene_tag_lbl.text = "GOOD ENDING  •  A HOME WORTH KEEPING"
		_beats = _build_good_ending_beats(mc_id, guide_id)
		_start_music_cue("good_reunion")
	else:
		_scene_tag_lbl.text = "BAD ENDING  •  PROMISE UNFULFILLED"
		_beats = _build_bad_ending_beats(mc_id)
		_start_music_cue("bad_aftermath")

	visible = true
	_hint_lbl.text = "E / Space / Click: next   •   Esc: skip"
	_left_portrait_box.visible = false
	_right_portrait_box.visible = false
	_title_card.visible = false
	_dlg_panel.visible = false
	_dlg_speaker_tab.visible = false
	_animate_letterbox(true)

	ending_cutscene_started.emit(norm)
	_beat_idx = -1
	_next_beat()
	return true


func advance_step() -> void:
	if not is_playing() or _finishing:
		return
	if _is_typing:
		_complete_typing()
		return
	if _waiting_for_advance:
		PamanaUITheme.play_sfx("click")
		_waiting_for_advance = false
		_beat_hold_timer = 0.0
		_next_beat()


func trigger_skip() -> void:
	if not is_playing() or _finishing:
		return
	PamanaUITheme.play_sfx("click")
	_finish_ending(true)


func jump_to_beat_for_capture(target_idx: int) -> void:
	if not is_playing():
		return
	var clamped := clampi(target_idx, 0, maxi(0, _beats.size() - 1))
	_kill_active_tweens()
	_beat_idx = clamped - 1
	_next_beat()
	_kill_active_tweens()
	_complete_typing()
	_top_bar.position.y = 0.0
	_bot_bar.position.y = VIEW_H - BOT_BAR_H
	var b: Dictionary = _beats[clamped] if clamped < _beats.size() else {}
	var focus := str(b.get("focus", "none"))
	if _left_portrait_box.visible:
		_left_portrait_box.position = LEFT_PORTRAIT_HOME
		_left_portrait_box.modulate = PORTRAIT_LIT if focus == "left" else PORTRAIT_DIM
	if _right_portrait_box.visible:
		_right_portrait_box.position = RIGHT_PORTRAIT_HOME
		_right_portrait_box.modulate = PORTRAIT_LIT if focus == "right" else PORTRAIT_DIM
	if _title_card.visible:
		_title_card.modulate.a = 1.0
	_dark_veil.modulate.a = float(b.get("veil_alpha", 0.30))
	_warm_wash.modulate.a = float(b.get("warm_alpha", 0.0))


# ============================================================================
# CANONICAL STORYBOARDS (GDD Cutscene #5 & Cutscene #6, pp. 11, 23, 28)
# ============================================================================
func _build_good_ending_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	return [
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.48,
			"warm_alpha": 0.06,
			"left": {"id": mc_id, "emo": "relieved"},
			"right": {"id": "PAM-KAPITANA-TERESA", "emo": "determined"},
			"focus": "right",
			"speaker": "Kapitana Teresa Ramos",
			"text": "The responding authorities have safely escorted Elias out and placed the authenticated records into formal review. NewDawn's disputed land claims will answer to the law.",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.34,
			"warm_alpha": 0.10,
			"left": {"id": mc_id, "emo": "happy"},
			"right": {"id": "PAM-ELIAS", "emo": "relieved"},
			"focus": "right",
			"speaker": "Kuya Elias",
			"text": "You came. You actually came.",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.28,
			"warm_alpha": 0.12,
			"left": {"id": mc_id, "emo": "happy"},
			"right": {"id": "PAM-ELIAS", "emo": "happy"},
			"focus": "left",
			"speaker": mc_name,
			"text": "We made a promise, didn't we? You don't get to break it now.",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.22,
			"warm_alpha": 0.10,
			"left": {"id": "PAM-ALING-ROSA", "emo": "happy"},
			"right": {"id": guide_id, "emo": "happy"},
			"focus": "left",
			"speaker": "Aling Rosa",
			"text": "Welcome home, Elias. Look how your younger sibling cared for the farm—and brought Barangay Masigla together.",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.18,
			"warm_alpha": 0.12,
			"left": {"id": "PAM-ALING-ROSA", "emo": "happy"},
			"right": {"id": guide_id, "emo": "happy"},
			"focus": "right",
			"speaker": guide_name,
			"text": "See? Nobody has to carry this valley alone. Morning's waiting back at the fields!",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.10,
			"warm_alpha": 0.16,
			"left": {"id": mc_id, "emo": "happy"},
			"right": {"id": "PAM-ELIAS", "emo": "happy"},
			"focus": "right",
			"speaker": "Kuya Elias",
			"text": "Then let's grow this place together.",
		},
		{
			"backdrop": C16_GOOD,
			"veil_alpha": 0.42,
			"warm_alpha": 0.08,
			"card": {
				"title": "GOOD ENDING — A HOME WORTH KEEPING",
				"sub": "Elias returns home • South Gate & Expanded Free Farming Ready",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.4,
		},
	]


func _build_bad_ending_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	return [
		{
			"backdrop": C16_BAD,
			"veil_alpha": 0.46,
			"warm_alpha": 0.0,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-ROGELIO-VARGAS", "emo": "serious"},
			"focus": "right",
			"speaker": "Rogelio Vargas",
			"text": "You came in without enough backing to stop this. Security—lock down the annex perimeter now!",
		},
		{
			"backdrop": C16_BAD,
			"veil_alpha": 0.62,
			"warm_alpha": 0.0,
			"left": {"id": mc_id, "emo": "surprised"},
			"right": {"id": "PAM-ELIAS", "emo": "concerned"},
			"focus": "right",
			"speaker": "Kuya Elias (Beyond the Annex)",
			"text": "No—stay back! Please don't come any closer!",
		},
		{
			# GDD Cutscene #6: Strictly non-graphic dark cut + single restrained off-screen impact cue
			"backdrop": C16_BAD,
			"veil_alpha": 0.96,
			"warm_alpha": 0.0,
			"play_offscreen_cue": true,
			"card": {
				"title": "THE VALLEY FALLS SILENT",
				"sub": "A sudden off-screen shot echoes past the annex gate as the perimeter closes.",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.2,
		},
		{
			"backdrop": C16_BAD,
			"veil_alpha": 0.36,
			"warm_alpha": 0.0,
			"left": {"id": mc_id, "emo": "sad"},
			"focus": "left",
			"speaker": mc_name,
			"text": "I should have prepared better.",
		},
		{
			"backdrop": C16_BAD,
			"veil_alpha": 0.48,
			"warm_alpha": 0.0,
			"card": {
				"title": "BAD ENDING — PROMISE UNFULFILLED",
				"sub": "Your Protected MQ6 Checkpoint preserves your farm, crops, and quest progress.",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.4,
		},
	]


# ============================================================================
# PLAYBACK & HANDOFF TO EndingCreditsScreen
# ============================================================================
func _next_beat() -> void:
	_beat_idx += 1
	if _beat_idx >= _beats.size():
		_finish_ending(false)
		return

	var beat: Dictionary = _beats[_beat_idx]
	var bg_path := str(beat.get("backdrop", ""))
	if not bg_path.is_empty():
		_backdrop_rect.texture = PamanaUITheme.load_tex(bg_path)

	var tw_v := _new_tween()
	tw_v.set_parallel(true)
	tw_v.tween_property(_dark_veil, "modulate:a", float(beat.get("veil_alpha", 0.30)), 0.45)
	tw_v.tween_property(_warm_wash, "modulate:a", float(beat.get("warm_alpha", 0.0)), 0.55)

	if bool(beat.get("play_offscreen_cue", false)):
		_play_muffled_offscreen_cue()

	if beat.has("card") and beat["card"] is Dictionary:
		var cc := beat["card"] as Dictionary
		_left_portrait_box.visible = false
		_right_portrait_box.visible = false
		_dlg_panel.visible = false
		_dlg_speaker_tab.visible = false
		_card_title_lbl.text = str(cc.get("title", ""))
		_card_sub_lbl.text = str(cc.get("sub", ""))
		_title_card.visible = true
		_title_card.modulate.a = 0.0
		var tw_c := _new_tween()
		tw_c.tween_property(_title_card, "modulate:a", 1.0, 0.45)
		_waiting_for_advance = true
		_beat_hold_timer = float(beat.get("hold_sec", 2.3))
		return

	_title_card.visible = false
	_apply_portraits(beat)

	var speaker := str(beat.get("speaker", ""))
	var text := str(beat.get("text", ""))
	if text.is_empty():
		_dlg_panel.visible = false
		_dlg_speaker_tab.visible = false
		_waiting_for_advance = true
		_beat_hold_timer = float(beat.get("hold_sec", 1.2))
	else:
		_show_dialogue_line(speaker, text)


func _apply_portraits(beat: Dictionary) -> void:
	var focus := str(beat.get("focus", "none"))
	if beat.has("left") and beat["left"] is Dictionary:
		var ld := beat["left"] as Dictionary
		var tex := CharacterLibrary.get_portrait(str(ld.get("id", "")), str(ld.get("emo", "neutral")))
		if tex:
			var was_hidden := not _left_portrait_box.visible
			_left_portrait_tex.texture = tex
			_left_portrait_box.visible = true
			if was_hidden:
				_left_portrait_box.position = LEFT_PORTRAIT_HOME + Vector2(-42, 0)
				_left_portrait_box.modulate.a = 0.0
				var tw := _new_tween()
				tw.set_parallel(true)
				tw.tween_property(_left_portrait_box, "position", LEFT_PORTRAIT_HOME, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(_left_portrait_box, "modulate", PORTRAIT_LIT if focus == "left" else PORTRAIT_DIM, 0.25)
			else:
				var tw2 := _new_tween()
				tw2.tween_property(_left_portrait_box, "modulate", PORTRAIT_LIT if focus == "left" else PORTRAIT_DIM, 0.20)
	else:
		_left_portrait_box.visible = false

	if beat.has("right") and beat["right"] is Dictionary:
		var rd := beat["right"] as Dictionary
		var tex_r := CharacterLibrary.get_portrait(str(rd.get("id", "")), str(rd.get("emo", "neutral")))
		if tex_r:
			var was_hidden_r := not _right_portrait_box.visible
			_right_portrait_tex.texture = tex_r
			_right_portrait_box.visible = true
			if was_hidden_r:
				_right_portrait_box.position = RIGHT_PORTRAIT_HOME + Vector2(42, 0)
				_right_portrait_box.modulate.a = 0.0
				var tw_r := _new_tween()
				tw_r.set_parallel(true)
				tw_r.tween_property(_right_portrait_box, "position", RIGHT_PORTRAIT_HOME, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw_r.tween_property(_right_portrait_box, "modulate", PORTRAIT_LIT if focus == "right" else PORTRAIT_DIM, 0.25)
			else:
				var tw_r2 := _new_tween()
				tw_r2.tween_property(_right_portrait_box, "modulate", PORTRAIT_LIT if focus == "right" else PORTRAIT_DIM, 0.20)
	else:
		_right_portrait_box.visible = false


func _show_dialogue_line(speaker: String, text: String) -> void:
	_dlg_panel.visible = true
	_dlg_speaker_tab.visible = not speaker.is_empty()
	_dlg_speaker_lbl.text = speaker
	_full_text = text
	_dlg_text_lbl.text = text
	_waiting_for_advance = true
	_beat_hold_timer = 0.0

	var cps := _get_cps()
	if cps >= 1000.0 or PamanaUITheme._is_reduced_motion():
		_is_typing = false
		_dlg_text_lbl.visible_characters = -1
		_dlg_cont_icon.visible = true
		_dlg_hint_lbl.text = "[E / Space / Click] Continue"
	else:
		_is_typing = true
		_shown_chars = 0.0
		_dlg_text_lbl.visible_characters = 0
		_dlg_cont_icon.visible = false
		_dlg_hint_lbl.text = "[E / Space / Click] Complete"


func _complete_typing() -> void:
	if _is_typing:
		_is_typing = false
		_dlg_text_lbl.visible_characters = -1
		_dlg_cont_icon.visible = true
		_dlg_hint_lbl.text = "[E / Space / Click] Continue"


func _finish_ending(skipped: bool) -> void:
	if _finishing or _active_kind.is_empty():
		return
	_finishing = true
	var kind := _active_kind
	_kill_active_tweens()
	_stop_music_cue(0.25 if not skipped else 0.10)

	if kind == "good":
		GameStateManager.mark_cutscene_played("CS_END_GOOD")
	else:
		GameStateManager.mark_cutscene_played("CS_END_BAD")

	visible = false
	_active_kind = ""
	_finishing = false
	TimeManager.remove_pause_reason("ending_cutscene")
	TimeManager.remove_pause_reason("mq6_mission")
	if _hud and is_instance_valid(_hud):
		_hud.visible = _hud_was_visible

	ending_cutscene_finished.emit(kind, skipped)

	if _on_complete_handoff.is_valid():
		_on_complete_handoff.call(kind)
	elif _hud and is_instance_valid(_hud) and _hud.has_method("open_ending"):
		_hud.call("open_ending", kind)


# ============================================================================
# PROCESS & INPUT
# ============================================================================
func _process(delta: float) -> void:
	if not is_playing() or _finishing:
		return
	if _skip_armed_timer > 0.0:
		_skip_armed_timer -= delta
		if _skip_armed_timer <= 0.0 and _hint_lbl:
			_hint_lbl.text = "E / Space / Click: next   •   Esc: skip"
	if _beat_hold_timer > 0.0:
		_beat_hold_timer -= delta
		if _beat_hold_timer <= 0.0:
			_waiting_for_advance = false
			_next_beat()
			return
	if _is_typing:
		_shown_chars += delta * _get_cps()
		var cnt := int(_shown_chars)
		if cnt != _dlg_text_lbl.visible_characters and cnt % 3 == 0:
			PamanaUITheme.play_sfx("blip")
		if cnt >= _full_text.length():
			_complete_typing()
		else:
			_dlg_text_lbl.visible_characters = cnt
	elif _dlg_cont_icon and _dlg_cont_icon.visible and not PamanaUITheme._is_reduced_motion():
		_bob_t += delta * 5.2
		_dlg_cont_icon.position.y = sin(_bob_t) * 1.5


func _input(event: InputEvent) -> void:
	if not is_playing() or _finishing:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if _skip_armed_timer > 0.0:
				trigger_skip()
			else:
				_skip_armed_timer = 2.0
				_hint_lbl.text = "Press Esc again to skip cutscene"
			return
		if kc in [KEY_E, KEY_SPACE, KEY_ENTER]:
			get_viewport().set_input_as_handled()
			advance_step()
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mp := (event as InputEventMouseButton).position
		if _skip_btn and _skip_btn.get_global_rect().has_point(mp):
			return
		get_viewport().set_input_as_handled()
		advance_step()


func _get_cps() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm and sm.has_method("get_text_cps"):
		return float(sm.call("get_text_cps"))
	return 36.0


func _new_tween() -> Tween:
	var tw := create_tween()
	_active_tweens.append(tw)
	return tw


func _kill_active_tweens() -> void:
	for tw: Tween in _active_tweens:
		if tw and tw.is_valid():
			tw.kill()
	_active_tweens.clear()


# ============================================================================
# UI CONSTRUCTION
# ============================================================================
func _build_ui() -> void:
	_root = Control.new()
	_root.name = "EndingCutsceneRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_backdrop_rect = TextureRect.new()
	_backdrop_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_backdrop_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_backdrop_rect)

	_dark_veil = ColorRect.new()
	_dark_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark_veil.color = Color(0.03, 0.06, 0.05, 1.0)
	_dark_veil.modulate.a = 0.35
	_dark_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dark_veil)

	_warm_wash = ColorRect.new()
	_warm_wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_warm_wash.color = Color(1.0, 0.88, 0.58, 1.0)
	_warm_wash.modulate.a = 0.0
	_warm_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_warm_wash)

	_top_bar = ColorRect.new()
	_top_bar.position = Vector2(0, -TOP_BAR_H)
	_top_bar.size = Vector2(VIEW_W, TOP_BAR_H)
	_top_bar.color = Color("#0c1712", 0.96)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_bar)

	var top_accent := ColorRect.new()
	top_accent.position = Vector2(0, TOP_BAR_H - 1)
	top_accent.size = Vector2(VIEW_W, 1)
	top_accent.color = Color("#d89a3c", 0.85)
	_top_bar.add_child(top_accent)

	_scene_tag_lbl = Label.new()
	_scene_tag_lbl.position = Vector2(12, 6)
	_scene_tag_lbl.size = Vector2(280, 14)
	_scene_tag_lbl.add_theme_font_size_override("font_size", 8)
	_scene_tag_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_top_bar.add_child(_scene_tag_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.position = Vector2(294, 6)
	_hint_lbl.size = Vector2(262, 14)
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_lbl.add_theme_font_size_override("font_size", 7)
	_hint_lbl.add_theme_color_override("font_color", Color("#d8ccb0"))
	_top_bar.add_child(_hint_lbl)

	_skip_btn = Button.new()
	_skip_btn.position = Vector2(564, 4)
	_skip_btn.size = Vector2(66, 18)
	_skip_btn.text = "Skip [Esc]"
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color("#1c3327")
	sb_n.border_color = Color("#d89a3c")
	sb_n.set_border_width_all(1)
	sb_n.set_corner_radius_all(3)
	sb_n.content_margin_left = 4
	sb_n.content_margin_right = 4
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color("#2a4a38")
	sb_h.border_color = PamanaUITheme.COLOR_GOLD
	_skip_btn.add_theme_stylebox_override("normal", sb_n)
	_skip_btn.add_theme_stylebox_override("hover", sb_h)
	_skip_btn.add_theme_stylebox_override("pressed", sb_h)
	_skip_btn.add_theme_stylebox_override("focus", sb_h)
	_skip_btn.add_theme_font_size_override("font_size", 7)
	_skip_btn.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_skip_btn.pressed.connect(trigger_skip)
	_top_bar.add_child(_skip_btn)

	_bot_bar = ColorRect.new()
	_bot_bar.position = Vector2(0, VIEW_H)
	_bot_bar.size = Vector2(VIEW_W, BOT_BAR_H)
	_bot_bar.color = Color("#0c1712", 0.96)
	_bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bot_bar)

	var bot_accent := ColorRect.new()
	bot_accent.position = Vector2(0, 0)
	bot_accent.size = Vector2(VIEW_W, 1)
	bot_accent.color = Color("#d89a3c", 0.65)
	_bot_bar.add_child(bot_accent)

	_left_portrait_box = _make_portrait_box("LeftPortraitBox", LEFT_PORTRAIT_HOME)
	_left_portrait_tex = _left_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_left_portrait_box)

	_right_portrait_box = _make_portrait_box("RightPortraitBox", RIGHT_PORTRAIT_HOME)
	_right_portrait_tex = _right_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_right_portrait_box)

	# Heritage C11 Dialogue Dock
	_dlg_panel = Control.new()
	_dlg_panel.position = Vector2(56, 224)
	_dlg_panel.size = Vector2(528, 108)
	_dlg_panel.visible = false
	_dlg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dlg_panel)

	var bg_tex := TextureRect.new()
	bg_tex.position = Vector2(12, 8)
	bg_tex.size = Vector2(504, 92)
	bg_tex.texture = PamanaUITheme.load_tex(C11_BACKING)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_panel.add_child(bg_tex)

	var vb := VBoxContainer.new()
	vb.position = Vector2(46, 30)
	vb.size = Vector2(436, 56)
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_panel.add_child(vb)

	_dlg_text_lbl = Label.new()
	_dlg_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_text_lbl.add_theme_font_size_override("font_size", 10)
	_dlg_text_lbl.add_theme_color_override("font_color", Color("#2a1a10"))
	vb.add_child(_dlg_text_lbl)

	var bot_row := HBoxContainer.new()
	bot_row.alignment = BoxContainer.ALIGNMENT_END
	bot_row.add_theme_constant_override("separation", 6)
	vb.add_child(bot_row)

	_dlg_hint_lbl = Label.new()
	_dlg_hint_lbl.text = "[E / Space / Click] Continue"
	_dlg_hint_lbl.add_theme_font_size_override("font_size", 7)
	_dlg_hint_lbl.add_theme_color_override("font_color", Color("#6a4222"))
	bot_row.add_child(_dlg_hint_lbl)

	_dlg_cont_icon = TextureRect.new()
	_dlg_cont_icon.custom_minimum_size = Vector2(12, 12)
	_dlg_cont_icon.texture = PamanaUITheme.load_tex(C01_CONTINUE)
	_dlg_cont_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dlg_cont_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_cont_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bot_row.add_child(_dlg_cont_icon)

	var frame_tex := TextureRect.new()
	frame_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_tex.texture = PamanaUITheme.load_tex(C11_FRAME)
	frame_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_tex.stretch_mode = TextureRect.STRETCH_SCALE
	frame_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_panel.add_child(frame_tex)

	_dlg_speaker_tab = PanelContainer.new()
	_dlg_speaker_tab.position = Vector2(118, 204)
	_dlg_speaker_tab.custom_minimum_size = Vector2(198, 24)
	var np_tex := PamanaUITheme.load_scaled_tex(C11_NAMEPLATE, 0.25)
	if np_tex:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_9slice(np_tex, 18, 18, 6, 6, 14, 14, 3, 3))
	else:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("tooltip"))
	_dlg_speaker_tab.visible = false
	_root.add_child(_dlg_speaker_tab)

	_dlg_speaker_lbl = Label.new()
	_dlg_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dlg_speaker_lbl.add_theme_font_size_override("font_size", 9)
	_dlg_speaker_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_dlg_speaker_lbl.add_theme_color_override("font_outline_color", PamanaUITheme.COLOR_INK)
	_dlg_speaker_lbl.add_theme_constant_override("outline_size", 2)
	_dlg_speaker_tab.add_child(_dlg_speaker_lbl)

	# Ending Card Overlay
	_title_card = Control.new()
	_title_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_card.visible = false
	_title_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title_card)

	var cc_bg := ColorRect.new()
	cc_bg.position = Vector2(96, 100)
	cc_bg.size = Vector2(448, 152)
	cc_bg.color = Color("#0e1c15", 0.90)
	_title_card.add_child(cc_bg)

	var cc_crest := TextureRect.new()
	cc_crest.position = Vector2(266, 108)
	cc_crest.size = Vector2(108, 32)
	cc_crest.texture = PamanaUITheme.load_tex(C01_PALAY_CREST)
	cc_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cc_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_card.add_child(cc_crest)

	_card_title_lbl = Label.new()
	_card_title_lbl.position = Vector2(108, 146)
	_card_title_lbl.size = Vector2(424, 26)
	_card_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_title_lbl.add_theme_font_size_override("font_size", 11)
	_card_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_card_title_lbl.add_theme_color_override("font_outline_color", Color("#12100a"))
	_card_title_lbl.add_theme_constant_override("outline_size", 3)
	_title_card.add_child(_card_title_lbl)

	var cc_div := TextureRect.new()
	cc_div.position = Vector2(204, 174)
	cc_div.size = Vector2(232, 18)
	cc_div.texture = PamanaUITheme.load_tex(C01_HEADER_DIV)
	cc_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cc_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_card.add_child(cc_div)

	_card_sub_lbl = Label.new()
	_card_sub_lbl.position = Vector2(114, 198)
	_card_sub_lbl.size = Vector2(412, 34)
	_card_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_sub_lbl.add_theme_font_size_override("font_size", 9)
	_card_sub_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_CREAM)
	_title_card.add_child(_card_sub_lbl)


func _make_portrait_box(node_name: String, home_pos: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = node_name
	pc.position = home_pos
	pc.size = Vector2(92, 92)
	pc.visible = false
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	pc.add_theme_stylebox_override("panel", sb)

	var inner := Control.new()
	inner.name = "InnerHost"
	inner.custom_minimum_size = Vector2(92, 92)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(inner)

	var back_fill := ColorRect.new()
	back_fill.position = Vector2(12, 12)
	back_fill.size = Vector2(68, 68)
	back_fill.color = Color("#1c2e24", 0.94)
	inner.add_child(back_fill)

	var tr := TextureRect.new()
	tr.name = "PortraitTex"
	tr.position = Vector2(12, 12)
	tr.size = Vector2(68, 68)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inner.add_child(tr)

	var frame := TextureRect.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.texture = PamanaUITheme.load_tex(C11_PORTRAIT_FRAME)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	inner.add_child(frame)
	return pc


func _animate_letterbox(enter: bool) -> void:
	var top_y := 0.0 if enter else -TOP_BAR_H
	var bot_y := (VIEW_H - BOT_BAR_H) if enter else VIEW_H
	if PamanaUITheme._is_reduced_motion():
		_top_bar.position.y = top_y
		_bot_bar.position.y = bot_y
		return
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(_top_bar, "position:y", top_y, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_bot_bar, "position:y", bot_y, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


# ============================================================================
# PROCEDURAL ENDING CUES (Warm Reunion / Somber Aftermath / Restrained Off-Screen Cue)
# ============================================================================
func _build_audio() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "EndingCuePlayer"
	_music_player.bus = "Master"
	add_child(_music_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "EndingSfxPlayer"
	_sfx_player.bus = "Master"
	add_child(_sfx_player)

	_music_streams["good_reunion"] = _synth_cue(PackedFloat32Array([261.63, 329.63, 392.0, 523.25, 440.0, 392.0, 329.63, 523.25]), 0.54)
	_music_streams["bad_aftermath"] = _synth_cue(PackedFloat32Array([220.0, 196.0, 174.61, 164.81, 196.0, 174.61, 164.81, 146.83]), 0.72)
	_muffled_cue_stream = _synth_muffled_impact()


func _synth_cue(notes: PackedFloat32Array, step_sec: float) -> AudioStreamWAV:
	var total_sec := step_sec * float(notes.size())
	var total_samples := int(total_sec * float(MUSIC_SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)
	var step_samples := int(step_sec * float(MUSIC_SAMPLE_RATE))
	for i in range(total_samples):
		var t := float(i) / float(MUSIC_SAMPLE_RATE)
		var note_idx := mini(i / maxi(1, step_samples), notes.size() - 1)
		var local_t := float(i % maxi(1, step_samples)) / float(maxi(1, step_samples))
		var freq := notes[note_idx]
		var env := sin(clampf(local_t * 3.14159, 0.0, 3.14159)) * exp(-local_t * 1.45)
		var sample := (sin(TAU * freq * t) * 0.50 + sin(TAU * freq * 0.5 * t) * 0.25 + sin(TAU * freq * 2.0 * t) * 0.08) * env * 0.22
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		pcm[i * 2] = s16 & 0xFF
		pcm[i * 2 + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MUSIC_SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = pcm
	return wav


func _synth_muffled_impact() -> AudioStreamWAV:
	# GDD p. 23: "A single off-screen impact/gunshot cue for Bad Ending is optional and should not be startlingly loud."
	var total_samples := int(0.45 * float(MUSIC_SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)
	for i in range(total_samples):
		var t := float(i) / float(MUSIC_SAMPLE_RATE)
		var env := exp(-t * 10.5)
		var sample := (sin(TAU * 92.0 * t) * 0.55 + sin(TAU * 54.0 * t) * 0.35) * env * 0.24
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		pcm[i * 2] = s16 & 0xFF
		pcm[i * 2 + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MUSIC_SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm
	return wav


func _play_muffled_offscreen_cue() -> void:
	if _sfx_player and _muffled_cue_stream:
		_sfx_player.stream = _muffled_cue_stream
		_sfx_player.volume_db = -10.0
		_sfx_player.play()


func _start_music_cue(cue_id: String) -> void:
	if not _music_player or not _music_streams.has(cue_id):
		return
	_music_player.stream = _music_streams[cue_id] as AudioStream
	_music_gain = 0.0
	_apply_music_gain(0.0)
	_music_player.play()
	var tw := _new_tween()
	tw.tween_method(_apply_music_gain, 0.0, 1.0, 0.70)


func _stop_music_cue(fade_sec: float) -> void:
	if not _music_player or not _music_player.playing:
		return
	var tw := create_tween()
	tw.tween_method(_apply_music_gain, _music_gain, 0.0, maxf(0.05, fade_sec))
	tw.tween_callback(func():
		if _music_player and is_instance_valid(_music_player):
			_music_player.stop()
	)


func _apply_music_gain(g: float) -> void:
	_music_gain = g
	if not _music_player:
		return
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	var mv := 0.72
	if sm:
		var raw_mv: Variant = sm.get("bgm_volume")
		if raw_mv is float or raw_mv is int:
			mv = float(raw_mv)
	var linear := clampf(g * mv, 0.0001, 1.0)
	_music_player.volume_db = linear_to_db(linear) - 6.0
