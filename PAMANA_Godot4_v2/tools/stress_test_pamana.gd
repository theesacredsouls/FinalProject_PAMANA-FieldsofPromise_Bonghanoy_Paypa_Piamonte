extends Node
## PAMANA: Fields of Promise — Comprehensive Godot 4.7.2 Stress Test Suite
## Benchmarks & stress-tests:
##   S01: All 6 world scenes x 3 rapid load/unload cycles (load ms, static MB, orphan nodes)
##   S02: Full 33-character SpriteFrames & portraits cache stress
##   S03: 24-hour day/night + 15-NPC schedule thrashing on MAP 02 Village (300 frames)
##   S04: Rapid cutscene lock, overlap rejection, abort, and skip across MQ1/MQ5/MQ6/Endings
##   S05: HUD & modal open/close spam (50 cycles) + TimeManager pause-reason leak check
##   S06: 30-day farm grid & overnight growth + inventory/economy invariant stress
##   S07: 25x save/load/checkpoint roundtrips + corrupted JSON recovery
##   S08: Progression idempotency, locked-route fuzzing, & 500x ending truth-table fuzzing
##   S09: Intro Part 1 (HD Bible sprites x 22 beats x Male/Female x 3 cycles + skip spam) & Intro Part 2 live skip/leak stress

const TMP_SAVE := "res://tools/_tmp_stress_save.json"
const TMP_CP := "res://tools/_tmp_stress_cp.json"
const TMP_BAD := "res://tools/_tmp_stress_corrupt.json"

var _results: Array[Dictionary] = []
var _failures: int = 0
var _warnings: Array[String] = []


func _ready() -> void:
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	await get_tree().process_frame

	var t0 := Time.get_ticks_msec()
	await _s01_all_maps_load_unload_and_leaks()
	await _s02_all_33_characters_cache_stress()
	await _s03_map02_npc_schedule_and_daynight_thrash()
	await _s04_cutscene_directors_lock_skip_abort_spam()
	await _s05_modal_spam_and_pause_refcount()
	await _s06_farming_30_days_stress()
	await _s07_save_load_checkpoint_and_corruption()
	await _s08_progression_and_truth_table_fuzz()
	await _s09_intro_part1_hd_sprites_and_part2_stress()

	# Cleanup temporary files
	for p: String in [TMP_SAVE, TMP_CP, TMP_BAD]:
		var abs_p := ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(abs_p):
			DirAccess.remove_absolute(abs_p)

	var total_sec := float(Time.get_ticks_msec() - t0) / 1000.0
	print("\n================ PAMANA STRESS TEST REPORT ================")
	for r: Dictionary in _results:
		print("[%s] %s — %s" % ["PASS" if bool(r["ok"]) else "FAIL", str(r["id"]), str(r["detail"])])
	if not _warnings.is_empty():
		print("\n--- WARNINGS / OBSERVATIONS ---")
		for w: String in _warnings:
			print("  ! %s" % w)
	print("FINAL: %d/%d PASS in %.2fs | StaticMem=%.1f MB | Orphans=%d" % [
		_results.size() - _failures,
		_results.size(),
		total_sec,
		Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
	])
	get_tree().quit(0 if _failures == 0 else 1)


func _record(sid: String, ok: bool, detail: String) -> void:
	_results.append({"id": sid, "ok": ok, "detail": detail})
	if not ok:
		_failures += 1
	print("[%s] %s: %s" % ["PASS" if ok else "FAIL", sid, detail])


func _s01_all_maps_load_unload_and_leaks() -> void:
	GameStateManager.setup_mq6_preview_handoff("male", "Marco", true, true, true)
	var scenes: Array[String] = [
		"res://world/map01a_family_farm.tscn",
		"res://world/map01a_farmhouse_interior.tscn",
		"res://world/map02_barangay_village.tscn",
		"res://world/map02_barangay_hall_interior.tscn",
		"res://world/map03_riverside_forest.tscn",
		"res://world/map04_newdawn_site.tscn",
	]
	# Warmup 1 pass to separate one-time resource cache from true per-cycle leaks
	for sp: String in scenes:
		var pk := load(sp) as PackedScene
		var inst := pk.instantiate()
		add_child(inst)
		await get_tree().process_frame
		inst.queue_free()
		await get_tree().process_frame

	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var mem_before := Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	var max_load_ms := 0
	var total_loads := 0
	var sum_ms := 0

	for _cycle in range(3):
		for sp: String in scenes:
			var t_start := Time.get_ticks_msec()
			var pk := load(sp) as PackedScene
			if pk == null:
				_record("S01", false, "Failed to load scene: %s" % sp)
				return
			var inst := pk.instantiate()
			add_child(inst)
			await get_tree().process_frame
			var dt := Time.get_ticks_msec() - t_start
			max_load_ms = maxi(max_load_ms, dt)
			sum_ms += dt
			total_loads += 1
			inst.queue_free()
			await get_tree().process_frame
			await get_tree().process_frame

	var orphans_after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var mem_after := Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	var orphan_delta := orphans_after - orphans_before
	var mem_delta := mem_after - mem_before
	if orphan_delta > 0:
		_warnings.append("S01: Orphan node count grew by +%d across 18 scene cycles (before=%d, after=%d)" % [orphan_delta, orphans_before, orphans_after])
	if mem_delta > 25.0:
		_warnings.append("S01: Static memory grew by +%.1f MB across 18 scene cycles" % mem_delta)
	var avg_ms := float(sum_ms) / float(maxi(1, total_loads))
	var ok := total_loads == 18 and orphan_delta <= 12 and mem_delta < 50.0
	_record("S01", ok, "18_scene_cycles avg=%.1fms max=%dms mem=%.1f->%.1fMB(Δ%+.1f) orphans=%d->%d(Δ%+d)" % [
		avg_ms, max_load_ms, mem_before, mem_after, mem_delta, orphans_before, orphans_after, orphan_delta
	])


func _s02_all_33_characters_cache_stress() -> void:
	var t0 := Time.get_ticks_msec()
	var raw := FileAccess.get_file_as_string("res://art/characters/character_catalog.json")
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		_record("S02", false, "Could not parse character_catalog.json")
		return
	var cat := parsed as Dictionary
	var ids: Array[String] = []
	for k: Variant in cat.keys():
		ids.append(str(k))
	CharacterLibrary.preload_characters(ids)

	var missing_sf := 0
	var missing_ports := 0
	var total_ports := 0
	for cid: String in ids:
		var sf := CharacterLibrary.get_sprite_frames(cid)
		if sf == null or sf.get_animation_names().is_empty():
			missing_sf += 1
		var entry := cat[cid] as Dictionary
		var ports := entry.get("portraits", {}) as Dictionary
		for emo: Variant in ports.keys():
			total_ports += 1
			var tex := CharacterLibrary.get_portrait(cid, str(emo))
			if tex == null:
				missing_ports += 1
	var dt := Time.get_ticks_msec() - t0
	var ok := ids.size() == 33 and missing_sf == 0 and missing_ports == 0
	_record("S02", ok, "chars=%d/33 spriteframes_ok=%d portraits=%d missing_sf=%d missing_ports=%d time=%dms" % [
		ids.size(), ids.size() - missing_sf, total_ports, missing_sf, missing_ports, dt
	])


func _s03_map02_npc_schedule_and_daynight_thrash() -> void:
	GameStateManager.setup_mq5_preview_handoff("male", "Marco", true, false, false)
	var pk := load("res://world/map02_barangay_village.tscn") as PackedScene
	var village := pk.instantiate() as Node2D
	add_child(village)
	await get_tree().process_frame
	await get_tree().process_frame

	var coord := village.get_node_or_null("NPCLayer") as NpcSceneCoordinator
	var npc_count := coord.npcs.size() if coord else 0
	var max_frame_ms := 0.0
	var sum_frame_ms := 0.0
	var nan_detected := false
	var frames := 300

	for i in range(frames):
		# Sweep full 24h cycle (0..1439 min) twice over 300 frames -> triggers every schedule transition & night lanterns
		var sim_min := fmod(float(i) * 9.6, 1440.0)
		TimeManager.set_time(1 + (i / 150), sim_min, true)
		var f0 := Time.get_ticks_usec()
		await get_tree().process_frame
		var f_ms := float(Time.get_ticks_usec() - f0) / 1000.0
		sum_frame_ms += f_ms
		if f_ms > max_frame_ms:
			max_frame_ms = f_ms
		if coord:
			for npc: PamanaNPC in coord.npcs:
				if is_instance_valid(npc):
					if is_nan(npc.global_position.x) or is_nan(npc.global_position.y):
						nan_detected = true

	village.queue_free()
	await get_tree().process_frame
	var avg_ms := sum_frame_ms / float(frames)
	if max_frame_ms > 50.0:
		_warnings.append("S03: Peak frame time during 24h NPC schedule thrash was %.1fms (avg=%.1fms)" % [max_frame_ms, avg_ms])
	var ok := npc_count >= 14 and not nan_detected and avg_ms < 33.3
	_record("S03", ok, "npcs=%d frames=%d avg=%.2fms max=%.2fms nan=%s" % [npc_count, frames, avg_ms, max_frame_ms, str(nan_detected)])


func _s04_cutscene_directors_lock_skip_abort_spam() -> void:
	var all_ok := true
	var details: Array[String] = []

	# 1. MQ1 Director: lock overlap + abort + skip restore
	GameStateManager.start_fresh_game("male", "Marco")
	QuestManager.completed_subquests["1.1"] = true
	QuestManager.completed_subquests["1.2"] = true
	QuestManager.completed_subquests["1.3"] = true
	QuestManager.current_subquest_id = "1.4"
	var farm := (load("res://world/map01a_family_farm.tscn") as PackedScene).instantiate() as Node2D
	add_child(farm)
	await get_tree().process_frame
	var mq1_dir := farm.get_node_or_null("MQ1CutsceneDirector") as MQ1CutsceneDirector
	var mq1_ok := false
	if mq1_dir:
		var s1 := mq1_dir.request_scene("CS_MQ01_02")
		var overlap_rej := not mq1_dir.request_scene("CS_MQ01_03")
		mq1_dir.abort_and_restore("StressTestAbort")
		var not_paused_after_abort := not TimeManager.is_paused()
		var s2 := mq1_dir.request_scene("CS_MQ01_02")
		mq1_dir.trigger_skip()
		await get_tree().process_frame
		mq1_ok = s1 and overlap_rej and not_paused_after_abort and s2 and not mq1_dir.is_playing() and not TimeManager.is_paused()
	farm.queue_free()
	await get_tree().process_frame
	if not mq1_ok: all_ok = false
	details.append("MQ1=%s" % str(mq1_ok))

	# 2. MQ5 Director: lock + abort + rapid skip across CS_MQ05_01/02/03
	GameStateManager.setup_mq5_preview_handoff("female", "Lia", true, false, false)
	var hall := (load("res://world/map02_barangay_hall_interior.tscn") as PackedScene).instantiate() as Node2D
	add_child(hall)
	await get_tree().process_frame
	var mq5_dir := hall.get_node_or_null("MQ5CutsceneDirector") as MQ5CutsceneDirector
	var mq5_ok := false
	if mq5_dir:
		var a1 := mq5_dir.request_scene("CS_MQ05_01")
		var ov5 := not mq5_dir.request_scene("CS_MQ05_02")
		mq5_dir.abort_and_restore("StressTestAbort")
		var a2 := mq5_dir.request_scene("CS_MQ05_01")
		mq5_dir.trigger_skip()
		await get_tree().process_frame
		mq5_ok = a1 and ov5 and a2 and not mq5_dir.is_playing() and not TimeManager.is_paused()
	hall.queue_free()
	await get_tree().process_frame
	if not mq5_ok: all_ok = false
	details.append("MQ5=%s" % str(mq5_ok))

	# 3. MQ6 + Ending Directors: rapid cycle x 5
	GameStateManager.setup_mq6_preview_handoff("male", "Marco", true, true, true)
	QuestManager.start_mq6_mission(null, TMP_CP)
	var site := (load("res://world/map04_newdawn_site.tscn") as PackedScene).instantiate() as Node2D
	add_child(site)
	await get_tree().process_frame
	var mq6_dir := site.get_node_or_null("MQ6CutsceneDirector") as MQ6CutsceneDirector
	var end_dir := site.get_node_or_null("EndingCutsceneDirector") as EndingCutsceneDirector
	var mq6_end_ok := true
	if mq6_dir and end_dir:
		var c61 := mq6_dir.request_scene("CS_MQ06_01")
		var ov6 := not mq6_dir.request_scene("CS_MQ06_02")
		mq6_dir.trigger_skip()
		await get_tree().process_frame
		if not (c61 and ov6 and not mq6_dir.is_playing()):
			mq6_end_ok = false
		for k: String in ["good", "bad", "good", "bad"]:
			var es := end_dir.request_ending(k)
			var ov_e := not end_dir.request_ending("bad")
			end_dir.trigger_skip()
			await get_tree().process_frame
			var hud := site.get_node_or_null("UI/Map01AHud")
			if hud and hud.has_method("close_top_modal"):
				hud.call("close_top_modal")
			if not (es and ov_e and not end_dir.is_playing()):
				mq6_end_ok = false
	else:
		mq6_end_ok = false
	site.queue_free()
	await get_tree().process_frame
	TimeManager.remove_pause_reason("mq6_mission")
	if not mq6_end_ok or TimeManager.is_paused():
		all_ok = false
	details.append("MQ6+Endings=%s" % str(mq6_end_ok))
	details.append("clock_clean=%s" % str(not TimeManager.is_paused()))
	_record("S04", all_ok, " ".join(details))


func _s05_modal_spam_and_pause_refcount() -> void:
	GameStateManager.setup_mq6_preview_handoff("male", "Marco", true, false, true)
	var hall := (load("res://world/map02_barangay_hall_interior.tscn") as PackedScene).instantiate() as Node2D
	add_child(hall)
	await get_tree().process_frame
	var hud := hall.get_node_or_null("UI").get_child(0) as Map01AHud
	var rec := hall.get_node_or_null("UI/MQ5RecordsReviewModal") as MQ5RecordsReviewModal
	var rdy := hall.get_node_or_null("UI/RescueReadinessModal") as RescueReadinessModal
	var dlg := hall.get_node_or_null("UI/PamanaDialogueBox") as PamanaDialogueBox

	var t0 := Time.get_ticks_msec()
	for _i in range(50):
		hud.open_inventory(); hud.close_top_modal()
		hud.open_journal(0); hud.close_top_modal()
		hud.open_pause(); hud.close_top_modal()
		hud.open_save_load(); hud.close_top_modal()
		hud.open_mercado("buy"); hud.close_top_modal()
		hud.open_pandayan(); hud.close_top_modal()
		hud.open_character_setup(); hud.close_top_modal()
		hud.open_sleep_modal(); hud.close_top_modal()
		rec.open_mode("sq51"); rec.close_modal()
		rdy.open_readiness(); rdy.close_modal()
		dlg.start_dialogue([{"speaker": "Test", "text": "Stress line"}]); dlg.close_dialogue()
	await get_tree().process_frame
	var dt := Time.get_ticks_msec() - t0
	var leaked_pause := TimeManager.is_paused()
	var modal_still_open := hud.is_modal_open() or rec.visible or rdy.visible or dlg.is_dialogue_active()
	hall.queue_free()
	await get_tree().process_frame
	var ok := not leaked_pause and not modal_still_open
	_record("S05", ok, "550_modal_open_close_ops in %dms pause_leaked=%s modal_stuck=%s" % [dt, str(leaked_pause), str(modal_still_open)])


func _s06_farming_30_days_stress() -> void:
	GameStateManager.start_fresh_game("male", "Marco")
	QuestManager.commit_mq1_finale()
	InventoryManager.add_item("seed_pechay", 60)
	InventoryManager.add_item("seed_tomato", 30)
	var farm := (load("res://world/map01a_family_farm.tscn") as PackedScene).instantiate() as Node2D
	add_child(farm)
	await get_tree().process_frame

	var grid := farm.get_node_or_null("FarmPlotGrid") as FarmPlotGrid
	var planted := 0
	var harvested := 0
	var neg_inv := false

	if grid:
		var hoe_item := {"id": "tool_hoe", "kind": "tool"}
		var seed_item := {"id": "seed_pechay", "kind": "seed", "crop_id": "pechay", "label": "Pechay Seeds"}
		var can_item := {"id": "tool_watering_can", "kind": "tool"}
		var harv_item := {"id": "tool_harvest", "kind": "tool"}
		for day_i in range(30):
			for x in range(6):
				for y in range(4):
					var cell := Vector2i(x, y)
					grid.interact_cell(cell, hoe_item)
					if grid.interact_cell(cell, seed_item).begins_with("Planted"):
						planted += 1
					grid.interact_cell(cell, can_item)
					if grid.interact_cell(cell, harv_item).begins_with("Harvested"):
						harvested += 1
			grid.advance_overnight()
			TimeManager.advance_to_morning()
			for k: Variant in InventoryManager.items.keys():
				if int(InventoryManager.items[k]) < 0:
					neg_inv = true

	var had_grid := grid != null
	var lv := InventoryManager.farming_level
	var cap_ok := lv <= InventoryManager.MAX_STORY_LEVEL
	farm.queue_free()
	await get_tree().process_frame
	var ok := had_grid and planted >= 24 and harvested >= 24 and not neg_inv and cap_ok
	_record("S06", ok, "30_days planted=%d harvested=%d lv=%d(cap_ok=%s) neg_inv=%s" % [planted, harvested, lv, str(cap_ok), str(neg_inv)])


func _s07_save_load_checkpoint_and_corruption() -> void:
	GameStateManager.setup_mq6_preview_handoff("female", "Lia", true, false, true)
	InventoryManager.pesos = 777
	var cp_ok := QuestManager.start_mq6_mission(null, TMP_CP)
	var cp_snapshot := FileAccess.get_file_as_string(ProjectSettings.globalize_path(TMP_CP))

	var t0 := Time.get_ticks_msec()
	var roundtrips_ok := true
	for i in range(25):
		InventoryManager.pesos = 100 + i * 7
		if not GameStateManager.save_game(false, null, TMP_SAVE):
			roundtrips_ok = false
			break
		InventoryManager.pesos = 0
		if not GameStateManager.load_game(false, TMP_SAVE, false):
			roundtrips_ok = false
			break
		if InventoryManager.pesos != 100 + i * 7:
			roundtrips_ok = false
			break
	var dt := Time.get_ticks_msec() - t0

	# Corrupt JSON resilience check
	var f := FileAccess.open(ProjectSettings.globalize_path(TMP_BAD), FileAccess.WRITE)
	f.store_string("{corrupted_json: [1, 2,")
	f.close()
	var bad_load_rejected := not GameStateManager.load_game(false, TMP_BAD, false)
	var bad_meta := GameStateManager.get_slot_metadata(false, TMP_BAD)
	var bad_meta_flagged := bool(bad_meta.get("exists", false)) and not bool(bad_meta.get("valid", true))

	# Verify Protected MQ6 Checkpoint stayed untouched across 25 normal saves
	var cp_after := FileAccess.get_file_as_string(ProjectSettings.globalize_path(TMP_CP))
	var cp_intact := (cp_snapshot == cp_after) and GameStateManager.load_game(true, TMP_CP, false) and InventoryManager.pesos == 777
	TimeManager.remove_pause_reason("mq6_mission")

	var ok := cp_ok and roundtrips_ok and bad_load_rejected and bad_meta_flagged and cp_intact
	_record("S07", ok, "25_roundtrips=%s(%dms) corrupt_rejected=%s cp_isolated_intact=%s" % [
		str(roundtrips_ok), dt, str(bad_load_rejected and bad_meta_flagged), str(cp_intact)
	])


func _s08_progression_and_truth_table_fuzz() -> void:
	# 1. Fuzz 500 truth-table cases including invalid choice classes
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var classes: Array[String] = ["safe", "unsafe", "", "invalid", "SAFE", "null"]
	var fuzz_ok := true
	for _i in range(500):
		var c1 := rng.randi_range(0, 1) == 1
		var c2 := rng.randi_range(0, 1) == 1
		var c3 := rng.randi_range(0, 1) == 1
		var cls: String = classes[rng.randi_range(0, classes.size() - 1)]
		var res := QuestManager.evaluate_ending_eligibility_truth_table(c1, c2, c3, cls)
		if cls != "safe" and cls != "unsafe":
			if res != "pending":
				fuzz_ok = false
		elif c1 and c2 and c3 and cls == "safe":
			if res != "good":
				fuzz_ok = false
		else:
			if res != "bad":
				fuzz_ok = false

	# 2. WorldRouter locked-area & bogus-area spam must never leave _is_transitioning stuck
	GameStateManager.start_fresh_game("male", "Marco")
	var blocked_count := {"n": 0}
	var cb := func(_aid: String, _reason: String): blocked_count["n"] = int(blocked_count["n"]) + 1
	WorldRouter.travel_blocked.connect(cb)
	for _j in range(20):
		WorldRouter.travel_to("map02_barangay")
		WorldRouter.travel_to("map03_riverside")
		WorldRouter.travel_to("map04_newdawn")
		WorldRouter.travel_to("nonexistent_area_xyz")
	WorldRouter.travel_blocked.disconnect(cb)
	var router_ok := (int(blocked_count["n"]) == 60) and not WorldRouter._is_transitioning

	# 3. MQ1/MQ5/MQ6 commit idempotency spam (10x repeated calls)
	var mq1_first := QuestManager.commit_mq1_finale()
	var mq1_dup := false
	for _k in range(10):
		if QuestManager.commit_mq1_finale():
			mq1_dup = true

	var ok := fuzz_ok and router_ok and mq1_first and not mq1_dup
	_record("S08", ok, "500_truth_fuzz=%s 60_locked_routes_blocked=%s router_unstuck=%s idempotent_commits=%s" % [
		str(fuzz_ok), str(int(blocked_count["n"]) == 60), str(not WorldRouter._is_transitioning), str(mq1_first and not mq1_dup)
	])


func _s09_intro_part1_hd_sprites_and_part2_stress() -> void:
	var t0 := Time.get_ticks_msec()
	var hd_paths: Array[String] = [
		CutscenePrologueOverlay.HD_YOUNG_ELIAS,
		CutscenePrologueOverlay.HD_YOUNG_ELIAS_FAREWELL,
		CutscenePrologueOverlay.HD_YOUNG_MC_MALE,
		CutscenePrologueOverlay.HD_YOUNG_MC_FEMALE,
		CutscenePrologueOverlay.HD_ADOPTIVE_FATHER,
		CutscenePrologueOverlay.HD_ADOPTIVE_MOTHER,
		CutscenePrologueOverlay.HD_ADULT_ELIAS,
		CutscenePrologueOverlay.HD_ADULT_MC_MALE,
		CutscenePrologueOverlay.HD_ADULT_MC_FEMALE,
		CutscenePrologueOverlay.HD_ADULT_MC_MALE_BACK,
		CutscenePrologueOverlay.HD_ADULT_MC_FEMALE_BACK,
	]
	var hd_ok := 0
	for hp: String in hd_paths:
		var tx := PamanaUITheme.load_tex(hp)
		if tx != null and tx.get_height() >= 256:
			hd_ok += 1

	var beats_stepped := 0
	var skip_idempotent := true
	var p2_cycles_ok := true
	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))

	for cycle in range(3):
		var gender := "male" if (cycle % 2 == 0) else "female"
		var pname := "Marco" if gender == "male" else "Lia"
		GameStateManager.start_fresh_game(gender, pname)

		var ov := CutscenePrologueOverlay.new()
		add_child(ov)
		var emits := {"n": 0}
		ov.cutscene_finished.connect(func(_sk: bool): emits["n"] = int(emits["n"]) + 1)
		ov.play_prologue()
		for bi in range(ov.get_step_count()):
			ov.set_step_for_preview(bi)
			beats_stepped += 1
		ov.finish(true)
		ov.finish(true)
		if int(emits["n"]) != 1 or TimeManager.is_paused():
			skip_idempotent = false
		ov.queue_free()
		await get_tree().process_frame

		# Part 2 real-time northern arrival + rapid skip stress
		WorldRouter.pending_spawn_tag = "intro_north"
		var farm := (load("res://world/map01a_family_farm.tscn") as PackedScene).instantiate() as Node2D
		add_child(farm)
		await get_tree().process_frame
		await get_tree().process_frame
		var dir := farm.call("get_intro2_director") as IntroPart2CutsceneDirector
		var player := farm.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		if dir == null or not dir.is_playing():
			p2_cycles_ok = false
		else:
			dir.trigger_skip()
			dir.trigger_skip()
			await get_tree().process_frame
			var dist := player.global_position.distance_to(IntroPart2CutsceneDirector.SAFE_EXTERIOR_ANCHOR) if player else 999.0
			if dir.is_playing() or dist > 2.0 or TimeManager.is_paused():
				p2_cycles_ok = false
		farm.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame

	var orphans_after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var orphan_delta := orphans_after - orphans_before
	if orphan_delta > 0:
		_warnings.append("S09: Orphan node count grew by +%d across 3 Intro Part 1+2 cycles" % orphan_delta)
	var dt := Time.get_ticks_msec() - t0
	var ok := (hd_ok == hd_paths.size()) and (beats_stepped == 66) and skip_idempotent and p2_cycles_ok and (orphan_delta <= 4) and not TimeManager.is_paused()
	_record("S09", ok, "hd_sprites=%d/%d beats=%d skip_idempotent=%s p2_3cycles=%s orphans_delta=%+d time=%dms" % [
		hd_ok, hd_paths.size(), beats_stepped, str(skip_idempotent), str(p2_cycles_ok), orphan_delta, dt
	])
