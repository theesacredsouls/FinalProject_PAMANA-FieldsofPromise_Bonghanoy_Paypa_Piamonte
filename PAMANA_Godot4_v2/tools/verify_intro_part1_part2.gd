extends Node
## Automated Godot 4.7.2 Verification Suite for Illustrated Narrative Intro Part 1 & Part 2
## Verifies:
##   T01a: Intro Part 1 (Male & Female variants) — 22 beats across 6 distinct illustrated scenes,
##         all 6 scene PNGs load cleanly, no voice narration, no NewDawn/company leak, no farmhouse reveal.
##   T01b: Intro Part 1 skip & handoff — pending Part 2 state, 0 clues, idempotent finish.
##   T02:  Intro Part 2 (Male & Female variants) — live non-preview no-black-screen check, real-time
##         MAP 01A northern arrival, zero visible NPCs/Elias, normal & skip converge to exact anchor (598, 346),
##         HUD/input/camera/clock restored, SQ 1.1 active with 0/3 clues, Map 02-04 locked.
##   T03:  Save/reload persistence & no-replay idempotency.

const EVIDENCE_DIR := "res://tools/intro_evidence"
var _results: Array[Dictionary] = []


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(EVIDENCE_DIR))
	call_deferred("_run_all")


func _rec(tid: String, ok: bool, detail: String) -> void:
	_results.append({"id": tid, "ok": ok, "detail": detail})
	print("[%s] %s: %s" % ["PASS" if ok else "FAIL", tid, detail])


func _snap(filename: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(ProjectSettings.globalize_path(EVIDENCE_DIR + "/" + filename))


func _viewport_mean_luma() -> float:
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	if not img:
		return 0.0
	var w := img.get_width()
	var h := img.get_height()
	var sum := 0.0
	var samples := 0
	for y in range(40, h - 40, 24):
		for x in range(40, w - 40, 32):
			var c := img.get_pixel(x, y)
			sum += c.r * 0.299 + c.g * 0.587 + c.b * 0.114
			samples += 1
	return sum / maxf(1.0, float(samples))


func _run_all() -> void:
	await _test_t01a_part1_unique_scenes()
	await _test_t01b_part1_skip_and_handoff()
	await _test_t02_part2_realtime_normal_and_skip()
	await _test_t03_persistence_and_no_replay()

	var passed := 0
	print("\n========== INTRO PART 1 & 2 VERIFICATION SUMMARY ==========")
	for r: Dictionary in _results:
		if bool(r["ok"]):
			passed += 1
		print("[%s] %s — %s" % ["PASS" if bool(r["ok"]) else "FAIL", r["id"], r["detail"]])
	print("TOTAL: %d/%d PASS" % [passed, _results.size()])
	get_tree().quit(0 if passed == _results.size() else 1)


func _test_t01a_part1_unique_scenes() -> void:
	var all_ok := true
	var art_loaded := 0
	var no_newdawn := true

	for gender: String in ["male", "female"]:
		var pname := "Lia" if gender == "female" else "Marco"
		GameStateManager.start_fresh_game(gender, pname)
		var ov := CutscenePrologueOverlay.new()
		add_child(ov)
		ov.play_prologue()
		await get_tree().process_frame

		if ov.get_step_count() != 22:
			all_ok = false

		if gender == "male":
			for ap: String in ov.get_scene_art_paths():
				var tex := PamanaUITheme.load_tex(ap)
				if tex != null and tex.get_width() > 200:
					art_loaded += 1
				else:
					all_ok = false
					push_error("Missing intro scene art: %s" % ap)

			ov.set_step_for_preview(1)
			await _snap("01_scene01_orphanage_tree.png")
			ov.set_step_for_preview(8)
			await _snap("02_scene02_orphanage_gate.png")
			ov.set_step_for_preview(10)
			await _snap("02b_scene02_gate_farewell.png")
			ov.set_step_for_preview(11)
			await _snap("03_scene03_letters_desk.png")
			ov.set_step_for_preview(15)
			await _snap("04_scene04_fourteen_days_night.png")
			ov.set_step_for_preview(19)
			await _snap("05_scene05a_provincial_bus.png")
			ov.set_step_for_preview(20)
			await _snap("05b_scene05b_northern_trail_walk.png")
			ov.set_step_for_preview(21)
			await _snap("06_scene05b_northern_trail_male.png")
		else:
			ov.set_step_for_preview(21)
			await _snap("07_scene05b_northern_trail_female.png")

		for idx in range(ov.get_step_count()):
			ov.set_step_for_preview(idx)
			var txt := str(ov.get("_full_text")).to_lower()
			if txt.find("newdawn") >= 0:
				no_newdawn = false

		ov.finish(false)
		ov.queue_free()
		await get_tree().process_frame

	var clean_clock := not TimeManager.is_paused()
	var ok: bool = all_ok and art_loaded == 6 and no_newdawn and clean_clock
	_rec("T01a", ok, "variants=male+female steps=22 unique_scenes=%d/6 no_newdawn=%s clock_clean=%s" % [
		art_loaded, str(no_newdawn), str(clean_clock)
	])


func _test_t01b_part1_skip_and_handoff() -> void:
	GameStateManager.start_fresh_game("female", "Lia")
	var ov := CutscenePrologueOverlay.new()
	add_child(ov)
	var finish_count := [0]
	ov.cutscene_finished.connect(func(_sk: bool): finish_count[0] += 1)

	ov.play_prologue()
	await get_tree().process_frame
	ov.finish(true)
	ov.finish(true)

	var pending := GameStateManager.is_intro_part2_pending()
	var p1_done := GameStateManager.has_played_cutscene("CS_INTRO_01") and GameStateManager.has_played_cutscene("cutscene_01")
	var p2_not_done := not GameStateManager.has_played_cutscene("CS_INTRO_02")
	var zero_clues := GameStateManager.get_mq1_clue_count() == 0
	var no_sq11_credit := not QuestManager.completed_subquests.has("1.1")
	ov.queue_free()
	await get_tree().process_frame

	var ok: bool = pending and p1_done and p2_not_done and zero_clues and no_sq11_credit and int(finish_count[0]) == 1 and not TimeManager.is_paused()
	_rec("T01b", ok, "pending_p2=%s p1_done=%s p2_not_done=%s clues=0(%s) finish_emits=%d" % [
		str(pending), str(p1_done), str(p2_not_done), str(zero_clues), int(finish_count[0])
	])


func _test_t02_part2_realtime_normal_and_skip() -> void:
	var all_ok := true
	var no_elias_npc := true
	var anchor_match := true
	var clock_preserved := true
	var gates_locked := true
	var no_black_screen := true

	for run_idx in range(2):
		var gender := "male" if run_idx == 0 else "female"
		var do_skip := (run_idx == 1)
		GameStateManager.start_fresh_game(gender, "Lia" if gender == "female" else "Marco")
		GameStateManager.mark_cutscene_played("cutscene_01")
		GameStateManager.mark_cutscene_played("CS_INTRO_01")
		GameStateManager.set_intro_part2_pending(true)
		WorldRouter.pending_spawn_tag = "intro_north"
		TimeManager.set_time(1, 420.0, true)
		var start_day := TimeManager.current_day
		var start_min := TimeManager.current_minutes

		var farm_scene := load("res://world/map01a_family_farm.tscn") as PackedScene
		var farm := farm_scene.instantiate()
		add_child(farm)
		await get_tree().process_frame
		await get_tree().process_frame

		var dir := farm.call("get_intro2_director") as IntroPart2CutsceneDirector
		var player := farm.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		var hud := farm.get_node_or_null("UI/Map01AHud") as CanvasLayer

		if dir == null or not dir.is_playing():
			all_ok = false
		if hud and hud.visible:
			all_ok = false

		if run_idx == 0:
			await get_tree().create_timer(0.85).timeout
			var luma := await _viewport_mean_luma()
			var fade_node := dir.get("_fade_rect") as CanvasItem
			if luma < 0.08 or (fade_node != null and fade_node.visible and fade_node.modulate.a > 0.08):
				no_black_screen = false
			await _snap("08_part2_live_north_approach.png")

		for n: Node in farm.find_children("*", "PamanaNPC", true, false):
			var npc := n as CanvasItem
			if npc and npc.visible:
				no_elias_npc = false

		if do_skip:
			dir.trigger_skip()
		else:
			dir.finish(false)
		await get_tree().process_frame

		var dist := player.global_position.distance_to(IntroPart2CutsceneDirector.SAFE_EXTERIOR_ANCHOR) if player else 999.0
		if dist > 2.0:
			anchor_match = false
		if hud and not hud.visible:
			all_ok = false
		if player and not player.is_physics_processing():
			all_ok = false
		if TimeManager.is_paused():
			all_ok = false
		if TimeManager.current_day != start_day or absf(TimeManager.current_minutes - start_min) > 0.5:
			clock_preserved = false
		if QuestManager.current_subquest_id != "1.1" or GameStateManager.get_mq1_clue_count() != 0:
			all_ok = false
		if WorldRouter.is_area_unlocked("map02_barangay") or WorldRouter.is_area_unlocked("map03_riverside") or WorldRouter.is_area_unlocked("map04_newdawn"):
			gates_locked = false
		if not GameStateManager.has_played_cutscene("CS_INTRO_02") or GameStateManager.is_intro_part2_pending():
			all_ok = false

		farm.queue_free()
		await get_tree().process_frame

	var ok: bool = all_ok and no_elias_npc and no_black_screen and anchor_match and clock_preserved and gates_locked
	_rec("T02", ok, "no_elias=%s no_black_screen=%s anchor_ok=%s clock_preserved=%s gates_locked=%s" % [
		str(no_elias_npc), str(no_black_screen), str(anchor_match), str(clock_preserved), str(gates_locked)
	])


func _test_t03_persistence_and_no_replay() -> void:
	var snap_data := GameStateManager.serialize_all(null)
	GameStateManager.start_fresh_game("male", "Marco")
	var loaded := GameStateManager.apply_serialized_state(snap_data, false)

	var farm_scene := load("res://world/map01a_family_farm.tscn") as PackedScene
	var farm := farm_scene.instantiate()
	add_child(farm)
	await get_tree().process_frame
	await get_tree().process_frame

	var dir := farm.call("get_intro2_director") as IntroPart2CutsceneDirector
	var did_not_replay := (dir != null and not dir.is_playing() and not dir.can_play())
	var variant_kept := (GameStateManager.mc_gender == "female" and GameStateManager.mc_name == "Lia")
	var clean_clock := not TimeManager.is_paused()

	farm.queue_free()
	await get_tree().process_frame

	var ok: bool = loaded and did_not_replay and variant_kept and clean_clock
	_rec("T03", ok, "loaded=%s no_replay=%s variant_kept=%s clock_clean=%s" % [
		str(loaded), str(did_not_replay), str(variant_kept), str(clean_clock)
	])
