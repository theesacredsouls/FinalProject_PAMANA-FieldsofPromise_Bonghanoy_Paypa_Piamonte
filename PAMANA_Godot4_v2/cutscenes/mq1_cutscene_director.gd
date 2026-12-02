extends CanvasLayer
class_name MQ1CutsceneDirector
## PAMANA: Fields of Promise — Main Quest 1 ("The Silent Farm") Real-Time Cutscene Director
## Orchestrates:
##   - CS_MQ01_02: "Aling Rosa's Warning" (30–45s real-time encounter on Map 01A)
##   - CS_MQ01_03: "Renewing the Promise" (25–35s real-time finale at the farmhouse reflection point)
##
## Presentation style inspired by PAMANA_Godot_4.7_polished (cinematic letterbox framing,
## dual-portrait slide-in with speaker-lit / listener-dimmed focus, smooth camera glides,
## typewriter dialogue, double-Esc safe skip, chapter completion card, crossfading music cues)
## while strictly using ONLY the latest canonical PAMANA_Godot4_v2 character sprites, portraits,
## Heritage C11/C12 UI art, and the live Map 01A world state (actual repaired fence & planted pechay).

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

# Bound world references (never duplicated!)
var _world: Node2D = null
var _player: MapExplorerPlayer = null
var _hud: Map01AHud = null
var _npc_coord: NpcSceneCoordinator = null
var _farm_grid: FarmPlotGrid = null
var _fence_anchor: Vector2 = Vector2(452, 114)
var _reflection_anchor: Vector2 = Vector2(598, 356)
var _on_state_refresh: Callable = Callable()

# Exclusive cinematic lock & snapshots
var _active_scene_id: String = ""
var _attempt_id: int = 0
var _committed_keys: Dictionary = {}
var _cam_snapshot: Dictionary = {}
var _hud_was_visible: bool = true
var _active_rosa: PamanaNPC = null
var _rosa_snapshot_pos: Vector2 = Vector2.ZERO
var _player_snapshot_facing: String = "down"

# Beat playback state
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

# Cinematic UI nodes
var _root: Control
var _top_bar: ColorRect
var _top_accent: ColorRect
var _bot_bar: ColorRect
var _scene_tag_lbl: Label
var _hint_lbl: Label
var _skip_btn: Button
var _sun_wash: ColorRect

# Dual Expressive Portraits (4.7_polished speaker-lit / listener-dimmed presentation, v2 canonical portraits)
var _left_portrait_box: PanelContainer
var _left_portrait_tex: TextureRect
var _right_portrait_box: PanelContainer
var _right_portrait_tex: TextureRect

# Aged Promise Letter Insert (CS_MQ01_03, built from approved C12 parchment & C01 flourishes)
var _letter_panel: Control
var _letter_body: Label

# Heritage C11 Dialogue Dock
var _dlg_panel: Control
var _dlg_speaker_tab: PanelContainer
var _dlg_speaker_lbl: Label
var _dlg_text_lbl: Label
var _dlg_hint_lbl: Label
var _dlg_cont_icon: TextureRect

# Chapter Completion Card (inspired by 4.7_polished chapter_card)
var _chapter_card: Control
var _chapter_title_lbl: Label
var _chapter_sub_lbl: Label

# Gentle Procedural Cue Audio (headless-safe, SettingsManager volume-aware, crossfaded)
var _music_player: AudioStreamPlayer
var _music_gain: float = 0.0
var _music_streams: Dictionary = {}


func _ready() -> void:
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_build_audio()


func bind_world(
	world: Node2D,
	player: MapExplorerPlayer,
	hud: Map01AHud,
	npc_coord: NpcSceneCoordinator,
	farm_grid: FarmPlotGrid,
	fence_pos: Vector2,
	reflection_pos: Vector2,
	refresh_cb: Callable = Callable()
) -> void:
	_world = world
	_player = player
	_hud = hud
	_npc_coord = npc_coord
	_farm_grid = farm_grid
	_fence_anchor = fence_pos
	_reflection_anchor = reflection_pos
	_on_state_refresh = refresh_cb


func is_playing() -> bool:
	return not _active_scene_id.is_empty()


func get_current_scene_id() -> String:
	return _active_scene_id


func get_current_beat_index() -> int:
	return _beat_idx


func can_play_scene(scene_id: String) -> bool:
	if is_playing():
		return false
	var cc := get_node_or_null("/root/CinematicCoordinator")
	if cc and cc.has_method("is_active") and bool(cc.call("is_active")):
		return false
	if GameStateManager.has_played_cutscene(scene_id):
		return false
	match scene_id:
		"CS_INTRO_02":
			return not QuestManager.is_subquest_completed("1.1") and QuestManager.current_subquest_id.is_empty()
		"CS_MQ01_ROSA_INTRO":
			return QuestManager.is_rosa_intro_eligible()
		"CS_MQ01_02":
			return QuestManager.is_sq14_rosa_eligible()
		"CS_MQ01_03":
			return QuestManager.is_mq1_reflection_ready()
		_:
			return false


func request_scene(scene_id: String, rosa_override: PamanaNPC = null) -> bool:
	if not can_play_scene(scene_id):
		return false
	if not _player or not is_instance_valid(_player):
		return false

	# 1. Claim exclusive cinematic token & record durable pending attempt
	_active_scene_id = scene_id
	_finishing = false
	_attempt_id = GameStateManager.set_pending_cutscene(scene_id)
	_skip_armed_timer = 0.0
	_beat_idx = -1
	_waiting_for_advance = false
	_is_typing = false

	# 2. Snapshot controls, clock, camera, HUD, and NPC schedules
	TimeManager.add_pause_reason("cutscene_" + scene_id)
	_player_snapshot_facing = _player.facing
	if _player.has_method("set_input_locked"):
		_player.set_input_locked(true)
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	_snapshot_camera()

	if _hud and is_instance_valid(_hud):
		_hud_was_visible = _hud.visible
		_hud.visible = false

	if _on_state_refresh.is_valid():
		_on_state_refresh.call()

	# Preload canonical character portraits & frames upfront
	var mc_id := GameStateManager.get_mc_char_id()
	CharacterLibrary.preload_characters([mc_id, "PAM-ALING-ROSA"])

	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("push_cinematic_snapshot"):
		am.call("push_cinematic_snapshot")

	# 3. Stage verified scene actors & build ordered beats
	if scene_id == "CS_INTRO_02":
		_active_rosa = null
		_beats = _build_cs_intro_02_beats(mc_id)
		_scene_tag_lbl.text = "PROLOGUE PART 2  •  ARRIVAL AT THE SILENT FARM"
		if am and am.has_method("play_music"):
			am.call("play_music", "the_road_back_reprise", 0.6)
		if am and am.has_method("play_ambient"):
			am.call("play_ambient", "farm_countryside", 0.6)
		_start_cue_music("promise_we_keep")
	elif scene_id == "CS_MQ01_ROSA_INTRO":
		_active_rosa = rosa_override
		if _active_rosa == null and _npc_coord:
			_active_rosa = _npc_coord.get_npc("rosa_farm_visit")
		if _active_rosa == null or not is_instance_valid(_active_rosa):
			abort_and_restore("Missing Aling Rosa actor for CS_MQ01_ROSA_INTRO")
			return false
		# Spawn Aling Rosa from verified east farm lane (walkable corridor y=374, x=780)
		_active_rosa.global_position = Vector2(780.0, 374.0)
		_rosa_snapshot_pos = Vector2(426.0, 368.0)
		_active_rosa.suspend_for_cutscene()
		_active_rosa.play_cutscene_pose("idle", "left")
		_beats = _build_cs_mq01_rosa_intro_beats(mc_id)
		_scene_tag_lbl.text = "MAIN QUEST 1  •  A FAMILIAR NEIGHBOR"
		if am and am.has_method("play_music"):
			am.call("play_music", "a_forgotten_home", 0.6)
		if am and am.has_method("play_ambient"):
			am.call("play_ambient", "farm_countryside", 0.5)
		_start_cue_music("unspoken_concerns")
	elif scene_id == "CS_MQ01_02":
		_active_rosa = rosa_override
		if _active_rosa == null and _npc_coord:
			_active_rosa = _npc_coord.get_npc("rosa_farm_visit")
		if _active_rosa == null or not is_instance_valid(_active_rosa):
			abort_and_restore("Missing Aling Rosa actor for CS_MQ01_02")
			return false
		_rosa_snapshot_pos = _active_rosa.global_position
		_active_rosa.suspend_for_cutscene()
		_beats = _build_cs_mq01_02_beats(mc_id)
		_scene_tag_lbl.text = "MAIN QUEST 1  •  ALING ROSA'S WARNING"
		if am and am.has_method("play_music"):
			am.call("play_music", "unspoken_concerns", 0.6)
		_start_cue_music("unspoken_concerns")
	elif scene_id == "CS_MQ01_03":
		_active_rosa = null
		_beats = _build_cs_mq01_03_beats(mc_id)
		_scene_tag_lbl.text = "MAIN QUEST 1  •  RENEWING THE PROMISE"
		if am and am.has_method("play_music"):
			am.call("play_music", "the_promise_we_keep", 0.6)
		_start_cue_music("promise_we_keep")
	else:
		abort_and_restore("Unknown scene_id: " + scene_id)
		return false

	# 4. Animate cinematic letterbox entry
	visible = true
	_letter_panel.visible = false
	_chapter_card.visible = false
	_dlg_panel.visible = false
	_left_portrait_box.visible = false
	_right_portrait_box.visible = false
	_sun_wash.modulate.a = 0.0
	_hint_lbl.text = "E / Space / Click: next   •   Esc: skip"

	_animate_letterbox(true)
	cutscene_started.emit(scene_id)
	_next_beat()
	return true


func advance_step() -> void:
	## Public advance handler (used by input and automated Godot runtime tests).
	if not is_playing() or _finishing:
		return
	if _is_typing:
		_complete_typing()
		return
	if _waiting_for_advance:
		PamanaUITheme.play_sfx("click")
		_waiting_for_advance = false
		_next_beat()


func trigger_skip() -> void:
	## Public safe skip (routes directly into the same single idempotent finish transaction).
	if not is_playing() or _finishing:
		return
	PamanaUITheme.play_sfx("click")
	_finish_scene(true)


func abort_and_restore(reason: String = "") -> void:
	## Safe interruption/error handler: releases lock and restores snapshot without committing completion.
	if not reason.is_empty():
		push_warning("[MQ1CutsceneDirector] Aborted: %s" % reason)
	var sid := _active_scene_id
	_kill_active_tweens()
	_stop_cue_music(0.25)
	_restore_world_snapshot()
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("pop_cinematic_snapshot"):
		am.call("pop_cinematic_snapshot")
	visible = false
	_active_scene_id = ""
	_finishing = false
	if not sid.is_empty():
		TimeManager.remove_pause_reason("cutscene_" + sid)
	if _on_state_refresh.is_valid():
		_on_state_refresh.call()


# ============================================================================
# SCENE BEAT DEFINITIONS (Intro Part 2, Aling Rosa Intro, SQ 1.4 & MQ1 Finale)
# ============================================================================
func _build_cs_intro_02_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	return [
		{
			"kind": "camera_pan",
			"stage_mc_pos": Vector2(368.0, 224.0),
			"mc_dir": "down",
			"mc_anim": "idle",
			"cam_pos": Vector2(560.0, 268.0),
			"cam_zoom": Vector2(1.16, 1.16),
			"cam_dur": 1.25,
			"hold_sec": 0.55,
			"sun_alpha": 0.12,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "concerned",
			"npc_id": "",
			"text": "The yard is completely quiet... weeds along the paths, the fence leaning, and Kuya Elias's lantern still unlit.",
			"mc_dir": "right",
			"mc_anim": "concern",
			"cam_pos": Vector2(468.0, 252.0),
			"cam_zoom": Vector2(1.22, 1.22),
			"cam_dur": 0.75,
			"slide_portraits": true,
			"sun_alpha": 0.10,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "determined",
			"npc_id": "",
			"text": "I should check inside Kuya's farmhouse first. Maybe he left a note—or something on his desk that explains where he went.",
			"mc_dir": "right",
			"mc_anim": "determined",
			"cam_pos": Vector2(566.0, 294.0),
			"cam_zoom": Vector2(1.24, 1.24),
			"cam_dur": 0.75,
			"sun_alpha": 0.08,
		},
	]


func _build_cs_mq01_rosa_intro_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	# Verified obstacle-free courtyard coordinates:
	# MC exits porch at (598, 336) -> walks to (612, 368) facing right
	# Aling Rosa spawns on east lane (780, 374) -> walks to (706, 370), then (656, 368) facing left
	var mc_meet_pos := Vector2(612.0, 368.0)
	var rosa_notice_pos := Vector2(706.0, 370.0)
	var rosa_meet_pos := Vector2(656.0, 368.0)
	var mid_cam := Vector2(634.0, 392.0)

	return [
		# Steps 1-2: Aling Rosa enters from the east lane and walks toward the farmhouse porch
		{
			"kind": "camera_pan",
			"mc_dir": "down",
			"mc_anim": "idle",
			"stage_rosa_pos": rosa_notice_pos,
			"rosa_move_dur": 0.95,
			"rosa_dir": "left",
			"rosa_anim": "idle",
			"cam_pos": Vector2(676.0, 366.0),
			"cam_zoom": Vector2(1.20, 1.20),
			"cam_dur": 0.85,
			"hold_sec": 0.25,
			"sun_alpha": 0.08,
		},
		# Steps 3-5: Protagonist notices Aling Rosa (subtle camera shake + surprised reaction), then both walk to meet
		{
			"kind": "camera_pan",
			"stage_mc_pos": mc_meet_pos,
			"mc_move_delay": 0.34,
			"mc_dir": "right",
			"mc_anim": "surprise",
			"mc_end_anim": "idle",
			"mc_emote": "!",
			"stage_rosa_pos": rosa_meet_pos,
			"rosa_move_dur": 0.72,
			"rosa_dir": "left",
			"rosa_anim": "idle",
			"camera_shake_amp": 3.0,
			"camera_shake_dur": 0.26,
			"sfx": "hover",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.28, 1.28),
			"cam_dur": 0.65,
			"hold_sec": 0.38,
			"sun_alpha": 0.12,
		},
		# Steps 6-8: Meaningful introductory dialogue establishing identity, bond with Elias, concern & farm encouragement
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "surprised",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": "Oh—excuse me, po! I didn't hear anyone coming up the path.",
			"mc_dir": "right",
			"mc_anim": "surprise",
			"rosa_dir": "left",
			"rosa_anim": "idle",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.30, 1.30),
			"cam_dur": 0.45,
			"slide_portraits": true,
		},
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "neutral",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": "Naku, I didn't mean to startle you, anak! I'm Aling Rosa—your Kuya Elias's neighbor from just up the barangay lane, and the retired barangay secretary.",
			"mc_dir": "right",
			"mc_anim": "idle",
			"rosa_dir": "left",
			"rosa_anim": "conversation",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.30, 1.30),
			"cam_dur": 0.40,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "concerned",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "concerned",
			"text": "I'm %s, Elias's younger sibling. His letters stopped weeks ago, and inside... his desk and journal looked like he left in a hurry." % mc_name,
			"mc_dir": "right",
			"mc_anim": "talk",
			"rosa_dir": "left",
			"rosa_anim": "idle",
			"cam_pos": mid_cam + Vector2(0.0, -4.0),
			"cam_zoom": Vector2(1.32, 1.32),
			"cam_dur": 0.45,
		},
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "sad",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "concerned",
			"text": "So you really are his little sibling... Elias spoke about you with so much pride. When his lamp went dark fourteen days ago, I came by every morning hoping he'd just gone to help a friend.",
			"mc_dir": "right",
			"mc_anim": "concern",
			"rosa_dir": "left",
			"rosa_anim": "conversation",
			"cam_pos": mid_cam + Vector2(0.0, -4.0),
			"cam_zoom": Vector2(1.34, 1.34),
			"cam_dur": 0.50,
		},
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "neutral",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": "Don't carry all that worry alone today, anak. Elias poured his heart into this soil—start by clearing the yard, patching the broken fence, and getting a few starter seeds watered.",
			"mc_dir": "right",
			"mc_anim": "nod_yes",
			"rosa_dir": "left",
			"rosa_anim": "meeting_gesture",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.26, 1.26),
			"cam_dur": 0.55,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "determined",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "relieved",
			"text": "Thank you, Aling Rosa. I'll get the farm back on its feet first—and once I've tended the beds, I'd like to talk more about Kuya.",
			"mc_dir": "right",
			"mc_anim": "greet",
			"rosa_dir": "left",
			"rosa_anim": "idle",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.24, 1.24),
			"cam_dur": 0.45,
		},
	]


func _build_cs_mq01_02_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var rosa_pos := _active_rosa.global_position
	var already_introduced := bool(GameStateManager.mq1_state.get("rosa_intro_done", false)) or GameStateManager.has_played_cutscene("CS_MQ01_ROSA_INTRO")
	# Pick a verified walkable approach anchor beside Aling Rosa (never overlapping)
	var mc_on_left := _player.global_position.x <= rosa_pos.x
	var mc_anchor := rosa_pos + (Vector2(-38.0, 4.0) if mc_on_left else Vector2(38.0, 4.0))
	mc_anchor.x = clampf(mc_anchor.x, 120.0, 860.0)
	mc_anchor.y = clampf(mc_anchor.y, 160.0, 740.0)
	var mid_cam := (rosa_pos + mc_anchor) * 0.5 + Vector2(0.0, 38.0)
	var east_glance := Vector2(minf(mid_cam.x + 96.0, 790.0), mid_cam.y)
	var mc_dir := "right" if mc_anchor.x < rosa_pos.x else "left"
	var rosa_dir := "left" if mc_dir == "right" else "right"
	var opening_line := (
		"Look at what you've done with the yard, %s—the fence stands sturdy again and the pechay beds are watered. Elias would be so proud." % mc_name
		if already_introduced
		else "You must be Elias's younger sibling. Your brother was a hardworking man."
	)
	var reply_line := (
		"Thank you, Aling Rosa. Now that the starter beds are cared for, please—what else did you notice before Kuya disappeared?"
		if already_introduced
		else "Yes, po. I came to look for him."
	)

	return [
		# 00-08s: Rosa turns toward MC, stops walking, greets them; camera frames both
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "neutral",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": opening_line,
			"stage_mc_pos": mc_anchor,
			"mc_dir": mc_dir,
			"mc_anim": "idle",
			"rosa_dir": rosa_dir,
			"rosa_anim": "conversation",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.26, 1.26),
			"cam_dur": 0.75,
			"slide_portraits": true,
		},
		# 08-18s: Warm portrait focus shifts to MC; short concern pause
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "concerned",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": reply_line,
			"mc_dir": mc_dir,
			"mc_anim": "nod_yes",
			"rosa_dir": rosa_dir,
			"rosa_anim": "idle",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.30, 1.30),
			"cam_dur": 0.60,
			"pause_before": 0.35,
		},
		# 18-30s: Rosa recalls Elias helping neighbors & differing accounts (preliminary only)
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "concerned",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "concerned",
			"text": "He often helped his neighbors. But something had been troubling him lately. People here have different stories about what happened.",
			"mc_dir": mc_dir,
			"mc_anim": "concern",
			"rosa_dir": rosa_dir,
			"rosa_anim": "conversation",
			"cam_pos": mid_cam + Vector2(0, -4),
			"cam_zoom": Vector2(1.34, 1.34),
			"cam_dur": 0.70,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "serious",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "concerned",
			"text": "Do you think someone in the barangay knows more?",
			"mc_dir": mc_dir,
			"mc_anim": "talk",
			"rosa_dir": rosa_dir,
			"rosa_anim": "idle",
			"cam_pos": mid_cam + Vector2(0, -4),
			"cam_zoom": Vector2(1.34, 1.34),
			"cam_dur": 0.45,
		},
		# 30-45s: Rosa gestures toward the village route; camera glances east; MC thanks her
		{
			"kind": "dialogue",
			"speaker": "Aling Rosa",
			"speaker_side": "right",
			"mc_id": mc_id,
			"mc_emotion": "neutral",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "serious",
			"text": "Perhaps. Get to know the people there. You may find something that helps.",
			"mc_dir": "right",
			"mc_anim": "idle",
			"rosa_dir": "right",
			"rosa_anim": "meeting_gesture",
			"cam_pos": east_glance,
			"cam_zoom": Vector2(1.22, 1.22),
			"cam_dur": 0.95,
		},
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "relieved",
			"npc_id": "PAM-ALING-ROSA",
			"npc_emotion": "happy",
			"text": "Thank you, Aling Rosa.",
			"mc_dir": mc_dir,
			"mc_anim": "greet",
			"rosa_dir": rosa_dir,
			"rosa_anim": "idle",
			"cam_pos": mid_cam,
			"cam_zoom": Vector2(1.22, 1.22),
			"cam_dur": 0.70,
		},
	]


func _build_cs_mq01_03_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var crops_focus := _compute_planted_pechay_center()
	var fence_focus := _fence_anchor + Vector2(0.0, 26.0)
	var earned_overview := (fence_focus + crops_focus + _reflection_anchor) / 3.0

	return [
		# 00-07s: MC stops at reflection anchor and looks toward actual repaired fence
		{
			"kind": "camera_pan",
			"stage_mc_pos": _reflection_anchor,
			"mc_dir": "up",
			"mc_anim": "idle",
			"cam_pos": fence_focus,
			"cam_zoom": Vector2(1.24, 1.24),
			"cam_dur": 1.35,
			"hold_sec": 0.90,
			"sun_alpha": 0.14,
		},
		# 07-16s: Show aged promise letter insert & MC thoughtful portrait
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "sad",
			"npc_id": "",
			"text": "You never gave up on our promise, Kuya. Neither will I.",
			"mc_dir": "down",
			"mc_anim": "read_document",
			"cam_pos": _reflection_anchor + Vector2(0.0, -14.0),
			"cam_zoom": Vector2(1.30, 1.30),
			"cam_dur": 0.90,
			"show_letter": true,
			"slide_portraits": true,
			"sun_alpha": 0.22,
		},
		# 16-25s: Return camera to actual planted starter pechay & repaired farm; modest earned improvement
		{
			"kind": "dialogue",
			"speaker": mc_name,
			"speaker_side": "left",
			"mc_id": mc_id,
			"mc_emotion": "determined",
			"npc_id": "",
			"text": "I'll take care of this place. And I'll find you.",
			"mc_dir": "down",
			"mc_anim": "determined",
			"cam_pos": crops_focus + Vector2(36.0, 22.0),
			"cam_zoom": Vector2(1.16, 1.16),
			"cam_dur": 1.05,
			"show_letter": false,
			"sun_alpha": 0.18,
		},
		# 25-35s: Hold on modest improvement, settle camera back to player & display chapter complete card
		{
			"kind": "chapter_card",
			"mc_dir": "down",
			"mc_anim": "idle",
			"cam_pos": earned_overview.lerp(_reflection_anchor, 0.55),
			"cam_zoom": Vector2(1.15, 1.15),
			"cam_dur": 0.85,
			"card_title": "MAIN QUEST 1 COMPLETE",
			"card_sub": "The Silent Farm  •  Barangay Village Route Unlocked  •  MQ 2.1 Active",
			"hold_sec": 2.10,
		},
	]


func _compute_planted_pechay_center() -> Vector2:
	if _farm_grid and is_instance_valid(_farm_grid):
		var acc := Vector2.ZERO
		var cnt := 0
		for cell: Vector2i in QuestManager.MQ1_DESIGNATED_SOIL_CELLS:
			acc += _farm_grid.get_cell_center(cell)
			cnt += 1
		if cnt > 0:
			return acc / float(cnt)
	return Vector2(223.0, 576.0)


# ============================================================================
# BEAT EXECUTION ENGINE
# ============================================================================
func _next_beat() -> void:
	if not is_playing() or _finishing:
		return
	_beat_idx += 1
	if _beat_idx >= _beats.size():
		_finish_scene(false)
		return

	var b: Dictionary = _beats[_beat_idx]
	cutscene_beat_changed.emit(_active_scene_id, _beat_idx, _beats.size())

	# 1. Actor staging & canonical animations
	if b.has("mc_emote") and _player and is_instance_valid(_player) and _player.has_method("show_reaction_emote"):
		_player.show_reaction_emote(str(b["mc_emote"]), 0.90)
	if b.has("sfx"):
		PamanaUITheme.play_sfx(str(b["sfx"]))

	if b.has("stage_mc_pos") and _player and is_instance_valid(_player):
		var target_mc := b["stage_mc_pos"] as Vector2
		var move_delay := float(b.get("mc_move_delay", 0.0))
		var end_anim := str(b.get("mc_end_anim", b.get("mc_anim", "idle")))
		if _player.global_position.distance_to(target_mc) > 4.0:
			if move_delay > 0.01 and not PamanaUITheme._is_reduced_motion():
				_player.play_cutscene_anim(str(b.get("mc_anim", "idle")), str(b.get("mc_dir", _player.facing)), false)
				var move_dur := clampf(_player.global_position.distance_to(target_mc) / 76.0, 0.25, 0.75)
				var tw_p := _new_tween()
				tw_p.tween_interval(move_delay)
				tw_p.tween_callback(func():
					if _player and is_instance_valid(_player):
						_player.face_toward(target_mc)
						_player.play_cutscene_anim("walk", _player.facing, true)
				)
				tw_p.tween_property(_player, "global_position", target_mc, move_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tw_p.tween_callback(func():
					if _player and is_instance_valid(_player):
						_player.play_cutscene_anim(end_anim, str(b.get("mc_dir", _player.facing)), true)
				)
			else:
				_player.face_toward(target_mc)
				_player.play_cutscene_anim("walk", _player.facing, true)
				var move_dur := clampf(_player.global_position.distance_to(target_mc) / 92.0, 0.18, 0.70)
				var tw_p := _new_tween()
				tw_p.tween_property(_player, "global_position", target_mc, move_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tw_p.tween_callback(func():
					if _player and is_instance_valid(_player):
						_player.play_cutscene_anim(end_anim, str(b.get("mc_dir", _player.facing)), true)
				)
		else:
			_player.play_cutscene_anim(end_anim, str(b.get("mc_dir", _player.facing)), true)
	elif _player and is_instance_valid(_player) and b.has("mc_anim"):
		_player.play_cutscene_anim(str(b.get("mc_anim", "idle")), str(b.get("mc_dir", _player.facing)), true)

	if b.has("stage_rosa_pos") and _active_rosa and is_instance_valid(_active_rosa):
		var target_r := b["stage_rosa_pos"] as Vector2
		if _active_rosa.global_position.distance_to(target_r) > 4.0:
			_active_rosa.face_toward(target_r)
			_active_rosa.play_cutscene_pose("walk", _active_rosa.facing)
			var r_dur := float(b.get("rosa_move_dur", clampf(_active_rosa.global_position.distance_to(target_r) / 72.0, 0.25, 1.1)))
			if PamanaUITheme._is_reduced_motion():
				r_dur = 0.20
			var tw_r := _new_tween()
			tw_r.tween_property(_active_rosa, "global_position", target_r, r_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw_r.tween_callback(func():
				if _active_rosa and is_instance_valid(_active_rosa):
					_active_rosa.play_cutscene_pose(str(b.get("rosa_anim", "idle")), str(b.get("rosa_dir", _active_rosa.facing)))
			)
		else:
			_active_rosa.play_cutscene_pose(str(b.get("rosa_anim", "idle")), str(b.get("rosa_dir", _active_rosa.facing)))
	elif _active_rosa and is_instance_valid(_active_rosa) and b.has("rosa_anim"):
		_active_rosa.play_cutscene_pose(str(b.get("rosa_anim", "idle")), str(b.get("rosa_dir", _active_rosa.facing)))

	# 2. Smooth camera choreography (clamped strictly to Map 01A limits) + optional brief shake
	if b.has("cam_pos"):
		_glide_camera(
			b["cam_pos"] as Vector2,
			b.get("cam_zoom", Vector2(1.20, 1.20)) as Vector2,
			float(b.get("cam_dur", 0.70))
		)
	if b.has("camera_shake_amp"):
		_apply_subtle_camera_shake(float(b["camera_shake_amp"]), float(b.get("camera_shake_dur", 0.26)))

	# 3. Subtle warm sunlight veil
	if b.has("sun_alpha"):
		var tw_s := _new_tween()
		tw_s.tween_property(_sun_wash, "modulate:a", float(b["sun_alpha"]), 0.65)

	# 4. Aged Promise Letter Insert toggle (CS_MQ01_03)
	var want_letter := bool(b.get("show_letter", false))
	_set_letter_visible(want_letter)

	# 5. Dispatch beat type
	var kind := str(b.get("kind", "dialogue"))
	if kind == "camera_pan":
		_dlg_panel.visible = false
		_left_portrait_box.visible = false
		_right_portrait_box.visible = false
		_chapter_card.visible = false
		_waiting_for_advance = false
		var wait_dur := float(b.get("cam_dur", 1.0)) + float(b.get("hold_sec", 0.6))
		if PamanaUITheme._is_reduced_motion():
			wait_dur = 0.35
		_beat_hold_timer = wait_dur
		return

	if kind == "chapter_card":
		_dlg_panel.visible = false
		_left_portrait_box.visible = false
		_right_portrait_box.visible = false
		_show_chapter_card(str(b.get("card_title", "")), str(b.get("card_sub", "")), float(b.get("hold_sec", 2.0)))
		return

	# Dialogue beat
	_chapter_card.visible = false
	_present_dialogue_beat(b)


func _present_dialogue_beat(b: Dictionary) -> void:
	var mc_id := str(b.get("mc_id", GameStateManager.get_mc_char_id()))
	var mc_emo := str(b.get("mc_emotion", "neutral"))
	var npc_id := str(b.get("npc_id", ""))
	var npc_emo := str(b.get("npc_emotion", "neutral"))
	var side := str(b.get("speaker_side", "left"))
	var slide := bool(b.get("slide_portraits", false))

	var mc_tex := CharacterLibrary.get_portrait(mc_id, mc_emo)
	_left_portrait_tex.texture = mc_tex
	_left_portrait_box.visible = (mc_tex != null)

	var npc_tex: Texture2D = CharacterLibrary.get_portrait(npc_id, npc_emo) if not npc_id.is_empty() else null
	_right_portrait_tex.texture = npc_tex
	_right_portrait_box.visible = (npc_tex != null)

	if slide and not PamanaUITheme._is_reduced_motion():
		if _left_portrait_box.visible:
			_left_portrait_box.position = LEFT_PORTRAIT_HOME + Vector2(-46.0, 0.0)
			var tw_l := _new_tween()
			tw_l.tween_property(_left_portrait_box, "position", LEFT_PORTRAIT_HOME, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if _right_portrait_box.visible:
			_right_portrait_box.position = RIGHT_PORTRAIT_HOME + Vector2(46.0, 0.0)
			var tw_r := _new_tween()
			tw_r.tween_property(_right_portrait_box, "position", RIGHT_PORTRAIT_HOME, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_left_portrait_box.position = LEFT_PORTRAIT_HOME
		_right_portrait_box.position = RIGHT_PORTRAIT_HOME

	# Active speaker lit & subtly raised; listener dimmed cleanly (4.7_polished style)
	var left_lit := (side == "left") or not _right_portrait_box.visible
	var right_lit := (side == "right") and _right_portrait_box.visible
	var tw_f := _new_tween()
	tw_f.set_parallel(true)
	if _left_portrait_box.visible:
		tw_f.tween_property(_left_portrait_box, "modulate", PORTRAIT_LIT if left_lit else PORTRAIT_DIM, 0.18)
	if _right_portrait_box.visible:
		tw_f.tween_property(_right_portrait_box, "modulate", PORTRAIT_LIT if right_lit else PORTRAIT_DIM, 0.18)

	_dlg_panel.visible = true
	var sp := str(b.get("speaker", ""))
	_dlg_speaker_lbl.text = sp
	_dlg_speaker_tab.visible = not sp.is_empty()
	_dlg_speaker_tab.position = Vector2(376, 214) if side == "right" else Vector2(114, 214)

	_full_text = str(b.get("text", ""))
	_dlg_text_lbl.text = _full_text
	_shown_chars = 0.0
	var cps := _get_cps()
	if cps >= 1000.0 or PamanaUITheme._is_reduced_motion() or _full_text.is_empty():
		_is_typing = false
		_dlg_text_lbl.visible_characters = -1
		_dlg_cont_icon.visible = true
		_dlg_hint_lbl.text = "[E / Space / Click] Continue"
	else:
		_is_typing = true
		_dlg_text_lbl.visible_characters = 0
		_dlg_cont_icon.visible = false
		_dlg_hint_lbl.text = "[E / Space / Click] Complete"
	_waiting_for_advance = true


func _complete_typing() -> void:
	_is_typing = false
	_dlg_text_lbl.visible_characters = -1
	_dlg_cont_icon.visible = true
	_dlg_hint_lbl.text = "[E / Space / Click] Continue"


func _show_chapter_card(title_txt: String, sub_txt: String, hold_sec: float) -> void:
	_chapter_title_lbl.text = title_txt
	_chapter_sub_lbl.text = sub_txt
	_chapter_card.visible = true
	_chapter_card.modulate.a = 0.0
	_waiting_for_advance = true
	PamanaUITheme.play_sfx("success")
	var tw := _new_tween()
	tw.tween_property(_chapter_card, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	_beat_hold_timer = hold_sec + 0.55


func _set_letter_visible(show_letter: bool) -> void:
	if show_letter:
		_letter_body.text = (
			"To my younger sibling %s,\n\n"
			+ "The roof leaks when the rains come, and the north fence still leans after the storm—but this soil remembers every hand that cares for it.\n\n"
			+ "Come home whenever you're ready. Our promise still stands.\n"
			+ "— Kuya Elias"
		) % GameStateManager.mc_name
		_letter_panel.visible = true
		_letter_panel.modulate.a = 0.0
		PamanaUITheme.play_sfx("page")
		var tw := _new_tween()
		tw.tween_property(_letter_panel, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	elif _letter_panel.visible:
		var tw := _new_tween()
		tw.tween_property(_letter_panel, "modulate:a", 0.0, 0.30)
		tw.tween_callback(func(): _letter_panel.visible = false)


# ============================================================================
# SINGLE IDEMPOTENT FINISH / SKIP TRANSACTION (Appendix H)
# ============================================================================
func _finish_scene(skipped: bool) -> void:
	if _finishing or _active_scene_id.is_empty():
		return
	_finishing = true
	var sid := _active_scene_id
	_kill_active_tweens()
	_stop_cue_music(0.70 if not skipped else 0.20)

	# Apply authorized narrative state commit EXACTLY ONCE (normal & skip parity!)
	_commit_finish_transaction(sid)

	# Smoothly settle camera back to player & open letterbox
	_dlg_panel.visible = false
	_left_portrait_box.visible = false
	_right_portrait_box.visible = false
	_letter_panel.visible = false
	_chapter_card.visible = false
	_sun_wash.modulate.a = 0.0

	if not skipped and not PamanaUITheme._is_reduced_motion():
		_animate_letterbox(false)
		_settle_camera_back(0.45)
		await get_tree().create_timer(0.46).timeout

	var rosa_for_walkback := _active_rosa if sid == "CS_MQ01_ROSA_INTRO" else null
	if sid == "CS_MQ01_ROSA_INTRO":
		_active_rosa = null # Hand off to walk_cutscene_return_to after snapshot restore

	_restore_world_snapshot()

	if rosa_for_walkback and is_instance_valid(rosa_for_walkback):
		if skipped:
			rosa_for_walkback.global_position = Vector2(426.0, 368.0)
			rosa_for_walkback.restore_from_cutscene()
			rosa_for_walkback.facing = "right"
			rosa_for_walkback.default_facing = "right"
		else:
			rosa_for_walkback.walk_cutscene_return_to(
				[Vector2(540.0, 368.0), Vector2(426.0, 368.0)],
				"right",
				"reading_records"
			)

	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("pop_cinematic_snapshot"):
		am.call("pop_cinematic_snapshot")

	visible = false
	_active_scene_id = ""
	_finishing = false
	TimeManager.remove_pause_reason("cutscene_" + sid)

	if _on_state_refresh.is_valid():
		_on_state_refresh.call()
	if _hud and is_instance_valid(_hud):
		_hud.refresh()
		if sid == "CS_INTRO_02":
			_hud.show_toast("Subquest 1.1 Active: Enter Elias's farmhouse [E] to search for clues.")
		elif sid == "CS_MQ01_ROSA_INTRO":
			if QuestManager.is_subquest_completed("1.1"):
				_hud.show_toast("Aling Rosa is nearby! Next: Clear yard debris, gather wood & repair the north fence (1.2).")
			else:
				_hud.show_toast("You met Aling Rosa! Finish inspecting the farmhouse or tend the yard.")
		elif sid == "CS_MQ01_02":
			_hud.show_toast("Aling Rosa's testimony logged! Return to the farmhouse reflection marker.")
		elif sid == "CS_MQ01_03":
			_hud.show_toast("Main Quest 1 — The Silent Farm Completed! Barangay Village unlocked & MQ 2.1 active.")

	# Persist durable flags cleanly (never alters crop growth or day/time)
	if _world and _world.has_method("sync_farm_plots_to_router"):
		_world.call("sync_farm_plots_to_router")
	GameStateManager.save_game(false, _player)

	cutscene_finished.emit(sid, skipped)


func _commit_finish_transaction(scene_id: String) -> void:
	var idemp_key := "%s#%d" % [scene_id, _attempt_id]
	if _committed_keys.has(idemp_key):
		return
	_committed_keys[idemp_key] = true
	GameStateManager.clear_pending_cutscene()

	if scene_id == "CS_INTRO_02":
		if not GameStateManager.has_played_cutscene("CS_INTRO_02"):
			GameStateManager.mark_cutscene_played("CS_INTRO_02")
		var cc := get_node_or_null("/root/CinematicCoordinator")
		if cc:
			cc.completed_scenes["CS_INTRO_02"] = true
			if cc.has_method("clear_pending_scene"):
				cc.call("clear_pending_scene", "CS_INTRO_02")
		if QuestManager.current_subquest_id.is_empty() and not QuestManager.is_subquest_completed("1.1"):
			QuestManager.activate_subquest("1.1")
	elif scene_id == "CS_MQ01_ROSA_INTRO":
		if not GameStateManager.has_played_cutscene("CS_MQ01_ROSA_INTRO"):
			GameStateManager.mark_cutscene_played("CS_MQ01_ROSA_INTRO")
		GameStateManager.mq1_state["rosa_intro_done"] = true
		GameStateManager.mark_npc_first_meeting("aling_rosa")
		QuestManager.set_objective_flag("mq1_rosa_intro_done", true)
	elif scene_id == "CS_MQ01_02":
		if not GameStateManager.has_played_cutscene("CS_MQ01_02"):
			GameStateManager.mark_cutscene_played("CS_MQ01_02")
		var cc := get_node_or_null("/root/CinematicCoordinator")
		if cc:
			cc.completed_scenes["CS_MQ01_02"] = true
		GameStateManager.mq1_state["cs_mq01_02_done"] = true
		GameStateManager.mq1_state["rosa_met"] = true
		GameStateManager.quest_overrides["mq1_rosa_visit_done"] = true
		InventoryManager.log_evidence(
			"ev_rosa_warning",
			"Aling Rosa's Testimony",
			"Aling Rosa remembers Elias helping his neighbors, says something troubled him lately, and notes people in the barangay have differing accounts."
		)
		QuestManager.complete_subquest("1.4")
		# Village gate intentionally remains LOCKED until CS_MQ01_03 commits!
	elif scene_id == "CS_MQ01_03":
		# Preserves exact starter crop state & repaired fence; unlocks village & activates SQ 2.1 once.
		QuestManager.commit_mq1_finale()
		var cc := get_node_or_null("/root/CinematicCoordinator")
		if cc:
			cc.completed_scenes["CS_MQ01_03"] = true


# ============================================================================
# CAMERA & WORLD SNAPSHOT / RESTORE
# ============================================================================
func _snapshot_camera() -> void:
	_cam_snapshot.clear()
	if not _player or not _player.cam:
		return
	var cam := _player.cam
	_cam_snapshot = {
		"top_level": cam.top_level,
		"pos": cam.position,
		"global_pos": cam.get_screen_center_position(),
		"zoom": cam.zoom,
		"smoothing": cam.position_smoothing_enabled,
		"ll": cam.limit_left,
		"lt": cam.limit_top,
		"lr": cam.limit_right,
		"lb": cam.limit_bottom,
	}
	cam.top_level = true
	cam.position_smoothing_enabled = false
	cam.global_position = _cam_snapshot["global_pos"] as Vector2


func _glide_camera(target_pos: Vector2, target_zoom: Vector2, dur: float) -> void:
	if not _player or not _player.cam:
		return
	var cam := _player.cam
	var clamped := _clamp_camera_target(target_pos, target_zoom)
	if dur <= 0.02 or PamanaUITheme._is_reduced_motion():
		cam.global_position = clamped
		cam.zoom = target_zoom
		return
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(cam, "global_position", clamped, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "zoom", target_zoom, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _apply_subtle_camera_shake(amplitude: float = 3.0, duration: float = 0.26) -> void:
	## Brief subtle camera shake respecting SettingsManager.reduced_motion.
	if PamanaUITheme._is_reduced_motion() or not _player or not _player.cam:
		return
	var cam := _player.cam
	var tw := _new_tween()
	var steps := 6
	var step_t := maxf(0.02, duration / float(steps))
	for i in range(steps):
		var decay := 1.0 - (float(i) / float(steps))
		var sign_x := 1.0 if (i % 2 == 0) else -1.0
		var sign_y := -0.6 if (i % 3 == 0) else 0.5
		tw.tween_property(cam, "offset", Vector2(sign_x * amplitude * decay, sign_y * amplitude * 0.65 * decay), step_t)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _settle_camera_back(dur: float) -> void:
	if not _player or not _player.cam or _cam_snapshot.is_empty():
		return
	var cam := _player.cam
	var home_zoom := _cam_snapshot.get("zoom", Vector2(1.15, 1.15)) as Vector2
	var home_pos := _clamp_camera_target(_player.global_position, home_zoom)
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(cam, "global_position", home_pos, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "zoom", home_zoom, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _clamp_camera_target(pos: Vector2, zoom_val: Vector2) -> Vector2:
	var half_w := (VIEW_W * 0.5) / maxf(zoom_val.x, 0.25)
	var half_h := (VIEW_H * 0.5) / maxf(zoom_val.y, 0.25)
	var ll := float(_cam_snapshot.get("ll", -16))
	var lt := float(_cam_snapshot.get("lt", -16))
	var lr := float(_cam_snapshot.get("lr", 1028))
	var lb := float(_cam_snapshot.get("lb", 910))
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
			cam.offset = Vector2.ZERO
			cam.position = _cam_snapshot.get("pos", Vector2.ZERO) as Vector2
			cam.zoom = _cam_snapshot.get("zoom", Vector2(1.15, 1.15)) as Vector2
			cam.limit_left = int(_cam_snapshot.get("ll", -16))
			cam.limit_top = int(_cam_snapshot.get("lt", -16))
			cam.limit_right = int(_cam_snapshot.get("lr", 1028))
			cam.limit_bottom = int(_cam_snapshot.get("lb", 910))
			cam.position_smoothing_enabled = bool(_cam_snapshot.get("smoothing", true))
			cam.reset_smoothing()
	_cam_snapshot.clear()

	if _active_rosa and is_instance_valid(_active_rosa):
		_active_rosa.restore_from_cutscene()
	_active_rosa = null

	if _hud and is_instance_valid(_hud):
		_hud.visible = _hud_was_visible


# ============================================================================
# PROCESS & INPUT ROUTING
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
		# Block gameplay movement/hotkeys during active cutscene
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
# UI CONSTRUCTION (PAMANA v2 Heritage C11/C12 + 4.7_polished Cinema Layout)
# ============================================================================
func _build_ui() -> void:
	_root = Control.new()
	_root.name = "MQ1CutsceneRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Warm golden atmospheric wash (subtle, only during reflection beats)
	_sun_wash = ColorRect.new()
	_sun_wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sun_wash.color = Color(1.0, 0.90, 0.62, 1.0)
	_sun_wash.modulate.a = 0.0
	_sun_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_sun_wash)

	# Top & bottom cinema letterbox bars with rice-gold accent hairline
	_top_bar = ColorRect.new()
	_top_bar.position = Vector2(0, -TOP_BAR_H)
	_top_bar.size = Vector2(VIEW_W, TOP_BAR_H)
	_top_bar.color = Color("#0c1712", 0.96)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_bar)

	_top_accent = ColorRect.new()
	_top_accent.position = Vector2(0, TOP_BAR_H - 1)
	_top_accent.size = Vector2(VIEW_W, 1)
	_top_accent.color = Color("#d89a3c", 0.85)
	_top_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_bar.add_child(_top_accent)

	_scene_tag_lbl = Label.new()
	_scene_tag_lbl.position = Vector2(12, 6)
	_scene_tag_lbl.size = Vector2(276, 14)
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

	# Dual Expressive Portraits (Left = MC, Right = Aling Rosa)
	_left_portrait_box = _make_portrait_box("LeftPortraitBox", LEFT_PORTRAIT_HOME)
	_left_portrait_tex = _left_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_left_portrait_box)

	_right_portrait_box = _make_portrait_box("RightPortraitBox", RIGHT_PORTRAIT_HOME)
	_right_portrait_tex = _right_portrait_box.get_node("InnerHost/PortraitTex") as TextureRect
	_root.add_child(_right_portrait_box)

	# Aged Promise Letter Insert (CS_MQ01_03, C12 parchment)
	_letter_panel = Control.new()
	_letter_panel.name = "PromiseLetterInsert"
	_letter_panel.position = Vector2(168, 38)
	_letter_panel.size = Vector2(304, 174)
	_letter_panel.visible = false
	_letter_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_letter_panel)

	var l_shadow := ColorRect.new()
	l_shadow.position = Vector2(4, 4)
	l_shadow.size = Vector2(304, 174)
	l_shadow.color = Color(0.03, 0.04, 0.03, 0.56)
	l_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter_panel.add_child(l_shadow)

	var l_backing := ColorRect.new()
	l_backing.position = Vector2(10, 8)
	l_backing.size = Vector2(284, 158)
	l_backing.color = Color("#f3e3be", 0.96)
	l_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter_panel.add_child(l_backing)

	var l_bg := TextureRect.new()
	l_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	l_bg.texture = PamanaUITheme.load_tex(C12_PARCHMENT)
	l_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l_bg.stretch_mode = TextureRect.STRETCH_SCALE
	l_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter_panel.add_child(l_bg)

	var l_hdr := Label.new()
	l_hdr.position = Vector2(24, 14)
	l_hdr.size = Vector2(256, 16)
	l_hdr.text = "ELIAS'S PROMISE LETTER"
	l_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_hdr.add_theme_font_size_override("font_size", 8)
	l_hdr.add_theme_color_override("font_color", Color("#5a371c"))
	_letter_panel.add_child(l_hdr)

	var l_flourish := TextureRect.new()
	l_flourish.position = Vector2(88, 28)
	l_flourish.size = Vector2(128, 12)
	l_flourish.texture = PamanaUITheme.load_tex(C01_FLOURISH)
	l_flourish.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l_flourish.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	l_flourish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter_panel.add_child(l_flourish)

	_letter_body = Label.new()
	_letter_body.position = Vector2(28, 44)
	_letter_body.size = Vector2(248, 114)
	_letter_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_letter_body.add_theme_font_size_override("font_size", 8)
	_letter_body.add_theme_color_override("font_color", Color("#2a1a10"))
	_letter_panel.add_child(_letter_body)

	# Heritage C11 Dialogue Dock
	_dlg_panel = Control.new()
	_dlg_panel.name = "CinematicDialogueDock"
	_dlg_panel.position = Vector2(0, 0)
	_dlg_panel.size = Vector2(VIEW_W, VIEW_H)
	_dlg_panel.visible = false
	_dlg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dlg_panel)

	var box_host := Control.new()
	box_host.position = Vector2(96, 230)
	box_host.size = Vector2(448, 100)
	box_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_panel.add_child(box_host)

	var bg_tex := TextureRect.new()
	bg_tex.position = Vector2(12, 10)
	bg_tex.size = Vector2(424, 80)
	bg_tex.texture = PamanaUITheme.load_tex(C11_BACKING)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_host.add_child(bg_tex)

	var vb := VBoxContainer.new()
	vb.position = Vector2(38, 28)
	vb.size = Vector2(372, 48)
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_host.add_child(vb)

	_dlg_text_lbl = Label.new()
	_dlg_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_text_lbl.add_theme_font_size_override("font_size", 9)
	_dlg_text_lbl.add_theme_color_override("font_color", Color("#2a1a10"))
	vb.add_child(_dlg_text_lbl)

	var bot_row := HBoxContainer.new()
	bot_row.alignment = BoxContainer.ALIGNMENT_END
	bot_row.add_theme_constant_override("separation", 4)
	bot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(bot_row)

	_dlg_hint_lbl = Label.new()
	_dlg_hint_lbl.text = "[E / Space / Click] Continue"
	_dlg_hint_lbl.add_theme_font_size_override("font_size", 7)
	_dlg_hint_lbl.add_theme_color_override("font_color", Color("#6a4222"))
	bot_row.add_child(_dlg_hint_lbl)

	_dlg_cont_icon = TextureRect.new()
	_dlg_cont_icon.custom_minimum_size = Vector2(11, 11)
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
	box_host.add_child(frame_tex)

	_dlg_speaker_tab = PanelContainer.new()
	_dlg_speaker_tab.position = Vector2(114, 214)
	_dlg_speaker_tab.custom_minimum_size = Vector2(150, 22)
	var np_tex := PamanaUITheme.load_scaled_tex(C11_NAMEPLATE, 0.25)
	if np_tex:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_9slice(np_tex, 18, 18, 6, 6, 12, 12, 2, 2))
	else:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("tooltip"))
	_dlg_panel.add_child(_dlg_speaker_tab)

	_dlg_speaker_lbl = Label.new()
	_dlg_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dlg_speaker_lbl.add_theme_font_size_override("font_size", 9)
	_dlg_speaker_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_dlg_speaker_lbl.add_theme_color_override("font_outline_color", PamanaUITheme.COLOR_INK)
	_dlg_speaker_lbl.add_theme_constant_override("outline_size", 2)
	_dlg_speaker_tab.add_child(_dlg_speaker_lbl)

	# Stylized Chapter Complete Card (CS_MQ01_03 ending beat)
	_chapter_card = Control.new()
	_chapter_card.name = "ChapterCompleteCard"
	_chapter_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_card.visible = false
	_chapter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chapter_card)

	var card_veil := ColorRect.new()
	card_veil.position = Vector2(0, 108)
	card_veil.size = Vector2(VIEW_W, 144)
	card_veil.color = Color("#0b1611", 0.80)
	card_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_card.add_child(card_veil)

	var card_top_line := ColorRect.new()
	card_top_line.position = Vector2(96, 108)
	card_top_line.size = Vector2(448, 2)
	card_top_line.color = PamanaUITheme.COLOR_GOLD
	_chapter_card.add_child(card_top_line)

	var card_bot_line := ColorRect.new()
	card_bot_line.position = Vector2(96, 250)
	card_bot_line.size = Vector2(448, 2)
	card_bot_line.color = PamanaUITheme.COLOR_GOLD
	_chapter_card.add_child(card_bot_line)

	var crest := TextureRect.new()
	crest.position = Vector2(268, 114)
	crest.size = Vector2(104, 34)
	crest.texture = PamanaUITheme.load_tex(C01_PALAY_CREST)
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chapter_card.add_child(crest)

	_chapter_title_lbl = Label.new()
	_chapter_title_lbl.position = Vector2(40, 152)
	_chapter_title_lbl.size = Vector2(560, 28)
	_chapter_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_title_lbl.add_theme_font_size_override("font_size", 16)
	_chapter_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_chapter_title_lbl.add_theme_color_override("font_outline_color", Color("#0b1410"))
	_chapter_title_lbl.add_theme_constant_override("outline_size", 3)
	_chapter_card.add_child(_chapter_title_lbl)

	var div := TextureRect.new()
	div.position = Vector2(204, 182)
	div.size = Vector2(232, 18)
	div.texture = PamanaUITheme.load_tex(C01_HEADER_DIV)
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chapter_card.add_child(div)

	_chapter_sub_lbl = Label.new()
	_chapter_sub_lbl.position = Vector2(40, 206)
	_chapter_sub_lbl.size = Vector2(560, 24)
	_chapter_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_sub_lbl.add_theme_font_size_override("font_size", 9)
	_chapter_sub_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_CREAM)
	_chapter_sub_lbl.add_theme_color_override("font_outline_color", Color("#0b1410"))
	_chapter_sub_lbl.add_theme_constant_override("outline_size", 2)
	_chapter_card.add_child(_chapter_sub_lbl)


func _make_portrait_box(box_name: String, pos: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = box_name
	pc.position = pos
	pc.size = Vector2(92, 96)
	pc.custom_minimum_size = Vector2(92, 96)
	pc.visible = false
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxEmpty.new()
	pc.add_theme_stylebox_override("panel", sb)

	var inner_host := Control.new()
	inner_host.name = "InnerHost"
	inner_host.custom_minimum_size = Vector2(92, 96)
	inner_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(inner_host)

	var inner_bg := ColorRect.new()
	inner_bg.position = Vector2(12, 15)
	inner_bg.size = Vector2(68, 68)
	inner_bg.color = Color("#EAD7B0", 0.98)
	inner_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_host.add_child(inner_bg)

	var tex := TextureRect.new()
	tex.name = "PortraitTex"
	tex.position = Vector2(13, 16)
	tex.size = Vector2(66, 66)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_host.add_child(tex)

	var border := TextureRect.new()
	border.position = Vector2(0, 0)
	border.size = Vector2(92, 96)
	border.texture = PamanaUITheme.load_tex(C11_PORTRAIT_FRAME)
	border.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	border.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	border.stretch_mode = TextureRect.STRETCH_SCALE
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_host.add_child(border)
	return pc


func _animate_letterbox(enter: bool) -> void:
	var top_target := 0.0 if enter else -TOP_BAR_H
	var bot_target := (VIEW_H - BOT_BAR_H) if enter else VIEW_H
	if PamanaUITheme._is_reduced_motion():
		_top_bar.position.y = top_target
		_bot_bar.position.y = bot_target
		return
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(_top_bar, "position:y", top_target, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_bot_bar, "position:y", bot_target, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


# ============================================================================
# PROCEDURAL GENTLE CUTSCENE CUES (Zero external dependency fallback)
# ============================================================================
func _build_audio() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MQ1CueMusicPlayer"
	if AudioServer.get_bus_index("Music") >= 0:
		_music_player.bus = &"Music"
	_music_player.volume_db = -80.0
	add_child(_music_player)


func _start_cue_music(cue_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not _music_streams.has(cue_name):
		_music_streams[cue_name] = _synth_gentle_cue(cue_name)
	var st := _music_streams[cue_name] as AudioStreamWAV
	if not st:
		return
	_music_player.stream = st
	_music_gain = 0.0
	_apply_music_gain(0.0)
	_music_player.play()
	var tw := _new_tween()
	tw.tween_method(_apply_music_gain, 0.0, 1.0, 1.1)


func _stop_cue_music(fade_sec: float = 0.5) -> void:
	if not _music_player or not _music_player.playing:
		return
	if DisplayServer.get_name() == "headless" or fade_sec <= 0.05:
		_music_player.stop()
		return
	var tw := create_tween()
	tw.tween_method(_apply_music_gain, _music_gain, 0.0, fade_sec)
	tw.tween_callback(_music_player.stop)


func _apply_music_gain(g: float) -> void:
	_music_gain = clampf(g, 0.0, 1.0)
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	var vol := 0.55
	if sm:
		var mv: Variant = sm.get("master_volume")
		var bv: Variant = sm.get("bgm_volume")
		var mf := float(mv) if (mv is float or mv is int) else 0.85
		var bf := float(bv) if (bv is float or bv is int) else 0.75
		vol = clampf(mf * bf, 0.0, 1.0)
	var effective := vol * _music_gain * 0.42
	_music_player.volume_db = -80.0 if effective <= 0.0008 else linear_to_db(effective)


func _synth_gentle_cue(cue_name: String) -> AudioStreamWAV:
	# Gentle warm acoustic/piano + soft bamboo-flute motif (4.8s seamless loop)
	var dur := 4.8
	var n := int(MUSIC_SAMPLE_RATE * dur)
	var pcm := PackedByteArray()
	pcm.resize(n * 2)
	var notes: PackedFloat32Array = PackedFloat32Array([293.66, 349.23, 440.00, 392.00, 329.63, 392.00, 349.23, 293.66])
	if cue_name != "unspoken_concerns":
		notes = PackedFloat32Array([261.63, 329.63, 392.00, 523.25, 440.00, 392.00, 329.63, 293.66])
	var step := dur / float(notes.size())
	var pad_base := 146.83 if cue_name == "unspoken_concerns" else 130.81
	for i in range(n):
		var t := float(i) / float(MUSIC_SAMPLE_RATE)
		var idx := mini(notes.size() - 1, int(t / step))
		var lt := fmod(t, step) / step
		var env := sin(minf(lt * 8.0, 1.0) * PI * 0.5) * pow(maxf(0.0, 1.0 - lt), 1.45)
		var f := notes[idx]
		var piano := (sin(TAU * f * t) * 0.72 + sin(TAU * f * 2.0 * t) * 0.20) * env * 0.34
		var pad := (sin(TAU * pad_base * t) * 0.55 + sin(TAU * pad_base * 1.5 * t) * 0.30) * 0.14
		var loop_env := 1.0
		if t < 0.12:
			loop_env = t / 0.12
		elif t > dur - 0.12:
			loop_env = (dur - t) / 0.12
		var sample := clampi(int(round((piano + pad) * loop_env * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MUSIC_SAMPLE_RATE
	w.stereo = false
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	w.data = pcm
	return w
