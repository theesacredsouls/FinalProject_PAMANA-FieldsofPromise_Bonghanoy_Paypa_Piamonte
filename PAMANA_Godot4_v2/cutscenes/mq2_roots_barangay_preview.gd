extends Node
## Standalone Godot Editor (F6) Preview Launcher for Main Quest 2 ("Roots of the Barangay")
## Seeds verified MQ1-complete state on MAP 02 Barangay Village so you can preview
## CS_MQ02_01, CS_MQ02_02, CS_MQ02_03, toggle Male/Female MC, or play interactively.

var _world: Node2D = null
var _overlay: CanvasLayer = null
var _gender: String = "male"
var _status_lbl: Label = null


func _ready() -> void:
	_build_preview_bar()
	_reload_world_state()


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
		["CS_MQ02_01", func(): _play_scene("CS_MQ02_01")],
		["CS_MQ02_02", func(): _play_scene("CS_MQ02_02")],
		["CS_MQ02_03", func(): _play_scene("CS_MQ02_03")],
		["Toggle MC", func(): _toggle_gender()],
		["Interactive", func(): _hide_bar_for_play()],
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


func _reload_world_state() -> void:
	if _world and is_instance_valid(_world):
		_world.queue_free()
		await get_tree().process_frame
	GameStateManager.setup_mq2_preview_handoff(_gender, "")
	TimeManager.set_time(2, 540.0, true)
	var packed := load("res://world/map02_barangay_village.tscn") as PackedScene
	_world = packed.instantiate() as Node2D
	add_child(_world)
	await get_tree().process_frame
	_update_status("MQ2 Preview Ready (%s)" % GameStateManager.mc_name)


func _play_scene(scene_id: String) -> void:
	await _reload_world_state()
	QuestManager.completed_subquests["2.1"] = true
	GameStateManager.mq2_state["starter_pechay_harvested"] = 3
	GameStateManager.mq2_state["sq21_complete"] = true
	if scene_id in ["CS_MQ02_02", "CS_MQ02_03"]:
		QuestManager.commit_cs_mq02_01()
		QuestManager.completed_subquests["2.2"] = true
		QuestManager.completed_subquests["2.3"] = true
		QuestManager.current_subquest_id = "2.4"
		GameStateManager.mq2_state["account_tomas"] = true
		GameStateManager.mq2_state["account_supporter"] = true
		GameStateManager.mq2_state["account_rosa"] = true
		GameStateManager.mq2_state["meeting_reference_inspected"] = true
		GameStateManager.mq2_state["sq24_compared"] = true
	if scene_id == "CS_MQ02_03":
		QuestManager.commit_cs_mq02_02()
	var dir := _world.get_node_or_null("MQ2CutsceneDirector") as MQ2CutsceneDirector
	if dir == null:
		dir = MQ2CutsceneDirector.new()
		dir.name = "MQ2CutsceneDirector"
		_world.add_child(dir)
		var p_node := _world.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		var hud := _world.get("_hud") as Map01AHud
		var npc_coord := _world.get("_npc_coord") as NpcSceneCoordinator
		dir.bind_world(_world, p_node, hud, npc_coord)
	if dir:
		dir.request_scene(scene_id, true)
		_update_status("Playing %s" % scene_id)


func _toggle_gender() -> void:
	_gender = "female" if _gender == "male" else "male"
	_reload_world_state()


func _hide_bar_for_play() -> void:
	if _overlay:
		_overlay.visible = false


func _update_status(txt: String) -> void:
	if _status_lbl:
		_status_lbl.text = txt
