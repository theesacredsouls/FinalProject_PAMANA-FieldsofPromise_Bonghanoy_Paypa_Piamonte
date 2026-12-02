extends Node
## PAMANA Centralized Cinematic Coordinator (V2.0 Appendix C & H)
## Guarantees:
## - Exclusive single-token ownership across CS_INTRO_01 + all 18 real-time scenes
## - Snapshot & clean restoration of player controls, camera, HUD, clock, NPC schedules & audio
## - Single idempotent finish/skip transaction keyed by scene_id + attempt_id
## - Consequential choice skip guard (never auto-selects player decisions)
## - Safe interruption/reload recovery without duplicating rewards or objective credit

signal scene_started(scene_id: String, attempt_id: int)
signal scene_finished(scene_id: String, skipped: bool)
signal scene_aborted(scene_id: String)
signal pending_scene_changed(scene_id: String)

const SCENE_IDS: Array[String] = [
	"CS_INTRO_01",
	"CS_INTRO_02",
	"CS_MQ01_02",
	"CS_MQ01_03",
	"CS_MQ02_01",
	"CS_MQ02_02",
	"CS_MQ02_03",
	"CS_MQ03_01",
	"CS_MQ03_02",
	"CS_MQ03_03",
	"CS_MQ04_01",
	"CS_MQ04_02",
	"CS_MQ04_03",
	"CS_MQ04_04",
	"CS_MQ05_01",
	"CS_MQ05_02",
	"CS_MQ05_03",
	"CS_MQ06_01",
	"CS_MQ06_02",
]

## Durable state persisted in save files
var completed_scenes: Dictionary = {}   # scene_id -> true
var pending_scene_id: String = ""
var pending_scene_anchor: String = ""
var pending_scene_meta: Dictionary = {}
var attempt_counter: int = 0

## Ephemeral runtime token & snapshot state
var _active_scene_id: String = ""
var _active_attempt_id: int = 0
var _token_held: bool = false
var _choice_gate_active: bool = false
var _committed_keys: Dictionary = {}    # "scene_id:attempt_id" -> true
var _snapshot: Dictionary = {}


func reset_for_new_game() -> void:
	if _token_held:
		_release_snapshot_and_lock()
	completed_scenes.clear()
	pending_scene_id = ""
	pending_scene_anchor = ""
	pending_scene_meta.clear()
	attempt_counter = 0
	_committed_keys.clear()
	_choice_gate_active = false


func is_valid_scene_id(scene_id: String) -> bool:
	return SCENE_IDS.has(scene_id)


func is_active() -> bool:
	return _token_held


func get_active_scene_id() -> String:
	return _active_scene_id


func get_active_attempt_id() -> int:
	return _active_attempt_id


func is_scene_completed(scene_id: String) -> bool:
	return bool(completed_scenes.get(scene_id, false))


func get_scene_logical_state(scene_id: String) -> String:
	if is_scene_completed(scene_id):
		return "completed"
	if _token_held and _active_scene_id == scene_id:
		return "running"
	if pending_scene_id == scene_id:
		return "pending"
	return "not_started"


func stage_pending_scene(scene_id: String, anchor: String = "", meta: Dictionary = {}) -> bool:
	if not is_valid_scene_id(scene_id) or is_scene_completed(scene_id):
		return false
	pending_scene_id = scene_id
	pending_scene_anchor = anchor
	pending_scene_meta = meta.duplicate(true)
	pending_scene_changed.emit(pending_scene_id)
	return true


func clear_pending_scene(scene_id: String = "") -> void:
	if scene_id.is_empty() or pending_scene_id == scene_id:
		pending_scene_id = ""
		pending_scene_anchor = ""
		pending_scene_meta.clear()
		pending_scene_changed.emit("")


func has_pending_scene(scene_id: String = "") -> bool:
	if pending_scene_id.is_empty() or is_scene_completed(pending_scene_id):
		return false
	if scene_id.is_empty():
		return true
	return pending_scene_id == scene_id


func set_consequential_choice_gate(active: bool) -> void:
	_choice_gate_active = active


func is_consequential_choice_pending() -> bool:
	return _choice_gate_active


func can_skip() -> bool:
	return _token_held and not _choice_gate_active


func claim_scene(scene_id: String, context: Dictionary = {}) -> Dictionary:
	## Acquires the exclusive cinematic token and snapshots player/camera/HUD/clock/audio.
	## context keys (all optional): player (Node2D), camera (Camera2D), hud (Control),
	## hide_hud (bool, default true), pause_clock (bool, default true), allow_replay (bool, default false).
	if not is_valid_scene_id(scene_id):
		return {"ok": false, "error": "Unknown scene_id: %s" % scene_id}
	var allow_replay := bool(context.get("allow_replay", false))
	if not allow_replay and is_scene_completed(scene_id):
		return {"ok": false, "error": "Scene already completed: %s" % scene_id}
	if _token_held:
		return {"ok": false, "error": "Cinematic token already held by %s" % _active_scene_id}

	attempt_counter += 1
	_active_scene_id = scene_id
	_active_attempt_id = attempt_counter
	_token_held = true
	_choice_gate_active = false

	var pause_reason := "cinematic:" + scene_id
	var pause_clock := bool(context.get("pause_clock", true))
	var hide_hud := bool(context.get("hide_hud", true))
	var player_node: Variant = context.get("player", null)
	var cam_node: Variant = context.get("camera", null)
	var hud_node: Variant = context.get("hud", null)

	_snapshot = {
		"pause_reason": pause_reason if pause_clock else "",
		"player": player_node,
		"camera": cam_node,
		"hud": hud_node,
		"hide_hud": hide_hud,
		"had_cam_snapshot": false,
		"had_hud_visible": true,
	}

	if pause_clock and TimeManager:
		TimeManager.add_pause_reason(pause_reason)

	if player_node != null and is_instance_valid(player_node):
		if player_node.has_method("set_input_locked"):
			player_node.call("set_input_locked", true)
		if player_node is CharacterBody2D:
			(player_node as CharacterBody2D).velocity = Vector2.ZERO

	if cam_node is Camera2D and is_instance_valid(cam_node):
		var cam := cam_node as Camera2D
		_snapshot["had_cam_snapshot"] = true
		_snapshot["cam_top_level"] = cam.top_level
		_snapshot["cam_pos"] = cam.position
		_snapshot["cam_zoom"] = cam.zoom
		_snapshot["cam_smoothing"] = cam.position_smoothing_enabled
		_snapshot["cam_ll"] = cam.limit_left
		_snapshot["cam_lt"] = cam.limit_top
		_snapshot["cam_lr"] = cam.limit_right
		_snapshot["cam_lb"] = cam.limit_bottom

	if hud_node is CanvasItem and is_instance_valid(hud_node):
		var ci := hud_node as CanvasItem
		_snapshot["had_hud_visible"] = ci.visible
		if hide_hud:
			ci.visible = false

	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("push_cinematic_snapshot"):
		am.call("push_cinematic_snapshot")

	var idem_key := "%s:%d" % [scene_id, _active_attempt_id]
	scene_started.emit(scene_id, _active_attempt_id)
	return {
		"ok": true,
		"scene_id": scene_id,
		"attempt_id": _active_attempt_id,
		"idempotency_key": idem_key,
	}


func commit_scene_finish(
	scene_id: String,
	attempt_id: int,
	skipped: bool,
	state_mutator: Callable = Callable(),
	mark_completed: bool = true,
	restore_audio_snapshot: bool = true
) -> bool:
	## Single idempotent exit transaction shared by normal playback AND skip.
	## Returns false if this (scene_id, attempt_id) was already committed or invalid.
	if skipped and _choice_gate_active:
		# Consequential choice cannot be bypassed or auto-selected by skipping
		return false

	var idem_key := "%s:%d" % [scene_id, attempt_id]
	if _committed_keys.has(idem_key):
		return false
	if _token_held and (_active_scene_id != scene_id or _active_attempt_id != attempt_id):
		return false
	if not _token_held and mark_completed and is_scene_completed(scene_id):
		return false

	_committed_keys[idem_key] = true
	if mark_completed:
		completed_scenes[scene_id] = true
		var gsm := get_node_or_null("/root/GameStateManager")
		if gsm and gsm.has_method("mark_cutscene_played"):
			gsm.call("mark_cutscene_played", scene_id)
		if pending_scene_id == scene_id:
			clear_pending_scene(scene_id)

	if state_mutator.is_valid():
		state_mutator.call(skipped)

	_release_snapshot_and_lock(restore_audio_snapshot)
	scene_finished.emit(scene_id, skipped)
	return true


func abort_scene(scene_id: String = "", restore_as_pending: bool = true, anchor: String = "") -> void:
	## Safe error / interruption recovery: restores snapshot & releases token without crediting completion.
	var target_id := scene_id if not scene_id.is_empty() else _active_scene_id
	if target_id.is_empty():
		return
	if restore_as_pending and not is_scene_completed(target_id) and is_valid_scene_id(target_id):
		stage_pending_scene(target_id, anchor)
	_release_snapshot_and_lock(true)
	scene_aborted.emit(target_id)


func _release_snapshot_and_lock(restore_audio: bool = true) -> void:
	var pause_reason := str(_snapshot.get("pause_reason", ""))
	if not pause_reason.is_empty() and TimeManager:
		TimeManager.remove_pause_reason(pause_reason)

	var player_node: Variant = _snapshot.get("player", null)
	if player_node != null and is_instance_valid(player_node):
		if player_node.has_method("set_input_locked"):
			player_node.call("set_input_locked", false)

	if bool(_snapshot.get("had_cam_snapshot", false)):
		var cam_v: Variant = _snapshot.get("camera", null)
		if cam_v is Camera2D and is_instance_valid(cam_v):
			var cam := cam_v as Camera2D
			cam.top_level = bool(_snapshot.get("cam_top_level", false))
			cam.position = _snapshot.get("cam_pos", Vector2.ZERO) as Vector2
			cam.zoom = _snapshot.get("cam_zoom", Vector2(1.15, 1.15)) as Vector2
			cam.position_smoothing_enabled = bool(_snapshot.get("cam_smoothing", true))
			cam.limit_left = int(_snapshot.get("cam_ll", -100000))
			cam.limit_top = int(_snapshot.get("cam_lt", -100000))
			cam.limit_right = int(_snapshot.get("cam_lr", 100000))
			cam.limit_bottom = int(_snapshot.get("cam_lb", 100000))
			cam.reset_smoothing()

	var hud_v: Variant = _snapshot.get("hud", null)
	if hud_v is CanvasItem and is_instance_valid(hud_v) and bool(_snapshot.get("hide_hud", true)):
		(hud_v as CanvasItem).visible = bool(_snapshot.get("had_hud_visible", true))

	if restore_audio:
		var am := get_node_or_null("/root/AudioManager")
		if am and am.has_method("pop_cinematic_snapshot"):
			am.call("pop_cinematic_snapshot")

	_snapshot.clear()
	_active_scene_id = ""
	_active_attempt_id = 0
	_token_held = false
	_choice_gate_active = false


func serialize() -> Dictionary:
	return {
		"completed_scenes": completed_scenes.duplicate(true),
		"pending_scene_id": pending_scene_id,
		"pending_scene_anchor": pending_scene_anchor,
		"pending_scene_meta": pending_scene_meta.duplicate(true),
		"attempt_counter": attempt_counter,
	}


func deserialize(data: Dictionary) -> void:
	reset_for_new_game()
	if data.is_empty():
		return
	if data.has("completed_scenes") and data["completed_scenes"] is Dictionary:
		completed_scenes = (data["completed_scenes"] as Dictionary).duplicate(true)
	pending_scene_id = str(data.get("pending_scene_id", ""))
	pending_scene_anchor = str(data.get("pending_scene_anchor", ""))
	if data.has("pending_scene_meta") and data["pending_scene_meta"] is Dictionary:
		pending_scene_meta = (data["pending_scene_meta"] as Dictionary).duplicate(true)
	attempt_counter = int(data.get("attempt_counter", 0))
	# Never leave a completed scene stuck as pending on load
	if not pending_scene_id.is_empty() and is_scene_completed(pending_scene_id):
		clear_pending_scene()
