extends Node
## PAMANA Authoritative Scene Router, Map Accessibility Gate & Plot Preserver (V2.0)
## Enforces Appendix D Story Accessibility Matrix at the destination layer so neither
## physical portals, fast travel, nor direct calls can bypass chapter progression.

signal area_changed(area_id: String, area_title: String)
signal travel_blocked(area_id: String, reason: String)

const AREAS: Dictionary = {
	"map01a_farm": {
		"title": "MAP 01A — Family Farm",
		"scene": "res://world/map01a_family_farm.tscn",
		"min_completed_chapter": 0,
	},
	"map01a_interior": {
		"title": "MAP 01A — Elias's Farmhouse Interior",
		"scene": "res://world/map01a_farmhouse_interior.tscn",
		"min_completed_chapter": 0,
	},
	"map01b_free_farm": {
		"title": "MAP 01B — Expanded Farming Area (Free Farming)",
		"scene": "res://world/map01b_free_farming.tscn",
		"min_completed_chapter": 6,
		"requires_good_ending": true,
	},
	"map02_barangay": {
		"title": "MAP 02 — Barangay Village",
		"scene": "res://world/map02_barangay_village.tscn",
		"min_completed_chapter": 1, # Unlocks ONLY after MQ1 (CS_MQ01_03) finishes
	},
	"map02_barangay_interior": {
		"title": "MAP 02 — Barangay Hall Interior",
		"scene": "res://world/map02_barangay_hall_interior.tscn",
		"min_completed_chapter": 1,
	},
	"map03_riverside": {
		"title": "MAP 03 — Riverside & Forest",
		"scene": "res://world/map03_riverside_forest.tscn",
		"min_completed_chapter": 2, # Unlocks ONLY after MQ2 (CS_MQ02_03) finishes
	},
	"map04_newdawn": {
		"title": "MAP 04 — NewDawn Development Site",
		"scene": "res://world/map04_newdawn_site.tscn",
		"min_completed_chapter": 3, # Public perimeter unlocks ONLY after MQ3 (CS_MQ03_03) finishes
	},
}

var current_area_id: String = "map01a_farm"
var pending_spawn_tag: String = "default"
var pending_farm_plots: Array = []
var discovered_areas: Array[String] = ["map01a_farm"]
var _is_transitioning: bool = false


func reset_for_new_game() -> void:
	current_area_id = "map01a_farm"
	pending_spawn_tag = "default"
	pending_farm_plots.clear()
	discovered_areas = ["map01a_farm"]
	_is_transitioning = false


func is_area_discovered(area_id: String) -> bool:
	return discovered_areas.has(area_id) and is_area_unlocked(area_id)


func discover_area(area_id: String) -> void:
	if AREAS.has(area_id) and is_area_unlocked(area_id) and not discovered_areas.has(area_id):
		discovered_areas.append(area_id)


func get_locked_reason_for_chapter(active_chapter: int) -> String:
	match active_chapter:
		1:
			return "I should finish what I need to do here first."
		2:
			return "I still need to finish helping around the barangay."
		3:
			return "Let's finish the survey before heading farther."
		_:
			return "I should keep to the areas I'm allowed to visit."


func can_access_area(area_id: String) -> Dictionary:
	if not AREAS.has(area_id):
		return {"allowed": false, "reason": "That path is not available."}
	var area_def: Dictionary = AREAS[area_id] as Dictionary
	if bool(area_def.get("requires_good_ending", false)):
		return can_access_free_farming()
	var req_ch := int(area_def.get("min_completed_chapter", 0))
	if req_ch <= 0:
		return {"allowed": true, "reason": ""}
	if QuestManager and QuestManager.has_method("is_chapter_completed"):
		if bool(QuestManager.call("is_chapter_completed", req_ch)):
			return {"allowed": true, "reason": ""}
		var cur_ch := int(QuestManager.call("get_active_chapter"))
		return {"allowed": false, "reason": get_locked_reason_for_chapter(cur_ch)}
	return {"allowed": false, "reason": "I should finish what I need to do here first."}


func is_area_unlocked(area_id: String) -> bool:
	var res := can_access_area(area_id)
	return bool(res.get("allowed", false))


func can_access_restricted_annex() -> Dictionary:
	if QuestManager and bool(QuestManager.get("mq6_started")):
		return {"allowed": true, "reason": ""}
	return {"allowed": false, "reason": "I should keep to the areas I'm allowed to visit."}


func can_access_free_farming() -> Dictionary:
	var gsm := get_node_or_null("/root/GameStateManager")
	var finalized := bool(gsm.call("is_good_ending_finalized")) if (gsm and gsm.has_method("is_good_ending_finalized")) else bool(InventoryManager and InventoryManager.good_ending_unlocked)
	if InventoryManager and InventoryManager.good_ending_unlocked and finalized:
		return {"allowed": true, "reason": ""}
	return {"allowed": false, "reason": "Kuya Elias's padlock still seals the South Gate."}


func is_transitioning() -> bool:
	return _is_transitioning


func travel_to(area_id: String, spawn_tag: String = "default", ignore_gate_for_verified_restore: bool = false) -> bool:
	if _is_transitioning or not AREAS.has(area_id):
		return false

	var area_def: Dictionary = AREAS[area_id] as Dictionary
	var hard_good_ending := bool(area_def.get("requires_good_ending", false))
	if (not ignore_gate_for_verified_restore) or hard_good_ending:
		var gate := can_access_area(area_id)
		if not bool(gate.get("allowed", false)):
			var reason := str(gate.get("reason", "I should finish what I need to do here first."))
			travel_blocked.emit(area_id, reason)
			return false

	discover_area(area_id)
	var scene_path: String = str(AREAS[area_id]["scene"])
	if not ResourceLoader.exists(scene_path):
		push_warning("[WorldRouter] Missing scene: %s" % scene_path)
		return false

	_is_transitioning = true
	TimeManager.add_pause_reason("scene_transition")
	pending_spawn_tag = spawn_tag
	var area_title := str(AREAS[area_id]["title"])
	var lt := get_tree().root.get_node_or_null("LoadingTransition")
	var use_full_bg := not (area_id.ends_with("interior") or current_area_id.ends_with("interior"))
	if lt and lt.has_method("begin_transition"):
		lt.call("begin_transition", area_title, use_full_bg)
		await get_tree().process_frame
		if lt.has_method("set_progress"):
			lt.call("set_progress", 0.45)
		current_area_id = area_id
		get_tree().change_scene_to_file(scene_path)
		await get_tree().process_frame
		if lt.has_method("set_progress"):
			lt.call("set_progress", 0.90)
		await get_tree().process_frame
		await lt.call("end_transition")
	else:
		var layer := CanvasLayer.new()
		layer.layer = 100
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_FULL_RECT)
		fill.color = Color("#13241c")
		fill.modulate.a = 0.0
		layer.add_child(fill)
		get_tree().root.add_child(layer)

		var tw := create_tween()
		tw.tween_property(fill, "modulate:a", 1.0, 0.18)
		await tw.finished

		current_area_id = area_id
		get_tree().change_scene_to_file(scene_path)
		await get_tree().process_frame

		var tw_in := create_tween()
		tw_in.tween_property(fill, "modulate:a", 0.0, 0.20)
		await tw_in.finished
		layer.queue_free()

	TimeManager.remove_pause_reason("scene_transition")
	_is_transitioning = false
	area_changed.emit(area_id, area_title)
	return true


func get_clean_area_label(area_id: String) -> String:
	var raw := str((AREAS.get(area_id, {}) as Dictionary).get("title", "Family Farm"))
	var sep := raw.find("—")
	if sep >= 0:
		return raw.substr(sep + 1).strip_edges()
	return raw.strip_edges()


func travel_to_featured(
	area_id: String,
	spawn_tag: String = "default",
	display_title: String = "",
	time_tint: Color = Color.WHITE,
	logo_elapsed: float = 0.0,
	ignore_gate_for_verified_restore: bool = false
) -> bool:
	if _is_transitioning or not AREAS.has(area_id):
		return false

	var lt := get_tree().root.get_node_or_null("LoadingTransition")
	if lt and lt.has_method("is_active") and bool(lt.call("is_active")):
		return false

	var area_def: Dictionary = AREAS[area_id] as Dictionary
	var hard_good_ending := bool(area_def.get("requires_good_ending", false))
	if (not ignore_gate_for_verified_restore) or hard_good_ending:
		var gate := can_access_area(area_id)
		if not bool(gate.get("allowed", false)):
			var reason := str(gate.get("reason", "I should finish what I need to do here first."))
			travel_blocked.emit(area_id, reason)
			return false

	discover_area(area_id)
	var scene_path: String = str(AREAS[area_id]["scene"])
	if not ResourceLoader.exists(scene_path):
		push_warning("[WorldRouter] Missing scene: %s" % scene_path)
		return false

	_is_transitioning = true
	TimeManager.add_pause_reason("scene_transition")
	pending_spawn_tag = spawn_tag
	var area_title := str(AREAS[area_id]["title"])
	var banner_title := display_title if not display_title.is_empty() else ("Traveling to %s" % get_clean_area_label(area_id))

	if lt and lt.has_method("run_featured_transition"):
		await lt.call(
			"run_featured_transition",
			banner_title,
			scene_path,
			func(): current_area_id = area_id,
			Callable(),
			6.0,
			time_tint,
			logo_elapsed
		)
	else:
		current_area_id = area_id
		get_tree().change_scene_to_file(scene_path)
		await get_tree().process_frame

	TimeManager.remove_pause_reason("scene_transition")
	_is_transitioning = false
	area_changed.emit(area_id, area_title)
	return true


func advance_pending_plots_overnight(catalog: Dictionary) -> int:
	## Runs overnight crop growth on exterior plots when sleeping inside the farmhouse,
	## strictly incrementing growth BEFORE clearing daily watered state.
	var grown := 0
	for i in range(pending_farm_plots.size()):
		var p: Dictionary = pending_farm_plots[i]
		var crop_id := str(p.get("crop_id", ""))
		if bool(p.get("watered", false)) and not crop_id.is_empty() and not bool(p.get("mature", false)):
			var cdata: CropData = catalog.get(crop_id, null)
			if cdata:
				p["watered_nights"] = int(p.get("watered_nights", 0)) + 1
				grown += 1
				if int(p["watered_nights"]) >= cdata.watered_nights_to_mature:
					p["mature"] = true
		p["watered"] = false
		p["watered_today_xp"] = false
		pending_farm_plots[i] = p
	return grown
