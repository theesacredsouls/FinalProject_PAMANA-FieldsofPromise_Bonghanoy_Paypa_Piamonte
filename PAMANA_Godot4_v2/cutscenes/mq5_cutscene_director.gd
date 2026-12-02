extends CanvasLayer
class_name MQ5CutsceneDirector
## PAMANA: Fields of Promise — Main Quest 5 ("Before the Promise Breaks") Real-Time Cutscene Director
## Orchestrates:
##   - CS_MQ05_01: "The Weight of the Truth" (45–60s real-time Barangay Hall meeting)
##   - CS_MQ05_02: "A Glimmer of Hope" (45–55s real-time records follow-up with Aling Rosa & Guide)
##   - CS_MQ05_03: "Before the Promise Breaks" (60–90s real-time chapter finale -> Rescue Readiness UI)
##
## Strictly uses ONLY canonical PAMANA_Godot4_v2 character sprites, portraits, Heritage C11/C12 UI art,
## and live Barangay Hall Interior world state. Zero combat, zero restricted entry, zero premature checkpoint.

signal cutscene_started(scene_id: String)
signal cutscene_beat_changed(scene_id: String, beat_index: int, total_beats: int)
signal cutscene_finished(scene_id: String, skipped: bool)

const VIEW_W := 640.0
const VIEW_H := 360.0
const TOP_BAR_H := 26.0
const BOT_BAR_H := 26.0

const C11_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_dialogue_frame.png"
const C11_BACKING := "res://art/ui/c11_dialogue/PAMANA_C11_reading_backing.png"
const C11_NAMEPLATE := "res://art/ui/c11_dialogue/PAMANA_C11_nameplate.png"
const C11_PORTRAIT_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_portrait_frame.png"
const C01_CONTINUE := "res://art/ui/c01_core/PAMANA_C01_icon_continue.png"
const C01_PALAY_CREST := "res://art/ui/c01_core/PAMANA_C01_panel_crest_palay.png"
const C01_HEADER_DIV := "res://art/ui/c01_core/PAMANA_C01_header_divider.png"
const C01_FLOURISH := "res://art/ui/c01_core/PAMANA_C01_palay_flourish.png"
const C12_PARCHMENT := "res://art/ui/c12_journal/PAMANA_C12_parchment_page.png"

const PORTRAIT_LIT := Color(1.0, 1.0, 1.0, 1.0)
const PORTRAIT_DIM := Color(0.54, 0.54, 0.62, 0.94)
const LEFT_PORTRAIT_HOME := Vector2(22, 134)
const RIGHT_PORTRAIT_HOME := Vector2(526, 134)

const MUSIC_SAMPLE_RATE := 22050

# Verified Barangay Hall Interior anchors (576x384)
const ANCHOR_ARCHIVE_DESK := Vector2(210, 152)
const ANCHOR_CAPTAIN_DESK := Vector2(396, 196)
const ANCHOR_HALL_CENTER := Vector2(288, 248)

var _world: Node2D = null
var _player: MapExplorerPlayer = null
var _hud: Map01AHud = null
var _npc_coord: NpcSceneCoordinator = null
var _on_state_refresh: Callable = Callable()
var _on_open_readiness: Callable = Callable()

# Exclusive cinematic lock & snapshots
var _active_scene_id: String = ""
var _attempt_id: int = 0
var _committed_keys: Dictionary = {}
var _cam_snapshot: Dictionary = {}
var _hud_was_visible: bool = true
var _suspended_actors: Array[PamanaNPC] = []
var _actor_map: Dictionary = {}

# Playback state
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
var _active_tweens: Array[Tween] = []

# UI nodes
var _root: Control
var _top_bar: ColorRect
var _bot_bar: ColorRect
var _scene_tag_lbl: Label
var _hint_lbl: Label
var _skip_btn: Button
var _atmo_wash: ColorRect

var _left_portrait_box: PanelContainer
var _left_portrait_tex: TextureRect
var _right_portrait_box: PanelContainer
var _right_portrait_tex: TextureRect

var _insert_panel: Control
var _insert_title_lbl: Label
var _insert_body_lbl: Label

var _dlg_panel: Control
var _dlg_speaker_tab: PanelContainer
var _dlg_speaker_lbl: Label
var _dlg_text_lbl: Label
var _dlg_hint_lbl: Label
var _dlg_cont_icon: TextureRect

var _chapter_card: Control
var _chapter_title_lbl: Label
var _chapter_sub_lbl: Label

var _music_player: AudioStreamPlayer
var _music_gain: float = 0.0
var _music_streams: Dictionary = {}


func _ready() -> void:
	layer = 46
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_build_audio()


func bind_world(
	world: Node2D,
	player: MapExplorerPlayer,
	hud: Map01AHud,
	npc_coord: NpcSceneCoordinator,
	refresh_cb: Callable = Callable(),
	open_readiness_cb: Callable = Callable()
) -> void:
	_world = world
	_player = player
	_hud = hud
	_npc_coord = npc_coord
	_on_state_refresh = refresh_cb
	_on_open_readiness = open_readiness_cb


func is_playing() -> bool:
	return not _active_scene_id.is_empty()


func get_current_scene_id() -> String:
	return _active_scene_id


func get_current_beat_index() -> int:
	return _beat_idx


func can_play_scene(scene_id: String) -> bool:
	if is_playing():
		return false
	if GameStateManager.has_played_cutscene(scene_id):
		return false
	match scene_id:
		"CS_MQ05_01":
			return QuestManager.is_cs_mq05_01_eligible()
		"CS_MQ05_02":
			return QuestManager.is_cs_mq05_02_eligible()
		"CS_MQ05_03":
			return QuestManager.is_cs_mq05_03_eligible()
		_:
			return false


func request_scene(scene_id: String, force_preview: bool = false) -> bool:
	if is_playing():
		return false
	if not force_preview and not can_play_scene(scene_id):
		return false
	if _player == null or not is_instance_valid(_player):
		return false

	_active_scene_id = scene_id
	_finishing = false
	_skip_armed_timer = 0.0
	_beat_hold_timer = 0.0
	_attempt_id = GameStateManager.set_pending_cutscene(scene_id)

	var mc_id := GameStateManager.get_mc_char_id()
	var guide_id := GameStateManager.get_active_guide_id()
	CharacterLibrary.preload_characters([mc_id, "PAM-KAPITANA-TERESA", "PAM-ALING-ROSA", guide_id])

	_snapshot_world_and_suspend(scene_id)

	match scene_id:
		"CS_MQ05_01":
			_scene_tag_lbl.text = "MQ 5  •  THE WEIGHT OF THE TRUTH"
			_beats = _build_cs_mq05_01_beats(mc_id, guide_id)
			_start_music_cue("weight_of_truth")
		"CS_MQ05_02":
			_scene_tag_lbl.text = "MQ 5  •  A GLIMMER OF HOPE"
			_beats = _build_cs_mq05_02_beats(mc_id, guide_id)
			_start_music_cue("glimmer_of_hope")
		"CS_MQ05_03":
			_scene_tag_lbl.text = "MQ 5  •  BEFORE THE PROMISE BREAKS"
			_beats = _build_cs_mq05_03_beats(mc_id, guide_id)
			_start_music_cue("before_promise_breaks")
		_:
			abort_and_restore("Unknown MQ5 scene_id: %s" % scene_id)
			return false

	visible = true
	_hint_lbl.text = "E / Space / Click: next   •   Esc: skip"
	_left_portrait_box.visible = false
	_right_portrait_box.visible = false
	_insert_panel.visible = false
	_chapter_card.visible = false
	_dlg_panel.visible = false
	_dlg_speaker_tab.visible = false
	_atmo_wash.modulate.a = 0.0
	_animate_letterbox(true)

	cutscene_started.emit(scene_id)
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
	_finish_scene(true)


func abort_and_restore(reason: String = "") -> void:
	if not reason.is_empty():
		push_warning("[MQ5CutsceneDirector] Aborting cutscene safely: %s" % reason)
	_kill_active_tweens()
	_stop_music_cue(0.15)
	_restore_world_snapshot()
	visible = false
	_active_scene_id = ""
	_finishing = false
	TimeManager.remove_pause_reason("cutscene")
	if _on_state_refresh.is_valid():
		_on_state_refresh.call()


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
	if str(b.get("insert", "none")) == "none":
		_insert_panel.visible = false
	elif _insert_panel.visible:
		_insert_panel.modulate.a = 1.0
	if _chapter_card.visible:
		_chapter_card.modulate.a = 1.0
	if _player and _player.cam and b.has("cam_pos"):
		var z := b.get("cam_zoom", Vector2(1.26, 1.26)) as Vector2
		_player.cam.zoom = z
		_player.cam.global_position = _clamp_camera_target(b["cam_pos"] as Vector2, z)


# ============================================================================
# SCENE DEFINITIONS (Verbatim V2 Package 07 — pp. 44, 47, 49)
# ============================================================================
func _build_cs_mq05_01_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(318, 224)
	var kap_pos := Vector2(382, 210)
	var rosa_pos := Vector2(262, 156)
	var guide_pos := Vector2(274, 242)
	var mid_kap := (mc_pos + kap_pos) * 0.5 + Vector2(0, 14)

	return [
		{
			"stage": {"mc": mc_pos, "kapitana": kap_pos, "rosa": rosa_pos, "guide": guide_pos},
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"kapitana": {"dir": "left", "anim": "briefing_gesture"},
				"rosa": {"dir": "right", "anim": "reading_records"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": mid_kap, "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 0.9,
			"insert": "journal",
			"insert_title": "MQ4 CORROBORATED JOURNAL RECORD",
			"insert_body": "• Nico Reyes Safe Testimony: Forced into white NewDawn service vehicle.\n• Supplier Log NDD-SVR-021: Unscheduled late-night compound transit.\n• Elias's Journal: Disputed boundary survey & coercion.",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-KAPITANA-TERESA", "emo": "serious"},
			"focus": "left",
			"speaker": mc_name,
			"text": "We know Kuya was taken. But we still don't know where he is.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"kapitana": {"dir": "left", "anim": "official_communication"},
				"rosa": {"dir": "right", "anim": "idle"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": kap_pos + Vector2(-12, 16), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.8,
			"insert": "none",
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-KAPITANA-TERESA", "emo": "serious"},
			"focus": "right",
			"speaker": "Kapitana Teresa",
			"text": "These are serious concerns. We need to establish what can be verified before taking action.",
		},
		{
			"mc_dir": "left", "mc_anim": "idle",
			"actors": {
				"kapitana": {"dir": "left", "anim": "document_review"},
				"rosa": {"dir": "right", "anim": "reading_records"},
				"guide": {"dir": "up", "anim": "idle"},
			},
			"cam_pos": ANCHOR_ARCHIVE_DESK + Vector2(16, 28), "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 1.0,
			"insert": "none",
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "serious"},
			"focus": "right",
			"speaker": "Aling Rosa (Records Custodian)",
			"text": "We can review the records that are available to us.",
		},
		{
			"mc_dir": "left", "mc_anim": "nod_yes",
			"actors": {
				"kapitana": {"dir": "left", "anim": "idle"},
				"rosa": {"dir": "right", "anim": "conversation"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": mc_pos + Vector2(-10, 16), "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "I understand. I just want to find my brother.",
			"guide_label": guide_name,
		},
	]


func _build_cs_mq05_02_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(278, 198)
	var rosa_pos := Vector2(262, 156)
	var guide_pos := Vector2(318, 206)
	var grp_mid := Vector2(280, 196)

	return [
		{
			"stage": {"mc": mc_pos, "rosa": rosa_pos, "guide": guide_pos},
			"mc_dir": "left", "mc_anim": "read_document",
			"actors": {
				"rosa": {"dir": "right", "anim": "reading_records"},
				"guide": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": grp_mid, "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.9,
			"insert": "annex_note",
			"insert_title": "VERIFIED RECORDS MATCH (PROBABLE LEAD)",
			"insert_body": "Supplier Registry NDD-SVR-021 aligns with Parcel NDD-04's northeast Restricted Annex.\nStatus: Probable location — requires official authority verification.",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "serious"},
			"focus": "right",
			"speaker": "Aling Rosa (Records Custodian)",
			"text": "The records are consistent. We have a probable location, but it still needs official verification.",
		},
		{
			"mc_dir": "left", "mc_anim": "concern",
			"actors": {
				"rosa": {"dir": "right", "anim": "conversation"},
				"guide": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": mc_pos + Vector2(0, 14), "cam_zoom": Vector2(1.34, 1.34), "cam_dur": 0.9,
			"insert": "none",
			"wash_alpha": 0.08,
			"left": {"id": mc_id, "emo": "surprised"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "After all this time… could Kuya really still be there?",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "right", "anim": "idle"},
				"guide": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": grp_mid + Vector2(14, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"wash_alpha": 0.05,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "right",
			"speaker": guide_name,
			"text": "There's finally something we can act on. But we need help.",
		},
		{
			"mc_dir": "right", "mc_anim": "determined",
			"actors": {
				"rosa": {"dir": "right", "anim": "meeting_gesture"},
				"guide": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": mc_pos + Vector2(12, 16), "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.8,
			"wash_alpha": 0.0,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "happy"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Let's tell Kapitana Teresa.",
		},
	]


func _build_cs_mq05_03_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(288, 250)
	var kap_pos := Vector2(334, 218)
	var rosa_pos := Vector2(262, 194)
	var guide_pos := Vector2(246, 260)
	var grp_mid := Vector2(288, 240)

	return [
		{
			"stage": {"mc": mc_pos, "kapitana": kap_pos, "rosa": rosa_pos, "guide": guide_pos},
			"mc_dir": "up", "mc_anim": "idle",
			"actors": {
				"kapitana": {"dir": "down", "anim": "document_review"},
				"rosa": {"dir": "down", "anim": "meeting_gesture"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": grp_mid, "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 0.9,
			"insert": "none",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "serious"},
			"focus": "right",
			"speaker": "Aling Rosa (Records Custodian)",
			"text": "The information supports our findings. The location is still probable.",
		},
		{
			"mc_dir": "up", "mc_anim": "idle",
			"actors": {
				"kapitana": {"dir": "down", "anim": "official_communication"},
				"rosa": {"dir": "down", "anim": "idle"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": kap_pos + Vector2(-18, 22), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-KAPITANA-TERESA", "emo": "determined"},
			"focus": "right",
			"speaker": "Kapitana Teresa",
			"text": "We'll coordinate with the proper authorities. No one goes in alone.",
		},
		{
			"mc_dir": "left", "mc_anim": "read_document",
			"actors": {
				"kapitana": {"dir": "down", "anim": "idle"},
				"rosa": {"dir": "down", "anim": "idle"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": mc_pos + Vector2(-8, 10), "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.9,
			"wash_alpha": 0.12,
			"insert": "promise_letter",
			"insert_title": "ELIAS'S PROMISE LETTER",
			"insert_body": "\"Dear %s,\nSomeday, we'll have a place we can call home—with green rows in the morning and warm rice on the table. Keep this letter until we stand there together.\"\n\n— Kuya Elias" % mc_name,
			"left": {"id": mc_id, "emo": "sad"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "right",
			"speaker": guide_name,
			"text": "You don't have to face this alone.",
		},
		{
			"mc_dir": "down", "mc_anim": "determined",
			"actors": {
				"kapitana": {"dir": "down", "anim": "briefing_gesture"},
				"rosa": {"dir": "down", "anim": "idle"},
				"guide": {"dir": "right", "anim": "idle"},
			},
			"cam_pos": grp_mid + Vector2(0, 8), "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 0.9,
			"wash_alpha": 0.08,
			"insert": "none",
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-KAPITANA-TERESA", "emo": "determined"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Hold on, Kuya. We're coming.",
		},
		{
			"mc_dir": "down", "mc_anim": "idle",
			"cam_pos": grp_mid, "cam_zoom": Vector2(1.15, 1.15), "cam_dur": 0.8,
			"wash_alpha": 0.0,
			"chapter_card": {
				"title": "CHAPTER 5 COMPLETE — BEFORE THE PROMISE BREAKS",
				"sub": "Main Quest 6 Available • Review Rescue Readiness to Continue",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.4,
		},
	]


# ============================================================================
# BEAT EXECUTION & FINISH / SKIP
# ============================================================================
func _next_beat() -> void:
	_beat_idx += 1
	if _beat_idx >= _beats.size():
		_finish_scene(false)
		return

	var beat: Dictionary = _beats[_beat_idx]
	cutscene_beat_changed.emit(_active_scene_id, _beat_idx, _beats.size())

	if beat.has("stage") and beat["stage"] is Dictionary:
		var st := beat["stage"] as Dictionary
		if st.has("mc") and _player:
			_player.global_position = st["mc"] as Vector2
		for key: String in ["kapitana", "rosa", "guide"]:
			if st.has(key) and _actor_map.has(key):
				var npc := _actor_map[key] as PamanaNPC
				if is_instance_valid(npc):
					npc.global_position = st[key] as Vector2

	if _player:
		_player.play_cutscene_anim(str(beat.get("mc_anim", "idle")), str(beat.get("mc_dir", "down")))

	if beat.has("actors") and beat["actors"] is Dictionary:
		var acts := beat["actors"] as Dictionary
		for akey: Variant in acts.keys():
			var ks := str(akey)
			if _actor_map.has(ks) and is_instance_valid(_actor_map[ks]):
				var ad := acts[akey] as Dictionary
				(_actor_map[ks] as PamanaNPC).play_cutscene_pose(str(ad.get("anim", "idle")), str(ad.get("dir", "down")))

	if beat.has("cam_pos"):
		_glide_camera(beat["cam_pos"] as Vector2, beat.get("cam_zoom", Vector2(1.24, 1.24)) as Vector2, float(beat.get("cam_dur", 0.85)))

	if beat.has("wash_alpha"):
		var tw_w := _new_tween()
		tw_w.tween_property(_atmo_wash, "modulate:a", float(beat["wash_alpha"]), 0.65)

	var insert_mode := str(beat.get("insert", "none"))
	if insert_mode != "none":
		_insert_title_lbl.text = str(beat.get("insert_title", "RECORD"))
		_insert_body_lbl.text = str(beat.get("insert_body", ""))
		_insert_panel.visible = true
		_insert_panel.modulate.a = 0.0
		var tw_i := _new_tween()
		tw_i.tween_property(_insert_panel, "modulate:a", 1.0, 0.45)
	elif _insert_panel.visible:
		var tw_io := _new_tween()
		tw_io.tween_property(_insert_panel, "modulate:a", 0.0, 0.25)
		tw_io.tween_callback(func(): _insert_panel.visible = false)

	if beat.has("chapter_card") and beat["chapter_card"] is Dictionary:
		var cc := beat["chapter_card"] as Dictionary
		_insert_panel.visible = false
		_left_portrait_box.visible = false
		_right_portrait_box.visible = false
		_dlg_panel.visible = false
		_dlg_speaker_tab.visible = false
		_chapter_title_lbl.text = str(cc.get("title", "CHAPTER COMPLETE"))
		_chapter_sub_lbl.text = str(cc.get("sub", ""))
		_chapter_card.visible = true
		_chapter_card.modulate.a = 0.0
		var tw_c := _new_tween()
		tw_c.tween_property(_chapter_card, "modulate:a", 1.0, 0.50)
		_waiting_for_advance = true
		_beat_hold_timer = float(beat.get("hold_sec", 2.4))
		return

	_chapter_card.visible = false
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


func _finish_scene(skipped: bool) -> void:
	if _finishing or _active_scene_id.is_empty():
		return
	_finishing = true
	var sid := _active_scene_id
	var idempotency_key := "%s#%d" % [sid, _attempt_id]
	_kill_active_tweens()

	_commit_scene_state_once(sid, idempotency_key)

	_stop_music_cue(0.30 if not skipped else 0.12)
	_animate_letterbox(false)
	_left_portrait_box.visible = false
	_right_portrait_box.visible = false
	_insert_panel.visible = false
	_chapter_card.visible = false
	_dlg_panel.visible = false
	_dlg_speaker_tab.visible = false
	_atmo_wash.modulate.a = 0.0

	_restore_world_snapshot()
	visible = false
	_active_scene_id = ""
	_finishing = false
	GameStateManager.clear_pending_cutscene()
	TimeManager.remove_pause_reason("cutscene")

	if _on_state_refresh.is_valid():
		_on_state_refresh.call()
	cutscene_finished.emit(sid, skipped)

	# Package 07 Exit Contract: CS_MQ05_03 opens Rescue Readiness panel cleanly after closing (no auto-Start!)
	if sid == "CS_MQ05_03" and _on_open_readiness.is_valid():
		_on_open_readiness.call()


func _commit_scene_state_once(scene_id: String, idempotency_key: String) -> void:
	if _committed_keys.has(idempotency_key):
		return
	_committed_keys[idempotency_key] = true
	match scene_id:
		"CS_MQ05_01":
			QuestManager.commit_cs_mq05_01()
		"CS_MQ05_02":
			QuestManager.commit_cs_mq05_02()
		"CS_MQ05_03":
			QuestManager.commit_cs_mq05_03()


# ============================================================================
# WORLD SNAPSHOT / CAMERA / RESTORE
# ============================================================================
func _snapshot_world_and_suspend(_scene_id: String) -> void:
	TimeManager.add_pause_reason("cutscene")
	_hud_was_visible = _hud.visible if (_hud and is_instance_valid(_hud)) else true
	if _hud and is_instance_valid(_hud):
		_hud.visible = false
	if _world and is_instance_valid(_world):
		var open_dlg := _world.get_node_or_null("UI/PamanaDialogueBox")
		if open_dlg and open_dlg.has_method("is_dialogue_active") and bool(open_dlg.call("is_dialogue_active")):
			open_dlg.call("close_dialogue")

	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	if _player.cam:
		var cam := _player.cam
		_cam_snapshot = {
			"top_level": cam.top_level,
			"pos": cam.position,
			"zoom": cam.zoom,
			"ll": cam.limit_left,
			"lt": cam.limit_top,
			"lr": cam.limit_right,
			"lb": cam.limit_bottom,
			"smoothing": cam.position_smoothing_enabled,
		}
		var start_gpos := cam.get_screen_center_position()
		cam.top_level = true
		cam.position_smoothing_enabled = false
		cam.global_position = start_gpos

	_suspended_actors.clear()
	_actor_map.clear()
	if _npc_coord and is_instance_valid(_npc_coord):
		var map_pairs := {
			"kapitana": "kapitana_teresa",
			"rosa": "hall_custodian_rosa",
			"guide": "hall_guide_companion",
		}
		for alias: String in map_pairs.keys():
			var npc := _npc_coord.get_npc(str(map_pairs[alias]))
			if npc and is_instance_valid(npc):
				npc.suspend_for_cutscene()
				_suspended_actors.append(npc)
				_actor_map[alias] = npc


func _glide_camera(target_world_pos: Vector2, target_zoom: Vector2, dur: float) -> void:
	if not _player or not _player.cam:
		return
	var cam := _player.cam
	var clamped := _clamp_camera_target(target_world_pos, target_zoom)
	if PamanaUITheme._is_reduced_motion() or dur <= 0.02:
		cam.global_position = clamped
		cam.zoom = target_zoom
		return
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(cam, "global_position", clamped, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "zoom", target_zoom, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _clamp_camera_target(pos: Vector2, zoom_val: Vector2) -> Vector2:
	var half_w := (VIEW_W * 0.5) / maxf(zoom_val.x, 0.25)
	var half_h := (VIEW_H * 0.5) / maxf(zoom_val.y, 0.25)
	var ll := float(_cam_snapshot.get("ll", -60))
	var lt := float(_cam_snapshot.get("lt", -40))
	var lr := float(_cam_snapshot.get("lr", 636))
	var lb := float(_cam_snapshot.get("lb", 424))
	return Vector2(
		clampf(pos.x, ll + half_w, maxf(ll + half_w, lr - half_w)),
		clampf(pos.y, lt + half_h, maxf(lt + half_h, lb - half_h))
	)


func _restore_world_snapshot() -> void:
	if _player and is_instance_valid(_player):
		_player.restore_after_cutscene()
		_player.set_physics_process(true)
		if _player.cam and not _cam_snapshot.is_empty():
			var cam := _player.cam
			cam.top_level = bool(_cam_snapshot.get("top_level", false))
			cam.position = _cam_snapshot.get("pos", Vector2.ZERO) as Vector2
			cam.zoom = _cam_snapshot.get("zoom", Vector2.ONE) as Vector2
			cam.limit_left = int(_cam_snapshot.get("ll", -60))
			cam.limit_top = int(_cam_snapshot.get("lt", -40))
			cam.limit_right = int(_cam_snapshot.get("lr", 636))
			cam.limit_bottom = int(_cam_snapshot.get("lb", 424))
			cam.position_smoothing_enabled = bool(_cam_snapshot.get("smoothing", true))
			cam.reset_smoothing()
	_cam_snapshot.clear()

	for npc: PamanaNPC in _suspended_actors:
		if is_instance_valid(npc):
			npc.restore_from_cutscene()
	_suspended_actors.clear()
	_actor_map.clear()

	if _hud and is_instance_valid(_hud):
		_hud.visible = _hud_was_visible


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
# UI CONSTRUCTION (Same verified Heritage C11/C12 cinema polish as MQ1)
# ============================================================================
func _build_ui() -> void:
	_root = Control.new()
	_root.name = "MQ5CutsceneRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_atmo_wash = ColorRect.new()
	_atmo_wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_atmo_wash.color = Color(0.95, 0.86, 0.62, 1.0)
	_atmo_wash.modulate.a = 0.0
	_atmo_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_atmo_wash)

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
	top_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	bot_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bot_bar.add_child(bot_accent)

	_left_portrait_box = _make_portrait_box("LeftPortraitBox", LEFT_PORTRAIT_HOME)
	_left_portrait_tex = _left_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_left_portrait_box)

	_right_portrait_box = _make_portrait_box("RightPortraitBox", RIGHT_PORTRAIT_HOME)
	_right_portrait_tex = _right_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_right_portrait_box)

	# Parchment Document / Journal / Promise Letter Insert
	_insert_panel = Control.new()
	_insert_panel.name = "DocumentInsert"
	_insert_panel.position = Vector2(168, 36)
	_insert_panel.size = Vector2(304, 174)
	_insert_panel.visible = false
	_insert_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_insert_panel)

	var sh := ColorRect.new()
	sh.position = Vector2(4, 4)
	sh.size = Vector2(304, 174)
	sh.color = Color(0.03, 0.04, 0.03, 0.56)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_insert_panel.add_child(sh)

	var l_backing := ColorRect.new()
	l_backing.position = Vector2(10, 8)
	l_backing.size = Vector2(284, 158)
	l_backing.color = Color("#f3e3be", 0.97)
	l_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_insert_panel.add_child(l_backing)

	var l_bg := TextureRect.new()
	l_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	l_bg.texture = PamanaUITheme.load_tex(C12_PARCHMENT)
	l_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l_bg.stretch_mode = TextureRect.STRETCH_SCALE
	l_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_insert_panel.add_child(l_bg)

	_insert_title_lbl = Label.new()
	_insert_title_lbl.position = Vector2(24, 14)
	_insert_title_lbl.size = Vector2(256, 16)
	_insert_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insert_title_lbl.add_theme_font_size_override("font_size", 8)
	_insert_title_lbl.add_theme_color_override("font_color", Color("#5a371c"))
	_insert_panel.add_child(_insert_title_lbl)

	var fl := TextureRect.new()
	fl.position = Vector2(88, 28)
	fl.size = Vector2(128, 12)
	fl.texture = PamanaUITheme.load_tex(C01_FLOURISH)
	fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_insert_panel.add_child(fl)

	_insert_body_lbl = Label.new()
	_insert_body_lbl.position = Vector2(26, 44)
	_insert_body_lbl.size = Vector2(252, 114)
	_insert_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insert_body_lbl.add_theme_font_size_override("font_size", 8)
	_insert_body_lbl.add_theme_color_override("font_color", Color("#2a1a10"))
	_insert_panel.add_child(_insert_body_lbl)

	# Heritage C11 Dialogue Dock
	_dlg_panel = Control.new()
	_dlg_panel.name = "C11DialogueDock"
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
	_dlg_speaker_tab.custom_minimum_size = Vector2(180, 24)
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

	# Chapter 5 Completion Card
	_chapter_card = Control.new()
	_chapter_card.name = "ChapterCompleteCard"
	_chapter_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_card.visible = false
	_chapter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chapter_card)

	var cc_bg := ColorRect.new()
	cc_bg.position = Vector2(112, 102)
	cc_bg.size = Vector2(416, 146)
	cc_bg.color = Color("#0e1c15", 0.90)
	_chapter_card.add_child(cc_bg)

	var cc_crest := TextureRect.new()
	cc_crest.position = Vector2(266, 108)
	cc_crest.size = Vector2(108, 32)
	cc_crest.texture = PamanaUITheme.load_tex(C01_PALAY_CREST)
	cc_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cc_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chapter_card.add_child(cc_crest)

	_chapter_title_lbl = Label.new()
	_chapter_title_lbl.position = Vector2(124, 146)
	_chapter_title_lbl.size = Vector2(392, 26)
	_chapter_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_title_lbl.add_theme_font_size_override("font_size", 11)
	_chapter_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_chapter_title_lbl.add_theme_color_override("font_outline_color", Color("#12100a"))
	_chapter_title_lbl.add_theme_constant_override("outline_size", 3)
	_chapter_card.add_child(_chapter_title_lbl)

	var cc_div := TextureRect.new()
	cc_div.position = Vector2(204, 174)
	cc_div.size = Vector2(232, 18)
	cc_div.texture = PamanaUITheme.load_tex(C01_HEADER_DIV)
	cc_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cc_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chapter_card.add_child(cc_div)

	_chapter_sub_lbl = Label.new()
	_chapter_sub_lbl.position = Vector2(128, 198)
	_chapter_sub_lbl.size = Vector2(384, 24)
	_chapter_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_sub_lbl.add_theme_font_size_override("font_size", 9)
	_chapter_sub_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_CREAM)
	_chapter_card.add_child(_chapter_sub_lbl)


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
	back_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(back_fill)

	var tr := TextureRect.new()
	tr.name = "PortraitTex"
	tr.position = Vector2(12, 12)
	tr.size = Vector2(68, 68)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(tr)

	var frame := TextureRect.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.texture = PamanaUITheme.load_tex(C11_PORTRAIT_FRAME)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
# PROCEDURAL GENTLE SOUNDTRACK CUES
# ============================================================================
func _build_audio() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MQ5CuePlayer"
	_music_player.bus = "Master"
	add_child(_music_player)
	_music_streams["weight_of_truth"] = _synth_cue(PackedFloat32Array([220.0, 261.63, 293.66, 246.94, 196.0, 220.0, 261.63, 196.0]), 0.65)
	_music_streams["glimmer_of_hope"] = _synth_cue(PackedFloat32Array([261.63, 329.63, 392.0, 329.63, 293.66, 349.23, 392.0, 523.25]), 0.56)
	_music_streams["before_promise_breaks"] = _synth_cue(PackedFloat32Array([220.0, 261.63, 329.63, 392.0, 349.23, 329.63, 293.66, 261.63]), 0.62)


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
