extends CanvasLayer
class_name IntroPart2CutsceneDirector
## PAMANA: Fields of Promise — Intro Part 2 ("Arrival at Elias's Farm" / CS_INTRO_02)
## Real-time in-engine Godot narrative & voiced cinematic on MAP 01A (Family Farm).
##
## Entry contract:
##   - Part 1 completed or skipped; selected MC retained; Map 01A loaded; CS_INTRO_02 not completed.
##   - Stages ONLY the selected MC (PAM-MC-MALE or PAM-MC-FEMALE with backpack); NO Elias NPC.
##   - Hides HUD & world beacons during playback; suspends player input & ordinary world clock.
## Exit contract (identical for normal completion and skip):
##   - MC settled at safe exterior porch anchor Vector2(598, 346) facing "up" (never opens door).
##   - Camera, HUD, input, and exact world clock restored; zero clue flags credited.
##   - Marks CS_INTRO_02 played idempotently and activates SQ 1.1 ("A Home Left Behind").

signal cutscene_started(scene_id: String)
signal cutscene_beat_changed(scene_id: String, beat_index: int, total_beats: int)
signal cutscene_finished(scene_id: String, skipped: bool)

const SCENE_ID := "CS_INTRO_02"
const VIEW_W := 640.0
const VIEW_H := 360.0
const TOP_BAR_H := 24.0

# Verified collision-free Map 01A coordinates (audited directly against map01a_family_farm.tscn)
const NORTH_ENTRY_POS := Vector2(368.0, 44.0)
const WAYPOINT_ARCH_SOUTH := Vector2(362.0, 152.0)
const WAYPOINT_OVERLOOK := Vector2(362.0, 232.0)
const WAYPOINT_COURTYARD := Vector2(382.0, 344.0)
const SAFE_EXTERIOR_ANCHOR := Vector2(598.0, 346.0)

# Real live Map 01A neglected landmark camera reveal anchors
const CAM_FENCE_FOCUS := Vector2(452.0, 134.0)
const CAM_PORCH_WATERING_CAN := Vector2(676.0, 298.0)
const CAM_OVERGROWN_PLOTS := Vector2(468.0, 424.0)
const CAM_EMPTY_ENTRANCE := Vector2(598.0, 294.0)

const TEX_C11_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_dialogue_frame.png"
const TEX_C11_BACKING := "res://art/ui/c11_dialogue/PAMANA_C11_reading_backing.png"
const TEX_C11_NAMEPLATE := "res://art/ui/c11_dialogue/PAMANA_C11_nameplate.png"
const TEX_C11_PORTRAIT_FRAME := "res://art/ui/c11_dialogue/PAMANA_C11_portrait_frame.png"
const TEX_CONTINUE_ICON := "res://art/ui/c01_core/PAMANA_C01_icon_continue.png"

var _world: Node2D = null
var _player: MapExplorerPlayer = null
var _hud: Map01AHud = null
var _on_state_refresh: Callable = Callable()

var _voice_audio: IntroVoiceAudio
var _active: bool = false
var _finishing: bool = false
var _committed: bool = false
var _hud_was_visible: bool = true
var _cam_snapshot: Dictionary = {}
var _active_tweens: Array[Tween] = []
var _fade_tween: Tween = null
var _hidden_npcs: Array[Dictionary] = []

var _beats: Array[Dictionary] = []
var _beat_idx: int = -1
var _full_text: String = ""
var _shown_chars: float = 0.0
var _is_typing: bool = false
var _auto_advance: bool = true
var _auto_wait: float = 0.0
var _bob_t: float = 0.0
var _footstep_timer: float = 0.0
var _player_walking: bool = false

# UI nodes
var _root: Control
var _fade_rect: ColorRect
var _top_bar: ColorRect
var _era_lbl: Label
var _step_lbl: Label
var _auto_btn: Button
var _skip_btn: Button

var _narrator_dock: Control
var _narrator_text_lbl: Label
var _narrator_hint_lbl: Label
var _narrator_cont_icon: TextureRect

var _dlg_dock: Control
var _dlg_speaker_tab: PanelContainer
var _dlg_speaker_lbl: Label
var _dlg_portrait_frame: PanelContainer
var _dlg_portrait_rect: TextureRect
var _dlg_text_lbl: Label
var _dlg_hint_lbl: Label
var _dlg_cont_icon: TextureRect


func _ready() -> void:
	layer = 44
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_voice_audio = IntroVoiceAudio.new()
	_voice_audio.name = "IntroPart2VoiceAudio"
	add_child(_voice_audio)
	_build_ui()


func _exit_tree() -> void:
	_kill_active_tweens()
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_restore_hidden_npcs()
	if _voice_audio and is_instance_valid(_voice_audio):
		_voice_audio.stop_all()
	if _active and TimeManager:
		TimeManager.remove_pause_reason("cutscene_" + SCENE_ID)
	_active = false


func bind_world(world: Node2D, player: MapExplorerPlayer, hud: Map01AHud, refresh_cb: Callable = Callable()) -> void:
	_world = world
	_player = player
	_hud = hud
	_on_state_refresh = refresh_cb


func is_playing() -> bool:
	return _active


func get_beat_count() -> int:
	return _beats.size()


func get_current_beat_index() -> int:
	return _beat_idx


func get_all_voice_paths() -> Array[String]:
	var out: Array[String] = []
	for b: Dictionary in _beats:
		var vp := str(b.get("voice", ""))
		if not vp.is_empty():
			out.append(vp)
	return out


func can_play() -> bool:
	if _active or _committed:
		return false
	if not _player or not is_instance_valid(_player):
		return false
	if GameStateManager.has_played_cutscene(SCENE_ID):
		return false
	if not GameStateManager.is_intro_part2_pending():
		return false
	return true


func request_play(force: bool = false) -> bool:
	if _active:
		return false
	if not force and not can_play():
		return false
	if not _player or not is_instance_valid(_player):
		return false

	_active = true
	_finishing = false
	_committed = false
	_beat_idx = -1
	_auto_advance = false
	_auto_wait = 0.0
	_player_walking = false

	# Claim exclusive cinematic pause token & snapshot live gameplay state
	if TimeManager:
		TimeManager.add_pause_reason("cutscene_" + SCENE_ID)
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	_snapshot_camera()

	if _hud and is_instance_valid(_hud):
		_hud_was_visible = _hud.visible
		_hud.visible = false

	# Stage ONLY the selected MC at verified northern approach (hide all other NPCs during quiet arrival!)
	_hide_world_npcs()
	_player.global_position = NORTH_ENTRY_POS
	_set_player_anim("idle", "down")

	if _on_state_refresh.is_valid():
		_on_state_refresh.call()

	var mc_id := GameStateManager.get_mc_char_id()
	var mc_name := GameStateManager.mc_name.strip_edges()
	if mc_name.is_empty():
		mc_name = "Lia" if GameStateManager.mc_gender == "female" else "Marco"
	CharacterLibrary.preload_characters([mc_id])

	_beats = [
		{
			"era": "NORTHERN APPROACH",
			"mode": "narrator",
			"speaker": "Narrator",
			"music": "road_back",
			"action": "walk_north_approach",
			"text": "The northern trail opened beneath the shade of old trees, leading onto the land Elias had written about for years. Yet the farm waiting ahead was strangely still.",
		},
		{
			"era": "A FORGOTTEN HOME",
			"mode": "narrator",
			"speaker": "Narrator",
			"music": "forgotten_home",
			"action": "pan_neglected_farm",
			"text": "Broken fence rails leaned into tall weeds, untended plots lay quiet, and an idle watering can rested dry beside the porch.",
		},
		{
			"era": "A FORGOTTEN HOME",
			"mode": "dialogue",
			"speaker": mc_name,
			"char_id": mc_id,
			"emotion": "worried",
			"action": "focus_mc_overlook",
			"text": "\"Is this really Kuya's farm?\"",
		},
		{
			"era": "THE EMPTY PORCH",
			"mode": "dialogue",
			"speaker": mc_name,
			"char_id": mc_id,
			"emotion": "concerned",
			"music": "silence_breeze",
			"action": "walk_to_porch_and_call",
			"text": "\"Kuya Elias? I'm here!\"",
		},
		{
			"era": "THE EMPTY PORCH",
			"mode": "narrator",
			"speaker": "Narrator",
			"music": "silence_breeze",
			"action": "look_around_yard",
			"text": "Only the breeze moving through the leaves answered across the yard.",
		},
		{
			"era": "THE EMPTY PORCH",
			"mode": "dialogue",
			"speaker": mc_name,
			"char_id": mc_id,
			"emotion": "worried",
			"music": "silence_breeze",
			"action": "call_again_porch",
			"text": "\"Kuya? Are you home?\"",
		},
		{
			"era": "WHERE ARE YOU, KUYA?",
			"mode": "narrator",
			"speaker": "Narrator",
			"music": "forgotten_home",
			"action": "hold_empty_entrance",
			"text": "The porch stood empty, the farmhouse door closed against the afternoon light. Whatever had pulled Elias away left no note waiting outside.",
		},
		{
			"era": "WHERE ARE YOU, KUYA?",
			"mode": "dialogue",
			"speaker": mc_name,
			"char_id": mc_id,
			"emotion": "concerned",
			"action": "focus_mc_porch",
			"text": "\"What happened here? This isn't how you described the farm, Kuya.\"",
		},
		{
			"era": "A HOME LEFT BEHIND",
			"mode": "dialogue",
			"speaker": mc_name,
			"char_id": mc_id,
			"emotion": "determined",
			"action": "blend_camera_home",
			"text": "\"Maybe there's something inside that can tell me where you are.\"",
		},
	]

	_update_auto_button()
	visible = true

	cutscene_started.emit(SCENE_ID)
	_step_to(0)

	# Start opening fade AFTER _step_to(0) using a dedicated tween so beat choreography
	# (_kill_active_tweens) can NEVER cancel the fade-in and trap the screen in black!
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	if not PamanaUITheme._is_reduced_motion():
		_fade_rect.visible = true
		_fade_rect.modulate.a = 1.0
		_fade_tween = create_tween()
		_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_fade_tween.tween_property(_fade_rect, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_fade_tween.tween_callback(func():
			if _fade_rect and is_instance_valid(_fade_rect):
				_fade_rect.visible = false
		)
	else:
		_fade_rect.modulate.a = 0.0
		_fade_rect.visible = false
	return true


func set_beat_for_preview(idx: int) -> void:
	if not _active:
		request_play(true)
	_kill_active_tweens()
	_fade_rect.visible = false
	_fade_rect.modulate.a = 0.0
	var clamped := clampi(idx, 0, maxi(0, _beats.size() - 1))
	if clamped >= 3 and _player:
		_player.global_position = SAFE_EXTERIOR_ANCHOR
		_set_player_anim("idle", "up")
	elif _player:
		_player.global_position = WAYPOINT_OVERLOOK
		_set_player_anim("idle", "right")
	_step_to(clamped, true)
	_complete_typing_immediately()


func advance_step() -> void:
	if not _active or _finishing:
		return
	if _is_typing:
		_complete_typing_immediately()
		return
	PamanaUITheme.play_sfx("click")
	if _beat_idx + 1 >= _beats.size():
		finish(false)
	else:
		_step_to(_beat_idx + 1)


func trigger_skip() -> void:
	if not _active or _finishing:
		return
	PamanaUITheme.play_sfx("click")
	finish(true)


func finish(skipped: bool) -> void:
	if not _active or _finishing:
		return
	_finishing = true
	_active = false
	_is_typing = false
	_player_walking = false
	_kill_active_tweens()
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	if _voice_audio:
		_voice_audio.stop_all()

	# Converge normal end and skip onto the EXACT same safe exterior porch anchor
	_restore_hidden_npcs()
	if _player and is_instance_valid(_player):
		_player.global_position = SAFE_EXTERIOR_ANCHOR
		_player.velocity = Vector2.ZERO
		_set_player_anim("idle", "up")
		_restore_camera()
		_player.set_physics_process(true)

	visible = false
	_fade_rect.visible = false

	# Idempotent persistence & SQ 1.1 activation (zero clue flags credited!)
	if not _committed:
		_committed = true
		GameStateManager.mark_cutscene_played(SCENE_ID)
		GameStateManager.set_intro_part2_pending(false)
		var cc := get_node_or_null("/root/CinematicCoordinator")
		if cc != null:
			if "completed_scenes" in cc:
				cc.completed_scenes[SCENE_ID] = true
			if cc.has_method("clear_pending_scene"):
				cc.call("clear_pending_scene", SCENE_ID)
		if GameStateManager.has_method("set_last_exterior_return"):
			GameStateManager.call("set_last_exterior_return", SAFE_EXTERIOR_ANCHOR, "up")
		if not QuestManager.completed_subquests.has("1.1"):
			QuestManager.activate_subquest("1.1")
		GameStateManager.save_game(false, _player)

	if TimeManager:
		TimeManager.remove_pause_reason("cutscene_" + SCENE_ID)

	if _hud and is_instance_valid(_hud):
		_hud.visible = _hud_was_visible
		_hud.refresh()
		_hud.show_toast("Subquest 1.1 Active: Enter Elias's farmhouse [E] to search for clues.")

	if _on_state_refresh.is_valid():
		_on_state_refresh.call()

	_finishing = false
	cutscene_finished.emit(SCENE_ID, skipped)


func _step_to(idx: int, instant_camera: bool = false) -> void:
	_beat_idx = idx
	if _beat_idx < 0 or _beat_idx >= _beats.size():
		finish(false)
		return

	var b: Dictionary = _beats[_beat_idx]
	_era_lbl.text = str(b.get("era", ""))
	_step_lbl.text = "%d / %d" % [_beat_idx + 1, _beats.size()]

	if b.has("music") and _voice_audio:
		var cue := str(b["music"])
		var gain := 0.14 if cue == "silence_breeze" else 0.20
		_voice_audio.play_cue_music(cue, gain)

	_run_beat_choreography(str(b.get("action", "")), instant_camera)

	var is_narrator := (str(b.get("mode", "narrator")) == "narrator")
	_narrator_dock.visible = is_narrator
	_dlg_dock.visible = not is_narrator

	_full_text = str(b.get("text", ""))
	if is_narrator:
		_narrator_text_lbl.text = _full_text
	else:
		_dlg_speaker_lbl.text = str(b.get("speaker", ""))
		_dlg_text_lbl.text = _full_text
		var ptex := CharacterLibrary.get_portrait(str(b.get("char_id", "")), str(b.get("emotion", "neutral")))
		if ptex:
			_dlg_portrait_rect.texture = ptex
			_dlg_portrait_frame.visible = true
			_dlg_speaker_tab.position = Vector2(150, 2)
		else:
			_dlg_portrait_rect.texture = null
			_dlg_portrait_frame.visible = false
			_dlg_speaker_tab.position = Vector2(68, 2)

	var cps := _get_cps()
	if cps >= 1000.0 or PamanaUITheme._is_reduced_motion() or _full_text.is_empty():
		_is_typing = false
		_active_text_label().visible_characters = -1
	else:
		_is_typing = true
		_shown_chars = 0.0
		_active_text_label().visible_characters = 0

	_auto_wait = 0.0
	_update_hints()
	cutscene_beat_changed.emit(SCENE_ID, _beat_idx, _beats.size())


func _run_beat_choreography(action_id: String, instant: bool) -> void:
	_kill_active_tweens()
	_player_walking = false
	if not _player or not is_instance_valid(_player):
		return

	var reduced := instant or PamanaUITheme._is_reduced_motion()
	match action_id:
		"walk_north_approach":
			_player.global_position = NORTH_ENTRY_POS
			if reduced:
				_player.global_position = WAYPOINT_OVERLOOK
				_set_player_anim("idle", "down")
				_set_camera_world_target(WAYPOINT_OVERLOOK, 0.0)
			else:
				_player_walking = true
				_set_player_anim("walk", "down")
				_set_camera_world_target(_player.global_position, 0.0)
				var tw := _track_tween(create_tween())
				tw.tween_property(_player, "global_position", WAYPOINT_ARCH_SOUTH, 2.2).set_trans(Tween.TRANS_SINE)
				tw.tween_property(_player, "global_position", WAYPOINT_OVERLOOK, 1.9).set_trans(Tween.TRANS_SINE)
				tw.tween_callback(func():
					_player_walking = false
					_set_player_anim("idle", "right")
				)
		"pan_neglected_farm":
			_player.global_position = WAYPOINT_OVERLOOK
			_set_player_anim("idle", "right")
			if reduced:
				_set_camera_world_target(CAM_PORCH_WATERING_CAN, 0.0)
			else:
				var tw := _track_tween(create_tween())
				tw.tween_method(_set_cam_pos_world, _get_cam_world_pos(), CAM_FENCE_FOCUS, 1.6).set_trans(Tween.TRANS_SINE)
				tw.tween_interval(0.55)
				tw.tween_method(_set_cam_pos_world, CAM_FENCE_FOCUS, CAM_PORCH_WATERING_CAN, 2.0).set_trans(Tween.TRANS_SINE)
				tw.tween_interval(0.55)
				tw.tween_method(_set_cam_pos_world, CAM_PORCH_WATERING_CAN, CAM_OVERGROWN_PLOTS, 1.8).set_trans(Tween.TRANS_SINE)
		"focus_mc_overlook":
			_player.global_position = WAYPOINT_OVERLOOK
			_set_player_anim("idle", "right")
			_set_camera_world_target(WAYPOINT_OVERLOOK + Vector2(32.0, 12.0), 0.0 if reduced else 1.1)
		"walk_to_porch_and_call":
			if reduced:
				_player.global_position = SAFE_EXTERIOR_ANCHOR
				_set_player_anim("idle", "up")
				_set_camera_world_target(SAFE_EXTERIOR_ANCHOR + Vector2(0.0, -24.0), 0.0)
			else:
				_player_walking = true
				_set_player_anim("walk", "down")
				var tw := _track_tween(create_tween())
				tw.tween_property(_player, "global_position", WAYPOINT_COURTYARD, 1.7).set_trans(Tween.TRANS_SINE)
				tw.tween_callback(func(): _set_player_anim("walk", "right"))
				tw.tween_property(_player, "global_position", SAFE_EXTERIOR_ANCHOR, 2.5).set_trans(Tween.TRANS_SINE)
				tw.tween_callback(func():
					_player_walking = false
					_set_player_anim("idle", "up")
					_set_camera_world_target(SAFE_EXTERIOR_ANCHOR + Vector2(0.0, -24.0), 0.75)
				)
		"look_around_yard":
			_player.global_position = SAFE_EXTERIOR_ANCHOR
			if reduced:
				_set_player_anim("idle", "left")
			else:
				_set_player_anim("idle", "left")
				var tw := _track_tween(create_tween())
				tw.tween_interval(1.1)
				tw.tween_callback(func(): _set_player_anim("idle", "right"))
				tw.tween_interval(1.1)
				tw.tween_callback(func(): _set_player_anim("idle", "up"))
		"call_again_porch":
			_player.global_position = SAFE_EXTERIOR_ANCHOR
			_set_player_anim("idle", "up")
			_set_camera_world_target(SAFE_EXTERIOR_ANCHOR + Vector2(0.0, -26.0), 0.0 if reduced else 0.7)
		"hold_empty_entrance":
			_player.global_position = SAFE_EXTERIOR_ANCHOR
			_set_player_anim("idle", "up")
			_set_camera_world_target(CAM_EMPTY_ENTRANCE, 0.0 if reduced else 1.5)
		"focus_mc_porch":
			_player.global_position = SAFE_EXTERIOR_ANCHOR
			_set_player_anim("idle", "down")
			_set_camera_world_target(SAFE_EXTERIOR_ANCHOR + Vector2(0.0, -14.0), 0.0 if reduced else 0.9)
		"blend_camera_home":
			_player.global_position = SAFE_EXTERIOR_ANCHOR
			_set_player_anim("idle", "up")
			_set_camera_world_target(SAFE_EXTERIOR_ANCHOR, 0.0 if reduced else 1.1)


func _process(delta: float) -> void:
	if not _active:
		return

	if _player_walking and _player and is_instance_valid(_player):
		# Keep camera smoothly centered on MC during real-time northern walk
		if _player.cam:
			_player.cam.position = Vector2.ZERO
		_footstep_timer += delta
		if _footstep_timer >= 0.34:
			_footstep_timer = 0.0
			if _voice_audio:
				_voice_audio.play_soft_footstep()

	if _is_typing:
		_shown_chars += delta * _get_cps()
		var cnt := int(_shown_chars)
		var lbl := _active_text_label()
		if cnt != lbl.visible_characters and cnt % 4 == 0:
			PamanaUITheme.play_sfx("blip")
		if cnt >= _full_text.length():
			_complete_typing_immediately()
		else:
			lbl.visible_characters = cnt
	else:
		if not PamanaUITheme._is_reduced_motion():
			_bob_t += delta * 4.8
			var off_y := sin(_bob_t) * 1.4
			if _narrator_cont_icon and _narrator_cont_icon.visible:
				_narrator_cont_icon.position.y = off_y
			if _dlg_cont_icon and _dlg_cont_icon.visible:
				_dlg_cont_icon.position.y = off_y
		if _auto_advance:
			if _player_walking:
				_auto_wait = 0.0
			else:
				_auto_wait += delta
				var hold := clampf(1.8 + float(_full_text.length()) * 0.020, 2.2, 4.4)
				if _auto_wait >= hold:
					_auto_wait = 0.0
					advance_step()


func _input(event: InputEvent) -> void:
	if not _active or _finishing:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			trigger_skip()
		elif event.keycode in [KEY_SPACE, KEY_E, KEY_ENTER]:
			get_viewport().set_input_as_handled()
			advance_step()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := (event as InputEventMouseButton).position
		if pos.y <= TOP_BAR_H:
			return
		get_viewport().set_input_as_handled()
		advance_step()


# ============================================================================
# CAMERA & PLAYER HELPERS
# ============================================================================
func _snapshot_camera() -> void:
	if not _player or not _player.cam:
		return
	var cam := _player.cam
	_cam_snapshot = {
		"position": cam.position,
		"zoom": cam.zoom,
		"position_smoothing_enabled": cam.position_smoothing_enabled,
	}


func _restore_camera() -> void:
	if not _player or not _player.cam or _cam_snapshot.is_empty():
		return
	var cam := _player.cam
	cam.position = _cam_snapshot.get("position", Vector2.ZERO) as Vector2
	cam.zoom = _cam_snapshot.get("zoom", Vector2.ONE) as Vector2
	cam.position_smoothing_enabled = bool(_cam_snapshot.get("position_smoothing_enabled", true))


func _get_cam_world_pos() -> Vector2:
	if not _player or not _player.cam:
		return Vector2.ZERO
	return _player.global_position + _player.cam.position


func _set_cam_pos_world(world_pos: Vector2) -> void:
	if not _player or not _player.cam:
		return
	_player.cam.position = world_pos - _player.global_position


func _set_camera_world_target(world_pos: Vector2, dur: float) -> void:
	if not _player or not _player.cam:
		return
	if dur <= 0.01:
		_set_cam_pos_world(world_pos)
		_player.cam.reset_smoothing()
	else:
		var tw := _track_tween(create_tween())
		tw.tween_method(_set_cam_pos_world, _get_cam_world_pos(), world_pos, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_player_anim(state: String, dir: String) -> void:
	if not _player or not is_instance_valid(_player):
		return
	_player.facing = dir
	if _player.has_method("_play_locomotion_anim"):
		_player.call("_play_locomotion_anim", state == "walk")
		return
	var sp := _player.get_node_or_null("AnimatedSprite") as AnimatedSprite2D
	if not sp:
		return
	var cid := GameStateManager.get_mc_char_id()
	var resolved := CharacterLibrary.resolve_animation(cid, state, dir)
	if sp.sprite_frames and sp.sprite_frames.has_animation(resolved):
		sp.sprite_frames.set_animation_loop(resolved, true)
		sp.play(resolved)


func _hide_world_npcs() -> void:
	_hidden_npcs.clear()
	if not _world or not is_instance_valid(_world):
		return
	for n: Node in _world.find_children("*", "PamanaNPC", true, false):
		var npc := n as CanvasItem
		if npc:
			_hidden_npcs.append({"node": npc, "was_visible": npc.visible})
			npc.visible = false


func _restore_hidden_npcs() -> void:
	for rec: Dictionary in _hidden_npcs:
		var npc: Variant = rec.get("node", null)
		if npc != null and is_instance_valid(npc):
			(npc as CanvasItem).visible = bool(rec.get("was_visible", false))
	_hidden_npcs.clear()


func _track_tween(tw: Tween) -> Tween:
	_active_tweens.append(tw)
	return tw


func _kill_active_tweens() -> void:
	for tw: Tween in _active_tweens:
		if tw and tw.is_valid():
			tw.kill()
	_active_tweens.clear()


func _active_text_label() -> Label:
	return _narrator_text_lbl if _narrator_dock.visible else _dlg_text_lbl


func _complete_typing_immediately() -> void:
	_is_typing = false
	_active_text_label().visible_characters = -1
	_update_hints()


func _update_hints() -> void:
	var is_last := (_beat_idx >= _beats.size() - 1)
	var txt := "[Space / E / Click] Finish Line" if _is_typing else ("[Space / E / Click] Explore Farm" if is_last else "[Space / E / Click] Continue")
	_narrator_hint_lbl.text = txt
	_dlg_hint_lbl.text = txt
	_narrator_cont_icon.visible = not _is_typing
	_dlg_cont_icon.visible = not _is_typing


func _toggle_auto() -> void:
	_auto_advance = not _auto_advance
	_auto_wait = 0.0
	PamanaUITheme.play_sfx("click")
	_update_auto_button()


func _update_auto_button() -> void:
	if _auto_btn:
		_auto_btn.text = "Auto: On" if _auto_advance else "Auto: Off"
		_style_cinema_button(_auto_btn, _auto_advance)


func _get_cps() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm and sm.has_method("get_text_cps"):
		return float(sm.call("get_text_cps"))
	return 38.0


# ============================================================================
# CINEMATIC LETTERBOX + NARRATOR & C11 CHARACTER DOCK UI
# ============================================================================
func _build_ui() -> void:
	_root = Control.new()
	_root.name = "IntroPart2Root"
	_root.position = Vector2.ZERO
	_root.size = Vector2(VIEW_W, VIEW_H)
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Top Cinema Bar
	_top_bar = ColorRect.new()
	_top_bar.position = Vector2(0, 0)
	_top_bar.size = Vector2(VIEW_W, TOP_BAR_H)
	_top_bar.color = Color("#0c1712", 0.94)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_top_bar)

	var top_rule := ColorRect.new()
	top_rule.position = Vector2(0, TOP_BAR_H - 1)
	top_rule.size = Vector2(VIEW_W, 1)
	top_rule.color = Color("#b88636", 0.72)
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top_rule)

	var title_lbl := Label.new()
	title_lbl.position = Vector2(10, 5)
	title_lbl.size = Vector2(216, 15)
	title_lbl.text = "INTRO PART II  •  ARRIVAL AT ELIAS'S FARM"
	title_lbl.add_theme_font_size_override("font_size", 7)
	title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_root.add_child(title_lbl)

	_era_lbl = Label.new()
	_era_lbl.position = Vector2(226, 5)
	_era_lbl.size = Vector2(148, 15)
	_era_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_era_lbl.add_theme_font_size_override("font_size", 7)
	_era_lbl.add_theme_color_override("font_color", Color("#d8c8a6"))
	_root.add_child(_era_lbl)

	_step_lbl = Label.new()
	_step_lbl.position = Vector2(436, 5)
	_step_lbl.size = Vector2(44, 15)
	_step_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_step_lbl.add_theme_font_size_override("font_size", 7)
	_step_lbl.add_theme_color_override("font_color", Color("#b8ad94"))
	_root.add_child(_step_lbl)

	_auto_btn = Button.new()
	_auto_btn.position = Vector2(486, 3)
	_auto_btn.size = Vector2(68, 18)
	_auto_btn.text = "Auto: Off"
	_style_cinema_button(_auto_btn, false)
	_auto_btn.pressed.connect(_toggle_auto)
	_root.add_child(_auto_btn)

	_skip_btn = Button.new()
	_skip_btn.position = Vector2(560, 3)
	_skip_btn.size = Vector2(70, 18)
	_skip_btn.text = "Skip [Esc]"
	_style_cinema_button(_skip_btn, true)
	_skip_btn.pressed.connect(trigger_skip)
	_root.add_child(_skip_btn)

	# Bottom Narrator Dock (floating cleanly over live Map 01A)
	_narrator_dock = Control.new()
	_narrator_dock.name = "NarratorDock"
	_narrator_dock.position = Vector2(0, 240)
	_narrator_dock.size = Vector2(VIEW_W, 120)
	_narrator_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_narrator_dock)

	var npanel := PanelContainer.new()
	npanel.position = Vector2(36, 14)
	npanel.size = Vector2(568, 96)
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color("#11211a", 0.94)
	nsb.border_color = Color("#d89a3c")
	nsb.set_border_width_all(2)
	nsb.set_corner_radius_all(5)
	nsb.content_margin_left = 18
	nsb.content_margin_right = 18
	nsb.content_margin_top = 14
	nsb.content_margin_bottom = 8
	npanel.add_theme_stylebox_override("panel", nsb)
	_narrator_dock.add_child(npanel)

	var nvb := VBoxContainer.new()
	nvb.add_theme_constant_override("separation", 4)
	npanel.add_child(nvb)

	_narrator_text_lbl = Label.new()
	_narrator_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrator_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_narrator_text_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_narrator_text_lbl.add_theme_font_size_override("font_size", 10)
	_narrator_text_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_CREAM)
	nvb.add_child(_narrator_text_lbl)

	var nbot := HBoxContainer.new()
	nbot.alignment = BoxContainer.ALIGNMENT_END
	nbot.add_theme_constant_override("separation", 5)
	nvb.add_child(nbot)

	_narrator_hint_lbl = Label.new()
	_narrator_hint_lbl.add_theme_font_size_override("font_size", 7)
	_narrator_hint_lbl.add_theme_color_override("font_color", Color("#d8b97a"))
	nbot.add_child(_narrator_hint_lbl)

	_narrator_cont_icon = TextureRect.new()
	_narrator_cont_icon.custom_minimum_size = Vector2(12, 12)
	_narrator_cont_icon.texture = PamanaUITheme.load_tex(TEX_CONTINUE_ICON)
	_narrator_cont_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_narrator_cont_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_narrator_cont_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	nbot.add_child(_narrator_cont_icon)

	var badge := PanelContainer.new()
	badge.position = Vector2(256, 4)
	badge.size = Vector2(128, 19)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color("#1d3629")
	bsb.border_color = PamanaUITheme.COLOR_GOLD
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(3)
	badge.add_theme_stylebox_override("panel", bsb)
	_narrator_dock.add_child(badge)

	var bl := Label.new()
	bl.text = "✦  NARRATOR  ✦"
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bl.add_theme_font_size_override("font_size", 8)
	bl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	badge.add_child(bl)

	# Bottom C11 Character Dialogue Dock
	_dlg_dock = Control.new()
	_dlg_dock.name = "CharacterDialogueDock"
	_dlg_dock.position = Vector2(0, 226)
	_dlg_dock.size = Vector2(VIEW_W, 134)
	_dlg_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_dock.visible = false
	_root.add_child(_dlg_dock)

	var host := Control.new()
	host.position = Vector2(44, 14)
	host.size = Vector2(552, 118)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_dock.add_child(host)

	var bg_tex := TextureRect.new()
	bg_tex.position = Vector2(14, 10)
	bg_tex.size = Vector2(524, 98)
	bg_tex.texture = PamanaUITheme.load_tex(TEX_C11_BACKING)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	host.add_child(bg_tex)

	var hbox := HBoxContainer.new()
	hbox.position = Vector2(34, 30)
	hbox.size = Vector2(464, 72)
	hbox.add_theme_constant_override("separation", 10)
	host.add_child(hbox)

	_dlg_portrait_frame = PanelContainer.new()
	_dlg_portrait_frame.custom_minimum_size = Vector2(68, 68)
	_dlg_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color("#EAD7B0", 1.0)
	psb.content_margin_left = 5
	psb.content_margin_right = 5
	psb.content_margin_top = 5
	psb.content_margin_bottom = 5
	_dlg_portrait_frame.add_theme_stylebox_override("panel", psb)
	hbox.add_child(_dlg_portrait_frame)

	_dlg_portrait_rect = TextureRect.new()
	_dlg_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dlg_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dlg_portrait_frame.add_child(_dlg_portrait_rect)

	var p_border := TextureRect.new()
	p_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_border.texture = PamanaUITheme.load_tex(TEX_C11_PORTRAIT_FRAME)
	p_border.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_border.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_border.stretch_mode = TextureRect.STRETCH_SCALE
	_dlg_portrait_frame.add_child(p_border)

	var txt_margin := MarginContainer.new()
	txt_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	txt_margin.add_theme_constant_override("margin_top", 5)
	txt_margin.add_theme_constant_override("margin_right", 22)
	txt_margin.add_theme_constant_override("margin_bottom", 2)
	hbox.add_child(txt_margin)

	var dvb := VBoxContainer.new()
	dvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dvb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dvb.add_theme_constant_override("separation", 2)
	txt_margin.add_child(dvb)

	_dlg_text_lbl = Label.new()
	_dlg_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_text_lbl.add_theme_font_size_override("font_size", 9)
	_dlg_text_lbl.add_theme_color_override("font_color", Color("#2a1a10"))
	dvb.add_child(_dlg_text_lbl)

	var dbot := HBoxContainer.new()
	dbot.alignment = BoxContainer.ALIGNMENT_END
	dbot.add_theme_constant_override("separation", 5)
	dvb.add_child(dbot)

	_dlg_hint_lbl = Label.new()
	_dlg_hint_lbl.add_theme_font_size_override("font_size", 7)
	_dlg_hint_lbl.add_theme_color_override("font_color", Color("#6a4222"))
	dbot.add_child(_dlg_hint_lbl)

	_dlg_cont_icon = TextureRect.new()
	_dlg_cont_icon.custom_minimum_size = Vector2(12, 12)
	_dlg_cont_icon.texture = PamanaUITheme.load_tex(TEX_CONTINUE_ICON)
	_dlg_cont_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dlg_cont_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_cont_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dbot.add_child(_dlg_cont_icon)

	var frame_tex := TextureRect.new()
	frame_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_tex.texture = PamanaUITheme.load_tex(TEX_C11_FRAME)
	frame_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_tex.stretch_mode = TextureRect.STRETCH_SCALE
	host.add_child(frame_tex)

	_dlg_speaker_tab = PanelContainer.new()
	_dlg_speaker_tab.position = Vector2(150, 2)
	_dlg_speaker_tab.custom_minimum_size = Vector2(152, 20)
	var np_tex := PamanaUITheme.load_scaled_tex(TEX_C11_NAMEPLATE, 0.25)
	if np_tex:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_9slice(np_tex, 18, 18, 6, 6, 14, 14, 2, 2))
	else:
		_dlg_speaker_tab.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("tooltip"))
	_dlg_dock.add_child(_dlg_speaker_tab)

	_dlg_speaker_lbl = Label.new()
	_dlg_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dlg_speaker_lbl.add_theme_font_size_override("font_size", 9)
	_dlg_speaker_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD)
	_dlg_speaker_lbl.add_theme_color_override("font_outline_color", PamanaUITheme.COLOR_INK)
	_dlg_speaker_lbl.add_theme_constant_override("outline_size", 2)
	_dlg_speaker_tab.add_child(_dlg_speaker_lbl)

	# Opening black fade curtain (above world, cleanly fades out on arrival)
	_fade_rect = ColorRect.new()
	_fade_rect.name = "OpeningFadeCurtain"
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color("#080e0b")
	_fade_rect.visible = false
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade_rect)


func _style_cinema_button(btn: Button, warm_gold: bool) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color("#1c3327") if warm_gold else Color("#14231c")
	n.border_color = Color("#d89a3c") if warm_gold else Color("#5c7a66")
	n.set_border_width_all(1)
	n.set_corner_radius_all(3)
	n.content_margin_left = 5
	n.content_margin_right = 5
	n.content_margin_top = 1
	n.content_margin_bottom = 1

	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color("#284837")
	h.border_color = PamanaUITheme.COLOR_GOLD

	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_font_size_override("font_size", 7)
	btn.add_theme_color_override("font_color", PamanaUITheme.COLOR_GOLD if warm_gold else PamanaUITheme.COLOR_CREAM)
	btn.add_theme_color_override("font_hover_color", PamanaUITheme.COLOR_GOLD)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
