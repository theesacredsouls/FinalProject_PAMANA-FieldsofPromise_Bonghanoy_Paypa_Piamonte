extends Node
## Standalone Godot Editor (F6) Preview Launcher for Main Quest 6 ("The Promise We Keep")
## Seeds verified MQ5-completed readiness state and lets you preview CS_MQ06_01, SQ 6.1-6.3,
## the mandatory consequential final choice, CS_MQ06_02, and Good/Bad eligibility storage.

var _world: Node2D = null
var _overlay: CanvasLayer = null
var _gender: String = "male"
var _sq1: bool = true
var _sq4: bool = true
var _sq5: bool = true
var _status_lbl: Label = null


func _ready() -> void:
	_build_preview_bar()
	_load_site_for_mq6()


func _build_preview_bar() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 60
	add_child(_overlay)

	var bar := PanelContainer.new()
	bar.position = Vector2(8, 318)
	bar.size = Vector2(624, 36)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#102118", 0.94)
	sb.border_color = Color("#d89a3c")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	bar.add_theme_stylebox_override("panel", sb)
	_overlay.add_child(bar)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	bar.add_child(hb)

	var btns := [
		["CS_MQ06_01", func(): _play_cs01()],
		["Final Choice", func(): _open_final_choice()],
		["CS_MQ06_02", func(): _play_cs02()],
		["Toggle MC", func(): _toggle_gender()],
		["Flags 3/3↔0/3", func(): _toggle_flags()],
		["Interactive", func(): _overlay.visible = false],
	]
	for spec: Array in btns:
		var b := Button.new()
		b.text = str(spec[0])
		b.add_theme_font_size_override("font_size", 7)
		b.pressed.connect(spec[1] as Callable)
		hb.add_child(b)

	_status_lbl = Label.new()
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.add_theme_font_size_override("font_size", 7)
	_status_lbl.add_theme_color_override("font_color", Color("#f2d58a"))
	hb.add_child(_status_lbl)


func _load_site_for_mq6() -> void:
	if _world and is_instance_valid(_world):
		_world.queue_free()
		await get_tree().process_frame
	GameStateManager.setup_mq6_preview_handoff(_gender, "", _sq1, _sq4, _sq5)
	QuestManager.start_mq6_mission(null, "res://tools/mq5_mq6_evidence/_preview_mq6_cp.json")
	WorldRouter.pending_spawn_tag = "mq6_official_entry"
	var packed := load("res://world/map04_newdawn_site.tscn") as PackedScene
	_world = packed.instantiate() as Node2D
	add_child(_world)
	await get_tree().process_frame
	_update_status("MQ6 Ready (%s | Prep %d/3)" % [GameStateManager.mc_name, GameStateManager.get_rescue_readiness_count()])


func _ensure_mq6_director() -> MQ6CutsceneDirector:
	if not _world:
		return null
	var dir := _world.get_node_or_null("MQ6CutsceneDirector") as MQ6CutsceneDirector
	if dir == null:
		dir = MQ6CutsceneDirector.new()
		dir.name = "MQ6CutsceneDirector"
		_world.add_child(dir)
		var p_node := _world.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		var hud := _world.get("_hud") as Map01AHud
		var npc_coord := _world.get("_npc_coord") as NpcSceneCoordinator
		dir.bind_world(_world, p_node, hud, npc_coord)
	return dir


func _play_cs01() -> void:
	await _load_site_for_mq6()
	var dir := _ensure_mq6_director()
	if dir:
		dir.request_scene("CS_MQ06_01", true)
		_update_status("Playing CS_MQ06_01")


func _open_final_choice() -> void:
	await _load_site_for_mq6()
	QuestManager.commit_cs_mq06_01()
	GameStateManager.mq6_state["sq61_diagram_confirmed"] = true
	GameStateManager.mq6_state["sq61_offices_reached"] = true
	QuestManager.commit_sq61_authorized_entry()
	GameStateManager.mq6_state["sq62_room_identified"] = true
	GameStateManager.mq6_state["sq62_elias_heard"] = true
	QuestManager.commit_sq62_locked_annex()
	var p := _world.get_node_or_null("MapExplorerPlayer") as Node2D
	if p:
		p.global_position = Vector2(1410, 444)
	if _world.has_method("open_mq6_final_choice_dialogue"):
		_world.call("open_mq6_final_choice_dialogue")
	_update_status("SQ 6.3 Final Choice Active")


func _play_cs02() -> void:
	await _load_site_for_mq6()
	QuestManager.commit_cs_mq06_01()
	GameStateManager.mq6_state["sq61_diagram_confirmed"] = true
	GameStateManager.mq6_state["sq61_offices_reached"] = true
	QuestManager.commit_sq61_authorized_entry()
	GameStateManager.mq6_state["sq62_room_identified"] = true
	GameStateManager.mq6_state["sq62_elias_heard"] = true
	QuestManager.commit_sq62_locked_annex()
	QuestManager.record_mq6_final_choice("choice_lawful_stand_together")
	var dir := _ensure_mq6_director()
	if dir:
		dir.request_scene("CS_MQ06_02", true)
		_update_status("Playing CS_MQ06_02 (Neutral Finale)")


func _toggle_gender() -> void:
	_gender = "female" if _gender == "male" else "male"
	_load_site_for_mq6()


func _toggle_flags() -> void:
	var nxt := not (_sq1 and _sq4 and _sq5)
	_sq1 = nxt
	_sq4 = nxt
	_sq5 = nxt
	_load_site_for_mq6()


func _update_status(txt: String) -> void:
	if _status_lbl:
		_status_lbl.text = txt
