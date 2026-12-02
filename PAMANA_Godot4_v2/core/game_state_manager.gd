extends Node
## PAMANA Autoload: Central Protagonist Selection, Narrative State, Save/Checkpoint & MQ6 Evaluation (V2.0)

signal protagonist_changed(mc_gender: String, mc_name: String)
signal guide_changed(guide_id: String)
signal state_loaded
signal deduction_solved(ded_id: String, title: String)
signal rescue_readiness_changed(flag_key: String, value: bool)
signal mq6_branch_evaluated(eligible_route: String, attempt_id: int)

const SAVE_PATH := "user://pamana_save_v2.json"
const SAVE_SLOTS: Array[String] = [
	"user://pamana_save_v2.json",
	"user://pamana_save_slot2.json",
	"user://pamana_save_slot3.json",
]
const CHECKPOINT_PATH := "user://pamana_checkpoint_mq6.json"
const SCHEMA_VERSION := 3

var _save_counter: int = 0

## Story evidence comparisons (Journal deductions).
## Per V2.0 Appendix A, Journal deductions NEVER grant optional SQ1/SQ4/SQ5 preparation flags;
## those three readiness flags are exclusively owned by optional quests SQ1, SQ4, and SQ5.
const EVIDENCE_CONTRADICTIONS: Array[Dictionary] = [
	{
		"id": "ded_permit_vs_annex",
		"pair": ["ev_newdawn_permit_notice", "ev_restricted_annex_log"],
		"title": "Falsified Permit vs. Late-Night Haul Logs",
		"summary": "Public notice claims finished 2025 facility while supplier ledger NDD-SVR-021 proves covert ongoing pours.",
	},
	{
		"id": "ded_rally_vs_permit",
		"pair": ["ev_rally_poster", "ev_newdawn_permit_notice"],
		"title": "Suppressed Petition vs. Permit Timeline",
		"summary": "Ripped community rally banner links pre-disappearance land protests directly to NewDawn's contested permit.",
	},
	{
		"id": "ded_board_vs_annex",
		"pair": ["ev_newdawn_project_board", "ev_restricted_annex_log"],
		"title": "Boundary Encroachment & Supply Chain",
		"summary": "3.80ha NDD-04 footprint overlaps river trail & rice plots supplied by Riverside Supply.",
	},
]

var mc_gender: String = "male"  # "male" -> PAM-MC-MALE + PAM-MAYA | "female" -> PAM-MC-FEMALE + PAM-MIKO
var mc_name: String = "Marco"
var has_chosen_protagonist: bool = false
var prologue_completed: bool = false
var intro_part2_pending: bool = false
var story_completed: bool = false
var canonical_ending: String = "" # "" | "good" | "bad"
var map01b_state: Dictionary = {}
var played_cutscenes: Dictionary = {}
var active_save_slot: int = 0
var solved_deductions: Array[String] = []
var npc_first_meetings: Dictionary = {} # npc_key -> true

## Three optional preparation flags (strictly bound to SQ1, SQ4, SQ5 completion)
var rescue_readiness: Dictionary = {
	"sq1_community_support": false,
	"sq4_ceo_evidence": false,
	"sq5_rescue_backup": false,
}

## MQ6 consequential choice & deferred ending handoff evaluation (never plays endings or unlocks Free Farming here)
var mq6_final_choice: Dictionary = {
	"choice_id": "",
	"classification": "", # Strictly "safe" or "unsafe" when validly chosen
	"attempt_id": 0,
}
var mq6_branch_evaluation: Dictionary = {
	"evaluated": false,
	"attempt_id": 0,
	"eligible_route": "", # "good" or "bad"
}

var quest_overrides: Dictionary = {
	"mq1_rosa_visit_done": false,
	"mq3_guide_active": false,
	"mq3_guide_waypoint": 0,
	"mq4_nico_safe_testimony": false,
	"mq5_official_response_ready": false,
	"mq6_active": false,
}
var npc_friendship: Dictionary = {
	"guide": 0,
	"barangay": 0,
	"benjie": 0,
}

# Persisted NPC runtime positions/activities/facing across scene loads & save files
var npc_runtime_state: Dictionary = {}
var _deferred_player_restore: Dictionary = {}

# Durable chapter state bags shared by transferred MQ1-MQ6 cutscene directors & quest modals
var mq1_state: Dictionary = _default_mq1_state()
var mq2_state: Dictionary = _default_mq2_state()
var mq3_state: Dictionary = _default_mq3_state()
var mq4_state: Dictionary = _default_mq4_state()
var mq5_state: Dictionary = _default_mq5_state()
var mq6_state: Dictionary = _default_mq6_state()


static func _default_mq1_state() -> Dictionary:
	return {
		"interior_entered": false,
		"clue_photo": false,
		"clue_desk": false,
		"clue_journal": false,
		"sq11_enter_line_shown": false,
		"sq12_intro_line_shown": false,
		"sq12_wood_ready_line_shown": false,
		"sq13_intro_line_shown": false,
		"cleared_debris_ids": [],
		"wood_collected_mq12": 0,
		"fence_repaired": false,
		"rosa_intro_done": false,
		"rosa_met": false,
		"cs_mq01_02_done": false,
		"cs_mq01_03_done": false,
		"mq1_completed": false,
		"pending_cutscene_id": "",
		"pending_cutscene_attempt": 0,
		"last_exterior_return": {"x": 598.0, "y": 336.0, "facing": "down"},
	}


static func _default_mq2_state() -> Dictionary:
	return {
		"starter_pechay_harvested": 0,
		"sq21_checked_line_shown": false,
		"sq21_complete": false,
		"cs_mq02_01_done": false,
		"met_nestor": false,
		"met_nelson": false,
		"sold_pechay": false,
		"bought_item": false,
		"sq22_complete": false,
		"met_arturo": false,
		"met_junjun": false,
		"toolshed_repaired": false,
		"account_tomas": false,
		"account_supporter": false,
		"account_rosa": false,
		"meeting_reference_inspected": false,
		"sq24_compared": false,
		"cs_mq02_02_done": false,
		"riverside_lead_recorded": false,
		"cs_mq02_03_done": false,
		"mq2_completed": false,
		"sq1_bayanihan_done": false,
	}


static func _default_mq3_state() -> Dictionary:
	return {
		"sq31_complete": false,
		"guide_met": false,
		"cs_mq03_01_done": false,
		"guide_waypoint_index": 0,
		"guide_route_complete": false,
		"inspected_survey_ids": [],
		"sq33_compared": false,
		"cs_mq03_02_done": false,
		"survey_anomaly_recorded": false,
		"cs_mq03_03_done": false,
		"mq3_completed": false,
		"sq2_lola_garden_done": false,
	}


static func _default_mq4_state() -> Dictionary:
	return {
		"sq41_corn_planted": false,
		"cs_mq04_01_done": false,
		"account_dario": false,
		"account_ramil": false,
		"public_notice_inspected": false,
		"sq41_complete": false,
		"cs_mq04_02_done": false,
		"nico_partial_testimony_recorded": false,
		"vehicle_log_inspected": false,
		"witness_ramon_recorded": false,
		"sq43_compared": false,
		"cs_mq04_03_done": false,
		"corroboration_ready": false,
		"cs_mq04_04_done": false,
		"abduction_corroborated": false,
		"mq4_completed": false,
		"sq3_benjie_delivery_done": false,
	}


static func _default_mq5_state() -> Dictionary:
	return {
		"mq4_handoff_ready": false,
		"kapitana_met": false,
		"cs_mq05_01_done": false,
		"sq51_reviewed_docs": [],
		"sq51_compared": false,
		"chavez_link_recorded": false,
		"sq52_reviewed_records": [],
		"sq52_records_verified": false,
		"cs_mq05_02_done": false,
		"probable_location_recorded": false,
		"sq53_report_submitted": false,
		"sq53_official_response_discussed": false,
		"cs_mq05_03_done": false,
		"mq5_completed": false,
		"readiness_unlocked": false,
		"sq4_authenticated_submitted": false,
		"sq5_protection_confirmed": false,
	}


static func _default_mq6_state() -> Dictionary:
	return {
		"mq6_available": false,
		"mq6_active": false,
		"mq6_completed": false,
		"checkpoint_created": false,
		"checkpoint_attempt_id": 0,
		"cs_mq06_01_done": false,
		"sq61_diagram_confirmed": false,
		"sq61_offices_reached": false,
		"sq62_room_identified": false,
		"sq62_elias_heard": false,
		"final_choice_id": "",
		"final_choice_class": "",
		"cs_mq06_02_done": false,
		"ending_eligibility": "",
		"eligibility_evaluated": false,
		"evaluation_count": 0,
		"deferred_ending_handoff_ready": false,
	}


func set_pending_cutscene(scene_id: String) -> int:
	var attempt := int(mq1_state.get("pending_cutscene_attempt", 0)) + 1
	mq1_state["pending_cutscene_id"] = scene_id
	mq1_state["pending_cutscene_attempt"] = attempt
	return attempt


func clear_pending_cutscene() -> void:
	mq1_state["pending_cutscene_id"] = ""


func get_mc_char_id() -> String:
	return "PAM-MC-FEMALE" if mc_gender == "female" else "PAM-MC-MALE"


func get_active_guide_id() -> String:
	# GDD Canonical Rule: Maya appears ONLY for male MC; Miko appears ONLY for female MC
	return "PAM-MIKO" if mc_gender == "female" else "PAM-MAYA"


func get_active_guide_name() -> String:
	return "Miko" if mc_gender == "female" else "Maya"


func get_active_young_mc_id() -> String:
	return "PAM-CUT-YOUNG-MC-FEMALE" if mc_gender == "female" else "PAM-CUT-YOUNG-MC-MALE"


func is_elias_rescued() -> bool:
	return is_good_ending_finalized()


func is_good_ending_finalized() -> bool:
	if not bool(InventoryManager.good_ending_unlocked):
		return false
	if canonical_ending == "bad":
		return false
	if not canonical_ending.is_empty():
		return canonical_ending == "good"
	return true


func finalize_good_ending() -> void:
	story_completed = true
	canonical_ending = "good"
	InventoryManager.good_ending_unlocked = true
	if QuestManager:
		QuestManager.complete_subquest("6.3")
	if WorldRouter:
		WorldRouter.discover_area("map01b_free_farm")
	ensure_map01b_state()


func finalize_bad_ending() -> void:
	story_completed = false
	canonical_ending = "bad"
	InventoryManager.good_ending_unlocked = false


func get_default_map01b_state() -> Dictionary:
	return {
		"plots": [],
		"facilities": {
			"chicken_coop": false,
			"duck_pen": false,
			"goat_shed": false,
			"sprinklers": false,
			"seed_maker": false,
			"storage_upgrade": false,
			"field_expansion_7": false,
			"field_expansion_8": false,
			"irrigation_upgrade": false,
			"small_decorations": false,
			"farmhouse_cosmetics": false,
		},
		"animals": {
			"chickens": 0,
			"ducks": 0,
			"goats": 0,
		},
		"animal_products_ready": {
			"eggs": 0,
			"duck_eggs": 0,
			"goat_milk": 0,
		},
		"orchard": [
			{"slot": 0, "species": "mango", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
			{"slot": 1, "species": "mango", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
			{"slot": 2, "species": "banana", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
			{"slot": 3, "species": "banana", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
			{"slot": 4, "species": "papaya", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
			{"slot": 5, "species": "papaya", "stage": 0, "watered_nights": 0, "watered": false, "mature": false, "planted": false, "fruit_ready": false},
		],
	}


func ensure_map01b_state() -> Dictionary:
	var def := get_default_map01b_state()
	if not (map01b_state is Dictionary) or map01b_state.is_empty():
		map01b_state = def
		return map01b_state
	for key: String in ["facilities", "animals", "animal_products_ready"]:
		var dsub := def[key] as Dictionary
		if not map01b_state.has(key) or not (map01b_state[key] is Dictionary):
			map01b_state[key] = dsub.duplicate(true)
		else:
			var cur := map01b_state[key] as Dictionary
			for sk: Variant in dsub.keys():
				if not cur.has(sk):
					cur[sk] = dsub[sk]
	if not map01b_state.has("plots") or not (map01b_state["plots"] is Array):
		map01b_state["plots"] = []
	if not map01b_state.has("orchard") or not (map01b_state["orchard"] is Array) or (map01b_state["orchard"] as Array).size() < 6:
		map01b_state["orchard"] = (def["orchard"] as Array).duplicate(true)
	return map01b_state


func advance_map01b_overnight() -> Dictionary:
	var st := ensure_map01b_state()
	var facs := st["facilities"] as Dictionary
	var has_sprinklers := bool(facs.get("sprinklers", false)) or bool(facs.get("irrigation_upgrade", false))
	var has_improved_irrig := bool(facs.get("irrigation_upgrade", false))
	var catalog := CropData.create_full_catalog()

	var crops_grown := 0
	var plots_arr := st["plots"] as Array
	for i: int in range(plots_arr.size()):
		var p := plots_arr[i] as Dictionary
		var crop_id := str(p.get("crop_id", ""))
		if not crop_id.is_empty() and not bool(p.get("mature", false)):
			var eff_watered := bool(p.get("watered", false)) or (has_sprinklers and bool(p.get("tilled", false)))
			if eff_watered:
				var cd: CropData = catalog.get(crop_id, null)
				if cd:
					var step := 2 if has_improved_irrig else 1
					p["watered_nights"] = int(p.get("watered_nights", 0)) + step
					crops_grown += 1
					if int(p["watered_nights"]) >= cd.watered_nights_to_mature:
						p["mature"] = true
		p["watered"] = has_sprinklers and bool(p.get("tilled", false))
		p["watered_today_xp"] = false
		plots_arr[i] = p

	var orchard_grown := 0
	var orchard_arr := st["orchard"] as Array
	for j: int in range(orchard_arr.size()):
		var t := orchard_arr[j] as Dictionary
		if not bool(t.get("planted", false)):
			continue
		if not bool(t.get("fruit_ready", false)):
			var nights := int(t.get("watered_nights", 0)) + 1
			t["watered_nights"] = nights
			if nights >= 3:
				t["stage"] = 3
				t["mature"] = true
				t["fruit_ready"] = true
				orchard_grown += 1
			elif nights == 2:
				t["stage"] = 2
			elif nights >= 1:
				t["stage"] = 1
		orchard_arr[j] = t

	var animals := st["animals"] as Dictionary
	var ready := st["animal_products_ready"] as Dictionary
	var ch_cnt := maxi(0, int(animals.get("chickens", 0))) if bool(facs.get("chicken_coop", false)) else 0
	var dk_cnt := maxi(0, int(animals.get("ducks", 0))) if bool(facs.get("duck_pen", false)) else 0
	var gt_cnt := maxi(0, int(animals.get("goats", 0))) if bool(facs.get("goat_shed", false)) else 0
	if ch_cnt > 0:
		ready["eggs"] = mini(12, int(ready.get("eggs", 0)) + ch_cnt)
	if dk_cnt > 0:
		ready["duck_eggs"] = mini(12, int(ready.get("duck_eggs", 0)) + dk_cnt)
	if gt_cnt > 0:
		ready["goat_milk"] = mini(12, int(ready.get("goat_milk", 0)) + gt_cnt)

	return {"crops_grown": crops_grown, "orchard_grown": orchard_grown, "products": ch_cnt + dk_cnt + gt_cnt}


func set_intro_part2_pending(pending: bool) -> void:
	intro_part2_pending = pending and not has_played_cutscene("CS_INTRO_02")


func is_intro_part2_pending() -> bool:
	return intro_part2_pending and not has_played_cutscene("CS_INTRO_02")


func get_mq1_clue_count() -> int:
	var n := 0
	if bool(mq1_state.get("clue_photo", false)): n += 1
	if bool(mq1_state.get("clue_desk", false)): n += 1
	if bool(mq1_state.get("clue_journal", false)): n += 1
	return n


func mark_cutscene_played(cutscene_id: String) -> void:
	if not cutscene_id.is_empty():
		played_cutscenes[cutscene_id] = true
		if cutscene_id == "cutscene_01" or cutscene_id == "CS_INTRO_01":
			prologue_completed = true
		elif cutscene_id == "CS_INTRO_02":
			intro_part2_pending = false
		elif cutscene_id == "CS_MQ01_ROSA_INTRO":
			mq1_state["rosa_intro_done"] = true
			npc_first_meetings["aling_rosa"] = true
			played_cutscenes["CS_INTRO_01"] = true


func has_played_cutscene(cutscene_id: String) -> bool:
	if (cutscene_id == "cutscene_01" or cutscene_id == "CS_INTRO_01") and prologue_completed:
		return true
	var cc := get_node_or_null("/root/CinematicCoordinator")
	if cc and cc.has_method("is_scene_completed") and bool(cc.call("is_scene_completed", cutscene_id)):
		return true
	return bool(played_cutscenes.get(cutscene_id, false))


func mark_npc_first_meeting(npc_key: String) -> void:
	if not npc_key.is_empty():
		npc_first_meetings[npc_key] = true


func has_met_npc(npc_key: String) -> bool:
	return bool(npc_first_meetings.get(npc_key, false))


func set_rescue_readiness_flag(flag_key: String, value: bool) -> bool:
	if not rescue_readiness.has(flag_key):
		return false
	if bool(rescue_readiness[flag_key]) == value:
		return false
	rescue_readiness[flag_key] = value
	rescue_readiness_changed.emit(flag_key, value)
	return true


func record_mq6_final_choice(choice_id: String, classification: String, attempt_id: int = 1) -> bool:
	var norm_class := classification.strip_edges().to_lower()
	if choice_id.strip_edges().is_empty() or not (norm_class in ["safe", "unsafe"]):
		return false
	mq6_final_choice = {
		"choice_id": choice_id.strip_edges(),
		"classification": norm_class,
		"attempt_id": maxi(1, attempt_id),
	}
	return true


func has_valid_mq6_final_choice() -> bool:
	var cid := str(mq6_final_choice.get("choice_id", ""))
	var cls := str(mq6_final_choice.get("classification", ""))
	return (not cid.is_empty()) and (cls in ["safe", "unsafe"])


func evaluate_mq6_branch(attempt_id: int = 1) -> Dictionary:
	## Evaluates the exact 16-combination truth table (B01–B16) once per attempt.
	## Stops at deferred ending handoff: NEVER plays endings or unlocks Free Farming here.
	if not has_valid_mq6_final_choice():
		return {
			"evaluated": false,
			"status": "pending_choice",
			"eligible_route": "",
		}
	var norm_attempt := maxi(1, attempt_id)
	if bool(mq6_branch_evaluation.get("evaluated", false)) and int(mq6_branch_evaluation.get("attempt_id", 0)) == norm_attempt:
		# Idempotent: return already-committed evaluation for this attempt without re-emitting
		return mq6_branch_evaluation.duplicate(true)

	var has_comm := bool(rescue_readiness.get("sq1_community_support", false))
	var has_ceo := bool(rescue_readiness.get("sq4_ceo_evidence", false))
	var has_backup := bool(rescue_readiness.get("sq5_rescue_backup", false))
	var is_safe := (str(mq6_final_choice.get("classification", "")) == "safe")

	var route := "good" if (has_comm and has_ceo and has_backup and is_safe) else "bad"
	mq6_branch_evaluation = {
		"evaluated": true,
		"attempt_id": norm_attempt,
		"eligible_route": route,
	}
	mq6_branch_evaluated.emit(route, norm_attempt)
	return mq6_branch_evaluation.duplicate(true)


func set_protagonist(gender: String, custom_name: String = "") -> void:
	var norm_gender := "female" if gender.to_lower() == "female" else "male"
	var changed_gender := (norm_gender != mc_gender)
	mc_gender = norm_gender
	if not custom_name.strip_edges().is_empty():
		mc_name = custom_name.strip_edges()
	elif changed_gender and (mc_name == "Marco" or mc_name == "Lia"):
		mc_name = "Lia" if mc_gender == "female" else "Marco"
	has_chosen_protagonist = true
	protagonist_changed.emit(mc_gender, mc_name)
	if changed_gender:
		guide_changed.emit(get_active_guide_id())


func record_npc_state(npc_key: String, area_id: String, pos: Vector2, facing: String, state_name: String, schedule_phase: String) -> void:
	npc_runtime_state[npc_key] = {
		"area_id": area_id,
		"x": snappedf(pos.x, 0.1),
		"y": snappedf(pos.y, 0.1),
		"facing": facing,
		"state": state_name,
		"phase": schedule_phase,
	}


func get_npc_saved_state(npc_key: String, current_area_id: String, current_phase: String) -> Dictionary:
	if not npc_runtime_state.has(npc_key):
		return {}
	var rec: Dictionary = npc_runtime_state[npc_key] as Dictionary
	if str(rec.get("area_id", "")) == current_area_id and str(rec.get("phase", "")) == current_phase:
		return rec
	return {}


func serialize_all(player_node: Node2D = null) -> Dictionary:
	var inv_items := {}
	if InventoryManager:
		inv_items = InventoryManager.items.duplicate(true)
	var p_pos := {"x": 368.0, "y": 224.0, "facing": "down"}
	if player_node and is_instance_valid(player_node):
		p_pos = {
			"x": snappedf(player_node.global_position.x, 0.1),
			"y": snappedf(player_node.global_position.y, 0.1),
			"facing": str(player_node.get("facing")) if player_node.get("facing") != null else "down",
		}
	var cc := get_node_or_null("/root/CinematicCoordinator")
	var cin_data: Dictionary = cc.call("serialize") as Dictionary if (cc and cc.has_method("serialize")) else {}
	var q_data: Dictionary = QuestManager.serialize() if QuestManager.has_method("serialize") else {
		"current_subquest_id": QuestManager.current_subquest_id,
		"completed_subquests": QuestManager.completed_subquests.duplicate(true),
	}
	_save_counter += 1
	return {
		"schema_version": SCHEMA_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"save_seq": _save_counter,
		"mc_gender": mc_gender,
		"mc_name": mc_name,
		"has_chosen_protagonist": has_chosen_protagonist,
		"prologue_completed": prologue_completed,
		"intro_part2_pending": intro_part2_pending,
		"story_completed": story_completed,
		"canonical_ending": canonical_ending,
		"map01b_state": ensure_map01b_state().duplicate(true),
		"played_cutscenes": played_cutscenes.duplicate(true),
		"cinematics": cin_data,
		"area_id": WorldRouter.current_area_id,
		"player": p_pos,
		"time": {
			"day": TimeManager.current_day,
			"minutes": TimeManager.current_minutes,
		},
		"inventory": {
			"pesos": InventoryManager.pesos,
			"farming_xp": InventoryManager.farming_xp,
			"farming_level": InventoryManager.farming_level,
			"selected_slot": InventoryManager.selected_slot,
			"items": inv_items,
			"evidence": InventoryManager.evidence.duplicate(true),
			"good_ending_unlocked": InventoryManager.good_ending_unlocked,
			"tool_tiers": InventoryManager.tool_tiers.duplicate(true),
		},
		"quests": q_data,
		"discovered_areas": WorldRouter.discovered_areas.duplicate(),
		"solved_deductions": solved_deductions.duplicate(),
		"npc_first_meetings": npc_first_meetings.duplicate(true),
		"farm_plots": WorldRouter.pending_farm_plots.duplicate(true),
		"rescue_readiness": rescue_readiness.duplicate(true),
		"mq6_final_choice": mq6_final_choice.duplicate(true),
		"mq6_branch_evaluation": mq6_branch_evaluation.duplicate(true),
		"quest_overrides": quest_overrides.duplicate(true),
		"npc_friendship": npc_friendship.duplicate(true),
		"npc_runtime_state": npc_runtime_state.duplicate(true),
		"mq1_state": mq1_state.duplicate(true),
		"mq2_state": mq2_state.duplicate(true),
		"mq3_state": mq3_state.duplicate(true),
		"mq4_state": mq4_state.duplicate(true),
		"mq5_state": mq5_state.duplicate(true),
		"mq6_state": mq6_state.duplicate(true),
	}


func save_game(is_checkpoint: bool = false, player_node: Node2D = null, path_override: String = "") -> bool:
	var target_path := path_override if not path_override.is_empty() else (CHECKPOINT_PATH if is_checkpoint else SAVE_PATH)
	var payload := serialize_all(player_node)
	var f := FileAccess.open(target_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return true


func load_game(from_checkpoint: bool = false, path_override: String = "", travel_to_saved_area: bool = true) -> bool:
	var target_path := path_override if not path_override.is_empty() else (CHECKPOINT_PATH if from_checkpoint else SAVE_PATH)
	if not FileAccess.file_exists(target_path):
		return false
	var raw := FileAccess.get_file_as_string(target_path)
	var data: Variant = JSON.parse_string(raw)
	if not (data is Dictionary):
		return false
	return apply_serialized_state(data as Dictionary, travel_to_saved_area)


func apply_serialized_state(data: Dictionary, travel_to_saved_area: bool = true) -> bool:
	if int(data.get("schema_version", 0)) < 1:
		return false
	mc_gender = "female" if str(data.get("mc_gender", "male")) == "female" else "male"
	mc_name = str(data.get("mc_name", "Lia" if mc_gender == "female" else "Marco"))
	has_chosen_protagonist = bool(data.get("has_chosen_protagonist", true))
	prologue_completed = bool(data.get("prologue_completed", false))
	canonical_ending = str(data.get("canonical_ending", ""))
	story_completed = bool(data.get("story_completed", false))
	played_cutscenes = (data.get("played_cutscenes", {}) as Dictionary).duplicate(true) if (data.get("played_cutscenes", null) is Dictionary) else {}
	intro_part2_pending = bool(data.get("intro_part2_pending", false)) and not bool(played_cutscenes.get("CS_INTRO_02", false))

	var tm_d: Dictionary = data.get("time", {}) as Dictionary
	var loaded_day := maxi(1, int(tm_d.get("day", 1)))
	var loaded_min := clampf(float(tm_d.get("minutes", 360.0)), 0.0, 1439.9)
	if TimeManager.has_method("set_time"):
		TimeManager.set_time(loaded_day, loaded_min, true)
	else:
		TimeManager.current_day = loaded_day
		TimeManager.current_minutes = loaded_min
		TimeManager.minute_changed.emit(TimeManager.current_day, int(TimeManager.current_minutes) / 60, int(TimeManager.current_minutes) % 60)
		TimeManager.phase_changed.emit(TimeManager.get_phase_name())

	var inv_d: Dictionary = data.get("inventory", {}) as Dictionary
	if not inv_d.is_empty():
		InventoryManager.pesos = int(inv_d.get("pesos", 120))
		InventoryManager.farming_xp = int(inv_d.get("farming_xp", 0))
		InventoryManager.farming_level = int(inv_d.get("farming_level", 1))
		InventoryManager.selected_slot = int(inv_d.get("selected_slot", 0))
		if inv_d.has("items") and inv_d["items"] is Dictionary:
			InventoryManager.items = (inv_d["items"] as Dictionary).duplicate(true)
		elif inv_d.has("counts") and inv_d["counts"] is Dictionary:
			InventoryManager.items = (inv_d["counts"] as Dictionary).duplicate(true)
		if inv_d.has("evidence") and inv_d["evidence"] is Dictionary:
			InventoryManager.evidence = (inv_d["evidence"] as Dictionary).duplicate(true)
		InventoryManager.good_ending_unlocked = bool(inv_d.get("good_ending_unlocked", false)) and (canonical_ending != "bad")
		if canonical_ending.is_empty() and InventoryManager.good_ending_unlocked:
			canonical_ending = "good"
			story_completed = true
		elif canonical_ending == "bad":
			InventoryManager.good_ending_unlocked = false
			story_completed = false
		if inv_d.has("tool_tiers") and inv_d["tool_tiers"] is Dictionary:
			InventoryManager.tool_tiers = (inv_d["tool_tiers"] as Dictionary).duplicate(true)
		InventoryManager.inventory_changed.emit()

	if data.has("map01b_state") and data["map01b_state"] is Dictionary:
		map01b_state = (data["map01b_state"] as Dictionary).duplicate(true)
	else:
		map01b_state = get_default_map01b_state()
	ensure_map01b_state()

	# Restore QuestManager BEFORE discovered_areas so map gate checks use authoritative progression
	var q_d: Dictionary = data.get("quests", {}) as Dictionary
	if QuestManager.has_method("deserialize"):
		QuestManager.deserialize(q_d)
	else:
		if q_d.has("current_subquest_id"):
			QuestManager.current_subquest_id = str(q_d.get("current_subquest_id", "1.1"))
		if q_d.has("completed_subquests") and q_d["completed_subquests"] is Dictionary:
			QuestManager.completed_subquests = (q_d["completed_subquests"] as Dictionary).duplicate(true)
			QuestManager.quest_updated.emit("")

	# Restore CinematicCoordinator state
	var cc := get_node_or_null("/root/CinematicCoordinator")
	if cc and cc.has_method("deserialize"):
		var cin_d: Dictionary = data.get("cinematics", {}) as Dictionary
		if cin_d.is_empty() and prologue_completed:
			cin_d = {"completed_scenes": {"CS_INTRO_01": true}}
		cc.call("deserialize", cin_d)

	if data.has("discovered_areas") and data["discovered_areas"] is Array:
		WorldRouter.discovered_areas.clear()
		for da: Variant in data["discovered_areas"] as Array:
			WorldRouter.discover_area(str(da))
		if not WorldRouter.discovered_areas.has("map01a_farm"):
			WorldRouter.discovered_areas.append("map01a_farm")

	solved_deductions.clear()
	if data.has("solved_deductions") and data["solved_deductions"] is Array:
		for sd: Variant in data["solved_deductions"] as Array:
			var s := str(sd)
			if not s.is_empty() and not solved_deductions.has(s):
				solved_deductions.append(s)

	npc_first_meetings = (data.get("npc_first_meetings", {}) as Dictionary).duplicate(true) if (data.get("npc_first_meetings", null) is Dictionary) else {}

	if data.has("farm_plots") and data["farm_plots"] is Array:
		WorldRouter.pending_farm_plots = (data["farm_plots"] as Array).duplicate(true)
	if data.has("rescue_readiness") and data["rescue_readiness"] is Dictionary:
		rescue_readiness = (data["rescue_readiness"] as Dictionary).duplicate(true)
	if data.has("mq6_final_choice") and data["mq6_final_choice"] is Dictionary:
		mq6_final_choice = (data["mq6_final_choice"] as Dictionary).duplicate(true)
	else:
		mq6_final_choice = {"choice_id": "", "classification": "", "attempt_id": 0}
	if data.has("mq6_branch_evaluation") and data["mq6_branch_evaluation"] is Dictionary:
		mq6_branch_evaluation = (data["mq6_branch_evaluation"] as Dictionary).duplicate(true)
	else:
		mq6_branch_evaluation = {"evaluated": false, "attempt_id": 0, "eligible_route": ""}

	if data.has("quest_overrides") and data["quest_overrides"] is Dictionary:
		quest_overrides = (data["quest_overrides"] as Dictionary).duplicate(true)
	if data.has("npc_friendship") and data["npc_friendship"] is Dictionary:
		npc_friendship = (data["npc_friendship"] as Dictionary).duplicate(true)
	if data.has("npc_runtime_state") and data["npc_runtime_state"] is Dictionary:
		npc_runtime_state = (data["npc_runtime_state"] as Dictionary).duplicate(true)
	mq1_state = _default_mq1_state()
	if data.has("mq1_state") and data["mq1_state"] is Dictionary:
		for k: Variant in (data["mq1_state"] as Dictionary).keys():
			mq1_state[k] = (data["mq1_state"] as Dictionary)[k]
	mq2_state = _default_mq2_state()
	if data.has("mq2_state") and data["mq2_state"] is Dictionary:
		for k: Variant in (data["mq2_state"] as Dictionary).keys():
			mq2_state[k] = (data["mq2_state"] as Dictionary)[k]
	mq3_state = _default_mq3_state()
	if data.has("mq3_state") and data["mq3_state"] is Dictionary:
		for k: Variant in (data["mq3_state"] as Dictionary).keys():
			mq3_state[k] = (data["mq3_state"] as Dictionary)[k]
	mq4_state = _default_mq4_state()
	if data.has("mq4_state") and data["mq4_state"] is Dictionary:
		for k: Variant in (data["mq4_state"] as Dictionary).keys():
			mq4_state[k] = (data["mq4_state"] as Dictionary)[k]
	mq5_state = _default_mq5_state()
	if data.has("mq5_state") and data["mq5_state"] is Dictionary:
		for k: Variant in (data["mq5_state"] as Dictionary).keys():
			mq5_state[k] = (data["mq5_state"] as Dictionary)[k]
	mq6_state = _default_mq6_state()
	if data.has("mq6_state") and data["mq6_state"] is Dictionary:
		for k: Variant in (data["mq6_state"] as Dictionary).keys():
			mq6_state[k] = (data["mq6_state"] as Dictionary)[k]

	if data.has("player") and data["player"] is Dictionary:
		_deferred_player_restore = (data["player"] as Dictionary).duplicate(true)
		_deferred_player_restore["area_id"] = str(data.get("area_id", ""))

	protagonist_changed.emit(mc_gender, mc_name)
	guide_changed.emit(get_active_guide_id())
	state_loaded.emit()

	var saved_area := str(data.get("area_id", ""))
	last_loaded_area_id = saved_area if (not saved_area.is_empty() and WorldRouter.AREAS.has(saved_area)) else "map01a_farm"
	if travel_to_saved_area and not saved_area.is_empty() and WorldRouter.AREAS.has(saved_area):
		if WorldRouter.is_area_unlocked(saved_area):
			WorldRouter.travel_to(saved_area, "restored_save")
		else:
			# Safety: never restore player into an unauthorized locked area
			WorldRouter.travel_to("map01a_farm", "default")
	return true


func consume_deferred_player_restore() -> Dictionary:
	var d := _deferred_player_restore.duplicate(true)
	_deferred_player_restore.clear()
	return d


func has_save_file() -> bool:
	for sp: String in SAVE_SLOTS:
		if FileAccess.file_exists(sp):
			return true
	return false


func save_to_slot(slot_idx: int, player_node: Node2D = null) -> bool:
	var idx := clampi(slot_idx, 0, SAVE_SLOTS.size() - 1)
	active_save_slot = idx
	return save_game(false, player_node, SAVE_SLOTS[idx])


var last_loaded_area_id: String = "map01a_farm"


func load_from_slot(slot_idx: int, travel_to_saved_area: bool = true) -> bool:
	var idx := clampi(slot_idx, 0, SAVE_SLOTS.size() - 1)
	active_save_slot = idx
	return load_game(false, SAVE_SLOTS[idx], travel_to_saved_area)


func load_from_slot_featured(
	slot_idx: int,
	title_prefix: String = "Resuming Journey",
	time_tint: Color = Color.WHITE,
	logo_elapsed: float = 0.0
) -> bool:
	if WorldRouter.is_transitioning():
		return false
	var ok := load_from_slot(slot_idx, false)
	if not ok:
		return false
	var target_area := last_loaded_area_id
	var spawn_tag := "restored_save"
	if target_area.is_empty() or not WorldRouter.AREAS.has(target_area) or not WorldRouter.is_area_unlocked(target_area):
		target_area = "map01a_farm"
		spawn_tag = "default"
	var clean_name := WorldRouter.get_clean_area_label(target_area)
	var banner := "%s — %s" % [title_prefix, clean_name]
	WorldRouter.travel_to_featured(target_area, spawn_tag, banner, time_tint, logo_elapsed)
	return true


func delete_save_slot(slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx >= SAVE_SLOTS.size():
		return false
	var target_path: String = SAVE_SLOTS[slot_idx]
	if not FileAccess.file_exists(target_path):
		return false
	var abs_path := ProjectSettings.globalize_path(target_path)
	var err := DirAccess.remove_absolute(abs_path)
	if err != OK:
		var udir := DirAccess.open("user://")
		if udir != null:
			err = udir.remove(target_path.get_file())
	if FileAccess.file_exists(target_path):
		return false
	if active_save_slot == slot_idx:
		active_save_slot = get_most_recent_slot_index() if has_save_file() else 0
	return true


func get_story_slot_metadata(slot_idx: int) -> Dictionary:
	var idx := clampi(slot_idx, 0, SAVE_SLOTS.size() - 1)
	return get_slot_metadata(false, SAVE_SLOTS[idx])


func get_most_recent_slot_index() -> int:
	var best_idx := 0
	var best_time := -1
	var best_seq := -1
	for i in range(SAVE_SLOTS.size()):
		var sp := SAVE_SLOTS[i]
		if FileAccess.file_exists(sp):
			var mt := int(FileAccess.get_modified_time(sp))
			var seq := 0
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(sp))
			if parsed is Dictionary:
				seq = int((parsed as Dictionary).get("save_seq", 0))
			if mt > best_time or (mt == best_time and seq > best_seq):
				best_time = mt
				best_seq = seq
				best_idx = i
	return best_idx


func has_checkpoint_file() -> bool:
	return FileAccess.file_exists(CHECKPOINT_PATH)


func try_link_evidence(ev_a: String, ev_b: String) -> Dictionary:
	if ev_a.is_empty() or ev_b.is_empty() or ev_a == ev_b:
		return {"matched": false, "already_solved": false, "summary": "Select two different evidence records to link."}
	for rec: Dictionary in EVIDENCE_CONTRADICTIONS:
		var pair := rec["pair"] as Array
		if pair.has(ev_a) and pair.has(ev_b):
			var ded_id := str(rec["id"])
			var already := solved_deductions.has(ded_id)
			if not already:
				solved_deductions.append(ded_id)
				deduction_solved.emit(ded_id, str(rec["title"]))
			return {
				"matched": true,
				"already_solved": already,
				"id": ded_id,
				"title": str(rec["title"]),
				"summary": str(rec["summary"]),
			}
	return {"matched": false, "already_solved": false, "summary": "These clues do not contradict yet. Compare dates, acreage, or delivery records!"}


func get_rescue_readiness_count() -> int:
	var n := 0
	for k: Variant in rescue_readiness.keys():
		if bool(rescue_readiness[k]):
			n += 1
	return n


func get_slot_metadata(is_checkpoint: bool = false, path_override: String = "") -> Dictionary:
	var target_path := path_override if not path_override.is_empty() else (CHECKPOINT_PATH if is_checkpoint else SAVE_PATH)
	if not FileAccess.file_exists(target_path):
		return {"exists": false, "valid": false, "is_checkpoint": is_checkpoint, "path": target_path}
	var raw := FileAccess.get_file_as_string(target_path)
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary) or int((parsed as Dictionary).get("schema_version", 0)) < 1:
		return {"exists": true, "valid": false, "is_checkpoint": is_checkpoint, "path": target_path, "error": "Corrupted or incompatible save record"}
	var d := parsed as Dictionary
	var inv_d := d.get("inventory", {}) as Dictionary
	var tm_d := d.get("time", {}) as Dictionary
	var area_id := str(d.get("area_id", "map01a_farm"))
	var area_title := str((WorldRouter.AREAS.get(area_id, {}) as Dictionary).get("title", area_id))
	return {
		"exists": true,
		"valid": true,
		"is_checkpoint": is_checkpoint,
		"path": target_path,
		"saved_at": str(d.get("saved_at", "")),
		"mc_gender": str(d.get("mc_gender", "male")),
		"mc_name": str(d.get("mc_name", "Marco")),
		"day": int(tm_d.get("day", 1)),
		"minutes": float(tm_d.get("minutes", 360.0)),
		"area_id": area_id,
		"area_title": area_title,
		"pesos": int(inv_d.get("pesos", 120)),
		"farming_level": int(inv_d.get("farming_level", 1)),
		"evidence_count": (inv_d.get("evidence", {}) as Dictionary).size(),
	}


func start_fresh_game(gender: String, custom_name: String) -> void:
	set_protagonist(gender, custom_name)
	prologue_completed = false
	intro_part2_pending = false
	story_completed = false
	canonical_ending = ""
	map01b_state = get_default_map01b_state()
	played_cutscenes.clear()
	npc_first_meetings.clear()
	rescue_readiness = {"sq1_community_support": false, "sq4_ceo_evidence": false, "sq5_rescue_backup": false}
	mq6_final_choice = {"choice_id": "", "classification": "", "attempt_id": 0}
	mq6_branch_evaluation = {"evaluated": false, "attempt_id": 0, "eligible_route": ""}
	quest_overrides = {
		"mq1_rosa_visit_done": false,
		"mq3_guide_active": false,
		"mq3_guide_waypoint": 0,
		"mq4_nico_safe_testimony": false,
		"mq5_official_response_ready": false,
		"mq6_active": false,
	}
	npc_friendship = {"guide": 0, "barangay": 0, "benjie": 0}
	npc_runtime_state.clear()
	solved_deductions.clear()
	_deferred_player_restore.clear()
	mq1_state = _default_mq1_state()
	mq2_state = _default_mq2_state()
	mq3_state = _default_mq3_state()
	mq4_state = _default_mq4_state()
	mq5_state = _default_mq5_state()
	mq6_state = _default_mq6_state()
	TimeManager.remove_pause_reason("mq6_mission")

	InventoryManager.pesos = 120
	InventoryManager.farming_level = 1
	InventoryManager.farming_xp = 0
	InventoryManager.good_ending_unlocked = false
	InventoryManager.selected_slot = 0
	InventoryManager.tool_tiers = {"hoe": 1, "watering_can": 1, "sickle": 1}
	InventoryManager.items = {
		"seed_pechay": 8,
		"seed_tomato": 4,
		"seed_eggplant": 3,
		"seed_corn": 3,
		"seed_rice": 3,
		"wood": 0,
	}
	InventoryManager.evidence.clear()
	InventoryManager.inventory_changed.emit()

	QuestManager.reset_for_new_game()
	WorldRouter.reset_for_new_game()

	var cc := get_node_or_null("/root/CinematicCoordinator")
	if cc and cc.has_method("reset_for_new_game"):
		cc.call("reset_for_new_game")
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("reset_for_new_game"):
		am.call("reset_for_new_game")


func setup_mq2_preview_handoff(gender: String = "male", custom_name: String = "") -> void:
	## Preview launcher helper: seeds verified MQ1-complete state for MQ2 previews.
	var resolved_name := custom_name if not custom_name.strip_edges().is_empty() else ("Lia" if gender == "female" else "Marco")
	start_fresh_game(gender, resolved_name)
	prologue_completed = true
	for cs_id: String in ["cutscene_01", "CS_INTRO_01", "CS_INTRO_02", "CS_MQ01_ROSA_INTRO", "CS_MQ01_02", "CS_MQ01_03"]:
		played_cutscenes[cs_id] = true
	mq1_state["interior_entered"] = true
	mq1_state["clue_photo"] = true
	mq1_state["clue_desk"] = true
	mq1_state["clue_journal"] = true
	mq1_state["cleared_debris_ids"] = QuestManager.MQ1_STARTER_DEBRIS_IDS.duplicate()
	mq1_state["fence_repaired"] = true
	mq1_state["rosa_intro_done"] = true
	mq1_state["rosa_met"] = true
	mq1_state["cs_mq01_02_done"] = true
	mq1_state["cs_mq01_03_done"] = true
	mq1_state["mq1_completed"] = true
	quest_overrides["mq1_rosa_visit_done"] = true
	for sq_id: String in ["1.1", "1.2", "1.3", "1.4"]:
		QuestManager.completed_subquests[sq_id] = true
	QuestManager.completed_chapters["1"] = true
	QuestManager.current_subquest_id = "2.1"
	InventoryManager.log_evidence("ev_elias_journal", "Elias's Farm Journal", "Elias documented coercive NewDawn land pressure and a troubling meeting before disappearing.")
	for aid: String in ["map01a_farm", "map01a_interior", "map02_barangay", "map02_barangay_interior"]:
		WorldRouter.discover_area(aid)
	TimeManager.set_time(2, 510.0, true)
	QuestManager.quest_updated.emit("2.1")


func setup_mq3_preview_handoff(gender: String = "male", custom_name: String = "") -> void:
	## Preview launcher helper: seeds verified MQ1-MQ2 complete state for MQ3 previews.
	setup_mq2_preview_handoff(gender, custom_name)
	for cs_id: String in ["CS_MQ02_01", "CS_MQ02_02", "CS_MQ02_03"]:
		played_cutscenes[cs_id] = true
	for sq_id: String in ["2.1", "2.2", "2.3", "2.4"]:
		QuestManager.completed_subquests[sq_id] = true
	QuestManager.completed_chapters["2"] = true
	QuestManager.current_subquest_id = "3.1"
	mq2_state["starter_pechay_harvested"] = 3
	mq2_state["sq21_complete"] = true
	mq2_state["cs_mq02_01_done"] = true
	mq2_state["met_nestor"] = true
	mq2_state["met_nelson"] = true
	mq2_state["sold_pechay"] = true
	mq2_state["bought_item"] = true
	mq2_state["sq22_complete"] = true
	mq2_state["met_arturo"] = true
	mq2_state["met_junjun"] = true
	mq2_state["toolshed_repaired"] = true
	mq2_state["account_tomas"] = true
	mq2_state["account_supporter"] = true
	mq2_state["account_rosa"] = true
	mq2_state["meeting_reference_inspected"] = true
	mq2_state["sq24_compared"] = true
	mq2_state["cs_mq02_02_done"] = true
	mq2_state["riverside_lead_recorded"] = true
	mq2_state["cs_mq02_03_done"] = true
	mq2_state["mq2_completed"] = true
	InventoryManager.log_evidence("ev_barangay_meeting_ref", "Barangay Meeting Reference", "Meeting reference documenting community discussion on NewDawn's riverside survey boundary.")
	InventoryManager.log_evidence("ev_barangay_land_records", "Barangay Boundary Blueprint", "Original barangay deed plat showing ancestral farmland boundaries along the riverside.")
	InventoryManager.log_evidence("ev_riverside_lead", "Riverside Survey Lead", "Aling Rosa and Mang Tomas point toward the riverside survey markers Elias was checking.")
	WorldRouter.discover_area("map03_riverside")
	TimeManager.set_time(4, 510.0, true)
	QuestManager.quest_updated.emit("3.1")


func setup_mq4_preview_handoff(gender: String = "male", custom_name: String = "") -> void:
	## Preview launcher helper: seeds verified MQ1-MQ3 complete state for MQ4 previews.
	setup_mq3_preview_handoff(gender, custom_name)
	for cs_id: String in ["CS_MQ03_01", "CS_MQ03_02", "CS_MQ03_03"]:
		played_cutscenes[cs_id] = true
	for sq_id: String in ["3.1", "3.2", "3.3"]:
		QuestManager.completed_subquests[sq_id] = true
	QuestManager.completed_chapters["3"] = true
	QuestManager.current_subquest_id = "4.1"
	mq3_state["sq31_complete"] = true
	mq3_state["guide_met"] = true
	mq3_state["cs_mq03_01_done"] = true
	mq3_state["guide_waypoint_index"] = 3
	mq3_state["guide_route_complete"] = true
	mq3_state["inspected_survey_ids"] = ["ev_survey_marker_1", "ev_survey_marker_2", "ev_survey_marker_3"]
	mq3_state["sq33_compared"] = true
	mq3_state["cs_mq03_02_done"] = true
	mq3_state["survey_anomaly_recorded"] = true
	mq3_state["cs_mq03_03_done"] = true
	mq3_state["mq3_completed"] = true
	InventoryManager.log_evidence("ev_survey_marker_1", "Riverside Survey Marker (Δ-01)", "NewDawn survey monument intersecting ancestral farmland.")
	InventoryManager.log_evidence("ev_survey_marker_2", "Forest Trail Survey Marker (Δ-02)", "Second concrete marker hidden past the northwestern bamboo grove along the upper river bend.")
	InventoryManager.log_evidence("ev_survey_marker_3", "Distant Survey Marker (Δ-03)", "Third eastern survey stake marking the NewDawn Development Site perimeter approach toward MAP 04.")
	InventoryManager.log_evidence("ev_riverside_survey_anomaly", "Riverside Survey Anomaly", "All three Δ survey markers align with the barangay meeting notice, indicating an unexplained survey encroachment near the river.")
	WorldRouter.discover_area("map04_newdawn")
	TimeManager.set_time(5, 510.0, true)
	QuestManager.quest_updated.emit("4.1")


func setup_mq5_preview_handoff(
	gender: String = "male",
	custom_name: String = "",
	sq1_community: bool = false,
	sq4_ceo: bool = false,
	sq5_backup: bool = false
) -> void:
	## Preview launcher helper: seeds MQ1-MQ4 completed handoff state for MQ5 preview scenes.
	var resolved_name := custom_name if not custom_name.strip_edges().is_empty() else ("Lia" if gender == "female" else "Marco")
	start_fresh_game(gender, resolved_name)
	prologue_completed = true
	for cs_id: String in [
		"cutscene_01", "CS_INTRO_01", "CS_INTRO_02", "CS_MQ01_ROSA_INTRO",
		"CS_MQ01_02", "CS_MQ01_03",
		"CS_MQ02_01", "CS_MQ02_02", "CS_MQ02_03",
		"CS_MQ03_01", "CS_MQ03_02", "CS_MQ03_03",
		"CS_MQ04_01", "CS_MQ04_02", "CS_MQ04_03", "CS_MQ04_04",
	]:
		played_cutscenes[cs_id] = true

	mq1_state["interior_entered"] = true
	mq1_state["clue_photo"] = true
	mq1_state["clue_desk"] = true
	mq1_state["clue_journal"] = true
	mq1_state["fence_repaired"] = true
	mq1_state["rosa_intro_done"] = true
	mq1_state["rosa_met"] = true
	mq1_state["cs_mq01_02_done"] = true
	mq1_state["cs_mq01_03_done"] = true
	mq1_state["mq1_completed"] = true

	for sq_id: String in ["1.1", "1.2", "1.3", "1.4", "2.1", "2.2", "2.3", "2.4", "3.1", "3.2", "3.3", "4.1", "4.2", "4.3"]:
		QuestManager.completed_subquests[sq_id] = true
	for ch in range(1, 5):
		QuestManager.completed_chapters[str(ch)] = true
	QuestManager.current_subquest_id = "5.1"

	mq5_state = _default_mq5_state()
	mq5_state["mq4_handoff_ready"] = true
	mq5_state["sq4_authenticated_submitted"] = sq4_ceo
	mq5_state["sq5_protection_confirmed"] = sq5_backup
	mq6_state = _default_mq6_state()

	rescue_readiness = {
		"sq1_community_support": sq1_community,
		"sq4_ceo_evidence": sq4_ceo,
		"sq5_rescue_backup": sq5_backup,
	}
	quest_overrides["mq1_rosa_visit_done"] = true
	quest_overrides["mq4_nico_safe_testimony"] = true

	InventoryManager.log_evidence("ev_elias_journal", "Elias's Farm Journal", "Elias documented coercive NewDawn land pressure and a troubling meeting before disappearing.")
	InventoryManager.log_evidence("ev_barangay_land_records", "Barangay Boundary Blueprint", "Original barangay deed plat showing ancestral farmland boundaries along the riverside.")
	InventoryManager.log_evidence("ev_survey_marker_1", "Riverside Survey Marker (Δ-01)", "NewDawn survey monument intersecting ancestral farmland.")
	InventoryManager.log_evidence("ev_newdawn_permit_notice", "NewDawn Public Development Notice", "Public notice for Project NDD-04 filed under municipal development permit.")
	InventoryManager.log_evidence("ev_nico_abduction_testimony", "Nico Reyes Safe Testimony", "Nico witnessed NewDawn-affiliated guards forcing Elias into a white company vehicle.")
	InventoryManager.log_evidence("ev_newdawn_vehicle_log", "Supplier & Vehicle Log (NDD-SVR-021)", "Independent vehicle log linking Cargo Truck NDD-7390 and white service pickups to the night Elias vanished.")

	for aid: String in ["map01a_farm", "map01a_interior", "map02_barangay", "map02_barangay_interior", "map03_riverside", "map04_newdawn"]:
		WorldRouter.discover_area(aid)
	TimeManager.set_time(6, 540.0, true)
	QuestManager.quest_updated.emit("5.1")


func setup_mq6_preview_handoff(
	gender: String = "male",
	custom_name: String = "",
	sq1_community: bool = true,
	sq4_ceo: bool = true,
	sq5_backup: bool = true
) -> void:
	## Preview launcher helper: seeds MQ5-completed readiness handoff for MQ6 & Ending preview scenes.
	setup_mq5_preview_handoff(gender, custom_name, sq1_community, sq4_ceo, sq5_backup)
	for cs_id: String in ["CS_MQ05_01", "CS_MQ05_02", "CS_MQ05_03"]:
		played_cutscenes[cs_id] = true
	InventoryManager.log_evidence(
		"ev_chavez_intermediary_link",
		"Authenticated Land Correspondence Link",
		"Barangay Hall correspondence connects NewDawn's local land dealings to Mr. Chavez through intermediaries."
	)
	InventoryManager.log_evidence(
		"ev_probable_annex_location",
		"Probable Location: NewDawn Restricted Annex",
		"Delivery designation NDD-SVR-021 and annex supply records indicate a probable holding location at NewDawn's Restricted Annex pending official verification."
	)
	for sq_id: String in ["5.1", "5.2", "5.3"]:
		QuestManager.completed_subquests[sq_id] = true
	QuestManager.completed_chapters["5"] = true
	QuestManager.mq6_available = true
	QuestManager.mq6_started = false
	QuestManager.current_subquest_id = "5.3"
	mq5_state["kapitana_met"] = true
	mq5_state["cs_mq05_01_done"] = true
	mq5_state["sq51_reviewed_docs"] = ["doc_correspondence_chavez_a", "doc_correspondence_intermediary_b"]
	mq5_state["sq51_compared"] = true
	mq5_state["chavez_link_recorded"] = true
	mq5_state["sq52_reviewed_records"] = ["rec_delivery_ndd_svr_021", "rec_annex_blueprint"]
	mq5_state["sq52_records_verified"] = true
	mq5_state["cs_mq05_02_done"] = true
	mq5_state["probable_location_recorded"] = true
	mq5_state["sq53_report_submitted"] = true
	mq5_state["sq53_official_response_discussed"] = true
	mq5_state["cs_mq05_03_done"] = true
	mq5_state["mq5_completed"] = true
	mq5_state["readiness_unlocked"] = true
	quest_overrides["mq5_official_response_ready"] = true
	mq6_state = _default_mq6_state()
	mq6_state["mq6_available"] = true
	mq6_state["mq6_active"] = false
	QuestManager.quest_updated.emit("5.3")

	TimeManager.set_time(1, TimeManager.START_MINUTES, true)
