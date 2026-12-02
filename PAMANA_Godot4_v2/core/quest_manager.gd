extends Node
## PAMANA Authoritative Quest, Objective & Optional Side-Quest Registry (V2.0)
## Single source of truth for all 6 Main Quests / 20 required subquests (SQ 1.1–6.3),
## 5 optional side quests (SQ1–SQ5), granular objective flags, and chapter completion.
## Required objectives remain strictly manual; cutscenes never auto-complete gameplay.

signal quest_updated(subquest_id: String)
signal subquest_activated(subquest_id: String)
signal subquest_completed(subquest_id: String)
signal chapter_completed(chapter_num: int)
signal optional_quest_updated(opt_id: String, state: String)
signal objective_flag_changed(flag_key: String, value: Variant)

const ORDER: Array[String] = [
	"1.1", "1.2", "1.3", "1.4",
	"2.1", "2.2", "2.3", "2.4",
	"3.1", "3.2", "3.3",
	"4.1", "4.2", "4.3",
	"5.1", "5.2", "5.3",
	"6.1", "6.2", "6.3",
]

const CHAPTER_TITLES: Dictionary = {
	1: "The Silent Farm",
	2: "Roots of the Barangay",
	3: "Whispers Along the River",
	4: "Shadows Behind NewDawn",
	5: "Before the Promise Breaks",
	6: "The Promise We Keep",
}

const QUESTS: Dictionary = {
	# MQ1 — The Silent Farm
	"1.1": {
		"chapter": 1, "chapter_title": "The Silent Farm",
		"title": "A Home Left Behind",
		"objective": "Enter Elias's farmhouse. Investigate the photograph, desk and journal.",
		"area": "map01a_interior",
	},
	"1.2": {
		"chapter": 1, "chapter_title": "The Silent Farm",
		"title": "A Home Worth Saving",
		"objective": "Clear the designated starter area. Gather wood. Repair the marked fence section.",
		"area": "map01a_farm",
	},
	"1.3": {
		"chapter": 1, "chapter_title": "The Silent Farm",
		"title": "Seeds of Tomorrow",
		"objective": "Prepare 3 soil tiles. Plant 3 pechay seeds. Water all 3 plots.",
		"area": "map01a_farm",
	},
	"1.4": {
		"chapter": 1, "chapter_title": "The Silent Farm",
		"title": "A Neighbor's Warning",
		"objective": "Aling Rosa is nearby. Speak with her to learn more about Elias.",
		"area": "map01a_farm",
	},
	# MQ2 — Roots of the Barangay
	"2.1": {
		"chapter": 2, "chapter_title": "Roots of the Barangay",
		"title": "The First Harvest",
		"objective": "Care for your pechay for two successful watered nights. Harvest all three when mature.",
		"area": "map01a_farm",
	},
	"2.2": {
		"chapter": 2, "chapter_title": "Roots of the Barangay",
		"title": "A Fair Day's Trade",
		"objective": "Meet Nestor and Nelson. Sell at least one pechay. Make a small purchase.",
		"area": "map02_barangay",
	},
	"2.3": {
		"chapter": 2, "chapter_title": "Roots of the Barangay",
		"title": "Fix What Remains",
		"objective": "Meet Mang Arturo and Junjun. Gather the required materials. Restore the fixed toolshed.",
		"area": "map02_barangay",
	},
	"2.4": {
		"chapter": 2, "chapter_title": "Roots of the Barangay",
		"title": "Stories Beneath the Same Roof",
		"objective": "Speak with Mang Tomas, the development supporter and Aling Rosa. Inspect the meeting reference.",
		"area": "map02_barangay",
	},
	# MQ3 — Whispers Along the River
	"3.1": {
		"chapter": 3, "chapter_title": "Whispers Along the River",
		"title": "New Roots, New Responsibilities",
		"objective": "Expand productive soil. Plant 3 tomato seeds and water all 3.",
		"area": "map01a_farm",
	},
	"3.2": {
		"chapter": 3, "chapter_title": "Whispers Along the River",
		"title": "A Guide Through the Green",
		"objective": "Follow your guide to the marked riverside landmarks.",
		"area": "map03_riverside",
	},
	"3.3": {
		"chapter": 3, "chapter_title": "Whispers Along the River",
		"title": "Marks Along the Water",
		"objective": "Inspect 3 survey landmarks. Compare the markings with the meeting reference.",
		"area": "map03_riverside",
	},
	# MQ4 — Shadows Behind NewDawn
	"4.1": {
		"chapter": 4, "chapter_title": "Shadows Behind NewDawn",
		"title": "Fields Under Pressure",
		"objective": "Plant 2 corn. Speak with affected growers. Inspect the public site notice.",
		"area": "map01a_farm",
	},
	"4.2": {
		"chapter": 4, "chapter_title": "Shadows Behind NewDawn",
		"title": "The Boy Who Saw Too Much",
		"objective": "Speak with Nico Reyes. Listen to what he remembers.",
		"area": "map02_barangay",
	},
	"4.3": {
		"chapter": 4, "chapter_title": "Shadows Behind NewDawn",
		"title": "The Missing Hours",
		"objective": "Compare Nico's testimony, Elias's journal and the independent vehicle log.",
		"area": "map02_barangay",
	},
	# MQ5 — Before the Promise Breaks
	"5.1": {
		"chapter": 5, "chapter_title": "Before the Promise Breaks",
		"title": "The Paper Trail",
		"objective": "Review authenticated land correspondence and compare it with earlier evidence.",
		"area": "map02_barangay_interior",
	},
	"5.2": {
		"chapter": 5, "chapter_title": "Before the Promise Breaks",
		"title": "Where the Road Ends",
		"objective": "Verify the authorized records and discuss the findings with the records custodian.",
		"area": "map02_barangay_interior",
	},
	"5.3": {
		"chapter": 5, "chapter_title": "Before the Promise Breaks",
		"title": "No One Goes Alone",
		"objective": "Submit the evidence to Kapitana Teresa. Complete the official-response discussion.",
		"area": "map02_barangay_interior",
	},
	# MQ6 — The Promise We Keep
	"6.1": {
		"chapter": 6, "chapter_title": "The Promise We Keep",
		"title": "Beyond the Gates",
		"objective": "Follow the current instructions from the responding authorities.",
		"area": "map04_newdawn",
	},
	"6.2": {
		"chapter": 6, "chapter_title": "The Promise We Keep",
		"title": "The Locked Annex",
		"objective": "Complete the authorized narrative interaction and listen for Elias.",
		"area": "map04_newdawn",
	},
	"6.3": {
		"chapter": 6, "chapter_title": "The Promise We Keep",
		"title": "The Promise We Keep",
		"objective": "Complete the final dialogue and choose your response.",
		"area": "map04_newdawn",
	},
}

## Direct contiguous handoffs within a chapter (no intervening cutscene gate before activation).
## Any subquest absent from this map holds for its chapter/intervening cutscene finish transaction.
const DIRECT_NEXT_SUBQUEST: Dictionary = {
	"1.1": "1.2",
	"1.2": "1.3",
	"1.3": "1.4",
	"2.2": "2.3",
	"2.3": "2.4",
	"3.2": "3.3",
	"4.1": "4.2",
	"4.2": "4.3",
	"5.1": "5.2",
	"5.2": "5.3",
	"6.1": "6.2",
	"6.2": "6.3",
}

## Five existing optional side quests kept strictly separate from required objectives.
const OPTIONAL_ORDER: Array[String] = ["SQ1", "SQ2", "SQ3", "SQ4", "SQ5"]
const OPTIONAL_QUESTS: Dictionary = {
	"SQ1": {
		"title": "Bayanihan sa Bukid",
		"min_chapter": 2,
		"npc_key": "mang_tomas",
		"objective": "Clear community farming debris and repair a small irrigation path.",
		"readiness_flag": "sq1_community_support",
	},
	"SQ2": {
		"title": "Lola Selya's Little Garden",
		"min_chapter": 3,
		"npc_key": "lola_selya",
		"objective": "Prepare and water two garden plots and plant supplied seeds.",
		"readiness_flag": "",
	},
	"SQ3": {
		"title": "A Worker's Honest Day",
		"min_chapter": 4,
		"npc_key": "benjie_navarro",
		"objective": "Deliver the ordinary crop order to Benjie's family.",
		"readiness_flag": "",
	},
	"SQ4": {
		"title": "The Record Must Hold",
		"min_chapter": 5,
		"npc_key": "aling_rosa",
		"objective": "Verify and submit authenticated records through the approved interaction.",
		"readiness_flag": "sq4_ceo_evidence",
	},
	"SQ5": {
		"title": "A Promise of Protection",
		"min_chapter": 5,
		"npc_key": "kapitana_teresa",
		"objective": "Confirm additional official backup and witness protection arrangements.",
		"readiness_flag": "sq5_rescue_backup",
	},
}

## Authoritative state
var current_subquest_id: String = "" # Empty until CS_INTRO_02 activates "1.1"
var completed_subquests: Dictionary = {} # subquest_id -> true
var completed_chapters: Dictionary = {}  # int chapter (or str key) -> true
var optional_states: Dictionary = {}     # opt_id -> "locked"|"available"|"active"|"completed"
var objective_flags: Dictionary = {}     # validated per-objective flags & counters
var notified_completed_subquests: Dictionary = {} # subquest_id -> true (prevents duplicate toasts across save/load)
var notified_completed_chapters: Dictionary = {}  # str(chapter_num) -> true
var mq6_available: bool = false
var mq6_started: bool = false


func _ready() -> void:
	_ensure_optional_defaults()


func _ensure_optional_defaults() -> void:
	for oid: String in OPTIONAL_ORDER:
		if not optional_states.has(oid):
			optional_states[oid] = "locked"


func reset_for_new_game() -> void:
	current_subquest_id = ""
	completed_subquests.clear()
	completed_chapters.clear()
	objective_flags.clear()
	notified_completed_subquests.clear()
	notified_completed_chapters.clear()
	optional_states.clear()
	_ensure_optional_defaults()
	mq6_available = false
	mq6_started = false
	quest_updated.emit("")


func get_chapter_title(chapter_num: int) -> String:
	return str(CHAPTER_TITLES.get(chapter_num, "Main Quest %d" % chapter_num))


func get_chapter_subquests(chapter_num: int) -> Array[String]:
	var out: Array[String] = []
	for qid: String in ORDER:
		var qd: Dictionary = QUESTS.get(qid, {}) as Dictionary
		if int(qd.get("chapter", 0)) == chapter_num:
			out.append(qid)
	return out


func get_chapter_completion_counts(chapter_num: int) -> Dictionary:
	var subqs := get_chapter_subquests(chapter_num)
	var done_cnt := 0
	for qid: String in subqs:
		if completed_subquests.has(qid):
			done_cnt += 1
	return {"done": done_cnt, "total": subqs.size()}


func get_completed_chapter_numbers() -> Array[int]:
	var out: Array[int] = []
	for ch in range(1, 7):
		if is_chapter_completed(ch):
			out.append(ch)
	return out


func consume_subquest_completion_notification(subquest_id: String) -> bool:
	if subquest_id.is_empty() or not completed_subquests.has(subquest_id):
		return false
	if bool(notified_completed_subquests.get(subquest_id, false)):
		return false
	notified_completed_subquests[subquest_id] = true
	return true


func consume_chapter_completion_notification(chapter_num: int) -> bool:
	var key := str(chapter_num)
	if not is_chapter_completed(chapter_num):
		return false
	if bool(notified_completed_chapters.get(key, false)):
		return false
	notified_completed_chapters[key] = true
	return true


func get_active_subquest_progress(subquest_id: String = "") -> String:
	var qid := subquest_id if not subquest_id.is_empty() else current_subquest_id
	if qid.is_empty():
		var ch := get_active_chapter()
		if ch == 1 and is_subquest_completed("1.4") and not is_chapter_completed(1):
			return "Stand at the farmhouse porch marker [E]"
		if mq6_available and not mq6_started:
			return "Confirm Rescue Readiness at Barangay Hall"
		return ""
	var gsm := _get_gsm()
	var mq1: Dictionary = (gsm.get("mq1_state") as Dictionary) if (gsm and gsm.get("mq1_state") is Dictionary) else {}
	var mq5: Dictionary = (gsm.get("mq5_state") as Dictionary) if (gsm and gsm.get("mq5_state") is Dictionary) else {}
	var mq6: Dictionary = (gsm.get("mq6_state") as Dictionary) if (gsm and gsm.get("mq6_state") is Dictionary) else {}
	match qid:
		"1.1":
			var entered := bool(mq1.get("interior_entered", false)) or bool(get_objective_flag("sq1_1_entered", false))
			var photo := bool(mq1.get("clue_photo", false)) or bool(get_objective_flag("sq1_1_photo", false))
			var desk := bool(mq1.get("clue_desk", false)) or bool(get_objective_flag("sq1_1_desk", false))
			var journal := bool(mq1.get("clue_journal", false)) or bool(get_objective_flag("sq1_1_journal", false))
			var found := (1 if photo else 0) + (1 if desk else 0) + (1 if journal else 0)
			if not entered:
				return "Enter Elias's farmhouse [E]"
			return "Farmhouse clues: %d/3 • Desk %s" % [found, "✓" if desk else "○"]
		"1.2":
			var cleared_arr: Variant = mq1.get("cleared_debris_ids", [])
			var cleared_cnt := (cleared_arr as Array).size() if (cleared_arr is Array) else int(get_objective_flag("sq1_2_debris_cleared", 0))
			var wood_cnt := mini(MQ1_WOOD_REQUIRED, InventoryManager.get_item_count("wood"))
			var fence_done := bool(mq1.get("fence_repaired", false)) or completed_subquests.has("1.2")
			return "Debris %d • Wood %d/%d • Fence %s" % [cleared_cnt, wood_cnt, MQ1_WOOD_REQUIRED, "✓" if fence_done else "○"]
		"1.3":
			var watered := int(get_objective_flag("sq1_3_watered_pechay", 0))
			return "Pechay plots watered: %d/3" % clampi(watered, 0, 3)
		"1.4":
			return "Speak with Aling Rosa in the farm yard [E]"
		"2.1":
			var harvested := int(get_objective_flag("sq2_1_harvested_pechay", 0))
			return "Mature pechay harvested: %d/3" % clampi(harvested, 0, 3)
		"5.1":
			var rev: Variant = mq5.get("sq51_reviewed_docs", [])
			var rcnt := (rev as Array).size() if (rev is Array) else 0
			return "Letters reviewed: %d/2" % mini(rcnt, 2)
		"5.2":
			var vdone := bool(mq5.get("sq52_records_verified", false))
			return "Records verified: %s" % ("✓" if vdone else "0/1")
		"5.3":
			var ev_cnt := 0
			for eid: String in MQ5_MANDATORY_EVIDENCE_IDS:
				if InventoryManager.evidence.has(eid):
					ev_cnt += 1
			return "Evidence dossier: %d/%d" % [ev_cnt, MQ5_MANDATORY_EVIDENCE_IDS.size()]
		"6.1":
			var d_ok := bool(mq6.get("sq61_diagram_confirmed", false))
			var o_ok := bool(mq6.get("sq61_offices_reached", false))
			return "Diagram %s • Offices %s" % ["✓" if d_ok else "○", "✓" if o_ok else "○"]
		"6.2":
			var r_ok := bool(mq6.get("sq62_room_identified", false))
			var e_ok := bool(mq6.get("sq62_elias_heard", false))
			return "Annex %s • Elias %s" % ["✓" if r_ok else "○", "✓" if e_ok else "○"]
		"6.3":
			return "Make your final decision inside the Annex"
	return ""


func get_subquest_state(subquest_id: String) -> String:
	if not QUESTS.has(subquest_id):
		return "locked"
	if completed_subquests.has(subquest_id):
		return "completed"
	if current_subquest_id == subquest_id:
		return "active"
	var idx := ORDER.find(subquest_id)
	if idx == 0:
		return "available"
	if idx > 0 and completed_subquests.has(ORDER[idx - 1]):
		return "available"
	return "locked"


func is_subquest_active(subquest_id: String) -> bool:
	return current_subquest_id == subquest_id and not completed_subquests.has(subquest_id)


func is_subquest_completed(subquest_id: String) -> bool:
	return bool(completed_subquests.get(subquest_id, false))


func is_chapter_completed(chapter_num: int) -> bool:
	return bool(completed_chapters.get(str(chapter_num), false))


func get_active_chapter() -> int:
	if not current_subquest_id.is_empty() and QUESTS.has(current_subquest_id):
		return int((QUESTS[current_subquest_id] as Dictionary).get("chapter", 1))
	for ch in range(1, 7):
		if not is_chapter_completed(ch):
			return ch
	return 6


func get_active_quest() -> Dictionary:
	if not current_subquest_id.is_empty() and QUESTS.has(current_subquest_id):
		return (QUESTS[current_subquest_id] as Dictionary).duplicate(true)
	# Between subquests (awaiting chapter finale or intervening cutscene)
	var ch := get_active_chapter()
	if ch == 1 and is_subquest_completed("1.4") and not is_chapter_completed(1):
		return {"chapter": 1, "title": "Renewing the Promise", "objective": "Return to the farmhouse reflection marker.", "area": "map01a_farm"}
	if ch == 2 and is_subquest_completed("2.1") and not is_subquest_completed("2.2"):
		return {"chapter": 2, "title": "Welcome to the Barangay", "objective": "Bring your first harvest to the Barangay marketplace.", "area": "map02_barangay"}
	if ch == 2 and is_subquest_completed("2.4") and not is_chapter_completed(2):
		return {"chapter": 2, "title": "Beyond the Barangay", "objective": "Head to the riverside approach marker.", "area": "map02_barangay"}
	if ch == 3 and is_subquest_completed("3.1") and not is_subquest_completed("3.2"):
		return {"chapter": 3, "title": "A Familiar Path", "objective": "Meet your guide at Riverside & Forest.", "area": "map03_riverside"}
	if ch == 3 and is_subquest_completed("3.3") and not is_chapter_completed(3):
		return {"chapter": 3, "title": "Beyond the River", "objective": "Meet at the riverside completion marker.", "area": "map03_riverside"}
	if ch == 4 and is_subquest_completed("4.3") and not is_chapter_completed(4):
		return {"chapter": 4, "title": "The Truth Behind the Silence", "objective": "Review the findings with your guide at the meeting point.", "area": "map02_barangay"}
	if ch == 5 and is_chapter_completed(4) and not is_subquest_completed("5.1"):
		return {"chapter": 5, "title": "The Weight of the Truth", "objective": "Speak with Kapitana Teresa inside Barangay Hall.", "area": "map02_barangay_interior"}
	if ch == 5 and is_subquest_completed("5.3") and not is_chapter_completed(5):
		return {"chapter": 5, "title": "Before the Promise Breaks", "objective": "Complete the final briefing inside Barangay Hall.", "area": "map02_barangay_interior"}
	if mq6_available and not mq6_started:
		return {"chapter": 6, "title": "Rescue Readiness", "objective": "Review preparations and confirm Start MQ6 when ready.", "area": "map02_barangay_interior"}
	if is_chapter_completed(6):
		return {"chapter": 6, "title": "The Promise We Keep", "objective": "Story evaluation recorded (deferred ending handoff).", "area": "map04_newdawn"}
	return {"chapter": 1, "title": "Family Farm", "objective": "Arrive at Elias's Family Farm.", "area": "map01a_farm"}


func activate_subquest(subquest_id: String) -> bool:
	if not QUESTS.has(subquest_id) or completed_subquests.has(subquest_id):
		return false
	# Enforce sequential prerequisite: previous subquest must already be completed
	var idx := ORDER.find(subquest_id)
	if idx > 0 and not completed_subquests.has(ORDER[idx - 1]):
		push_warning("[QuestManager] Blocked activating %s before predecessor %s completed." % [subquest_id, ORDER[idx - 1]])
		return false
	if current_subquest_id == subquest_id:
		return false
	current_subquest_id = subquest_id
	_refresh_optional_availability()
	subquest_activated.emit(subquest_id)
	quest_updated.emit(subquest_id)
	return true


func complete_subquest(subquest_id: String, allow_direct_advance: bool = true) -> bool:
	if not QUESTS.has(subquest_id) or completed_subquests.has(subquest_id):
		return false
	# Enforce sequential prerequisite so future subquests can never be credited out of order
	var idx := ORDER.find(subquest_id)
	if idx > 0 and not completed_subquests.has(ORDER[idx - 1]):
		push_warning("[QuestManager] Blocked completing %s before predecessor %s." % [subquest_id, ORDER[idx - 1]])
		return false
	completed_subquests[subquest_id] = true
	if current_subquest_id == subquest_id:
		if allow_direct_advance and DIRECT_NEXT_SUBQUEST.has(subquest_id):
			current_subquest_id = str(DIRECT_NEXT_SUBQUEST[subquest_id])
		else:
			current_subquest_id = ""
	subquest_completed.emit(subquest_id)
	if not current_subquest_id.is_empty():
		subquest_activated.emit(current_subquest_id)
	quest_updated.emit(subquest_id)
	return true


func complete_chapter(chapter_num: int) -> bool:
	var key := str(chapter_num)
	if completed_chapters.has(key):
		return false
	# Validate all required subquests of this chapter are completed first
	for qid: String in ORDER:
		var qd: Dictionary = QUESTS[qid] as Dictionary
		if int(qd.get("chapter", 0)) == chapter_num and not completed_subquests.has(qid):
			push_warning("[QuestManager] Blocked completing Chapter %d — %s incomplete." % [chapter_num, qid])
			return false
	completed_chapters[key] = true
	if chapter_num == 5:
		mq6_available = true
	_refresh_optional_availability()
	chapter_completed.emit(chapter_num)
	quest_updated.emit("MQ%d" % chapter_num)
	return true


func set_objective_flag(flag_key: String, value: Variant = true) -> void:
	if flag_key.is_empty():
		return
	if objective_flags.get(flag_key, null) == value:
		return
	objective_flags[flag_key] = value
	objective_flag_changed.emit(flag_key, value)


func get_objective_flag(flag_key: String, default_val: Variant = false) -> Variant:
	return objective_flags.get(flag_key, default_val)


func increment_objective_counter(flag_key: String, delta_val: int = 1) -> int:
	var cur := int(objective_flags.get(flag_key, 0)) + delta_val
	objective_flags[flag_key] = cur
	objective_flag_changed.emit(flag_key, cur)
	return cur


## Optional Side Quests (SQ1–SQ5) — Strictly separated from required objectives
func _refresh_optional_availability() -> void:
	_ensure_optional_defaults()
	var active_ch := get_active_chapter()
	for oid: String in OPTIONAL_ORDER:
		var st := str(optional_states.get(oid, "locked"))
		if st == "locked":
			var min_ch := int((OPTIONAL_QUESTS[oid] as Dictionary).get("min_chapter", 99))
			if active_ch >= min_ch or is_chapter_completed(min_ch - 1):
				optional_states[oid] = "available"
				optional_quest_updated.emit(oid, "available")


func get_optional_state(opt_id: String) -> String:
	_refresh_optional_availability()
	return str(optional_states.get(opt_id, "locked"))


func is_optional_completed(opt_id: String) -> bool:
	return str(optional_states.get(opt_id, "locked")) == "completed"


func activate_optional_quest(opt_id: String) -> bool:
	if not OPTIONAL_QUESTS.has(opt_id):
		return false
	_refresh_optional_availability()
	var st := str(optional_states.get(opt_id, "locked"))
	if st != "available":
		return false
	optional_states[opt_id] = "active"
	optional_quest_updated.emit(opt_id, "active")
	return true


func complete_optional_quest(opt_id: String) -> bool:
	if not OPTIONAL_QUESTS.has(opt_id):
		return false
	_refresh_optional_availability()
	var st := str(optional_states.get(opt_id, "locked"))
	if st == "completed" or st == "locked":
		return false
	optional_states[opt_id] = "completed"
	# Bind preparation flags exclusively through valid SQ1/SQ4/SQ5 completion
	var rflag := str((OPTIONAL_QUESTS[opt_id] as Dictionary).get("readiness_flag", ""))
	if not rflag.is_empty():
		var ml := Engine.get_main_loop() as SceneTree
		var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
		if gsm and gsm.has_method("set_rescue_readiness_flag"):
			gsm.call("set_rescue_readiness_flag", rflag, true)
	optional_quest_updated.emit(opt_id, "completed")
	return true


func get_farmhouse_stage() -> int:
	if InventoryManager.good_ending_unlocked:
		return 2
	if completed_subquests.has("2.3") or completed_subquests.has("1.2"):
		return 1
	return 0


func is_toolshed_repaired() -> bool:
	return completed_subquests.has("2.3") or InventoryManager.good_ending_unlocked


func serialize() -> Dictionary:
	return {
		"current_subquest_id": current_subquest_id,
		"completed_subquests": completed_subquests.duplicate(true),
		"completed_chapters": completed_chapters.duplicate(true),
		"optional_states": optional_states.duplicate(true),
		"objective_flags": objective_flags.duplicate(true),
		"notified_completed_subquests": notified_completed_subquests.duplicate(true),
		"notified_completed_chapters": notified_completed_chapters.duplicate(true),
		"mq6_available": mq6_available,
		"mq6_started": mq6_started,
	}


func deserialize(data: Dictionary) -> void:
	reset_for_new_game()
	if data.is_empty():
		return
	current_subquest_id = str(data.get("current_subquest_id", ""))
	if data.has("completed_subquests") and data["completed_subquests"] is Dictionary:
		completed_subquests = (data["completed_subquests"] as Dictionary).duplicate(true)
	if data.has("completed_chapters") and data["completed_chapters"] is Dictionary:
		completed_chapters = (data["completed_chapters"] as Dictionary).duplicate(true)
	else:
		# Backward compatibility with schema v2 saves that lacked completed_chapters
		for ch in range(1, 7):
			var all_done := true
			for qid: String in ORDER:
				if int((QUESTS[qid] as Dictionary).get("chapter", 0)) == ch and not completed_subquests.has(qid):
					all_done = false
					break
			if all_done:
				completed_chapters[str(ch)] = true
	if data.has("notified_completed_subquests") and data["notified_completed_subquests"] is Dictionary:
		notified_completed_subquests = (data["notified_completed_subquests"] as Dictionary).duplicate(true)
	else:
		for sq_k: Variant in completed_subquests.keys():
			notified_completed_subquests[str(sq_k)] = true
	if data.has("notified_completed_chapters") and data["notified_completed_chapters"] is Dictionary:
		notified_completed_chapters = (data["notified_completed_chapters"] as Dictionary).duplicate(true)
	else:
		for ch_k: Variant in completed_chapters.keys():
			notified_completed_chapters[str(ch_k)] = true
	if data.has("optional_states") and data["optional_states"] is Dictionary:
		optional_states = (data["optional_states"] as Dictionary).duplicate(true)
	_ensure_optional_defaults()
	if data.has("objective_flags") and data["objective_flags"] is Dictionary:
		objective_flags = (data["objective_flags"] as Dictionary).duplicate(true)
	mq6_available = bool(data.get("mq6_available", is_chapter_completed(5)))
	mq6_started = bool(data.get("mq6_started", false))
	_refresh_optional_availability()
	quest_updated.emit("")


# ==============================================================================
# Bridge constants & chapter transaction helpers for transferred MQ1/MQ5/MQ6
# cutscene directors, quest modals, and standalone preview scenes
# ==============================================================================
const MQ1_WOOD_REQUIRED: int = 3
const MQ1_STARTER_DEBRIS_IDS: Array[String] = ["EntryBranch", "YardWeeds1", "YardWeeds2", "YardDebris1"]
const MQ1_DESIGNATED_SOIL_CELLS: Array[Vector2i] = [Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)]

const MQ2_TOOLSHED_WOOD_REQUIRED: int = 2
const MQ2_TOOLSHED_TIN_REQUIRED: int = 2
const MQ2_TOOLSHED_NAILS_REQUIRED: int = 4

const MQ3_DESIGNATED_TOMATO_CELLS: Array[Vector2i] = [Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0)]
const MQ3_GUIDE_WAYPOINTS: Array[Vector2] = [
	Vector2(430, 608),
	Vector2(640, 608),
	Vector2(880, 560),
]
const MQ3_SURVEY_EVIDENCE_IDS: Array[String] = [
	"ev_survey_marker_1",
	"ev_survey_marker_2",
	"ev_survey_marker_3",
]

const MQ4_DESIGNATED_CORN_CELLS: Array[Vector2i] = [Vector2i(12, 0), Vector2i(13, 0)]

const MQ5_MANDATORY_EVIDENCE_IDS: Array[String] = [
	"ev_elias_journal",
	"ev_nico_abduction_testimony",
	"ev_newdawn_vehicle_log",
	"ev_chavez_intermediary_link",
	"ev_probable_annex_location",
]

const MQ6_FINAL_CHOICES: Dictionary = {
	"choice_lawful_stand_together": {
		"id": "choice_lawful_stand_together",
		"class": "safe",
		"label": "We are not doing this alone — let the authorities handle this lawfully.",
		"mc_line": "We are not doing this alone. The barangay and the proper authorities are already here—step aside and let them handle this lawfully.",
	},
	"choice_rush_confront_alone": {
		"id": "choice_rush_confront_alone",
		"class": "unsafe",
		"label": "Open that annex right now before I push past you myself!",
		"mc_line": "Enough stalling, Rogelio! Open that annex door right now before I push past you myself!",
	},
}


func _get_gsm() -> Node:
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null("GameStateManager") if ml else null


func is_mq1_complete() -> bool:
	if is_chapter_completed(1):
		return true
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ01_03")):
			return true
		var mq1: Variant = gsm.get("mq1_state")
		if mq1 is Dictionary and bool((mq1 as Dictionary).get("mq1_completed", false)):
			return true
	return completed_subquests.has("2.1") or current_subquest_id.begins_with("2.")


func is_rosa_farm_unlocked() -> bool:
	## Aling Rosa must NEVER appear in the Family Farm prematurely.
	## She becomes present only once her farmhouse-exit introduction has triggered/completed
	## (or when MQ1/SQ1.4 is already active/completed on a resumed/previewed save).
	if is_mq1_complete() or completed_subquests.has("1.4") or current_subquest_id == "1.4":
		return true
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("has_played_cutscene") and (
			bool(gsm.call("has_played_cutscene", "CS_MQ01_ROSA_INTRO"))
			or bool(gsm.call("has_played_cutscene", "CS_MQ01_02"))
		):
			return true
		var mq1: Variant = gsm.get("mq1_state")
		if mq1 is Dictionary and (
			bool((mq1 as Dictionary).get("rosa_intro_done", false))
			or bool((mq1 as Dictionary).get("cs_mq01_02_done", false))
		):
			return true
	return false


func is_rosa_intro_eligible() -> bool:
	## Exact 5 trigger conditions for the Aling Rosa Farmhouse-Exit Introduction Cutscene:
	## 1. Introductory Part 2 arrival cutscene (CS_INTRO_02) completed
	## 2. Player has entered Elias's farmhouse
	## 3. Required desk document has been inspected
	## 4. Player exits the farmhouse (verified by caller spawn_tag == "from_interior")
	## 5. Aling Rosa's introductory encounter has not previously occurred
	if is_mq1_complete() or completed_subquests.has("1.4"):
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var cc := (Engine.get_main_loop() as SceneTree).root.get_node_or_null("CinematicCoordinator") if Engine.get_main_loop() is SceneTree else null
	var intro2_done := (
		(gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_INTRO_02")))
		or (cc != null and cc.has_method("is_scene_completed") and bool(cc.call("is_scene_completed", "CS_INTRO_02")))
	)
	if not intro2_done:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ01_ROSA_INTRO")):
		return false
	var mq1: Variant = gsm.get("mq1_state")
	if not (mq1 is Dictionary):
		return false
	var d := mq1 as Dictionary
	if bool(d.get("rosa_intro_done", false)):
		return false
	var entered := bool(d.get("interior_entered", false)) or bool(get_objective_flag("sq1_1_entered", false))
	var desk_inspected := bool(d.get("clue_desk", false)) or bool(get_objective_flag("sq1_1_desk", false))
	return entered and desk_inspected


func is_sq14_rosa_eligible() -> bool:
	if not (completed_subquests.has("1.1") and completed_subquests.has("1.2") and completed_subquests.has("1.3")):
		return false
	if completed_subquests.has("1.4"):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ01_02")):
		return false
	return current_subquest_id == "1.4"


func is_mq1_reflection_ready() -> bool:
	if is_mq1_complete():
		return false
	if not (completed_subquests.has("1.1") and completed_subquests.has("1.2") and completed_subquests.has("1.3") and completed_subquests.has("1.4")):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ01_02"))
	return true


func commit_mq1_finale() -> bool:
	var already := is_mq1_complete()
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("mark_cutscene_played"):
			gsm.call("mark_cutscene_played", "CS_MQ01_03")
		var mq1: Variant = gsm.get("mq1_state")
		if mq1 is Dictionary:
			(mq1 as Dictionary)["cs_mq01_03_done"] = true
			(mq1 as Dictionary)["mq1_completed"] = true
	for req_id: String in ["1.1", "1.2", "1.3", "1.4"]:
		completed_subquests[req_id] = true
	completed_chapters["1"] = true
	if current_subquest_id in ["", "1.1", "1.2", "1.3", "1.4"]:
		current_subquest_id = "2.1"
	var ml := Engine.get_main_loop() as SceneTree
	var wr := ml.root.get_node_or_null("WorldRouter") if ml else null
	if wr and wr.has_method("discover_area"):
		wr.call("discover_area", "map02_barangay")
	if not already:
		_refresh_optional_availability()
		chapter_completed.emit(1)
		subquest_activated.emit("2.1")
		quest_updated.emit("2.1")
		return true
	return false


func is_mq4_complete() -> bool:
	if is_chapter_completed(4):
		return true
	var gsm := _get_gsm()
	if gsm:
		var mq5: Variant = gsm.get("mq5_state")
		if mq5 is Dictionary and bool((mq5 as Dictionary).get("mq4_handoff_ready", false)):
			return true
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ04_04")):
			return true
	return completed_subquests.has("4.3") or current_subquest_id.begins_with("5.") or current_subquest_id.begins_with("6.")


func is_mq5_complete() -> bool:
	if is_chapter_completed(5):
		return true
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ05_03")):
			return true
		var mq5: Variant = gsm.get("mq5_state")
		if mq5 is Dictionary and bool((mq5 as Dictionary).get("mq5_completed", false)):
			return true
	return false


func is_cs_mq05_01_eligible() -> bool:
	if not is_mq4_complete() or is_mq5_complete() or is_mq6_active() or is_mq6_complete():
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ05_01")):
		return false
	return true


func is_sq51_active() -> bool:
	if is_mq5_complete() or completed_subquests.has("5.1"):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ05_01")) and current_subquest_id == "5.1"
	return current_subquest_id == "5.1"


func is_sq52_active() -> bool:
	if is_mq5_complete() or completed_subquests.has("5.2"):
		return false
	return completed_subquests.has("5.1") and current_subquest_id == "5.2"


func is_cs_mq05_02_eligible() -> bool:
	if not is_sq52_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ05_02")):
		return false
	var mq5: Variant = gsm.get("mq5_state")
	return (mq5 is Dictionary) and bool((mq5 as Dictionary).get("sq52_records_verified", false))


func is_sq53_active() -> bool:
	if is_mq5_complete() or completed_subquests.has("5.3"):
		return false
	var gsm := _get_gsm()
	var cs2_done := bool(gsm.call("has_played_cutscene", "CS_MQ05_02")) if (gsm and gsm.has_method("has_played_cutscene")) else true
	return completed_subquests.has("5.2") and cs2_done and current_subquest_id == "5.3"


func is_cs_mq05_03_eligible() -> bool:
	if is_mq5_complete():
		return false
	if not (completed_subquests.has("5.1") and completed_subquests.has("5.2") and completed_subquests.has("5.3")):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ05_01")) and bool(gsm.call("has_played_cutscene", "CS_MQ05_02")) and not bool(gsm.call("has_played_cutscene", "CS_MQ05_03"))
	return true


func commit_cs_mq05_01() -> bool:
	var gsm := _get_gsm()
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ05_01")) if (gsm and gsm.has_method("has_played_cutscene")) else false
	if gsm:
		if gsm.has_method("mark_cutscene_played"):
			gsm.call("mark_cutscene_played", "CS_MQ05_01")
		var mq5: Variant = gsm.get("mq5_state")
		if mq5 is Dictionary:
			(mq5 as Dictionary)["cs_mq05_01_done"] = true
			(mq5 as Dictionary)["kapitana_met"] = true
	if not completed_subquests.has("5.1") and not is_mq5_complete():
		current_subquest_id = "5.1"
	if not already:
		quest_updated.emit("5.1")
		return true
	return false


func commit_sq51_link() -> bool:
	if completed_subquests.has("5.1"):
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq5: Variant = gsm.get("mq5_state")
	if not (mq5 is Dictionary):
		return false
	var d := mq5 as Dictionary
	var reviewed: Variant = d.get("sq51_reviewed_docs", [])
	if not (reviewed is Array) or (reviewed as Array).size() < 2:
		return false
	if not bool(d.get("sq51_compared", false)):
		return false
	d["chavez_link_recorded"] = true
	if not InventoryManager.evidence.has("ev_chavez_intermediary_link"):
		InventoryManager.log_evidence(
			"ev_chavez_intermediary_link",
			"Authenticated Land Correspondence Link",
			"Barangay Hall correspondence connects NewDawn's local land dealings to Mr. Chavez through intermediaries (not a direct confession)."
		)
	complete_subquest("5.1")
	return true


func commit_cs_mq05_02() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq5: Variant = gsm.get("mq5_state")
	if not (mq5 is Dictionary) or not bool((mq5 as Dictionary).get("sq52_records_verified", false)):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ05_02")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ05_02")
	var d := mq5 as Dictionary
	d["cs_mq05_02_done"] = true
	d["probable_location_recorded"] = true
	if not InventoryManager.evidence.has("ev_probable_annex_location"):
		InventoryManager.log_evidence(
			"ev_probable_annex_location",
			"Probable Location: NewDawn Restricted Annex",
			"Delivery designation NDD-SVR-021 and annex supply records indicate a probable holding location at NewDawn's Restricted Annex pending official verification."
		)
	if not completed_subquests.has("5.2"):
		complete_subquest("5.2")
	elif not already:
		quest_updated.emit("5.3")
	return not already


func has_all_mq5_mandatory_evidence() -> bool:
	for ev_id: String in MQ5_MANDATORY_EVIDENCE_IDS:
		if not InventoryManager.evidence.has(ev_id):
			return false
	return true


func commit_sq53_report() -> bool:
	if not is_sq53_active() or completed_subquests.has("5.3"):
		return false
	if not has_all_mq5_mandatory_evidence():
		return false
	var gsm := _get_gsm()
	if gsm:
		var mq5: Variant = gsm.get("mq5_state")
		if mq5 is Dictionary:
			(mq5 as Dictionary)["sq53_report_submitted"] = true
			(mq5 as Dictionary)["sq53_official_response_discussed"] = true
		var qo: Variant = gsm.get("quest_overrides")
		if qo is Dictionary:
			(qo as Dictionary)["mq5_official_response_ready"] = true
	complete_subquest("5.3")
	return true


func commit_cs_mq05_03() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var already := is_mq5_complete()
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ05_03")
	var mq5: Variant = gsm.get("mq5_state")
	if mq5 is Dictionary:
		(mq5 as Dictionary)["cs_mq05_03_done"] = true
		(mq5 as Dictionary)["mq5_completed"] = true
		(mq5 as Dictionary)["readiness_unlocked"] = true
	var mq6: Variant = gsm.get("mq6_state")
	if mq6 is Dictionary:
		(mq6 as Dictionary)["mq6_available"] = true
		if not bool((mq6 as Dictionary).get("mq6_active", false)):
			(mq6 as Dictionary)["mq6_active"] = false
	for req_id: String in ["5.1", "5.2", "5.3"]:
		completed_subquests[req_id] = true
	completed_chapters["5"] = true
	mq6_available = true
	if not already:
		_refresh_optional_availability()
		chapter_completed.emit(5)
		quest_updated.emit("5.3")
		return true
	return false


func is_mq6_available_not_active() -> bool:
	return is_mq5_complete() and not is_mq6_active() and not is_mq6_complete()


func is_mq6_active() -> bool:
	var gsm := _get_gsm()
	if gsm:
		var mq6: Variant = gsm.get("mq6_state")
		if mq6 is Dictionary:
			return bool((mq6 as Dictionary).get("mq6_active", false)) and not bool((mq6 as Dictionary).get("mq6_completed", false))
	return mq6_started and not is_chapter_completed(6)


func is_mq6_complete() -> bool:
	if is_chapter_completed(6):
		return true
	var gsm := _get_gsm()
	if gsm:
		var mq6: Variant = gsm.get("mq6_state")
		if mq6 is Dictionary and bool((mq6 as Dictionary).get("mq6_completed", false)):
			return true
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ06_02")):
			return true
	return false


func is_sq61_active() -> bool:
	if not is_mq6_active() or completed_subquests.has("6.1"):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ06_01")) and current_subquest_id == "6.1"
	return current_subquest_id == "6.1"


func is_sq62_active() -> bool:
	return is_mq6_active() and completed_subquests.has("6.1") and not completed_subquests.has("6.2") and current_subquest_id == "6.2"


func is_sq63_active() -> bool:
	return is_mq6_active() and completed_subquests.has("6.2") and not completed_subquests.has("6.3") and current_subquest_id == "6.3"


func has_valid_mq6_final_choice() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return false
	var d := mq6 as Dictionary
	var cid := str(d.get("final_choice_id", ""))
	var cclass := str(d.get("final_choice_class", ""))
	if cid.is_empty() or not MQ6_FINAL_CHOICES.has(cid):
		return false
	var expected_class := str((MQ6_FINAL_CHOICES[cid] as Dictionary).get("class", ""))
	return cclass == expected_class and (cclass == "safe" or cclass == "unsafe")


func is_cs_mq06_02_eligible() -> bool:
	if not is_mq6_active() or is_mq6_complete():
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and not bool(gsm.call("has_played_cutscene", "CS_MQ06_01")):
		return false
	return (
		completed_subquests.has("6.1")
		and completed_subquests.has("6.2")
		and completed_subquests.has("6.3")
		and has_valid_mq6_final_choice()
	)


func start_mq6_mission(player_node: Node2D = null, checkpoint_path_override: String = "") -> bool:
	var gsm := _get_gsm()
	if not gsm or not is_mq5_complete():
		return false
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return false
	var d := mq6 as Dictionary
	if bool(d.get("mq6_active", false)) or bool(d.get("mq6_completed", false)):
		return false
	var saved_ok := false
	if gsm.has_method("save_game"):
		saved_ok = bool(gsm.call("save_game", true, player_node, checkpoint_path_override))
	if not saved_ok:
		return false
	d["mq6_available"] = true
	d["mq6_active"] = true
	d["mq6_completed"] = false
	d["checkpoint_created"] = true
	d["checkpoint_attempt_id"] = int(d.get("checkpoint_attempt_id", 0)) + 1
	d["cs_mq06_01_done"] = false
	d["cs_mq06_02_done"] = false
	d["sq61_diagram_confirmed"] = false
	d["sq61_offices_reached"] = false
	d["sq62_room_identified"] = false
	d["sq62_elias_heard"] = false
	d["final_choice_id"] = ""
	d["final_choice_class"] = ""
	d["ending_eligibility"] = ""
	d["eligibility_evaluated"] = false
	mq6_available = true
	mq6_started = true
	var qo: Variant = gsm.get("quest_overrides")
	if qo is Dictionary:
		(qo as Dictionary)["mq6_active"] = true
	var played: Variant = gsm.get("played_cutscenes")
	if played is Dictionary:
		(played as Dictionary).erase("CS_MQ06_01")
		(played as Dictionary).erase("CS_MQ06_02")
	completed_subquests.erase("6.1")
	completed_subquests.erase("6.2")
	completed_subquests.erase("6.3")
	current_subquest_id = "6.1"
	TimeManager.add_pause_reason("mq6_mission")
	quest_updated.emit("6.1")
	return true


func commit_cs_mq06_01() -> bool:
	var gsm := _get_gsm()
	if not gsm or not is_mq6_active():
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ06_01")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ06_01")
	var mq6: Variant = gsm.get("mq6_state")
	if mq6 is Dictionary:
		(mq6 as Dictionary)["cs_mq06_01_done"] = true
	current_subquest_id = "6.1"
	TimeManager.add_pause_reason("mq6_mission")
	if not already:
		quest_updated.emit("6.1")
		return true
	return false


func commit_sq61_authorized_entry() -> bool:
	if not is_sq61_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return false
	var d := mq6 as Dictionary
	if not bool(d.get("sq61_diagram_confirmed", false)) or not bool(d.get("sq61_offices_reached", false)):
		return false
	complete_subquest("6.1")
	return true


func commit_sq62_locked_annex() -> bool:
	if not is_sq62_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return false
	var d := mq6 as Dictionary
	if not bool(d.get("sq62_room_identified", false)) or not bool(d.get("sq62_elias_heard", false)):
		return false
	complete_subquest("6.2")
	return true


func record_mq6_final_choice(choice_id: String) -> bool:
	if not is_sq63_active() or not MQ6_FINAL_CHOICES.has(choice_id):
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return false
	var choice_def := MQ6_FINAL_CHOICES[choice_id] as Dictionary
	var d := mq6 as Dictionary
	d["final_choice_id"] = choice_id
	d["final_choice_class"] = str(choice_def.get("class", ""))
	complete_subquest("6.3")
	return true


static func evaluate_ending_eligibility_truth_table(
	community_support: bool,
	ceo_evidence: bool,
	rescue_backup: bool,
	choice_class: String
) -> String:
	if choice_class != "safe" and choice_class != "unsafe":
		return "pending"
	if community_support and ceo_evidence and rescue_backup and choice_class == "safe":
		return "good"
	return "bad"


func commit_cs_mq06_02() -> Dictionary:
	var gsm := _get_gsm()
	if not gsm:
		return {"committed": false, "eligibility": "pending", "reason": "missing_gsm"}
	var mq6: Variant = gsm.get("mq6_state")
	if not (mq6 is Dictionary):
		return {"committed": false, "eligibility": "pending", "reason": "missing_mq6_state"}
	var d := mq6 as Dictionary
	if bool(d.get("eligibility_evaluated", false)):
		return {"committed": false, "already_evaluated": true, "eligibility": str(d.get("ending_eligibility", "pending"))}
	if not (completed_subquests.has("6.1") and completed_subquests.has("6.2") and completed_subquests.has("6.3")):
		return {"committed": false, "eligibility": "pending", "reason": "incomplete_subquests"}
	if not has_valid_mq6_final_choice():
		return {"committed": false, "eligibility": "pending", "reason": "unmade_or_invalid_choice"}
	var rr: Dictionary = (gsm.get("rescue_readiness") as Dictionary) if (gsm.get("rescue_readiness") is Dictionary) else {}
	var result := evaluate_ending_eligibility_truth_table(
		bool(rr.get("sq1_community_support", false)),
		bool(rr.get("sq4_ceo_evidence", false)),
		bool(rr.get("sq5_rescue_backup", false)),
		str(d.get("final_choice_class", ""))
	)
	if result == "pending":
		return {"committed": false, "eligibility": "pending", "reason": "invalid_choice_class"}
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ06_02")
	d["cs_mq06_02_done"] = true
	d["ending_eligibility"] = result
	d["eligibility_evaluated"] = true
	d["evaluation_count"] = int(d.get("evaluation_count", 0)) + 1
	d["mq6_completed"] = true
	d["mq6_active"] = false
	d["deferred_ending_handoff_ready"] = true
	completed_chapters["6"] = true
	var qo: Variant = gsm.get("quest_overrides")
	if qo is Dictionary:
		(qo as Dictionary)["mq6_active"] = false
	chapter_completed.emit(6)
	quest_updated.emit("6.3")
	return {
		"committed": true,
		"already_evaluated": false,
		"eligibility": result,
		"attempt_id": int(d.get("checkpoint_attempt_id", 1)),
	}


# ==============================================================================
# MQ2 / MQ3 / MQ4 Eligibility Predicates & Commit Transactions (Selective Integration)
# ==============================================================================
func is_mq2_complete() -> bool:
	if is_chapter_completed(2):
		return true
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ02_03")):
			return true
		var mq2: Variant = gsm.get("mq2_state")
		if mq2 is Dictionary and bool((mq2 as Dictionary).get("mq2_completed", false)):
			return true
	return current_subquest_id.begins_with("3.") or current_subquest_id.begins_with("4.") or current_subquest_id.begins_with("5.") or current_subquest_id.begins_with("6.")


func is_sq21_active() -> bool:
	return is_mq1_complete() and not is_mq2_complete() and not completed_subquests.has("2.1") and current_subquest_id == "2.1"


func is_cs_mq02_01_eligible() -> bool:
	if not is_mq1_complete() or is_mq2_complete() or not completed_subquests.has("2.1"):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ02_01")):
		return false
	return true


func is_sq22_active() -> bool:
	if is_mq2_complete() or completed_subquests.has("2.2"):
		return false
	var gsm := _get_gsm()
	var cs1 := bool(gsm.call("has_played_cutscene", "CS_MQ02_01")) if (gsm and gsm.has_method("has_played_cutscene")) else false
	return completed_subquests.has("2.1") and cs1 and current_subquest_id == "2.2"


func is_sq23_active() -> bool:
	return not is_mq2_complete() and completed_subquests.has("2.2") and not completed_subquests.has("2.3") and current_subquest_id == "2.3"


func is_sq24_active() -> bool:
	return not is_mq2_complete() and completed_subquests.has("2.3") and not completed_subquests.has("2.4") and current_subquest_id == "2.4"


func has_all_sq24_sources() -> bool:
	var gsm := _get_gsm()
	if not gsm or not (gsm.get("mq2_state") is Dictionary):
		return false
	var mq2 := gsm.get("mq2_state") as Dictionary
	return (
		bool(mq2.get("account_tomas", false))
		and bool(mq2.get("account_supporter", false))
		and bool(mq2.get("account_rosa", false))
		and bool(mq2.get("meeting_reference_inspected", false))
	)


func is_cs_mq02_02_eligible() -> bool:
	if not is_sq24_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ02_02")):
		return false
	var mq2: Variant = gsm.get("mq2_state")
	return has_all_sq24_sources() and (mq2 is Dictionary) and bool((mq2 as Dictionary).get("sq24_compared", false))


func is_cs_mq02_03_eligible() -> bool:
	if is_mq2_complete():
		return false
	if not (completed_subquests.has("2.1") and completed_subquests.has("2.2") and completed_subquests.has("2.3") and completed_subquests.has("2.4")):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ02_01")) and bool(gsm.call("has_played_cutscene", "CS_MQ02_02")) and not bool(gsm.call("has_played_cutscene", "CS_MQ02_03"))
	return true


func commit_cs_mq02_01() -> bool:
	var gsm := _get_gsm()
	if not gsm or not completed_subquests.has("2.1"):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ02_01")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ02_01")
	var d := gsm.get("mq2_state") as Dictionary
	d["cs_mq02_01_done"] = true
	if not completed_subquests.has("2.2") and not is_mq2_complete():
		current_subquest_id = "2.2"
	if not already:
		subquest_activated.emit("2.2")
		quest_updated.emit("2.2")
		return true
	return false


func commit_cs_mq02_02() -> bool:
	var gsm := _get_gsm()
	if not gsm or not has_all_sq24_sources():
		return false
	var d := gsm.get("mq2_state") as Dictionary
	if not bool(d.get("sq24_compared", false)):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ02_02")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ02_02")
	d["cs_mq02_02_done"] = true
	d["riverside_lead_recorded"] = true
	InventoryManager.log_evidence("ev_riverside_lead", "Riverside Survey Lead", "Aling Rosa noted Elias had concerns of his own and suggested the riverside survey may reveal more.")
	if not completed_subquests.has("2.4"):
		complete_subquest("2.4")
	elif not already:
		quest_updated.emit("2.4")
	return not already


func commit_cs_mq02_03() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var already := is_mq2_complete()
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ02_03")
	var d := gsm.get("mq2_state") as Dictionary
	d["cs_mq02_03_done"] = true
	d["mq2_completed"] = true
	for req_id: String in ["2.1", "2.2", "2.3", "2.4"]:
		completed_subquests[req_id] = true
	completed_chapters["2"] = true
	if current_subquest_id in ["", "2.1", "2.2", "2.3", "2.4"]:
		current_subquest_id = "3.1"
	var ml := Engine.get_main_loop() as SceneTree
	var wr := ml.root.get_node_or_null("WorldRouter") if ml else null
	if wr and wr.has_method("discover_area"):
		wr.call("discover_area", "map03_riverside")
	if not already:
		_refresh_optional_availability()
		chapter_completed.emit(2)
		subquest_activated.emit("3.1")
		quest_updated.emit("3.1")
		return true
	return false


func is_mq3_complete() -> bool:
	if is_chapter_completed(3):
		return true
	var gsm := _get_gsm()
	if gsm:
		if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ03_03")):
			return true
		var mq3: Variant = gsm.get("mq3_state")
		if mq3 is Dictionary and bool((mq3 as Dictionary).get("mq3_completed", false)):
			return true
	return current_subquest_id.begins_with("4.") or current_subquest_id.begins_with("5.") or current_subquest_id.begins_with("6.")


func is_sq31_active() -> bool:
	return is_mq2_complete() and not is_mq3_complete() and not completed_subquests.has("3.1") and current_subquest_id == "3.1"


func is_cs_mq03_01_eligible() -> bool:
	if not is_mq2_complete() or is_mq3_complete() or not completed_subquests.has("3.1"):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ03_01")):
		return false
	return true


func is_sq32_active() -> bool:
	if is_mq3_complete() or completed_subquests.has("3.2"):
		return false
	var gsm := _get_gsm()
	var cs1 := bool(gsm.call("has_played_cutscene", "CS_MQ03_01")) if (gsm and gsm.has_method("has_played_cutscene")) else false
	return completed_subquests.has("3.1") and cs1 and current_subquest_id == "3.2"


func is_sq33_active() -> bool:
	return not is_mq3_complete() and completed_subquests.has("3.2") and not completed_subquests.has("3.3") and current_subquest_id == "3.3"


func get_sq33_survey_count() -> int:
	var gsm := _get_gsm()
	if not gsm:
		return 0
	var d: Variant = gsm.get("mq3_state")
	if d is Dictionary and (d as Dictionary).get("inspected_survey_ids", null) is Array:
		return ((d as Dictionary)["inspected_survey_ids"] as Array).size()
	return 0


func has_all_sq33_sources() -> bool:
	var has_ref := InventoryManager.evidence.has("ev_barangay_meeting_ref") or InventoryManager.evidence.has("ev_barangay_land_records")
	return get_sq33_survey_count() >= 3 and has_ref


func is_cs_mq03_02_eligible() -> bool:
	if not is_sq33_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ03_02")):
		return false
	var mq3: Variant = gsm.get("mq3_state")
	return has_all_sq33_sources() and (mq3 is Dictionary) and bool((mq3 as Dictionary).get("sq33_compared", false))


func is_cs_mq03_03_eligible() -> bool:
	if is_mq3_complete():
		return false
	if not (completed_subquests.has("3.1") and completed_subquests.has("3.2") and completed_subquests.has("3.3")):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ03_01")) and bool(gsm.call("has_played_cutscene", "CS_MQ03_02")) and not bool(gsm.call("has_played_cutscene", "CS_MQ03_03"))
	return true


func commit_sq31_tomatoes_planted() -> bool:
	if not is_sq31_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	(gsm.get("mq3_state") as Dictionary)["sq31_complete"] = true
	complete_subquest("3.1")
	return true


func commit_cs_mq03_01() -> bool:
	var gsm := _get_gsm()
	if not gsm or not completed_subquests.has("3.1"):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ03_01")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ03_01")
	var d := gsm.get("mq3_state") as Dictionary
	d["guide_met"] = true
	d["cs_mq03_01_done"] = true
	if not bool(d.get("guide_route_complete", false)):
		var qo := gsm.get("quest_overrides") as Dictionary
		qo["mq3_guide_active"] = true
		qo["mq3_guide_waypoint"] = int(d.get("guide_waypoint_index", 0))
	if not completed_subquests.has("3.2") and not is_mq3_complete():
		current_subquest_id = "3.2"
	if not already:
		subquest_activated.emit("3.2")
		quest_updated.emit("3.2")
		return true
	return false


func validate_sq32_waypoint(step_idx: int) -> bool:
	if not is_sq32_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq3_state") as Dictionary
	var expected := int(d.get("guide_waypoint_index", 0))
	if step_idx != expected or step_idx < 0 or step_idx >= MQ3_GUIDE_WAYPOINTS.size():
		return false
	var next_idx := expected + 1
	d["guide_waypoint_index"] = next_idx
	var qo := gsm.get("quest_overrides") as Dictionary
	qo["mq3_guide_waypoint"] = next_idx
	if next_idx >= MQ3_GUIDE_WAYPOINTS.size():
		d["guide_route_complete"] = true
		qo["mq3_guide_active"] = false
		complete_subquest("3.2")
	else:
		quest_updated.emit("3.2")
	return true


func record_sq33_survey_marker(ev_id: String, ev_title: String, ev_summary: String) -> int:
	if not is_sq33_active() or not (ev_id in MQ3_SURVEY_EVIDENCE_IDS):
		return -1
	var gsm := _get_gsm()
	if not gsm:
		return -1
	var d := gsm.get("mq3_state") as Dictionary
	if not (d.get("inspected_survey_ids", null) is Array):
		d["inspected_survey_ids"] = []
	var arr := d["inspected_survey_ids"] as Array
	InventoryManager.log_evidence(ev_id, ev_title, ev_summary)
	if not arr.has(ev_id):
		arr.append(ev_id)
		quest_updated.emit("3.3")
	return arr.size()


func commit_sq33_comparison() -> bool:
	if not is_sq33_active() or not has_all_sq33_sources():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq3_state") as Dictionary
	if bool(d.get("sq33_compared", false)):
		return false
	d["sq33_compared"] = true
	quest_updated.emit("3.3")
	return true


func commit_cs_mq03_02() -> bool:
	var gsm := _get_gsm()
	if not gsm or not has_all_sq33_sources():
		return false
	var d := gsm.get("mq3_state") as Dictionary
	if not bool(d.get("sq33_compared", false)):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ03_02")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ03_02")
	d["cs_mq03_02_done"] = true
	d["survey_anomaly_recorded"] = true
	InventoryManager.log_evidence("ev_riverside_survey_anomaly", "Riverside Survey Anomaly", "Three riverside survey markers align with the barangay meeting notice, pointing toward an unexplained boundary survey anomaly.")
	if not completed_subquests.has("3.3"):
		complete_subquest("3.3")
	elif not already:
		quest_updated.emit("3.3")
	return not already


func commit_cs_mq03_03() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var already := is_mq3_complete()
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ03_03")
	var d := gsm.get("mq3_state") as Dictionary
	d["cs_mq03_03_done"] = true
	d["mq3_completed"] = true
	for req_id: String in ["3.1", "3.2", "3.3"]:
		completed_subquests[req_id] = true
	completed_chapters["3"] = true
	if current_subquest_id in ["", "3.1", "3.2", "3.3"]:
		current_subquest_id = "4.1"
	var ml := Engine.get_main_loop() as SceneTree
	var wr := ml.root.get_node_or_null("WorldRouter") if ml else null
	if wr and wr.has_method("discover_area"):
		wr.call("discover_area", "map04_newdawn")
	if not already:
		_refresh_optional_availability()
		chapter_completed.emit(3)
		subquest_activated.emit("4.1")
		quest_updated.emit("4.1")
		return true
	return false


func is_sq41_active() -> bool:
	return is_mq3_complete() and not is_mq4_complete() and not completed_subquests.has("4.1") and current_subquest_id == "4.1"


func is_cs_mq04_01_eligible() -> bool:
	if not is_sq41_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ04_01")):
		return false
	var mq4: Variant = gsm.get("mq4_state")
	return (mq4 is Dictionary) and bool((mq4 as Dictionary).get("sq41_corn_planted", false))


func is_sq42_active() -> bool:
	return not is_mq4_complete() and completed_subquests.has("4.1") and not completed_subquests.has("4.2") and current_subquest_id == "4.2"


func is_cs_mq04_02_eligible() -> bool:
	if not is_sq42_active():
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ04_02")):
		return false
	return true


func is_sq43_active() -> bool:
	if is_mq4_complete() or completed_subquests.has("4.3"):
		return false
	var gsm := _get_gsm()
	var cs2 := bool(gsm.call("has_played_cutscene", "CS_MQ04_02")) if (gsm and gsm.has_method("has_played_cutscene")) else false
	return completed_subquests.has("4.2") and cs2 and current_subquest_id == "4.3"


func has_all_sq43_sources() -> bool:
	return (
		InventoryManager.evidence.has("ev_nico_abduction_testimony")
		and InventoryManager.evidence.has("ev_elias_journal")
		and InventoryManager.evidence.has("ev_newdawn_vehicle_log")
	)


func is_cs_mq04_03_eligible() -> bool:
	if not is_sq43_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	if gsm.has_method("has_played_cutscene") and bool(gsm.call("has_played_cutscene", "CS_MQ04_03")):
		return false
	var mq4: Variant = gsm.get("mq4_state")
	return has_all_sq43_sources() and (mq4 is Dictionary) and bool((mq4 as Dictionary).get("sq43_compared", false))


func is_cs_mq04_04_eligible() -> bool:
	if is_mq4_complete():
		return false
	if not (completed_subquests.has("4.1") and completed_subquests.has("4.2") and completed_subquests.has("4.3")):
		return false
	var gsm := _get_gsm()
	if gsm and gsm.has_method("has_played_cutscene"):
		return bool(gsm.call("has_played_cutscene", "CS_MQ04_01")) and bool(gsm.call("has_played_cutscene", "CS_MQ04_02")) and bool(gsm.call("has_played_cutscene", "CS_MQ04_03")) and not bool(gsm.call("has_played_cutscene", "CS_MQ04_04"))
	return true


func record_sq41_corn_planted() -> bool:
	if not is_sq41_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq4_state") as Dictionary
	if bool(d.get("sq41_corn_planted", false)):
		return false
	d["sq41_corn_planted"] = true
	_check_sq41_completion()
	quest_updated.emit("4.1")
	return true


func commit_cs_mq04_01() -> bool:
	var gsm := _get_gsm()
	if not gsm or not is_sq41_active():
		return false
	var d := gsm.get("mq4_state") as Dictionary
	if not bool(d.get("sq41_corn_planted", false)):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ04_01")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ04_01")
	d["cs_mq04_01_done"] = true
	d["account_dario"] = true
	_check_sq41_completion()
	if not already:
		quest_updated.emit("4.1")
		return true
	return false


func record_sq41_grower_ramil() -> bool:
	if not is_sq41_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq4_state") as Dictionary
	if bool(d.get("account_ramil", false)):
		return false
	d["account_ramil"] = true
	_check_sq41_completion()
	quest_updated.emit("4.1")
	return true


func record_sq41_public_notice() -> bool:
	if not is_sq41_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq4_state") as Dictionary
	var was := bool(d.get("public_notice_inspected", false))
	d["public_notice_inspected"] = true
	InventoryManager.log_evidence("ev_newdawn_permit_notice", "NewDawn Public Development Notice", "Notice lists construction Mar–Dec 2025 under MPDO — yet on-site building is still at raw concrete frame stage.")
	_check_sq41_completion()
	if not was:
		quest_updated.emit("4.1")
	return not was


func _check_sq41_completion() -> void:
	if not is_sq41_active():
		return
	var gsm := _get_gsm()
	if not gsm:
		return
	var d := gsm.get("mq4_state") as Dictionary
	if bool(d.get("sq41_corn_planted", false)) and bool(d.get("cs_mq04_01_done", false)) and bool(d.get("account_dario", false)) and bool(d.get("account_ramil", false)) and bool(d.get("public_notice_inspected", false)):
		d["sq41_complete"] = true
		complete_subquest("4.1")


func commit_cs_mq04_02() -> bool:
	var gsm := _get_gsm()
	if not gsm or not completed_subquests.has("4.1"):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ04_02")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ04_02")
	var d := gsm.get("mq4_state") as Dictionary
	d["cs_mq04_02_done"] = true
	d["nico_partial_testimony_recorded"] = true
	var qo := gsm.get("quest_overrides") as Dictionary
	qo["mq4_nico_safe_testimony"] = true
	InventoryManager.log_evidence("ev_nico_abduction_testimony", "Nico Reyes Safe Testimony", "Nico recalls seeing someone taking Elias away in a company vehicle, though he does not know where they went.")
	if not completed_subquests.has("4.2"):
		complete_subquest("4.2")
	elif not already:
		quest_updated.emit("4.3")
	return not already


func record_sq43_vehicle_log() -> bool:
	if not is_sq43_active():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq4_state") as Dictionary
	var was := bool(d.get("vehicle_log_inspected", false))
	d["vehicle_log_inspected"] = true
	InventoryManager.log_evidence("ev_newdawn_vehicle_log", "Supplier & Vehicle Log (NDD-SVR-021)", "Independent public service lot log records Cargo Truck NDD-7390 and white NewDawn service pickups operating late on the evening Elias vanished.")
	if not was:
		quest_updated.emit("4.3")
	return not was


func commit_sq43_comparison() -> bool:
	if not is_sq43_active() or not has_all_sq43_sources():
		return false
	var gsm := _get_gsm()
	if not gsm:
		return false
	var d := gsm.get("mq4_state") as Dictionary
	if bool(d.get("sq43_compared", false)):
		return false
	d["sq43_compared"] = true
	quest_updated.emit("4.3")
	return true


func commit_cs_mq04_03() -> bool:
	var gsm := _get_gsm()
	if not gsm or not has_all_sq43_sources():
		return false
	var d := gsm.get("mq4_state") as Dictionary
	if not bool(d.get("sq43_compared", false)):
		return false
	var already := bool(gsm.call("has_played_cutscene", "CS_MQ04_03")) if gsm.has_method("has_played_cutscene") else false
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ04_03")
	d["cs_mq04_03_done"] = true
	d["corroboration_ready"] = true
	if not completed_subquests.has("4.3"):
		complete_subquest("4.3")
	elif not already:
		quest_updated.emit("4.3")
	return not already


func commit_cs_mq04_04() -> bool:
	var gsm := _get_gsm()
	if not gsm:
		return false
	var already := is_mq4_complete()
	if gsm.has_method("mark_cutscene_played"):
		gsm.call("mark_cutscene_played", "CS_MQ04_04")
	var d := gsm.get("mq4_state") as Dictionary
	d["cs_mq04_04_done"] = true
	d["abduction_corroborated"] = true
	d["mq4_completed"] = true
	var mq5: Variant = gsm.get("mq5_state")
	if mq5 is Dictionary:
		(mq5 as Dictionary)["mq4_handoff_ready"] = true
	InventoryManager.log_evidence("ev_abduction_corroborated", "Elias's Disappearance — Abduction Corroborated", "Nico's testimony, Elias's journal, and the independent vehicle log corroborate that Elias was taken involuntarily.")
	for req_id: String in ["4.1", "4.2", "4.3"]:
		completed_subquests[req_id] = true
	completed_chapters["4"] = true
	if current_subquest_id in ["", "4.1", "4.2", "4.3"]:
		current_subquest_id = "5.1"
	if not already:
		_refresh_optional_availability()
		chapter_completed.emit(4)
		subquest_activated.emit("5.1")
		quest_updated.emit("5.1")
		return true
	return false
