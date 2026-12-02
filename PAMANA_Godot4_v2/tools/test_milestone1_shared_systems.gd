extends Node
## Automated Runtime Verification Suite — Milestone 1: Shared Systems Foundation (V2.0)
## Runs inside the actual Godot 4.7.2 runtime with all autoloads live.

var _passed: int = 0
var _failed: int = 0
var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _assert(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] %s" % label)
	else:
		_failed += 1
		_failures.append(label)
		printerr("[FAIL] %s" % label)


func _run_all_tests() -> void:
	print("=== PAMANA V2.0 MILESTONE 1 — SHARED SYSTEMS RUNTIME VERIFICATION ===")
	_test_protagonist_and_guide_variants()
	_test_quest_manager_20_and_5_optional()
	_test_world_router_map_gates()
	_test_cinematic_coordinator_lock_skip_idempotency()
	_test_audio_manager_and_markers()
	_test_save_load_checkpoint_and_16_truth_table()
	_test_live_scene_instantiation()

	print("=====================================================================")
	print("MILESTONE 1 SUMMARY: %d PASSED, %d FAILED" % [_passed, _failed])
	if _failed > 0:
		for f: String in _failures:
			printerr("  -> FAILED: %s" % f)
		get_tree().quit(1)
	else:
		print("ALL MILESTONE 1 SHARED SYSTEMS TESTS PASSED!")
		get_tree().quit(0)


func _test_protagonist_and_guide_variants() -> void:
	GameStateManager.start_fresh_game("male", "Marco")
	_assert(GameStateManager.get_mc_char_id() == "PAM-MC-MALE", "Male MC -> PAM-MC-MALE")
	_assert(GameStateManager.get_active_guide_id() == "PAM-MAYA", "Male MC -> Guide PAM-MAYA")
	_assert(QuestManager.current_subquest_id == "", "New Game does not prematurely activate SQ 1.1")
	_assert(not GameStateManager.prologue_completed, "New Game starts with prologue_completed = false")

	GameStateManager.start_fresh_game("female", "Lia")
	_assert(GameStateManager.get_mc_char_id() == "PAM-MC-FEMALE", "Female MC -> PAM-MC-FEMALE")
	_assert(GameStateManager.get_active_guide_id() == "PAM-MIKO", "Female MC -> Guide PAM-MIKO")
	_assert(GameStateManager.get_active_young_mc_id() == "PAM-CUT-YOUNG-MC-FEMALE", "Female Young MC -> PAM-CUT-YOUNG-MC-FEMALE")


func _test_quest_manager_20_and_5_optional() -> void:
	GameStateManager.start_fresh_game("male", "Marco")
	_assert(QuestManager.ORDER.size() == 20, "QuestManager defines exactly 20 required subquests")
	_assert(QuestManager.OPTIONAL_ORDER.size() == 5, "QuestManager defines exactly 5 optional side quests")

	# Out-of-order protection
	_assert(not QuestManager.activate_subquest("1.2"), "Cannot activate SQ 1.2 before SQ 1.1 completed")
	_assert(not QuestManager.complete_subquest("2.1"), "Cannot complete SQ 2.1 out of order")
	_assert(not QuestManager.complete_chapter(1), "Cannot complete MQ1 before SQ 1.1–1.4 completed")
	_assert(QuestManager.get_optional_state("SQ1") == "locked", "SQ1 locked during MQ1")

	# Journal deduction must NOT grant optional rescue readiness flags
	InventoryManager.log_evidence("ev_rally_poster", "Poster", "Test")
	InventoryManager.log_evidence("ev_newdawn_permit_notice", "Notice", "Test")
	var link_res := GameStateManager.try_link_evidence("ev_rally_poster", "ev_newdawn_permit_notice")
	_assert(bool(link_res.get("matched", false)), "Journal deduction still matches valid pair")
	_assert(GameStateManager.get_rescue_readiness_count() == 0, "Journal deduction NEVER flips optional rescue readiness flags")

	# Sequential MQ1 walkthrough
	_assert(QuestManager.activate_subquest("1.1"), "Activate SQ 1.1")
	QuestManager.set_objective_flag("sq1_1_photo", true)
	_assert(bool(QuestManager.get_objective_flag("sq1_1_photo")), "Objective flag persisted in QuestManager")
	_assert(QuestManager.complete_subquest("1.1"), "Complete SQ 1.1 -> auto-activates 1.2")
	_assert(QuestManager.current_subquest_id == "1.2", "Current subquest is 1.2")
	_assert(QuestManager.complete_subquest("1.2"), "Complete SQ 1.2 -> 1.3")
	_assert(QuestManager.complete_subquest("1.3"), "Complete SQ 1.3 -> 1.4")
	_assert(QuestManager.complete_subquest("1.4"), "Complete SQ 1.4 -> holds for CS_MQ01_03")
	_assert(QuestManager.current_subquest_id == "", "Holds before MQ1 finale cutscene")
	_assert(QuestManager.complete_chapter(1), "Complete MQ1 chapter after 1.1–1.4")

	# Optional SQ1 unlocks in MQ2 and exclusively sets sq1_community_support
	_assert(QuestManager.get_optional_state("SQ1") == "available", "SQ1 becomes available once MQ1 completes")
	_assert(QuestManager.activate_optional_quest("SQ1"), "Activate SQ1")
	_assert(QuestManager.complete_optional_quest("SQ1"), "Complete SQ1")
	_assert(bool(GameStateManager.rescue_readiness["sq1_community_support"]), "SQ1 sets sq1_community_support")
	_assert(GameStateManager.get_rescue_readiness_count() == 1, "Readiness count is 1/3 after SQ1")

	# Complete MQ2–MQ5 sequentially to verify all 20 subquests + SQ2/SQ3 isolation
	_assert(QuestManager.activate_subquest("2.1"), "Activate SQ 2.1")
	_assert(QuestManager.complete_subquest("2.1"), "Complete SQ 2.1 -> holds for CS_MQ02_01")
	_assert(QuestManager.current_subquest_id == "", "Holds before CS_MQ02_01")
	_assert(QuestManager.activate_subquest("2.2"), "Activate SQ 2.2 after welcome")
	_assert(QuestManager.complete_subquest("2.2"), "Complete SQ 2.2 -> 2.3")
	_assert(QuestManager.complete_subquest("2.3"), "Complete SQ 2.3 -> 2.4")
	_assert(QuestManager.complete_subquest("2.4"), "Complete SQ 2.4 -> holds for CS_MQ02_03")
	_assert(QuestManager.complete_chapter(2), "Complete MQ2")

	# SQ2 must NOT alter rescue readiness
	_assert(QuestManager.activate_optional_quest("SQ2"), "Activate SQ2 in MQ3 window")
	_assert(QuestManager.complete_optional_quest("SQ2"), "Complete SQ2")
	_assert(GameStateManager.get_rescue_readiness_count() == 1, "SQ2 does NOT change rescue readiness")

	_assert(QuestManager.activate_subquest("3.1"), "Activate 3.1")
	_assert(QuestManager.complete_subquest("3.1"), "Complete 3.1")
	_assert(QuestManager.activate_subquest("3.2"), "Activate 3.2")
	_assert(QuestManager.complete_subquest("3.2"), "Complete 3.2 -> 3.3")
	_assert(QuestManager.complete_subquest("3.3"), "Complete 3.3")
	_assert(QuestManager.complete_chapter(3), "Complete MQ3")

	# SQ3 must NOT alter rescue readiness
	_assert(QuestManager.activate_optional_quest("SQ3"), "Activate SQ3 in MQ4 window")
	_assert(QuestManager.complete_optional_quest("SQ3"), "Complete SQ3")
	_assert(GameStateManager.get_rescue_readiness_count() == 1, "SQ3 does NOT change rescue readiness")

	_assert(QuestManager.activate_subquest("4.1"), "Activate 4.1")
	_assert(QuestManager.complete_subquest("4.1"), "Complete 4.1 -> 4.2")
	_assert(QuestManager.complete_subquest("4.2"), "Complete 4.2 -> 4.3")
	_assert(QuestManager.complete_subquest("4.3"), "Complete 4.3")
	_assert(QuestManager.complete_chapter(4), "Complete MQ4")

	_assert(QuestManager.activate_subquest("5.1"), "Activate 5.1")
	_assert(QuestManager.complete_subquest("5.1"), "Complete 5.1 -> 5.2")
	_assert(QuestManager.complete_subquest("5.2"), "Complete 5.2 -> 5.3")
	_assert(QuestManager.complete_subquest("5.3"), "Complete 5.3")
	_assert(QuestManager.complete_chapter(5), "Complete MQ5 -> MQ6 available")
	_assert(QuestManager.mq6_available and not QuestManager.mq6_started, "MQ6 available but not auto-started")

	_assert(QuestManager.activate_optional_quest("SQ4") and QuestManager.complete_optional_quest("SQ4"), "SQ4 sets CEO evidence flag")
	_assert(QuestManager.activate_optional_quest("SQ5") and QuestManager.complete_optional_quest("SQ5"), "SQ5 sets Rescue Backup flag")
	_assert(GameStateManager.get_rescue_readiness_count() == 3, "Readiness count is 3/3 after SQ1+SQ4+SQ5")


func _test_world_router_map_gates() -> void:
	GameStateManager.start_fresh_game("male", "Marco")
	# MQ1: Farm only
	_assert(WorldRouter.is_area_unlocked("map01a_farm"), "MQ1: Farm open")
	_assert(WorldRouter.is_area_unlocked("map01a_interior"), "MQ1: Farmhouse interior open")
	var g_vil := WorldRouter.can_access_area("map02_barangay")
	_assert(not bool(g_vil["allowed"]) and str(g_vil["reason"]) == "I should finish what I need to do here first.", "MQ1: Barangay locked with Appendix D line")
	_assert(not WorldRouter.is_area_unlocked("map03_riverside"), "MQ1: Riverside locked")
	_assert(not WorldRouter.is_area_unlocked("map04_newdawn"), "MQ1: NewDawn locked")
	_assert(not bool(WorldRouter.can_access_restricted_annex()["allowed"]), "MQ1: Restricted Annex locked")
	_assert(not bool(WorldRouter.can_access_free_farming()["allowed"]), "MQ1: Free Farming locked")

	# Direct travel_to must be rejected during MQ1
	var blocked_caught := [false]
	var cb := func(_aid: String, _r: String): blocked_caught[0] = true
	WorldRouter.travel_blocked.connect(cb)
	var tr_res := await WorldRouter.travel_to("map02_barangay", "from_farm")
	WorldRouter.travel_blocked.disconnect(cb)
	_assert((not tr_res) and bool(blocked_caught[0]), "WorldRouter.travel_to rejects locked map and emits travel_blocked")

	# Unlock MQ1 -> Village opens, River still locked
	for id: String in ["1.1", "1.2", "1.3", "1.4"]:
		QuestManager.completed_subquests[id] = true
	QuestManager.complete_chapter(1)
	_assert(WorldRouter.is_area_unlocked("map02_barangay"), "MQ2: Barangay unlocked after MQ1 completion")
	var g_riv := WorldRouter.can_access_area("map03_riverside")
	_assert(not bool(g_riv["allowed"]) and str(g_riv["reason"]) == "I still need to finish helping around the barangay.", "MQ2: Riverside locked with Appendix D line")

	# Unlock MQ2 -> River opens, NewDawn still locked
	for id: String in ["2.1", "2.2", "2.3", "2.4"]:
		QuestManager.completed_subquests[id] = true
	QuestManager.complete_chapter(2)
	_assert(WorldRouter.is_area_unlocked("map03_riverside"), "MQ3: Riverside unlocked after MQ2 completion")
	var g_nd := WorldRouter.can_access_area("map04_newdawn")
	_assert(not bool(g_nd["allowed"]) and str(g_nd["reason"]) == "Let's finish the survey before heading farther.", "MQ3: NewDawn locked with Appendix D line")

	# Unlock MQ3 -> NewDawn public opens, Restricted Annex still locked
	for id: String in ["3.1", "3.2", "3.3"]:
		QuestManager.completed_subquests[id] = true
	QuestManager.complete_chapter(3)
	_assert(WorldRouter.is_area_unlocked("map04_newdawn"), "MQ4: NewDawn public unlocked after MQ3 completion")
	var g_anx := WorldRouter.can_access_restricted_annex()
	_assert(not bool(g_anx["allowed"]) and str(g_anx["reason"]) == "I should keep to the areas I'm allowed to visit.", "MQ4–5: Restricted Annex locked with Appendix D line")

	# MQ6 started -> Restricted Annex opens, Free Farming STILL locked
	QuestManager.mq6_started = true
	_assert(bool(WorldRouter.can_access_restricted_annex()["allowed"]), "MQ6: Restricted Annex accessible under official response")
	_assert(not bool(WorldRouter.can_access_free_farming()["allowed"]), "MQ6: Free Farming remains locked (deferred ending handoff)")


func _test_cinematic_coordinator_lock_skip_idempotency() -> void:
	GameStateManager.start_fresh_game("female", "Lia")
	_assert(CinematicCoordinator.SCENE_IDS.size() == 19, "CinematicCoordinator registers CS_INTRO_01 + 18 real-time scene IDs")

	# Stage pending Part 2
	_assert(CinematicCoordinator.stage_pending_scene("CS_INTRO_02", "north_approach"), "Stage pending CS_INTRO_02")
	_assert(CinematicCoordinator.has_pending_scene("CS_INTRO_02"), "Pending CS_INTRO_02 detectable")

	# Create dummy player, camera, HUD to verify snapshot/restore
	var dummy_cam := Camera2D.new()
	dummy_cam.zoom = Vector2(1.15, 1.15)
	dummy_cam.position = Vector2(12, 34)
	add_child(dummy_cam)

	var dummy_hud := Control.new()
	dummy_hud.visible = true
	add_child(dummy_hud)

	var start_min := TimeManager.current_minutes
	var claim := CinematicCoordinator.claim_scene("CS_INTRO_02", {
		"camera": dummy_cam,
		"hud": dummy_hud,
		"hide_hud": true,
		"pause_clock": true,
	})
	_assert(bool(claim.get("ok", false)), "Claim exclusive cinematic token for CS_INTRO_02")
	_assert(CinematicCoordinator.is_active(), "Coordinator reports active")
	_assert(TimeManager.is_paused(), "TimeManager paused during cinematic")
	_assert(not dummy_hud.visible, "HUD hidden during cinematic")

	# Second concurrent claim MUST fail
	var claim2 := CinematicCoordinator.claim_scene("CS_MQ01_02", {})
	_assert(not bool(claim2.get("ok", false)), "Single-token exclusivity blocks concurrent scene claim")

	# Simulate cinematic camera pan
	dummy_cam.top_level = true
	dummy_cam.zoom = Vector2(1.4, 1.4)
	dummy_cam.position = Vector2(500, 500)

	# Consequential choice gate blocks skip
	CinematicCoordinator.set_consequential_choice_gate(true)
	_assert(not CinematicCoordinator.can_skip(), "Skip blocked while consequential choice pending")
	var bad_skip := CinematicCoordinator.commit_scene_finish("CS_INTRO_02", int(claim["attempt_id"]), true)
	_assert(not bad_skip, "commit_scene_finish rejects skip when choice gate active")
	CinematicCoordinator.set_consequential_choice_gate(false)
	_assert(CinematicCoordinator.can_skip(), "Skip re-enabled after choice resolved")

	# Commit finish (idempotent mutator counter)
	var mutate_count := [0]
	var mutator := func(_skipped: bool):
		mutate_count[0] = int(mutate_count[0]) + 1
		QuestManager.activate_subquest("1.1")

	var ok1 := CinematicCoordinator.commit_scene_finish("CS_INTRO_02", int(claim["attempt_id"]), true, mutator)
	var ok2 := CinematicCoordinator.commit_scene_finish("CS_INTRO_02", int(claim["attempt_id"]), false, mutator)
	_assert(ok1 and (not ok2) and int(mutate_count[0]) == 1, "Idempotent finish/skip executes state mutator exactly once")
	_assert(CinematicCoordinator.is_scene_completed("CS_INTRO_02"), "CS_INTRO_02 durably marked completed")
	_assert(not CinematicCoordinator.has_pending_scene("CS_INTRO_02"), "Pending flag cleared after commit")
	_assert(not TimeManager.is_paused() and absf(TimeManager.current_minutes - start_min) < 0.001, "Clock unpaused & preserved exact timestamp")
	_assert(dummy_hud.visible, "HUD visibility restored after cinematic")
	_assert((not dummy_cam.top_level) and dummy_cam.zoom.is_equal_approx(Vector2(1.15, 1.15)) and dummy_cam.position.is_equal_approx(Vector2(12, 34)), "Camera snapshot fully restored")

	# Interruption/abort test leaves uncompleted scene pending
	var c_abort := CinematicCoordinator.claim_scene("CS_MQ01_02", {"hud": dummy_hud, "pause_clock": true})
	_assert(bool(c_abort.get("ok", false)), "Claim CS_MQ01_02 for abort test")
	CinematicCoordinator.abort_scene("CS_MQ01_02", true, "rosa_anchor")
	_assert(not CinematicCoordinator.is_active(), "Abort releases lock")
	_assert(not CinematicCoordinator.is_scene_completed("CS_MQ01_02"), "Abort does NOT mark scene completed")
	_assert(CinematicCoordinator.has_pending_scene("CS_MQ01_02"), "Abort restores scene as pending")
	_assert(dummy_hud.visible and not TimeManager.is_paused(), "Abort restores HUD and clock")

	dummy_cam.queue_free()
	dummy_hud.queue_free()


func _test_audio_manager_and_markers() -> void:
	_assert(AudioManager.MUSIC_CUES.size() >= 26, "AudioManager registers all Appendix G working music cues")
	_assert(AudioBusExists("BGM") and AudioBusExists("SFX"), "AudioManager ensures BGM and SFX buses exist")
	AudioManager.play_music("the_silent_farm", 0.0)
	_assert(AudioManager.active_music_cue == "the_silent_farm", "AudioManager tracks active music cue cleanly in silent fallback")
	AudioManager.push_cinematic_snapshot()
	AudioManager.play_music("unspoken_concerns", 0.0)
	AudioManager.set_dialogue_ducked(true)
	_assert(AudioManager.is_dialogue_ducked, "Dialogue ducking state active")
	AudioManager.pop_cinematic_snapshot()
	_assert(AudioManager.active_music_cue == "the_silent_farm" and not AudioManager.is_dialogue_ducked, "AudioManager snapshot push/pop restores prior cue & ducking")

	var markers := ObjectiveMarkerLayer.new()
	add_child(markers)
	markers.set_destination_ring(true, Vector2(400, 300), "Farmhouse")
	markers.set_object_highlights([{"pos": Vector2(312, 108), "radius": 14.0}])
	markers.set_locked_exit_indicators([{"pos": Vector2(960, 420), "label": "Locked"}])
	markers.set_offscreen_target(true, Vector2(900, 300), "Aling Rosa")
	_assert(markers.visible, "ObjectiveMarkerLayer visible during ordinary gameplay")
	markers.clear_all()
	markers.queue_free()


func AudioBusExists(bus_name: String) -> bool:
	return AudioServer.get_bus_index(bus_name) >= 0


func _test_save_load_checkpoint_and_16_truth_table() -> void:
	var test_save_path := "user://test_m1_save.json"
	var test_cp_path := "user://test_m1_checkpoint.json"

	GameStateManager.start_fresh_game("female", "Lia")
	QuestManager.activate_subquest("1.1")
	QuestManager.set_objective_flag("sq1_1_photo", true)
	QuestManager.set_objective_flag("sq1_1_desk", true)
	CinematicCoordinator.completed_scenes["CS_INTRO_01"] = true
	CinematicCoordinator.stage_pending_scene("CS_INTRO_02", "north_approach")
	GameStateManager.mark_npc_first_meeting("aling_rosa")
	InventoryManager.pesos = 345
	TimeManager.set_time(3, 510.0, false)

	_assert(GameStateManager.save_game(false, null, test_save_path), "Save v3 normal slot")

	# Save separate checkpoint with different pesos & day
	InventoryManager.pesos = 777
	TimeManager.set_time(6, 720.0, false)
	_assert(GameStateManager.save_game(true, null, test_cp_path), "Save v3 protected MQ6 checkpoint")

	# Wipe runtime state and reload normal slot
	GameStateManager.start_fresh_game("male", "Marco")
	_assert(GameStateManager.load_game(false, test_save_path, false), "Load v3 normal slot")
	_assert(GameStateManager.mc_gender == "female" and GameStateManager.mc_name == "Lia", "Restored female protagonist & name")
	_assert(InventoryManager.pesos == 345 and TimeManager.current_day == 3, "Restored normal slot pesos & day")
	_assert(bool(QuestManager.get_objective_flag("sq1_1_photo")) and bool(QuestManager.get_objective_flag("sq1_1_desk")), "Restored objective flags")
	_assert(CinematicCoordinator.is_scene_completed("CS_INTRO_01") and CinematicCoordinator.has_pending_scene("CS_INTRO_02"), "Restored cinematic completed & pending state")
	_assert(GameStateManager.has_met_npc("aling_rosa"), "Restored NPC first-meeting flag")

	# Load separate checkpoint -> independent from normal save
	_assert(GameStateManager.load_game(true, test_cp_path, false), "Load separate protected MQ6 checkpoint")
	_assert(InventoryManager.pesos == 777 and TimeManager.current_day == 6, "Protected checkpoint preserved independently")

	# Clean up test save files
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_cp_path))

	# Test unmade choice guard + ALL 16 truth table combinations (B01–B16)
	GameStateManager.start_fresh_game("male", "Marco")
	var pending_res := GameStateManager.evaluate_mq6_branch(1)
	_assert((not bool(pending_res.get("evaluated", true))) and str(pending_res.get("status", "")) == "pending_choice", "Unmade final choice stays pending (never defaults to Bad)")

	var all_16_ok := true
	var idx := 0
	for comm: bool in [false, true]:
		for ceo: bool in [false, true]:
			for bkp: bool in [false, true]:
				for safe_c: bool in [false, true]:
					idx += 1
					GameStateManager.rescue_readiness["sq1_community_support"] = comm
					GameStateManager.rescue_readiness["sq4_ceo_evidence"] = ceo
					GameStateManager.rescue_readiness["sq5_rescue_backup"] = bkp
					GameStateManager.mq6_branch_evaluation = {"evaluated": false, "attempt_id": 0, "eligible_route": ""}
					GameStateManager.record_mq6_final_choice("choice_test_%d" % idx, "safe" if safe_c else "unsafe", idx)
					var ev := GameStateManager.evaluate_mq6_branch(idx)
					var expected := "good" if (comm and ceo and bkp and safe_c) else "bad"
					if str(ev.get("eligible_route", "")) != expected:
						all_16_ok = false
					# Idempotent repeat call check
					var ev_repeat := GameStateManager.evaluate_mq6_branch(idx)
					if str(ev_repeat.get("eligible_route", "")) != expected:
						all_16_ok = false
	_assert(all_16_ok and idx == 16, "All 16 Ending Eligibility combinations (B01–B16) match V2.0 truth table")
	_assert(not InventoryManager.good_ending_unlocked, "Evaluating B16 Good eligibility does NOT unlock Free Farming early")


func _test_live_scene_instantiation() -> void:
	for spath: String in [
		"res://ui/main_menu.tscn",
		"res://world/map01a_family_farm.tscn",
		"res://world/map02_barangay_village.tscn",
		"res://world/map03_riverside_forest.tscn",
		"res://world/map04_newdawn_site.tscn",
	]:
		var packed := load(spath) as PackedScene
		_assert(packed != null, "Scene loads cleanly: %s" % spath)
		if packed != null:
			var inst := packed.instantiate()
			_assert(inst != null, "Scene instantiates cleanly: %s" % spath)
			if inst:
				inst.queue_free()
